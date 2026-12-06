# 06 Meta-Schleife

> Musterstand (Branch `stand-nach-block-6`). Deine eigene Fassung entsteht in Block 6 aus deiner Lückenliste. Geprüft gegen OpenCode 2.3.2 am 06.12.2026.

## Die Schleife

arbeiten → Retro → Datei → besser arbeiten. Jede Lücke aus `docs/luecken.md` landet in genau einer Datei:

| Art der Lücke | wird zu | Datei im Repo |
|---|---|---|
| Regel | Zeile in `AGENTS.md` | `AGENTS.md`, Abschnitt "Aus der Retro" |
| Ablauf | Command | `.opencode/commands/retro.md`, `.opencode/commands/review-diff.md` |
| Wissen | Skill | `.opencode/skills/sla-regeln/SKILL.md` |
| Rechte, Modell, Schritte | eigener Agent | `.opencode/agents/nacht-v2.md` |
| Werkzeug | MCP oder Plugin | Block 7 und 8 |

Kennzahl: Lücken geschlossen: [Messwert] von [Messwert]

## Was wir gebaut haben (selbst geprüft)

- `/retro <ref>`: holt `git log` und `git diff --stat` seit `<ref>` per `` !`...` `` in den Prompt (`$1` wird auch in den Shell-Befehlen ersetzt) und läuft im Agent `plan`.
- `/review-diff <ziel> <schwerpunkt>`: Diff-Review in eigener Sitzung, ändert nichts.
- Skill `sla-regeln`: wird nur geladen, wenn nötig (Tool `skill`), der Agent sieht vorher nur Name und Beschreibung.
- Agent `nacht-v2`: wie `nacht`, aber `edit tests/*` deny und neue Tests nur als `tests/test_nacht_*.py`; Skill `sla-regeln` erlaubt. Bestehender Test schreiben: "Permission denied: edit".

Nächster Nachtlauf: `scripts/nachtlauf.sh --name <name> --agent nacht-v2 --modell <provider/modell>`.

## Prompt-Bibliothek

**Retro:** "Mach eine Retro auf die Session: was lief gut, was fehlte (Regel, Ablauf, Wissen, Werkzeug, Prüfung), höchstens drei neue Zeilen für AGENTS.md. Belege aus Log oder Diff, nichts erfinden."

**Interview vor der Arbeit:** "Bevor du anfängst: stell mir höchstens fünf Fragen, deren Antworten das Ergebnis am stärksten ändern. Erst nach meinen Antworten planst du."

**Feindliches Selbst-Review:** "Du bist jetzt ein strenger Reviewer, der diesen Diff ablehnen will. Finde die drei stärksten Gründe, mit Datei:Zeile. Wenn du keinen findest, sag das."

**Mach daraus einen Command:** "Mach aus dem, was wir gerade dreimal von Hand gemacht haben, einen Command in `.opencode/commands/<name>.md` mit Frontmatter `description` und `agent`."

**Mach daraus einen Skill:** "Schreib das Fachwissen aus dieser Session als Skill nach `.opencode/skills/<name>/SKILL.md`: Frontmatter `name` und `description` (wann benutzen), darunter höchstens zehn Schritte."

## Wie macht Claude Code das?

Gleiche Bausteine: `CLAUDE.md`, `.claude/commands/`, `.claude/skills/`, `.claude/agents/`. OpenCode liest `.claude/skills` sogar mit. Unterschied: Rechte pro Agent als Regelliste mit `deny`, die auch im Skript hält.
