#!/usr/bin/env bash
# Kurswerkzeuge für den OpenCode Grundkurs (Leitfall Hafenblick ticketdesk). Linux, macOS, WSL2.
#
#   ./kurs/kurs.sh setup               Python-Umgebung .venv anlegen (Python 3.10+), Pakete installieren
#   ./kurs/kurs.sh check               Selbsttest C0: Git, Node, Python, OpenCode-Version, Tests
#   ./kurs/kurs.sh modell start|stop|status    Übungsmodell (kein Schlüssel, 0 EUR) auf 127.0.0.1:47960
#   ./kurs/kurs.sh api start|stop|status       Ticket-API-Attrappe auf 127.0.0.1:47961
#   ./kurs/kurs.sh show [--full|--tools|--msgs] [N]   was das Modell im N-letzten Request bekommen hat
#   ./kurs/kurs.sh tool [run-Flags] -- '<tool> <json>'  Übungsmodell ruft genau ein Tool auf, zeigt Ergebnis + Exit-Code
#   ./kurs/kurs.sh log-leeren          Request-Log des Übungsmodells leeren
set -euo pipefail

OC_VERSION="2.3.2"                       # gepinnte Seminarversion (Stand 29.11.2026, am 04.12. neu prüfen)
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUN="$REPO/kurs/.laufzeit"
MODELL_PORT="${MODELL_PORT:-47960}"
API_PORT="${API_PORT:-47961}"
LOG="$RUN/requests.jsonl"
OPENCODE="${OPENCODE:-opencode}"
mkdir -p "$RUN"

if command -v timeout >/dev/null; then TO="timeout 120"; elif command -v gtimeout >/dev/null; then TO="gtimeout 120"; else TO=""; fi
die() { echo "kurs: $*" >&2; exit 1; }
ok()  { printf '  [ok]    %s\n' "$*"; }
bad() { printf '  [FEHLT] %s\n' "$*"; FAIL=1; }

find_python() {
  for p in "${PYTHON:-}" python3 python3.13 python3.12 python3.11 python3.10; do
    [ -n "$p" ] && command -v "$p" >/dev/null || continue
    "$p" -c 'import sys; sys.exit(0 if sys.version_info >= (3,10) else 1)' 2>/dev/null && { command -v "$p"; return; }
  done
  return 1
}

cmd_setup() {
  if [ ! -x "$REPO/.venv/bin/python" ]; then
    if PY="$(find_python)"; then
      echo "== .venv mit $PY ($("$PY" --version))"
      "$PY" -m venv "$REPO/.venv"
    elif command -v uv >/dev/null; then
      echo "== .venv mit uv (Python 3.12)"
      uv venv --quiet --python 3.12 "$REPO/.venv"
    else
      die "Python 3.10 oder neuer fehlt (python3 --version). Installieren oder PYTHON=/pfad/zu/python3.12 setzen."
    fi
  fi
  echo "== Pakete aus requirements.txt"
  if [ -x "$REPO/.venv/bin/pip" ]; then
    "$REPO/.venv/bin/python" -m pip install --quiet --disable-pip-version-check -r "$REPO/requirements.txt"
  else
    uv pip install --quiet --python "$REPO/.venv/bin/python" -r "$REPO/requirements.txt"
  fi
  echo "== Fertig. Weiter mit: ./kurs/kurs.sh check"
}

cmd_check() {
  FAIL=0
  echo "Selbsttest C0 (ticketdesk)"
  command -v git >/dev/null && ok "Git $(git --version | awk '{print $3}')" || bad "Git"
  if command -v node >/dev/null; then
    nv="$(node --version)"; [ "${nv#v}" \> "19" ] && [ "${nv:1:2}" -ge 20 ] 2>/dev/null && ok "Node $nv" || bad "Node $nv (20 oder neuer nötig)"
  else bad "Node.js (20 oder neuer)"; fi
  command -v jq >/dev/null && ok "jq $(jq --version 2>/dev/null | tr -d 'jq-')" || bad "jq (macOS: brew install jq, Linux: Paketmanager), nötig ab Block 3 (opencode run --format json)"
  if command -v timeout >/dev/null || command -v gtimeout >/dev/null; then ok "timeout"; else bad "timeout (macOS: brew install coreutils), nötig für den Nachtlauf"; fi
  command -v tmux >/dev/null && ok "tmux $(tmux -V 2>/dev/null | awk '{print $2}')" || printf '  [Hinweis] tmux fehlt (macOS: brew install tmux, Linux: Paketmanager), gebraucht ab Block 4\n'
  if PY="$(find_python)"; then ok "Python $("$PY" --version | awk '{print $2}')"; else bad "Python 3.10 oder neuer"; fi
  if command -v "$OPENCODE" >/dev/null; then
    v="$("$OPENCODE" --version 2>/dev/null | tr -d 'v' | awk '{print $NF}')"
    case "$v" in
      "$OC_VERSION") ok "OpenCode $v" ;;
      1.*) bad "OpenCode $v ist Version 1 (alt). Neu: npm uninstall -g opencode-ai && npm install -g @opencode/cli@$OC_VERSION" ;;
      *) bad "OpenCode $v, erwartet $OC_VERSION: npm install -g @opencode/cli@$OC_VERSION" ;;
    esac
  else bad "OpenCode (npm install -g @opencode/cli@$OC_VERSION)"; fi
  [ "${OPENCODE_DISABLE_AUTOUPDATE:-}" = "1" ] && ok "Autoupdate aus" || printf '  [Hinweis] OPENCODE_DISABLE_AUTOUPDATE=1 nicht gesetzt (siehe Setup-Mail)\n'
  if [ -x "$REPO/.venv/bin/pytest" ]; then
    r="$(cd "$REPO" && .venv/bin/pytest -rN --tb=no -p no:cacheprovider 2>&1 | tail -1 || true)"
    case "$r" in *failed*) hint=" (bis zum Nachtlauf ist test_p3_over_christmas absichtlich rot: Ticket T-2001)" ;; *) hint="" ;; esac
    ok "pytest läuft: $r$hint"
  else bad "Python-Umgebung fehlt: ./kurs/kurs.sh setup"; fi
  [ "$FAIL" = 0 ] && echo "C0 grün. Bis Montag!" || { echo "C0 noch nicht grün. Kein Problem: Install-Sprechstunde Mo 08:45."; exit 1; }
}

daemon() { # name port command...
  local name="$1" port="$2"; shift 2
  local pidf="$RUN/$name.pid"
  case "${ACTION:-status}" in
    start)
      if [ -f "$pidf" ] && kill -0 "$(cat "$pidf")" 2>/dev/null; then echo "$name läuft schon auf :$port"; return; fi
      nohup "$@" > "$RUN/$name.out" 2>&1 &
      echo $! > "$pidf"; sleep 0.7
      kill -0 "$(cat "$pidf")" 2>/dev/null && echo "$name läuft auf http://127.0.0.1:$port" || die "$name startet nicht, siehe $RUN/$name.out" ;;
    stop) [ -f "$pidf" ] && kill "$(cat "$pidf")" 2>/dev/null || true; rm -f "$pidf"; echo "$name gestoppt" ;;
    status) if [ -f "$pidf" ] && kill -0 "$(cat "$pidf")" 2>/dev/null; then echo "$name läuft auf :$port"; else echo "$name läuft nicht"; fi ;;
    *) die "start | stop | status" ;;
  esac
}

cmd_show() {
  local mode=summary n=1
  for a in "$@"; do case "$a" in --full) mode=full;; --tools) mode=tools;; --msgs) mode=msgs;; *) n="$a";; esac; done
  [ -s "$LOG" ] || die "noch keine Requests im Log ($LOG). Läuft das Übungsmodell? ./kurs/kurs.sh modell start"
  python3 -I "$REPO/kurs/show.py" "$LOG" "$mode" "$n"
}

cmd_tool() {
  local flags=()
  while [ $# -gt 0 ] && [ "$1" != "--" ]; do flags+=("$1"); shift; done
  [ "${1:-}" = "--" ] && shift
  [ $# -ge 1 ] || die "Aufruf: kurs.sh tool [--auto] [--agent X] -- '<tool> <json>'"
  local out="$RUN/letzter_lauf.ndjson"
  set +e
  (cd "$REPO" && $TO "$OPENCODE" run --standalone --archived --format json -m uebung/neutral ${flags[@]+"${flags[@]}"} "SCENARIO:tool $1") > "$out" 2> "$out.err"
  local rc=$?
  set -e
  python3 -I "$REPO/kurs/zusammenfassung.py" "$out"
  sed 's/\x1b\[[0-9;]*m//g' "$out.err" | grep -v '^\s*$' | head -5 || true
  echo "Exit-Code: $rc   (NDJSON: $out)"
}

case "${1:-}" in
  setup) cmd_setup ;;
  check) cmd_check ;;
  modell) ACTION="${2:-status}" daemon uebungsmodell "$MODELL_PORT" python3 -I "$REPO/kurs/uebungsmodell.py" "$MODELL_PORT" "$LOG" ;;
  api) ACTION="${2:-status}" daemon ticket-api "$API_PORT" python3 -I "$REPO/tools/ticket_api.py" --port "$API_PORT" ;;
  show) shift; cmd_show "$@" ;;
  tool) shift; cmd_tool "$@" ;;
  log-leeren) : > "$LOG"; echo "Request-Log geleert" ;;
  *) sed -n '2,11p' "$0" ;;
esac
