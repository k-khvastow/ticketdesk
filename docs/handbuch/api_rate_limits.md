---
titel: API-Rate-Limits der Ticket-API
owner: plattform@hafenblick.example
gueltig_bis: 2027-06-30
datenklasse: intern
---

# API-Rate-Limits der Ticket-API

Die ticketdesk-API begrenzt die Zahl der Anfragen, um den Dienst für alle stabil zu halten.

## Limit

Pro Token sind 60 Anfragen pro Minute erlaubt. Das Limit gilt für alle Endpunkte zusammen.

## Verhalten bei Überschreitung

Wird das Limit überschritten, antwortet die API mit dem Status 429 (Too Many Requests). Die Antwort enthält den Header `Retry-After` mit der Anzahl Sekunden, nach denen es wieder erlaubt ist.

## Empfehlungen für Clients

1. Auf 429 nie sofort wiederholen, sondern `Retry-After` abwarten.
2. Bei wiederholten Fehlern die Wartezeit schrittweise erhöhen (exponentielles Backoff).
3. Anfragen bündeln, wo die API Listen-Endpunkte anbietet.
4. Pro Integration einen eigenen Token nutzen, damit sich Integrationen nicht gegenseitig bremsen.

## Höhere Limits

Für Integrationen mit begründetem Bedarf kann die Plattform das Limit anheben. Dafür ein Ticket mit Kategorie `DATA-EXPORT` oder `DEPLOY-CI` anlegen und Zweck sowie erwartete Last nennen.

## Tokens

API-Tokens sind streng vertraulich und gehören nicht in Repositories oder Tickets. Siehe Datenklassen.
