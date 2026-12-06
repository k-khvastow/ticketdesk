---
description: Retro auf eine Session oder einen Nachtlauf, Ergebnis sind Vorschläge für Dateien
agent: plan
---
Mach eine Retro auf die Arbeit in diesem Repo seit $1 (Commit, Tag oder Branch).

Daten:
!`git log --oneline $1..HEAD`
!`git diff --stat $1..HEAD`

Lies außerdem `PROGRESS.md`, `ABSCHLUSSBERICHT.md` und `docs/luecken.md`, falls vorhanden.

Antworte in drei Teilen:
1. Was lief gut (höchstens 3 Punkte, mit Beleg aus Log oder Diff).
2. Was fehlte: je Lücke eine Art (Regel, Ablauf, Wissen, Werkzeug, Prüfung).
3. Vorschläge: höchstens 3 neue Zeilen für `AGENTS.md`, je ein Satz, und welche Lücke ein Command oder Skill wird.

Ändere nichts. Erfinde keine Belege.
