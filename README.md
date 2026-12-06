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
