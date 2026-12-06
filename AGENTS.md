# ticketdesk (Hafenblick Software GmbH, fiktiv)

Python 3.10+, FastAPI, pytest. Überblick: `docs/architektur.md`. Ordnerregeln stehen in `src/AGENTS.md`.

- Tests: `.venv/bin/pytest` · Dienst: `.venv/bin/uvicorn ticketdesk.api:app --app-dir src`
- Tests nie abschwächen oder an fehlerhaften Code anpassen. "Fertig" heißt: Testausgabe gezeigt.
- Commits klein, Deutsch, Ticket-ID vorne (`T-1003: ...`). Kein `git push`.
- Keine Secrets (`.env`) und keine Personendaten aus `data/` lesen, ausgeben oder committen.
