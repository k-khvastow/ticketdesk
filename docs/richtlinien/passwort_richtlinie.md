---
titel: Passwort-Richtlinie
owner: it@hafenblick.example
gueltig_bis: 2027-06-30
datenklasse: intern
---

# Passwort-Richtlinie

Anforderungen an Passwörter für alle Konten bei Hafenblick Software GmbH.

## Mindestanforderungen

- Mindestens 14 Zeichen.
- Keine Wörter aus dem Wörterbuch allein, keine Namen, keine Firmennamen.
- Kein Wiederverwenden der letzten 10 Passwörter.

## Passwort-Manager

Mitarbeitende nutzen den firmeneigenen Passwort-Manager. Passwörter stehen nicht in Notizen, Tickets, Chats oder Quellcode.

## Ablauf und Wechsel

Passwörter laufen nicht automatisch ab. Ein Wechsel ist Pflicht bei Verdacht auf Kompromittierung und nach einem Sicherheitsvorfall.

## Zwei-Faktor-Authentifizierung

2FA ist für alle internen Systeme Pflicht, ebenso für den ticketdesk-Admin. Das Zurücksetzen von 2FA ist im Runbook zu Login-Problemen beschrieben.

## Service-Konten und Schlüssel

Passwörter und Schlüssel von Service-Konten sind streng vertraulich. Sie liegen im Secret-Store der Plattform, niemals im Repository. Siehe Datenklassen.

## Verstöße

Ein im Klartext gefundenes Passwort wird sofort geändert. Es wird ein Ticket mit der Kategorie `ACC-LOGIN` angelegt und die IT informiert: it@hafenblick.example.
