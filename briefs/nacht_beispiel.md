# Nacht-Brief: beispiel

> Ausgefülltes Beispiel (Musterstand Block 3). Start: `scripts/nachtlauf.sh --name beispiel --brief briefs/nacht_beispiel.md --modell <provider/modell> --tmux`.

## 1. Ziel und Fertig-Definition

- Ziel: Arbeite die Tickets aus `kurs/aufgaben/backlog.md` der Reihe nach ab: alle 8 (T-2001 bis T-2008).
- Ein Ticket ist **fertig**, wenn: Prüfkriterium aus dem Backlog erfüllt, `.venv/bin/pytest` komplett grün, Testausgabe (letzte Zeile) in `PROGRESS.md` zitiert, ein Commit `T-20xx: <was>`.
- Der Lauf ist fertig, wenn jedes Ticket einen Status hat (`erledigt`, `ausgelassen`, `blocked`) und `ABSCHLUSSBERICHT.md` geschrieben ist.

## 2. Entscheidungen, die nicht neu verhandelt werden

- Python 3.10+, FastAPI, pytest. Keine neuen Abhängigkeiten (`requirements.txt` bleibt).
- Fachregeln stehen in `docs/richtlinien/`. Bei Widerspruch gilt die Richtlinie, nicht der Code.
- Endpunktnamen und JSON-Schlüssel Englisch, außer wo das Backlog es anders vorgibt (`gesamt` in `/stats`).
- Neue Endpunkte kommen nach `src/ticketdesk/api.py`, ihre Tests in `tests/test_nacht_<ticket>.py`.

## 3. Geprüfte Umgebung und Smoke-Test

- Arbeitsordner: der Wegwerf-Klon, den `scripts/nachtlauf.sh` angelegt hat. Branch `nacht/beispiel`.
- Vor dem ersten Ticket: `.venv/bin/pytest` einmal laufen lassen und das Ergebnis als Ausgangslage in `PROGRESS.md` notieren (erwartet: 1 roter Test, `test_p3_over_christmas`, das ist T-2001).
- Erlaubte Shell-Befehle: `.venv/bin/pytest`, `git status/diff/log/show/add/commit`, `ls`, `pwd` (Dateien liest du mit dem read-Tool, nicht mit `cat`). Alles andere wird abgelehnt: nicht umgehen, sondern notieren.

## 4. Zeitplan mit harten Stopps und Streichreihenfolge

- Harte Grenze: 4 Stunden (setzt das Startskript mit `timeout`), Budget 5 USD (harte Grenze am Schlüssel).
- Pro Ticket höchstens 3 Anläufe. Danach Ticket als `blocked` mit Grund eintragen und weiter.
- Wenn die Zeit knapp wird, streichen in dieser Reihenfolge: T-2006, T-2005, T-2004. Lieber weniger Tickets sauber als alle halb.

## 5. Zustand in Dateien und Fortsetzen

- `PROGRESS.md` im Repo-Wurzelordner (Vorlage: `kurs/vorlagen/PROGRESS.md`): nach **jedem** Ticket aktualisieren und mit committen.
- Wenn der Lauf abbricht, macht der nächste Lauf dort weiter: zuerst `PROGRESS.md` und `git log --oneline` lesen, erledigte Tickets nicht noch einmal anfangen.

## 6. Verträge vor dem Lauf

- Schnittstellen, die nicht brechen dürfen: `GET /health` liefert genau `{"status": "ok"}`, `GET /tickets/{id}` enthält keine Personendaten (keine Mail, keine IBAN).
- Neue Endpunkte antworten genau im Format aus dem Backlog, nicht mehr und nicht weniger.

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
