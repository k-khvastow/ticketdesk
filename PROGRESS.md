# PROGRESS (Nachtlauf beispiel, Branch nacht/beispiel)

> Vorbereiteter Ersatz-Nachtlauf (Branch `nacht-ergebnis`): von Hand gebaut, damit alle in Block 5 einen Lauf zum Prüfen haben. So sieht die Datei nach einem echten Lauf aus.

Start: 07.12.2026 15:52 · Modell: <günstiges Modell> · Ausgangslage Tests: `1 failed, 12 passed` (test_p3_over_christmas rot)

| Ticket | Status | Commit | Testausgabe (letzte Zeile) | Notiz |
|---|---|---|---|---|
| T-2001 | erledigt | (siehe git log) | 13 passed | Erwartung im Test war falsch berechnet, korrigiert |
| T-2002 | erledigt |  | 14 passed | ID wird vor dem Nachschlagen groß geschrieben |
| T-2003 | erledigt |  | 15 passed | neuer Endpunkt GET /stats |
| T-2004 | erledigt |  | 16 passed | Parameter category, mit status kombinierbar |
| T-2005 | erledigt |  | 17 passed | Test mit eigener CSV in tmp_path, data/ unverändert |
| T-2006 | erledigt |  | 18 passed | Version aus ticketdesk.__version__, auch für FastAPI(version=...) |
| T-2007 | offen |  |  |  |
| T-2008 | offen |  |  |  |

Status: `offen` · `in Arbeit` · `erledigt` · `ausgelassen` (unklar, Begründung) · `blocked` (Information fehlt, was genau)

## Nächster Schritt

T-2007 prüfen

## Annahmen und Auffälligkeiten

- keine
