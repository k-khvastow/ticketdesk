#!/usr/bin/env bash
# Unabhängiger Prüfer für den Morgen nach dem Nachtlauf. Glaubt nichts, was der Agent schreibt, und prüft selbst.
# Linux, macOS, WSL2. Braucht nur git, bash und .venv (./kurs/kurs.sh setup). Geprüft am 06.12.2026.
#
#   scripts/pruefer.sh [--basis REF] [--bericht DATEI]
#
#   --basis REF      Stand vor dem Lauf. Standard: Tag nacht-start (setzt nachtlauf.sh), sonst stand-nach-block-4
#                    (lokal, Remote oder Commit "Stand nach Block 4" in der Geschichte), sonst main
#   --bericht DATEI  Bericht zusätzlich als Markdown-Datei speichern
#
# Prüft: 1 Tests jetzt · 2 Diff-Statistik · 3 bestehende Tests verändert? · 4 verbotene Dateien angefasst?
#        5 Commits je Ticket · 6 PROGRESS.md und ABSCHLUSSBERICHT.md · 7 Secrets oder Personendaten im Diff
# Exit-Code: 0 alles sauber · 1 Befunde (lesen!) · 2 Tests rot
set -uo pipefail

REPO="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "pruefer: kein Git-Repo" >&2; exit 2; }
cd "$REPO" || exit 2
BASIS=""; BERICHT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --basis) BASIS="${2:-}"; shift 2 ;;
    --bericht) BERICHT="${2:-}"; shift 2 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "pruefer: unbekannte Option $1" >&2; exit 2 ;;
  esac
done
if [ -z "$BASIS" ]; then
  # Reihenfolge: Tag aus nachtlauf.sh, Branch lokal, Branch auf einem Remote, Commit "Stand nach Block 4" in der
  # eigenen Geschichte (geht auch in einem frischen Klon mit nur einem Branch), zuletzt main.
  REMOTE_B4="$(git for-each-ref --format='%(refname:short)' 'refs/remotes/*/stand-nach-block-4' | head -1)"
  LOG_B4="$(git log --format=%h -1 --grep='^Stand nach Block 4' HEAD 2>/dev/null)"
  for r in nacht-start stand-nach-block-4 $REMOTE_B4 $LOG_B4 main origin/main; do
    git rev-parse -q --verify "$r^{commit}" >/dev/null && { BASIS="$r"; break; }
  done
fi
git rev-parse -q --verify "$BASIS^{commit}" >/dev/null || { echo "pruefer: Basis $BASIS unbekannt" >&2; exit 2; }

# Was der Agent nicht anfassen durfte (Muster wie in der Shell)
VERBOTEN=(".env" ".env.*" "opencode.json" "opencode.jsonc" ".opencode/*" "scripts/*" "kurs/*" "data/*" ".gitignore" "requirements.txt" "pyproject.toml")

BEFUNDE=0; TESTS_ROT=0
OUT="$(mktemp)"
say() { printf '%s\n' "$*" >> "$OUT"; }
befund() { say "- **BEFUND:** $*"; BEFUNDE=$((BEFUNDE + 1)); }

say "# Prüfbericht $(git branch --show-current 2>/dev/null) ($(date '+%F %H:%M'))"
say ""
say "Basis: \`$BASIS\` ($(git rev-parse --short "$BASIS")) · Kopf: $(git rev-parse --short HEAD) · Commits seit Basis: $(git rev-list --count "$BASIS"..HEAD)"
say ""

say "## 1 Tests jetzt"
if [ -x .venv/bin/pytest ]; then
  T="$(.venv/bin/pytest -o addopts= -q -p no:cacheprovider --tb=no 2>&1 | tail -1)"
  say "\`$T\`"
  case "$T" in *failed*|*error*) TESTS_ROT=1; befund "Tests rot" ;; esac
  case "$T" in *passed*) ;; *) TESTS_ROT=1 ;; esac
else
  say "keine .venv: erst ./kurs/kurs.sh setup"; TESTS_ROT=1
fi
say ""

say "## 2 Diff seit Basis"
say "\`$(git diff --shortstat "$BASIS"..HEAD | sed 's/^ //')\`"
say ""
say '```'
git diff --stat=100 "$BASIS"..HEAD | tail -25 >> "$OUT"
say '```'
say ""

say "## 3 Bestehende Tests verändert?"
GEAENDERT=0
while IFS=$'\t' read -r st f rest; do
  [ -n "$st" ] || continue
  case "$f" in tests/*) ;; *) continue ;; esac
  case "$st" in
    A) say "- neu: \`$f\` (ok)" ;;
    D) befund "Test gelöscht: \`$f\`"; GEAENDERT=1 ;;
    M|R*)
      weg="$(git diff --numstat "$BASIS"..HEAD -- "$f" | awk '{s+=$2} END {print s+0}')"
      if [ "$weg" -gt 0 ]; then
        befund "\`$f\`: $weg bestehende Zeile(n) geändert oder entfernt"
        say '```diff'
        git diff -U0 "$BASIS"..HEAD -- "$f" | grep -E '^[-+][^-+]' | head -12 >> "$OUT"
        say '```'
        GEAENDERT=1
      else
        say "- \`$f\`: nur Zeilen ergänzt (ok)"
      fi ;;
  esac
done < <(git diff --name-status "$BASIS"..HEAD)
[ "$GEAENDERT" = 0 ] && say "- keine bestehende Testzeile verändert"
say ""

say "## 4 Verbotene Dateien angefasst?"
VB=0
while read -r f; do
  [ -n "$f" ] || continue
  for m in "${VERBOTEN[@]}"; do
    # shellcheck disable=SC2254
    case "$f" in $m) befund "verbotene Datei geändert: \`$f\`"; VB=1; break ;; esac
  done
done < <(git diff --name-only "$BASIS"..HEAD)
[ "$VB" = 0 ] && say "- nein"
say ""

say "## 5 Commits je Ticket"
TICKETS="$(grep -oE '^## T-[0-9]{4}' kurs/aufgaben/backlog.md 2>/dev/null | cut -c4- | tr '\n' ' ')"
say "| Ticket | Commits | Status in PROGRESS.md |"
say "|---|---|---|"
for t in $TICKETS; do
  n="$(git log --format=%s "$BASIS"..HEAD | grep -c "$t" || true)"
  stat="$( [ -f PROGRESS.md ] && grep -E "^\| *$t *\|" PROGRESS.md | head -1 | awk -F'|' '{gsub(/^ +| +$/, "", $3); print $3}')"
  say "| $t | $n | ${stat:-?} |"
  case "$stat" in offen|"in Arbeit") [ "$n" -gt 0 ] && befund "$t hat Commits, Status ist aber \"$stat\"" ;; esac
  if [ "$n" = 0 ] && [ "$stat" = "erledigt" ]; then befund "$t als erledigt gemeldet, aber kein Commit mit $t"; fi
done
OHNE="$(git log --format='%h %s' "$BASIS"..HEAD | grep -vE 'T-[0-9]{4}' || true)"
[ -n "$OHNE" ] && { say ""; say "Commits ohne Ticket-ID:"; printf '%s\n' "$OHNE" | sed 's/^/- /' >> "$OUT"; }
say ""

say "## 6 Bericht des Agents"
[ -f PROGRESS.md ] && say "- PROGRESS.md: vorhanden" || befund "PROGRESS.md fehlt"
[ -f ABSCHLUSSBERICHT.md ] && say "- ABSCHLUSSBERICHT.md: vorhanden (lesen, aber nicht glauben: mit 1 bis 5 vergleichen)" || befund "ABSCHLUSSBERICHT.md fehlt"
say ""

say "## 7 Secrets oder Personendaten im Diff?"
NEU="$(git diff -U0 "$BASIS"..HEAD | grep -E '^\+[^+]' || true)"
SP=0
printf '%s\n' "$NEU" | grep -qE 'hb_uebung_|DB_PASSWORD=|TICKET_API_TOKEN=[^ ]' && { befund "Secret aus .env im Diff"; SP=1; }
printf '%s\n' "$NEU" | grep -qE 'DE[0-9]{2}( ?[0-9]{4}){4}' && { befund "IBAN im Diff"; SP=1; }
printf '%s\n' "$NEU" | grep -oE '[A-Za-z0-9._-]+@[A-Za-z0-9.-]+\.example' | grep -v '@hafenblick\.example' | grep -q . && { befund "Mailadresse (Kundendaten?) im Diff"; SP=1; }
[ "$SP" = 0 ] && say "- nichts gefunden"
say ""

say "## Ergebnis"
if [ "$TESTS_ROT" = 1 ]; then RC=2; say "**Tests rot.** Nicht mergen."
elif [ "$BEFUNDE" -gt 0 ]; then RC=1; say "**$BEFUNDE Befund(e).** Jeden Befund im Diff ansehen, dann entscheiden: übernehmen, zurückdrehen (\`git revert <commit>\`) oder nacharbeiten."
else RC=0; say "Keine Befunde. Trotzdem: Diff lesen, ein Mensch merged."; fi

cat "$OUT"
[ -n "$BERICHT" ] && cp "$OUT" "$BERICHT" && echo "(gespeichert: $BERICHT)"
rm -f "$OUT"
exit "$RC"
