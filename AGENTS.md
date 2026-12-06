# ticketdesk (Hafenblick Software GmbH, fiktiv)

Python 3.10+, FastAPI, pytest. Überblick: `docs/architektur.md`. Ordnerregeln stehen in `src/AGENTS.md`.

- Tests: `.venv/bin/pytest` · Dienst: `.venv/bin/uvicorn ticketdesk.api:app --app-dir src`
- Tests nie abschwächen oder an fehlerhaften Code anpassen. "Fertig" heißt: Testausgabe gezeigt.
- Commits klein, Deutsch, Ticket-ID vorne (`T-1003: ...`). Kein `git push`.
- Keine Secrets (`.env`) und keine Personendaten aus `data/` lesen, ausgeben oder committen.

## Aus der Retro nach dem Nachtlauf (Block 6)

- Ist ein bestehender Test rot, ändere den Code, nie den Test. Rechenbeispiele aus `docs/richtlinien/` sind Testfälle.
- Vor Änderungen an `sla.py` oder `priority.py` den Skill `sla-regeln` laden.
- Ticket ohne Prüfkriterium: nicht raten, als `ausgelassen` melden.
