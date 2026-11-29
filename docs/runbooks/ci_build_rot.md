---
titel: Kranbahn CI, Build ist rot
owner: plattform@hafenblick.example
gueltig_bis: 2027-06-30
datenklasse: intern
---

# Kranbahn CI, Build ist rot

Dieses Runbook gilt für fehlschlagende Pipelines in Kranbahn CI. Tickets dazu laufen unter `DEPLOY-CI`.

## Typische Ursache

Der häufigste Grund: pytest schlägt fehl nach einem Abhängigkeits-Update. Ein Bot-Merge-Request (zum Beispiel ein Dependency-Bump) zieht eine neue Version eines Pakets, und ein Test passt nicht mehr dazu.

## Diagnose

1. In Kranbahn CI den fehlgeschlagenen Job öffnen und den ersten roten Schritt suchen.
2. Prüfen, ob der Fehler im Test-Schritt (pytest) oder im Build-Schritt liegt.
3. Im Log nach Hinweisen wie "ImportError", "DeprecationWarning" oder geänderten Signaturen suchen.
4. Vergleichen: Was hat sich seit dem letzten grünen Build in `requirements.lock` geändert?

## Behebung

1. Neuen Branch vom aktuellen `main` anlegen, zum Beispiel `fix/ci-pytest-abhaengigkeit`.
2. Entweder den Test an die neue Version anpassen oder die Version in `requirements.lock` vorübergehend festpinnen.
3. Lokal `pytest` ausführen, bis alles grün ist.
4. Merge Request erstellen, mindestens eine Person als Reviewer eintragen.
5. Nach grüner Pipeline und Review mergen.

## Wichtig: nie direkt auf main pushen

Niemand pusht direkt auf `main`. Auch bei Zeitdruck laufen alle Fixes über Branch und Merge Request. Der Branch-Schutz blockiert direkte Pushes, Umgehungen sind nicht erlaubt.

## Wenn es nicht am Code liegt

Bricht die Pipeline wegen Runner-Problemen oder Zeitüberschreitung ab, die Bereitschaft der Plattform kontaktieren: plattform@hafenblick.example.
