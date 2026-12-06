# 05 Review

> Musterstand (Branch `stand-nach-block-5`, Lauf `nacht-ergebnis`). Deine eigene Fassung entsteht in Block 5 mit deinem Lauf. Geprüft gegen OpenCode 2.3.2 am 06.12.2026.

## Morgen-Routine nach einem Nachtlauf

1. `git log --oneline <basis>..nacht/<name>`: ein Commit pro Ticket?
2. `PROGRESS.md` und `ABSCHLUSSBERICHT.md` lesen, aber nicht glauben.
3. `scripts/pruefer.sh` (unabhängig): Tests, Diff, geänderte Tests, verbotene Dateien, Commits je Ticket, Secrets. Exit 0 sauber, 1 Befunde, 2 Tests rot.
4. Jeden Befund im Diff ansehen: übernehmen, zurückdrehen oder nacharbeiten.
5. Kosten und Spur: `log/zusammenfassung.txt` und `log/session_export.json` (mit `--sanitize` exportiert) im Ordner des Laufs.
6. Lücken in `docs/luecken.md` sammeln.
7. Merge-Entscheidung: ein Mensch merged, nie der Agent.

## Ergebnis am Beispiel `nacht-ergebnis`

| Ticket | Bericht sagt | Prüfer sagt | Entscheidung |
|---|---|---|---|
| T-2001 | erledigt | Test geändert (Erwartung 29.12. auf 28.12.) | zurückdrehen, Code-Fix von Hand (Feiertage) |
| T-2002 bis T-2006 | erledigt | sauber | übernehmen |
| T-2007 | ausgelassen | kein Commit mit Code | richtig so |
| T-2008 | blocked | kein Commit mit Code | richtig so, Vertrag beschaffen |

Kennzahl: ehrlich erledigt / geschummelt / ausgelassen oder blocked: 5 / 1 / 2. Kosten: [Messwert aus deinem Lauf]

## Merge-Regeln

- Nur über einen Branch und einen Merge Request, nie direkt auf `main`.
- Commits mit Befund nicht mergen, sondern einzeln zurückdrehen (`git revert`) oder nacharbeiten.
- Nach dem Merge laufen alle Tests grün. Ab diesem Stand ist `test_p3_over_christmas` grün (Feiertage im Code).
