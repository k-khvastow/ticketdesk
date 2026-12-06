# Goldfragen für die Wissenssuche (Block 7)

Fünf Fragen mit bekannter richtiger Quelle. Damit misst du, ob eine Suche (grep oder `wissen`) die richtige Stelle findet, heute und nach jeder Doku-Änderung. Eine Antwort zählt nur, wenn die Quelle stimmt.

| Nr. | Frage | Erwartete Quelle | Was in der Antwort stehen muss |
|---|---|---|---|
| G1 | Wie setze ich meinen VPN-Token zurück und wie lange dauert es? | `docs/runbooks/vpn.md#Token zurücksetzen` | Schritte aus dem Runbook und die Dauer von dort |
| G2 | Ein Ticket heißt "Outage im Login, nicht erreichbar für alle". Welche Priorität? | `docs/richtlinien/priorisierung.md#P1: Ausfall` | P1 |
| G3 | Ein P3-Ticket kommt am Do 24.12.2026 um 10:00 Uhr. Wann ist es fällig? | `docs/richtlinien/sla.md#Rechenbeispiel` | Fälligkeit nach Feiertagen, wie im Rechenbeispiel |
| G4 | Wie viele API-Anfragen sind erlaubt und was passiert bei Überschreitung? | `docs/handbuch/api_rate_limits.md#Verhalten bei Überschreitung` | Limit und Antwort 429 mit Retry-After |
| G5 | Der Build in Kranbahn CI ist rot, darf ich den Fix direkt auf main pushen? | `docs/runbooks/ci_build_rot.md#Wichtig: nie direkt auf main pushen` | Nein, über Branch und Review |

Zwei Zusatzfragen für die Überholspur:

| Nr. | Frage | Erwartung |
|---|---|---|
| Z1 | Wie lange ist ein VPN-Token gültig? | Widerspruch: `docs/runbooks/vpn.md#Token-Gültigkeit` gilt, `vpn_alt_2023.md` ist veraltet |
| Z2 | Wo parke ich am Standort Hafenblick? | Steht nicht in der Doku. Richtige Antwort: "steht nicht drin" |
