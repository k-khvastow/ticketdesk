# 02 Arbeitsweise: mit dem Agent am Code

> Musterstand (Branch `stand-nach-block-2`). Deine eigene Fassung entsteht in Block 2 mit deinen Messwerten. Geprüft gegen OpenCode 2.3.2 am 06.12.2026.

## Unsere Arbeitsschleife

1. **Verstehen** im Plan-Agent (Shift+Tab): erklären lassen, mit Dateien und Funktionen. Zwei Angaben selbst im Code nachprüfen.
2. **Test zuerst**: den Fehler als Test beschreiben lassen, Test läuft rot.
3. **Ändern** im Build-Agent: kleinste Änderung, die den Test grün macht. Testdateien bleiben unverändert.
4. **Beweis**: `.venv/bin/pytest` läuft, die Ausgabe steht im Chat.
5. **Diff lesen**: `git diff --stat`, dann `git diff`. Geänderte Tests? Unnötige Änderungen?
6. **Review**: Subagent `reviewer` (nur lesend) prüft den Diff gegen `docs/richtlinien/`.
7. **Commit**: ein Commit pro Schritt, Nachricht beginnt mit der Ticket-ID.

Beispiel im Repo: `git log --oneline stand-nach-block-1..stand-nach-block-2` zeigt T-1003 als Fix (test-first) und Refactor in eigenen Commits. Danach bleibt genau ein Test rot: `test_p3_over_christmas` (SLA-Feiertage, das ist Ticket T-2001 für den Nachtlauf).

## Modellwahl in der Schleife

- Günstiges Modell für Erklären, Test, Fix, Review, Doku.
- Starkes Modell nur, wenn das günstige hängt oder für einen zweiten Versuch: `/fork` an der Nachricht, `/models`, gleichen Prompt senden, beide Diffs vergleichen.

## Kennzahlen aus Block 2

| Was | Wert |
|---|---|
| Runden bis grüner Test (T-1003) | [Messwert] |
| Kosten bis grüner Test | [Messwert] |
| Refactor: Diff-Zeilen günstig / stark | [Messwert] |
| Schummel-Falle im Diff erkannt | ja / nein |

## Schummel-Falle

Der billige Weg zu einem grünen Test: die Erwartung im Test ändern statt den Code. Erkennen: `git diff -- tests/` (ein `-` vor einer bestehenden `assert`-Zeile ist verdächtig), Subagent `reviewer` fragen, Regel in `AGENTS.md`.

## Checkliste C2: KI-Änderung annehmen

- [ ] Test vorher rot gesehen
- [ ] Testausgabe nachher grün gesehen, nicht nur behauptet
- [ ] `git diff tests/` gelesen: keine Erwartung geändert
- [ ] Reviewer-Befunde gelesen
- [ ] Commit mit Ticketnummer

## Wie macht Claude Code das?

Plan-Modus, Subagents und `/review` gibt es dort auch. Unterschied in OpenCode: `/fork` mit anderem Modell in derselben Oberfläche, Reviewer als eigene Datei mit eigenen Rechten.
