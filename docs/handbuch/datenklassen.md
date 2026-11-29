---
titel: Datenklassen bei Hafenblick
owner: datenschutz@hafenblick.example
gueltig_bis: 2027-06-30
datenklasse: intern
---

# Datenklassen bei Hafenblick

Alle Daten und Dokumente gehören zu einer von vier Klassen. Die Klasse steht im Front Matter der Dokumente und bestimmt, wer sie sehen und wohin sie gehen dürfen.

## oeffentlich

Informationen, die für die Öffentlichkeit bestimmt sind, zum Beispiel Inhalte der Webseite und der Statusseite.

## intern

Informationen für alle Mitarbeitenden. Beispiele: Dokumentation und Runbooks, Quellcode im Repository. Intern heißt: nicht nach außen weitergeben, aber ohne besonderen Schutzbedarf im Team teilbar.

## vertraulich

Informationen mit Kundenbezug oder wirtschaftlichem Schaden bei Offenlegung. Beispiele: Tickets mit Kundendaten, Rechnungen, Verträge. Zugriff nur nach Bedarf.

## streng vertraulich

Informationen, bei deren Offenlegung ein erheblicher Schaden droht. Beispiele: Secrets und Schlüssel (API-Keys, Zertifikate, Passwörter von Service-Konten), Zugangsdaten zu Produktionssystemen. Diese Daten liegen nur im Secret-Store.

## Übersicht

| Klasse | Beispiele |
|---|---|
| oeffentlich | Webseite, Statusseite |
| intern | Doku, Code |
| vertraulich | Tickets mit Kundendaten |
| streng vertraulich | Secrets, Schlüssel |

## Regeln für externe Dienste

Vertrauliche und streng vertrauliche Daten gehen nicht in externe Dienste. Für KI-Tools gilt zusätzlich die Richtlinie zur KI-Nutzung.

## Kennzeichnung

Neue Dokumente bekommen die Klasse im Front Matter. Im Zweifel wird die höhere Klasse gewählt. Fragen an datenschutz@hafenblick.example.
