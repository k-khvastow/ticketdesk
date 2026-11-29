---
titel: Monitoring-Alarme
owner: plattform@hafenblick.example
gueltig_bis: 2027-06-30
datenklasse: intern
---

# Monitoring-Alarme

Überblick über die Alarme des ticketdesk-Monitorings und was bei einem Alarm zu tun ist.

## Alarmstufen

- Info: erscheint nur im Dashboard, keine Aktion nötig.
- Warnung: Meldung im Kanal "#monitoring", Bearbeitung in Geschäftszeiten.
- Kritisch: Seite an die Bereitschaft (Pager), Reaktion innerhalb von 15 Minuten.

## Die wichtigsten Alarme

| Alarm | Schwellwert | Stufe |
|---|---|---|
| ticketdesk-Web nicht erreichbar | 3 Fehlschläge in Folge | Kritisch |
| Fehlerrate API | über 2 Prozent für 5 Minuten | Kritisch |
| Latenz p95 | über 1,5 Sekunden für 10 Minuten | Warnung |
| Festplatte Datenbank | über 85 Prozent | Warnung |
| Backup-Job | nicht erfolgreich bis 04:00 | Warnung |

## Vorgehen bei kritischem Alarm

1. Alarm in der Pager-App bestätigen (Acknowledge).
2. Dashboard prüfen: Betrifft es alle Nutzer oder nur einen Teil?
3. Bei vollständigem Ausfall Incident eröffnen und Priorität P1 setzen.
4. Kommunikation nach dem Runbook zur Incident-Kommunikation starten.

## Falschalarme

Wiederkehrende Falschalarme werden nicht stumm geschaltet, sondern per Ticket an die Plattform gemeldet, damit der Schwellwert angepasst wird.
