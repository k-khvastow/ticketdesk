---
titel: VPN-Zugang (Leuchtturm VPN)
owner: it@hafenblick.example
gueltig_bis: 2027-06-30
datenklasse: intern
---

# VPN-Zugang (Leuchtturm VPN)

Dieses Runbook beschreibt den Zugang zum Leuchtturm VPN für Mitarbeitende von Hafenblick Software GmbH. Tickets zu diesem Thema bekommen die Kategorie `NET-VPN`.

## Überblick

Das Leuchtturm VPN ist die einzige Möglichkeit, von außerhalb des Büros auf interne Dienste (ticketdesk-Admin, Kranbahn CI, Wiki) zuzugreifen. Die Anmeldung erfolgt mit Benutzername, Passwort und einem VPN-Token.

## Token-Gültigkeit

VPN-Tokens sind 30 Tage gültig. Fünf Tage vor Ablauf erscheint im Leuchtturm-Client ein Hinweis. Nach Ablauf ist keine Einwahl mehr möglich, bis ein neuer Token erzeugt wurde.

## Token zurücksetzen

Ein neuer Token wird im Hafenblick Self-Service-Portal erzeugt:

1. Im Portal anmelden (Zugang aus dem Büro-WLAN oder per Mobilfunk).
2. Menü "Sicherheit" öffnen.
3. Auf "VPN-Token neu erzeugen" klicken und den Dialog bestätigen.
4. Etwa 5 Minuten warten, bis der neue Token synchronisiert ist.
5. Im Leuchtturm-Client den neuen Token eintragen und die Verbindung neu starten.

Der alte Token wird dabei sofort ungültig.

## Typische Fehler

- "Token abgelaufen": Token wie oben zurücksetzen.
- "Token ungültig" direkt nach dem Zurücksetzen: Synchronisation dauert noch, 5 Minuten warten.
- Client verbindet, aber interne Seiten laden nicht: Client-Neustart, danach ggf. Ticket.

## Wann ein Ticket nötig ist

Hilft das Zurücksetzen nicht, legt die Person ein Ticket mit der Kategorie `NET-VPN` an. Fällt das VPN für alle aus (nicht erreichbar für alle), gilt P1 nach der Priorisierungsrichtlinie.

## Kontakt

IT: it@hafenblick.example
