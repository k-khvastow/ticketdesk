# 04 Langläufe

> Musterstand (Branch `stand-nach-block-4`). Deine eigene Fassung entsteht in Block 4. Geprüft gegen OpenCode 2.3.2 am 06.12.2026; was mit [T] markiert ist, haben wir nur ohne echtes Modell gesehen.

## Richter: `/goal`

- `/goal <Ziel>` startet eine Schleife: nach jeder Runde prüft ein Richter-Aufruf, ob das Ziel **mit Beleg** erreicht ist (`done`, `continue`, `blocked`). Eine Behauptung ohne Beleg zählt nicht.
- Steuern: `/goal pause`, `/goal resume`, `/goal clear`.
- Grenzen: höchstens 50 Runden, Abbruch nach 3 Runden ohne Fortschritt. Jede Runde kostet einen Aufruf extra. Der Richter ist dasselbe Modell im selben Kontext.
- Gutes Ziel: prüfbar und mit Beleg, z. B. "`.venv/bin/pytest tests/test_sla.py` grün, zeige die Ausgabe".
- Wichtig (geprüft 06.12.): `opencode run "/goal ..."` startet **kein** Ziel, das ist nur Text. `/goal` geht in der TUI (`opencode --prompt "/goal ..."`, dann aber mit Agent Build) oder über einen Server: `opencode serve`, erste Nachricht mit `opencode run --server ... --agent nacht`, dann `opencode api --server ... session.command` mit `{"name":"goal","text":"<Ziel>"}`. So bleibt der Agent `nacht` mit seinen Rechten auch für den Richter.
- Das macht `scripts/nachtlauf.sh --goal "<Ziel>"` für dich (Server nur auf 127.0.0.1, Zufallspasswort, endet mit dem Lauf). Status kommt in 2.3.2 als HTTP 500 mit dem Text in `message`, das ist kein Absturz.
- Kennzahl: Runden bis `done`: [Messwert] [T]

## Wächter: Grenzen von außen

| Gefahr | Wächter | Wo |
|---|---|---|
| Lauf hängt oder dreht Schleifen | `timeout` (Standard 4 h), Exit 124 | `scripts/nachtlauf.sh --dauer` |
| Kosten laufen weg | harte Budget-Grenze am Schlüssel (setzt kein Skript) | Provider-Konsole |
| Rechner schläft ein | `caffeinate -i` (macOS), `systemd-inhibit` (Linux) | `scripts/nachtlauf.sh` |
| Agent zerstört Arbeit | Wegwerf-Klon, eigener Branch `nacht/<name>`, kein Push | `scripts/nachtlauf.sh`, Agent `nacht` |
| Agent liest Secrets | `.env` im Klon entfernt, Agent `nacht` verbietet `.env` | `scripts/nachtlauf.sh`, `.opencode/agents/nacht.md` |
| Agent behauptet "fertig" | unabhängiger Prüfer am Morgen | `scripts/pruefer.sh` |

## Server statt Laptop: SSH und tmux

```bash
ssh mein-server
tmux new -s nacht                  # Sitzung anlegen
scripts/nachtlauf.sh --name kirill --modell <provider/modell>
# Strg+b, dann d: abkoppeln, SSH darf jetzt abbrechen
tmux attach -t nacht               # später wieder anhängen
```

`scripts/nachtlauf.sh --tmux` legt die tmux-Sitzung `nacht-<name>` selbst an. Ausblick: `opencode serve --hostname 127.0.0.1 --port <port>` auf dem Server und ein Client über einen SSH-Tunnel [T].

## Mehrere Agents parallel: Orca

Ein Prompt an mehrere Agents, jeder in einem eigenen Git-Worktree; danach Ergebnisse vergleichen und den besten Stand mergen. Kirill zeigt das live [T]. Ohne Zusatzwerkzeug geht das Grundmuster mit `opencode run --worktree` (Block 9).

## Startskript-Parameter (unser Standard)

| Parameter | Standard | Wofür |
|---|---|---|
| `--name` | (Pflicht) | Branch `nacht/<name>`, Ordner, Log |
| `--brief` | `briefs/nacht_<name>.md` | der Nacht-Brief |
| `--modell` | (Pflicht, oder `NACHT_MODELL`) | günstiges, tool-fähiges Modell |
| `--dauer` | `4h` | harte Zeitgrenze |
| `--budget` | `5 USD` | Erinnerung an die Grenze am Schlüssel |
| `--uebung` | aus | 5-Minuten-Kurzlauf mit dem Übungsmodell, 0 EUR |
| `--tmux` | aus | Lauf in eigener tmux-Sitzung |
| `--agent` | `nacht` | ab Block 6 `nacht-v2` |
| `--goal "<Ziel>"` | aus | nach dem ersten Durchgang `/goal` mit Richter, bis `done`, Pause oder Zeitgrenze |

Vor dem echten Lauf: Brief-Paar-Review (Checkliste C4) und Smoke-Test `scripts/nachtlauf.sh --name <name> --uebung`.
