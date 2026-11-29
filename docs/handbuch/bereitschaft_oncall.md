---
titel: Bereitschaft und On-Call
owner: plattform@hafenblick.example
gueltig_bis: 2027-06-30
datenklasse: intern
---

# Bereitschaft und On-Call

Regeln der Rufbereitschaft für ticketdesk und die zugehörige Infrastruktur.

## Wer ist in Bereitschaft

Die Plattform stellt eine Primär- und eine Sekundär-Bereitschaft. Die Rotation wechselt wöchentlich, Übergabe ist montags um 10:00 Uhr. Der Plan steht im Pager-Tool.

## Wofür die Bereitschaft zuständig ist

- Kritische Monitoring-Alarme (siehe Monitoring-Alarme).
- P1-Tickets außerhalb der Geschäftszeiten.
- Hotfix-Freigaben am Freitag.

## Erreichbarkeit

Die Primär-Bereitschaft bestätigt einen Alarm innerhalb von 15 Minuten. Bleibt die Bestätigung aus, wird nach weiteren 15 Minuten automatisch die Sekundär-Bereitschaft alarmiert.

## Ausstattung

Laptop mit VPN-Zugang (Leuchtturm VPN), Pager-App und Zugriff auf Kranbahn CI. Der VPN-Token wird vor Beginn der Rotation geprüft, damit er nicht mitten in der Bereitschaft abläuft.

## Übergabe

In der Übergabe werden offene Incidents, geplante Deployments und bekannte Auffälligkeiten besprochen und im Kanal "#bereitschaft" notiert.

## Ausgleich

Einsätze außerhalb der Arbeitszeit werden als Freizeit ausgeglichen. Details regelt die Teamleitung der Plattform.
