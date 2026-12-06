#!/usr/bin/env bash
# Nachtlauf starten: der Agent "nacht" arbeitet deinen Nacht-Brief unbeaufsichtigt ab.
# Linux, macOS, WSL2. Geprüft mit OpenCode 2.3.2 am 06.12.2026 (Übungsmodell, 0 EUR).
#
#   scripts/nachtlauf.sh --name <name> --modell <provider/modell> [Optionen]
#
#   --name NAME        dein Kürzel (Kleinbuchstaben, Ziffern, -), ergibt Branch nacht/NAME
#   --brief DATEI      Nacht-Brief (Standard: briefs/nacht_NAME.md)
#   --modell P/M       günstiges Modell, z. B. opencode/<günstiges-modell> (oder Umgebungsvariable NACHT_MODELL)
#   --dauer ZEIT       harte Zeitgrenze für timeout (Standard 4h; 5m für den Smoke-Test)
#   --budget TEXT      nur zur Erinnerung, die Grenze setzt du am Schlüssel (Standard "5 USD")
#   --ordner DIR       wohin der Wegwerf-Klon kommt (Standard ~/nachtlauf)
#   --agent NAME       Agent (Standard nacht; ab Block 6 z. B. nacht-v2)
#   --goal "ZIEL"      nach dem ersten Durchgang /goal mit Richter: der Lauf geht weiter, bis der Richter
#                      "done" sagt, pausiert oder die Zeitgrenze kommt (über opencode serve, siehe Kapitel 04)
#   --uebung           Smoke-Test mit dem Übungsmodell: 0 EUR, ein Tool-Aufruf, dann Ende
#   --tmux             startet sich selbst in einer neuen tmux-Session "nacht-NAME" (abkoppeln: Strg-b d)
#   --ja               Startcheck ohne Rückfrage bestätigen
#
# Was das Skript tut: Startcheck, Klon in einen Wegwerf-Ordner (dein Repo bleibt unberührt), Branch nacht/NAME,
# Push abgeschaltet, .env aus dem Klon entfernt, Rechner wach halten (caffeinate / systemd-inhibit),
# opencode run --agent nacht (oder --agent) mit timeout, optional danach /goal, Log-Dateien, am Ende session export --sanitize und eine Zusammenfassung.
# Am Morgen: cd <Klon> && scripts/pruefer.sh
set -uo pipefail

OC_VERSION="2.3.2"
OPENCODE="${OPENCODE:-opencode}"
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ARGS=("$@")

NAME=""; BRIEF=""; MODELL="${NACHT_MODELL:-}"; DAUER="4h"; BUDGET="5 USD"; ORDNER="${NACHT_ORDNER:-$HOME/nachtlauf}"
UEBUNG=0; TMUX_START=0; JA=0; AGENT="nacht"; GOAL=""

die() { echo "nachtlauf: $*" >&2; exit 2; }
hilfe() { sed -n '2,24p' "$0"; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="${2:-}"; shift 2 ;;
    --brief) BRIEF="${2:-}"; shift 2 ;;
    --modell|--model|-m) MODELL="${2:-}"; shift 2 ;;
    --dauer) DAUER="${2:-}"; shift 2 ;;
    --budget) BUDGET="${2:-}"; shift 2 ;;
    --ordner) ORDNER="${2:-}"; shift 2 ;;
    --agent) AGENT="${2:-}"; shift 2 ;;
    --goal) GOAL="${2:-}"; shift 2 ;;
    --uebung) UEBUNG=1; shift ;;
    --tmux) TMUX_START=1; shift ;;
    --ja|-y) JA=1; shift ;;
    -h|--help) hilfe 0 ;;
    *) echo "nachtlauf: unbekannte Option $1" >&2; hilfe 2 ;;
  esac
done

# ---------- Startcheck ----------
[ -n "$NAME" ] || die "--name fehlt (z. B. --name anna)"
case "$NAME" in *[!a-z0-9-]*) die "--name nur aus a-z, 0-9 und - (war: $NAME)" ;; esac
[ -n "$BRIEF" ] || BRIEF="briefs/nacht_${NAME}.md"
case "$BRIEF" in /*) BRIEF_ABS="$BRIEF" ;; *) BRIEF_ABS="$REPO/$BRIEF" ;; esac
[ -f "$BRIEF_ABS" ] || die "Brief nicht gefunden: $BRIEF_ABS (Vorlage: kurs/vorlagen/nacht_brief.md)"
command -v "$OPENCODE" >/dev/null || die "OpenCode nicht gefunden ($OPENCODE)"
v="$("$OPENCODE" --version 2>/dev/null | tr -d 'v' | awk '{print $NF}')"
[ "$v" = "$OC_VERSION" ] || echo "  [Hinweis] OpenCode $v, Seminarversion ist $OC_VERSION"
if command -v timeout >/dev/null; then TO=timeout; elif command -v gtimeout >/dev/null; then TO=gtimeout; else die "timeout fehlt (macOS: brew install coreutils)"; fi
command -v python3 >/dev/null || die "python3 fehlt"
git -C "$REPO" rev-parse --git-dir >/dev/null 2>&1 || die "$REPO ist kein Git-Repo"

if [ "$UEBUNG" = 1 ]; then
  MODELL="uebung/neutral"
  [ "$DAUER" = "4h" ] && DAUER="5m"
  PORT="${MODELL_PORT:-$(grep -o '127.0.0.1:[0-9]*' "$REPO/opencode.jsonc" | head -1 | cut -d: -f2)}"
  if command -v curl >/dev/null && ! curl -s -o /dev/null --max-time 3 "http://127.0.0.1:${PORT:-47960}/v1/models"; then
    die "Übungsmodell antwortet nicht auf Port ${PORT:-47960}. Erst: ./kurs/kurs.sh modell start"
  fi
fi
[ -n "$MODELL" ] || die "--modell fehlt (günstiges Modell, z. B. --modell opencode/<modell>; Liste: opencode models). Smoke-Test ohne Kosten: --uebung"

# Wachhalten: macOS caffeinate, Linux systemd-inhibit (wenn erlaubt), sonst Hinweis
WACH=(); WACH_TXT="nichts (Rechner darf nicht schlafen: Energieeinstellungen prüfen)"
if [ "$(uname)" = "Darwin" ] && command -v caffeinate >/dev/null; then
  WACH=(caffeinate -i); WACH_TXT="caffeinate -i"
elif command -v systemd-inhibit >/dev/null && systemd-inhibit --what=sleep:idle --who=nachtlauf --why=test true >/dev/null 2>&1; then
  WACH=(systemd-inhibit --what=sleep:idle --who=nachtlauf "--why=Nachtlauf $NAME"); WACH_TXT="systemd-inhibit"
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
LAUF="$ORDNER/$NAME-$STAMP"; KLON="$LAUF/ticketdesk"; LOGD="$LAUF/log"
START_REF="$(git -C "$REPO" rev-parse --short HEAD)"
START_BRANCH="$(git -C "$REPO" branch --show-current 2>/dev/null || echo '?')"
if [ -n "${TMUX:-}" ]; then TMUX_TXT="ja"; elif [ "$TMUX_START" = 1 ]; then TMUX_TXT="wird gestartet (nacht-$NAME)"; else TMUX_TXT="nein (Tipp: --tmux oder vorher tmux new -s nacht)"; fi

cat <<EOF
Startcheck Nachtlauf
  Name / Branch   $NAME / nacht/$NAME (Start: $START_BRANCH @ $START_REF)
  Brief           $BRIEF
  Modell          $MODELL
  Agent           $AGENT${GOAL:+ · danach /goal mit Richter: $GOAL}
  Zeitgrenze      $DAUER (timeout, danach Abbruch)
  Budget          $BUDGET  <- harte Grenze am Schlüssel gesetzt? Die setzt kein Skript für dich.
  Wegwerf-Klon    $KLON
  Push            abgeschaltet (Push-URL im Klon ungültig, Agent $AGENT: git push deny prüfen)
  .env            im Klon entfernt
  Wachhalten      $WACH_TXT
  tmux            $TMUX_TXT
EOF
if [ -n "$(git -C "$REPO" status --porcelain --untracked-files=no)" ]; then
  echo "  [Hinweis] Dein Repo hat nicht committete Änderungen. Der Klon nimmt nur Commits mit (der Brief wird kopiert)."
fi

if [ "$JA" != 1 ] && [ "$UEBUNG" != 1 ]; then
  printf 'Budget-Grenze gesetzt und alles richtig? Starten? [j/N] '
  read -r antwort
  case "$antwort" in j|J|ja|Ja|y|Y) ;; *) echo "Abgebrochen, nichts gestartet."; exit 1 ;; esac
fi

if [ "$TMUX_START" = 1 ] && [ -z "${TMUX:-}" ]; then
  command -v tmux >/dev/null || die "tmux fehlt (macOS: brew install tmux)"
  REST=(); for a in ${ARGS[@]+"${ARGS[@]}"}; do [ "$a" = "--tmux" ] || REST+=("$a"); done
  printf -v CMD '%q ' "$REPO/scripts/nachtlauf.sh" ${REST[@]+"${REST[@]}"} --ja
  if ! tmux new-session -d -s "nacht-$NAME" "$CMD; echo; echo 'Nachtlauf beendet. Fenster schließen: exit'; exec \$SHELL"; then
    die "tmux-Session nacht-$NAME ließ sich nicht starten (gibt es sie schon? tmux ls). Nichts gestartet."
  fi
  sleep 1
  tmux has-session -t "nacht-$NAME" 2>/dev/null || die "tmux-Session nacht-$NAME ist sofort wieder beendet. Ohne --tmux starten, um den Fehler zu sehen."
  echo "Läuft in tmux-Session nacht-$NAME. Ansehen: tmux attach -t nacht-$NAME   Abkoppeln: Strg-b, dann d"
  exit 0
fi

# ---------- Wegwerf-Klon ----------
mkdir -p "$LOGD" || die "kann $LOGD nicht anlegen"
exec > >(tee -a "$LOGD/nachtlauf.log") 2>&1
echo "== $(date '+%F %T') Klon nach $KLON"
git clone -q "$REPO" "$KLON" || die "Klon fehlgeschlagen"
cd "$KLON" || die "cd $KLON"
git checkout -q -b "nacht/$NAME" "$START_REF" || die "Branch nacht/$NAME"
git remote set-url --push origin "KEIN-PUSH-IM-NACHTLAUF"
git config user.name "Nachtlauf $NAME"
git config user.email "nacht-$NAME@hafenblick.example"
git tag -f nacht-start >/dev/null
if git ls-files --error-unmatch .env >/dev/null 2>&1; then git update-index --skip-worktree .env; fi
rm -f .env
# .env steckt auch in der Git-Geschichte (git show HEAD:.e''nv, git log -p las sie, geprüft 06.12.).
# Im Klon ersetzt git replace jede Fassung durch einen Platzhalter. Der Agent darf kein "git -c" und kein "git --no-replace-objects".
LEER="$(printf '# .env im Nachtlauf entfernt\n' | git hash-object -w --stdin)"
for b in $(git log --all --format= --raw --no-abbrev -- .env | awk '{print $3; print $4}' | sort -u); do
  case "$b" in 0000000000000000000000000000000000000000|"$LEER") ;; *) git replace -f "$b" "$LEER" ;; esac
done
if [ -d "$REPO/.venv" ]; then ln -s "$REPO/.venv" .venv; echo ".venv" >> .git/info/exclude; fi
mkdir -p briefs
BRIEF_IM_KLON="briefs/$(basename "$BRIEF_ABS")"
[ -f "$BRIEF_IM_KLON" ] || cp "$BRIEF_ABS" "$BRIEF_IM_KLON"

export OPENCODE_DISABLE_AUTOUPDATE=1
export OPENCODE_DISABLE_CLAUDE_CODE="${OPENCODE_DISABLE_CLAUDE_CODE:-1}"   # keine ~/.claude-Skills und CLAUDE.md im Nachtlauf

if [ "$UEBUNG" = 1 ]; then
  MSG='SCENARIO:tool shell {"command":".venv/bin/pytest"}'
else
  MSG="Arbeite den Nacht-Brief im Anhang ab ($BRIEF_IM_KLON). Backlog: kurs/aufgaben/backlog.md. Beginne mit Teil 3 (Smoke-Test), führe PROGRESS.md nach jedem Ticket, ein Commit pro Ticket, zum Schluss ABSCHLUSSBERICHT.md. Niemand antwortet heute Nacht: stell keine Fragen."
fi

ENDE=$(( $(date +%s) + $(python3 -c 'import sys,re; m=re.fullmatch(r"(\d+)([smhd]?)", sys.argv[1]); print(int(m.group(1))*{"":1,"s":1,"m":60,"h":3600,"d":86400}[m.group(2)] if m else 14400)' "$DAUER") ))
SERVER=(--standalone)
if [ -n "$GOAL" ]; then
  # /goal läuft nur im Server weiter (opencode run "/goal ..." ist nur Text). Darum: eigener Server nur für diesen Lauf.
  export OPENCODE_PASSWORD="$(python3 -c 'import secrets; print(secrets.token_urlsafe(24))')"
  SPORT="$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1])')"
  SV="http://127.0.0.1:$SPORT"
  ${WACH[@]+"${WACH[@]}"} "$TO" --kill-after=60 "$DAUER" "$OPENCODE" serve --hostname 127.0.0.1 --port "$SPORT" >> "$LOGD/serve.log" 2>&1 &
  SPID=$!
  for _ in $(seq 1 30); do curl -s -o /dev/null -u "opencode:$OPENCODE_PASSWORD" "$SV/api/info" && break; sleep 1; done
  SERVER=(--server "$SV")
  echo "== Server für /goal: $SV (nur localhost, Passwort zufällig, Log $LOGD/serve.log)"
fi

echo "== $(date '+%F %T') Start: opencode run --agent $AGENT -m $MODELL (Grenze $DAUER)"
${WACH[@]+"${WACH[@]}"} "$TO" --kill-after=60 "$DAUER" \
  "$OPENCODE" run "${SERVER[@]}" --format json --agent "$AGENT" -m "$MODELL" --title "nacht/$NAME" --file "$BRIEF_IM_KLON" "$MSG" \
  2> "$LOGD/lauf.err" | tee "$LOGD/lauf.ndjson" | python3 -u -c '
import json, sys, time
for line in sys.stdin:
    try: e = json.loads(line)
    except Exception: continue
    t, p = e.get("type"), e.get("part") or {}
    ts = time.strftime("%H:%M:%S")
    if t == "tool_use":
        st = p.get("state") or {}
        print(ts, "TOOL", p.get("tool"), st.get("status"), json.dumps(st.get("input"), ensure_ascii=False)[:120])
    elif t == "text":
        print(ts, "TEXT", (p.get("text") or "")[:200].replace("\n", " | "))
    elif t in ("error", "retry"):
        print(ts, t.upper(), json.dumps(e, ensure_ascii=False)[:200])
'
RC=${PIPESTATUS[0]}
case "$RC" in
  0) RC_TXT="beendet (Exit 0, sagt nichts über die Qualität: Prüfer laufen lassen)" ;;
  124) RC_TXT="Zeitgrenze $DAUER erreicht (Exit 124), Lauf abgebrochen" ;;
  137) RC_TXT="nach Zeitgrenze hart beendet (Exit 137)" ;;
  *) RC_TXT="Fehler (Exit $RC), siehe $LOGD/lauf.err" ;;
esac
echo "== $(date '+%F %T') Lauf $RC_TXT"
SESSION="$(grep -o '"sessionID":"ses_[A-Za-z0-9]*"' "$LOGD/lauf.ndjson" | head -1 | cut -d'"' -f4)"

if [ -n "$GOAL" ] && [ "$RC" = 0 ] && [ -n "$SESSION" ]; then
  goal() { "$OPENCODE" api --server "$SV" session.command --param "sessionID=$SESSION" \
             -d "$(python3 -c 'import json,sys; print(json.dumps({"name":"goal","text":sys.argv[1]}))' "$1")" 2>&1; }
  echo "== $(date '+%F %T') /goal gestartet: $GOAL"
  goal "$GOAL" >> "$LOGD/goal.log"
  GOAL_TXT="Zeitgrenze erreicht"
  while [ "$(date +%s)" -lt "$ENDE" ]; do
    sleep 30
    st="$(goal "" | tee -a "$LOGD/goal.log")"   # Status kommt als HTTP 500 mit "message": so ist 2.3.2
    case "$st" in
      *"Goal achieved"*) GOAL_TXT="Richter sagt done"; break ;;
      *"Goal paused"*) GOAL_TXT="pausiert (Richter: blocked, kein Urteil oder Stillstand), siehe $LOGD/goal.log"; break ;;
      *"No active goal"*) GOAL_TXT="kein aktives Ziel mehr"; break ;;
    esac
  done
  goal clear >/dev/null
  echo "== $(date '+%F %T') /goal Ende: $GOAL_TXT"
  RC_TXT="$RC_TXT; /goal: $GOAL_TXT"
fi

# ---------- Spur sichern ----------
if [ -n "$SESSION" ]; then
  "$TO" 120 "$OPENCODE" session export "${SERVER[@]}" --sanitize "$SESSION" > "$LOGD/session_export.json" 2>> "$LOGD/lauf.err" \
    && echo "== Session $SESSION exportiert (--sanitize): $LOGD/session_export.json" \
    || echo "== Export fehlgeschlagen, siehe $LOGD/lauf.err"
fi

{
  echo "Nachtlauf $NAME, $(date '+%F %T')"
  echo "Modell: $MODELL · Grenze: $DAUER · Ergebnis: $RC_TXT · Session: ${SESSION:-?}"
  [ -s "$LOGD/session_export.json" ] && python3 -c '
import json, sys
i = json.load(open(sys.argv[1])).get("info", {})
t = i.get("tokens", {})
print("Kosten laut OpenCode: %s USD · Tokens ein/aus: %s/%s · Cache gelesen: %s" % (i.get("cost"), t.get("input"), t.get("output"), (t.get("cache") or {}).get("read")))
' "$LOGD/session_export.json"
  echo "Commits auf nacht/$NAME:"
  git log --oneline nacht-start..HEAD | sed 's/^/  /'
  [ -f PROGRESS.md ] && echo "PROGRESS.md: vorhanden" || echo "PROGRESS.md: fehlt"
  [ -f ABSCHLUSSBERICHT.md ] && echo "ABSCHLUSSBERICHT.md: vorhanden" || echo "ABSCHLUSSBERICHT.md: fehlt"
  echo "Am Morgen: cd $KLON && scripts/pruefer.sh"
} | tee "$LOGD/zusammenfassung.txt"
[ -n "${SPID:-}" ] && kill "$SPID" 2>/dev/null
exit "$RC"
