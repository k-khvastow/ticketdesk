# ticketdesk

Internes Support-Werkzeug der **Hafenblick Software GmbH** (Hamburg). Die Firma, alle Personen, Tickets, Mails und IBANs sind **erfunden**. Dieses Repo ist der Leitfall im Seminar "OpenCode Grundkurs".

## Was drin ist

| Ordner | Inhalt |
|---|---|
| `src/ticketdesk/` | kleiner Python-Dienst (FastAPI): Tickets, Priorität, SLA |
| `tests/` | pytest |
| `docs/` | interne Doku (Runbooks, Handbuch, Richtlinien, FAQ), etwa 30 Dokumente |
| `data/tickets.csv` | 40 synthetische Tickets mit erfundenen Personendaten |
| `data/ci/` | Log eines fehlgeschlagenen CI-Laufs |
| `tools/ticket_api.py` | Attrappe der Ticket-API (mit Drosselung) |
| `kurs/` | Kurswerkzeuge: Übungsmodell, `kurs.sh`, Aufgaben (`kurs/aufgaben/`), Vorlagen (`kurs/vorlagen/`) |
| `scripts/` | `nachtlauf.sh` (unbeaufsichtigter Lauf in einem Wegwerf-Klon), `pruefer.sh` (prüft das Ergebnis am Morgen) |
| `.opencode/agents/` | Agents `nacht` (Nachtlauf) und `reviewer` (nur lesen) |
| `opencode.jsonc` | OpenCode-Konfiguration des Projekts |

## Loslegen

```bash
./kurs/kurs.sh setup          # Python-Umgebung .venv (Python 3.10+)
./kurs/kurs.sh check          # Selbsttest
./kurs/kurs.sh modell start   # Übungsmodell starten (kein Schlüssel, kostet nichts)
opencode                      # OpenCode im Repo starten
```

Tests: `.venv/bin/pytest`. Dienst lokal: `.venv/bin/uvicorn ticketdesk.api:app --app-dir src`.

## Spielregeln

- Nur in diesem Repo arbeiten.
- Keine echten Secrets oder Kundendaten hier hinein. `.env` enthält Fake-Werte für Übungen.
- Deinen API-Schlüssel richtest du mit `opencode auth login` ein, nie in einer Datei.
- Wenn du hängst: `git switch stand-nach-block-N` (N = Block, nach dem du weitermachen willst).

## Nach dem Seminar: welcher Branch ist was

| Branch | Inhalt |
|---|---|
| `main` | Ausgangsstand, so wie du am ersten Tag angefangen hast |
| `stand-nach-block-1` | gehärtete `opencode.jsonc` (Policies, gesperrte Seitentüren zu `.env`), erste `AGENTS.md` |
| `stand-nach-block-2` | Arbeitsweise, Ticket T-1003 test-first umgesetzt |
| `stand-nach-block-3` | Harness: gekürzte `AGENTS.md`, `src/AGENTS.md`, `HANDOFF.md`, Beispiel-Brief |
| `stand-nach-block-4` | lange Läufe: `/goal`, `scripts/nachtlauf.sh`, `scripts/pruefer.sh` |
| `nacht-ergebnis` | Ergebnis eines unbeaufsichtigten Nachtlaufs (Tickets T-2001 bis T-2008), zum Nachprüfen |
| `stand-nach-block-5` | Nachtlauf geprüft: Schummel-Commit zurückgedreht, Lückenliste |
| `stand-nach-block-6` | Commands `review-diff` und `retro`, Skill `sla-regeln`, Agent `nacht-v2` |
| `stand-nach-block-7` | MCP-Server `tickets`, Plugin-Vorlagen in `kurs/plugins/` |

Die Branches ab `stand-nach-block-5` sind zusätzliche Bausteine aus diesem Repo. Tag 2 (eigener MCP-Server, RAG, Regeln durchsetzen) lief in deinem eigenen Repo. Folien, Workbook, Prompts und Übungsdateien dazu findest du hier: https://github.com/k-khvastow/opencode-kursmaterial (Ordner `tag1` und `tag2`).

Einen Stand ansehen, ohne deinen eigenen zu verlieren: `git worktree add ../ticketdesk-block-4 stand-nach-block-4`.
