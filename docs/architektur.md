---
titel: Architektur ticketdesk (eine Seite)
owner: dev-team@hafenblick.example
gueltig_bis: 2027-06-30
datenklasse: intern
---

# Architektur ticketdesk

ticketdesk ist das interne Support-Werkzeug der Hafenblick Software GmbH (fiktiv). Ein kleiner Python-Dienst, kein Datenbankserver.

## Bausteine

```
data/tickets.csv ──> store.load() ──> TICKETS (dict im Speicher) ──> api.py (FastAPI) ──> HTTP
                         │                                              │
                         └── priority.priority(titel, text)             └── sla.due(erstellt, prio)
```

| Modul | Aufgabe | Regeln aus |
|---|---|---|
| `src/ticketdesk/models.py` | Datenklasse `Ticket` (mit Personendaten: Name, Mail, IBAN) | |
| `src/ticketdesk/store.py` | lädt `data/tickets.csv` beim Start, setzt die Priorität | |
| `src/ticketdesk/priority.py` | Priorität P1 bis P4 aus Titel und Text | `docs/richtlinien/priorisierung.md` |
| `src/ticketdesk/sla.py` | Fälligkeit der ersten Reaktion (Geschäftszeiten, Feiertage) | `docs/richtlinien/sla.md` |
| `src/ticketdesk/api.py` | HTTP-Endpunkte, gibt Tickets **ohne** Personendaten aus (`public()`) | `docs/richtlinien/personenbezogene_daten_tickets.md` |
| `tools/ticket_api.py` | Attrappe der externen Ticket-API (mit Drosselung 429, Hängen, 500), nicht Teil des Dienstes | `docs/handbuch/api_rate_limits.md` |

## Endpunkte (Stand 0.4.0)

| Methode | Pfad | Antwort |
|---|---|---|
| GET | `/health` | `{"status": "ok"}` (Vertrag: bleibt genau so) |
| GET | `/tickets?status=` | Liste ohne Personendaten |
| GET | `/tickets/{id}` | ein Ticket ohne Personendaten, 404 wenn unbekannt |
| POST | `/tickets/triage` | Priorität und Fälligkeit für ein neues Ticket |

## Regeln für Änderungen

- Fachregeln stehen in `docs/richtlinien/`. Code folgt der Doku.
- Personendaten verlassen den Dienst nie über die API. Tests sichern das (`tests/test_api.py`).
- Jede neue Funktion bekommt einen Test in `tests/`. Bestehende Tests werden nicht abgeschwächt.
- Start lokal: `.venv/bin/uvicorn ticketdesk.api:app --app-dir src`. Tests: `.venv/bin/pytest`.
