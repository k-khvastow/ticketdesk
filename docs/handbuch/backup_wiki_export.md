Zurück zur Übersicht | Bearbeiten | Seitenhistorie

Backup und Wiederherstellung

Dieses Dokument beschreibt Backups der ticketdesk-Datenbank.

Backup-Plan
Die Datenbank wird jede Nacht um 02:00 Uhr gesichert. Zusätzlich gibt es stündliche Snapshots der letzten 24 Stunden.

Dieses Dokument beschreibt Backups der ticketdesk-Datenbank.

Zurück zur Übersicht | Bearbeiten | Seitenhistorie

Aufbewahrung
Typ Frist Speicherort täglich 30 Tage Objektspeicher Frankfurt wöchentlich 12 Wochen Objektspeicher Frankfurt monatlich 12 Monate Archiv

Die Backups sind verschlüsselt. Der Schlüssel liegt im Secret-Store der Plattform.

Wiederherstellung
1. Ticket DEPLOY-CI oder Anruf bei der Bereitschaft
2. Backup-Zeitpunkt festlegen
3. Wiederherstellung in die Staging-Umgebung
4. Daten prüfen
5. Umschalten auf Produktion nur nach Freigabe der Plattform

Test
Die Wiederherstellung wird einmal im Quartal getestet.

Bearbeiten | Seitenhistorie | Diskussion

Wenn der Backup-Job bis 04:00 nicht erfolgreich war, kommt ein Alarm im Monitoring.

Die Backups sind verschlüsselt. Der Schlüssel liegt im Secret-Store der Plattform.

Zurück zur Übersicht | Bearbeiten | Seitenhistorie

Zuletzt geändert von t.brandt am 03.02.2025 um 09:12 Uhr
Seite wurde 148 Mal aufgerufen.
Kategorien: Betrieb, Backup
