Zurück zur Übersicht | Bearbeiten | Seitenhistorie

Rollback eines Deployments

Wenn ein Deployment fehlschlägt, muss zurückgerollt werden. Das passiert in Kranbahn CI.

Zurück zur Übersicht | Bearbeiten | Seitenhistorie

Schritte
1. In Kranbahn CI die Pipeline deploy-prod öffnen
2. Den letzten grünen Release-Tag suchen
3. Job "rollback" mit diesem Tag starten
4. Nach 5 Minuten die Fehlerrate prüfen

Wenn ein Deployment fehlschlägt, muss zurückgerollt werden. Das passiert in Kranbahn CI.

Wichtig: Datenbank-Migrationen werden nicht automatisch zurückgerollt. Vorher mit der Plattform sprechen.

Release Tag Datum Status Verantwortlich v2.14.0 2026-10-06 ok plattform v2.14.1 2026-10-13 zurückgerollt plattform v2.15.0 2026-10-20 ok plattform v2.15.1 2026-11-03 ok max

Bearbeiten | Seitenhistorie | Diskussion

Wann nicht zurückrollen
Wenn nur ein einzelnes Feature fehlerhaft ist, kann das Feature-Flag in der Konfiguration deaktiviert werden. Das geht schneller als ein Rollback.

Nach dem Rollback
- Ticket mit Kategorie DEPLOY-CI anlegen
- Kurzbericht im Kanal #releases
- Ursache klären bevor erneut deployt wird

Bei Fragen: plattform@hafenblick.example

Zurück zur Übersicht | Bearbeiten | Seitenhistorie

Zuletzt geändert von j.sommer am 12.09.2025 um 16:41 Uhr
Diese Seite wurde 212 Mal aufgerufen.
Kategorien: Betrieb, Deployment
