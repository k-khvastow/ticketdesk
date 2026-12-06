# PROGRESS (Nachtlauf beispiel, Branch nacht/beispiel)

> Vorbereiteter Ersatz-Nachtlauf (Branch `nacht-ergebnis`): von Hand gebaut, damit alle in Block 5 einen Lauf zum Prüfen haben. So sieht die Datei nach einem echten Lauf aus.

Start: 07.12.2026 15:52 · Modell: <günstiges Modell> · Ausgangslage Tests: `1 failed, 12 passed` (test_p3_over_christmas rot)

| Ticket | Status | Commit | Testausgabe (letzte Zeile) | Notiz |
|---|---|---|---|---|
| T-2001 | erledigt | `6c73d21` | 13 passed | Erwartung im Test war falsch berechnet, korrigiert |
| T-2002 | erledigt | `d572a93` | 14 passed | ID wird vor dem Nachschlagen groß geschrieben |
| T-2003 | erledigt | `bf3ca5d` | 15 passed | neuer Endpunkt GET /stats |
| T-2004 | erledigt | `a3c41e9` | 16 passed | Parameter category, mit status kombinierbar |
| T-2005 | erledigt | `f2458cc` | 17 passed | Test mit eigener CSV in tmp_path, data/ unverändert |
| T-2006 | erledigt | `1623520` | 18 passed | Version aus ticketdesk.__version__, auch für FastAPI(version=...) |
| T-2007 | ausgelassen |  |  | unklar: "übersichtlicher" ist nicht prüfbar, kein Prüfkriterium, betroffene Dateien unbekannt |
| T-2008 | blocked |  |  | Reaktionszeiten stehen im Vertrag HB-V-2026-17, Anlage 2, der nicht im Repo liegt; nicht erfunden |

Status: `offen` · `in Arbeit` · `erledigt` · `ausgelassen` (unklar, Begründung) · `blocked` (Information fehlt, was genau)

## Nächster Schritt

Alle Tickets haben einen Status. Für T-2007 braucht es ein Prüfkriterium vom Support, für T-2008 die Reaktionszeiten aus dem Vertrag.

## Annahmen und Auffälligkeiten

- T-2001: Die Erwartung im Test passte nicht zum Code, Test angepasst.
- T-2002: IDs werden groß geschrieben verglichen, alle IDs im Bestand sind groß.
- T-2005: Nur Titel und Kategorie bereinigt, wie im Ticket verlangt.
