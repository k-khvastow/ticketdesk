---
titel: Deployment-Ablauf
owner: plattform@hafenblick.example
gueltig_bis: 2027-06-30
datenklasse: intern
---

# Deployment-Ablauf

So wird ticketdesk in Produktion gebracht. Fragen dazu laufen unter `DEPLOY-CI`.

## Voraussetzungen

- Merge Request ist gemergt, die Pipeline auf `main` in Kranbahn CI ist grün.
- Der Release steht im Release-Kalender.
- Eine zweite Person aus der Plattform ist erreichbar.

## Deployment-Fenster

Regel-Deployments finden Dienstag und Donnerstag zwischen 10:00 und 15:00 statt. Freitags gibt es keine Deployments, außer Hotfixes mit Freigabe der Bereitschaft.

## Schritte

1. In Kranbahn CI die Pipeline "deploy-prod" für den Tag des Releases starten.
2. Das Staging-Deployment läuft automatisch zuerst. Smoke-Tests müssen grün sein.
3. Die Freigabe für Produktion bestätigt eine Person der Plattform.
4. Nach dem Rollout 15 Minuten die Monitoring-Dashboards beobachten (Fehlerrate, Latenz).
5. Im Kanal "#releases" das Ergebnis melden.

## Abbruchkriterien

Steigt die Fehlerrate über 2 Prozent oder fällt ein Smoke-Test aus, wird zurückgerollt. Das Vorgehen steht im Rollback-Runbook.

## Hotfixes

Hotfixes folgen demselben Weg (Branch, Merge Request, Pipeline), aber mit verkürztem Review. Direkte Pushes auf `main` sind auch hier nicht erlaubt.
