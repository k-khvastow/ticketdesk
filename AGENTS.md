# ticketdesk (Hafenblick Software GmbH, fiktiv)

> AGENTS.md v1 (Block 1): mit `/init` erzeugt und von Hand ergänzt. Absichtlich zu lang: in Block 3 kürzen wir sie und verschieben Ordnerregeln nach `src/AGENTS.md`.

Internes Support-Werkzeug: Python 3.10+, FastAPI, pytest. Code in `src/ticketdesk/`, Tests in `tests/`, Doku in `docs/`.

## Projektstruktur

- `src/ticketdesk/models.py`: Datenklasse `Ticket` (mit Personendaten)
- `src/ticketdesk/store.py`: lädt `data/tickets.csv` beim Start
- `src/ticketdesk/priority.py`: Priorität P1 bis P4 aus Titel und Text
- `src/ticketdesk/sla.py`: Fälligkeit der ersten Reaktion (Geschäftszeiten, Feiertage)
- `src/ticketdesk/api.py`: HTTP-Endpunkte, gibt Tickets ohne Personendaten aus
- `tools/ticket_api.py`: Attrappe der externen Ticket-API, nicht Teil des Dienstes
- `kurs/`: Kurswerkzeuge (Übungsmodell, `kurs.sh`), nicht anfassen
- Überblick auf einer Seite: `docs/architektur.md`

## Befehle

- Setup: `./kurs/kurs.sh setup`
- Tests: `.venv/bin/pytest`
- Ein Test: `.venv/bin/pytest tests/test_sla.py -q`
- Dienst lokal: `.venv/bin/uvicorn ticketdesk.api:app --app-dir src`

## Regeln

- Fachregeln (Priorität, SLA) stehen in `docs/richtlinien/`. Bei Widerspruch gilt die Richtlinie, nicht der Code.
- Jede neue Funktion bekommt einen Test in `tests/`.
- Ein Test wird nie gelöscht, abgeschwächt oder an fehlerhaften Code angepasst, um grün zu werden. Wenn ein Test falsch scheint: stoppen und fragen.
- "Fertig" heißt: Testausgabe gezeigt, nicht nur behauptet.
- Kleine Commits, Nachricht auf Deutsch, Ticket-ID vorne (`T-1003: ...`).
- Code und Bezeichner auf Englisch, Doku auf Deutsch.
- `/health` antwortet genau `{"status": "ok"}`: Vertrag, nicht ändern.

## Sicherheit

- Keine Secrets lesen oder ausgeben (`.env`, Schlüsseldateien).
- Keine Personendaten aus `data/` in Antworten oder Commits kopieren.
- Kein `git push`. Ein Mensch merged.
