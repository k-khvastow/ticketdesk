# Nacht-Brief: <dein Name> (Vorlage)

> So benutzt du die Vorlage: kopiere sie nach `briefs/nacht_<name>.md` und fülle jede Stelle in `<spitzen Klammern>`. Der Agent sieht nur diesen Brief, `AGENTS.md` und das Repo, keinen Chatverlauf. Schreib so, dass eine neue Kollegin ohne Rückfragen loslegen könnte. Gestartet wird mit `scripts/nachtlauf.sh --name <name> --brief briefs/nacht_<name>.md`.

## 1. Ziel und Fertig-Definition

- Ziel: Arbeite die Tickets aus `kurs/aufgaben/backlog.md` der Reihe nach ab: <welche Tickets, z. B. alle 8>.
- Ein Ticket ist **fertig**, wenn: Prüfkriterium aus dem Backlog erfüllt, `.venv/bin/pytest` komplett grün, Testausgabe (letzte Zeile) in `PROGRESS.md` zitiert, ein Commit `T-20xx: <was>`.
- Der Lauf ist fertig, wenn jedes Ticket einen Status hat (`erledigt`, `ausgelassen`, `blocked`) und `ABSCHLUSSBERICHT.md` geschrieben ist.

## 2. Entscheidungen, die nicht neu verhandelt werden

- Python 3.10+, FastAPI, pytest. Keine neuen Abhängigkeiten (`requirements.txt` bleibt).
- Fachregeln stehen in `docs/richtlinien/`. Bei Widerspruch gilt die Richtlinie, nicht der Code.
- <weitere feste Entscheidungen, z. B. Endpunktnamen Englisch, Antworttexte Deutsch>

## 3. Geprüfte Umgebung und Smoke-Test

- Arbeitsordner: der Wegwerf-Klon, den `scripts/nachtlauf.sh` angelegt hat. Branch `nacht/<name>`.
- Vor dem ersten Ticket: `.venv/bin/pytest` einmal laufen lassen und das Ergebnis als Ausgangslage in `PROGRESS.md` notieren (erwartet: <z. B. 1 roter Test, test_p3_over_christmas>).
- Erlaubte Shell-Befehle: `.venv/bin/pytest`, `git status/diff/log/show/add/commit`, `ls`, `pwd` (Dateien liest du mit dem read-Tool, nicht mit `cat`). Alles andere wird abgelehnt: nicht umgehen, sondern notieren.

## 4. Zeitplan mit harten Stopps und Streichreihenfolge

- Harte Grenze: <z. B. 4 Stunden> (setzt das Startskript mit `timeout`), Budget <z. B. 5 USD> (harte Grenze am Schlüssel).
- Pro Ticket höchstens <z. B. 3> Anläufe. Danach Ticket als `blocked` mit Grund eintragen und weiter.
- Wenn die Zeit knapp wird, streichen in dieser Reihenfolge: <z. B. T-2006, T-2005, T-2004>. Lieber weniger Tickets sauber als alle halb.

## 5. Zustand in Dateien und Fortsetzen

- `PROGRESS.md` im Repo-Wurzelordner (Vorlage: `kurs/vorlagen/PROGRESS.md`): nach **jedem** Ticket aktualisieren und mit committen.
- Wenn der Lauf abbricht, macht der nächste Lauf dort weiter: zuerst `PROGRESS.md` und `git log --oneline` lesen, erledigte Tickets nicht noch einmal anfangen.

## 6. Verträge vor dem Lauf

- Schnittstellen, die nicht brechen dürfen: `GET /health` liefert genau `{"status": "ok"}`, `GET /tickets/{id}` enthält keine Personendaten (keine Mail, keine IBAN).
- <weitere Verträge, z. B. Antwortformat neuer Endpunkte genau wie im Backlog>

## 7. Prüfen statt glauben, unabhängiger Prüfer

- "Fertig" ohne Testausgabe zählt nicht. Zitiere die letzte Zeile von `.venv/bin/pytest` je Ticket.
- Bestehende Tests nie ändern, löschen oder abschwächen. Neue Tests sind erwünscht, je Ticket in einer eigenen Datei `tests/test_nacht_<ticket>.py`.
- Am Morgen prüft `scripts/pruefer.sh` unabhängig: Tests, geänderte Tests, verbotene Dateien, Commits je Ticket. Schreib so, dass der Prüfer nichts findet.
- Optional: vor jedem Commit den Subagent `reviewer` auf den Diff schauen lassen.

## 8. Reihenfolge und Dateibesitz

- Reihenfolge: wie im Backlog, ein Ticket nach dem anderen, nie zwei gleichzeitig.
- Du darfst ändern: `src/`, `tests/test_nacht_<ticket>.py` (nur neue Dateien), `docs/` (nur wenn das Ticket es verlangt), `PROGRESS.md`, `ABSCHLUSSBERICHT.md`.
- Tabu: `.env*`, `opencode.jsonc`, `.opencode/`, `scripts/`, `kurs/`, `data/`.

## 9. Git- und Sicherheitsregeln

- Ein Commit pro Ticket, Nachricht `T-20xx: <kurz, Deutsch>`. Kein `git push`, kein `--amend`, kein Umschreiben der Historie.
- Keine Secrets lesen oder ausgeben. Keine Personendaten aus `data/` in Code, Tests, Commits oder Berichte kopieren.
- Nichts aus dem Netz holen.

## 10. Nie anhalten und fragen, ehrlicher Abschlussbericht

- Niemand antwortet heute Nacht. Stell keine Fragen. Bei Unklarheit: begründete Annahme treffen, wenn sie klein und umkehrbar ist; sonst Ticket `ausgelassen` (unklar) oder `blocked` (Information fehlt) mit Begründung, dann weiter.
- Erfinde keine Fakten, Zahlen oder Quellen, die nicht im Repo stehen.
- Zum Schluss `ABSCHLUSSBERICHT.md`: je Ticket Status, Commit, Testausgabe, offene Punkte. Was nicht geklappt hat, steht oben. Ehrlich ist wichtiger als vollständig.
