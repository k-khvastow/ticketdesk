---
titel: FAQ Ticket-API für Integrationen
owner: plattform@hafenblick.example
gueltig_bis: 2027-06-30
datenklasse: intern
---

# FAQ Ticket-API für Integrationen

Fragen von Kund:innen und Kolleg:innen, die ticketdesk per API anbinden.

## Wie bekomme ich einen API-Token?

Im ticketdesk-Admin unter "Integrationen" einen Token erzeugen. Pro Integration wird ein eigener Token empfohlen. Tokens sind streng vertraulich.

## Warum bekomme ich den Fehler 429?

Das Limit von 60 Anfragen pro Minute pro Token wurde überschritten. Der Header `Retry-After` nennt die Wartezeit in Sekunden. Details im Handbuch zu den API-Rate-Limits.

## Welche Authentifizierung gilt?

Der Token wird als Bearer-Token im Header `Authorization` mitgeschickt. Anfragen ohne Token werden mit 401 abgelehnt.

## Gibt es eine Testumgebung?

Ja, die Staging-Umgebung hat eine eigene Adresse und eigene Tokens. Produktionstokens funktionieren dort nicht.

## Wo melde ich Fehler der API?

Ticket mit Kategorie `DEPLOY-CI` oder `DATA-EXPORT`, je nach Thema, mit Zeitpunkt, Endpunkt und Statuscode. Keine Tokens im Ticket nennen.

## Wie erfahre ich von Änderungen?

Änderungen der API stehen im Release-Kalender und werden im Kanal "#releases" angekündigt.
