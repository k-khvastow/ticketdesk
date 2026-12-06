# 03 Harness

> Musterstand (Branch `stand-nach-block-3`). Deine eigene Fassung entsteht in Block 3. Geprüft gegen OpenCode 2.3.2 am 06.12.2026.

## Harness-Karte: welche Datei steuert was

| Was | OpenCode | Claude Code |
|---|---|---|
| Projektregeln | `AGENTS.md` (Wurzel), `src/AGENTS.md` (Ordner) | `CLAUDE.md` |
| Konfiguration, Rechte | `opencode.jsonc` (`permissions`, `policies`) | `.claude/settings.json` |
| Rollen | `.opencode/agents/*.md` | `.claude/agents/*.md` |
| Abläufe | `.opencode/commands/*.md` (Block 6) | `.claude/commands/`, Skills |
| Wissen auf Abruf | `.opencode/skills/<name>/SKILL.md` (Block 6) | `.claude/skills/` |
| Werkzeuge | MCP-Server, Plugins (Block 7, 8) | MCP-Server, Hooks |

Achtung: OpenCode liest auch `CLAUDE.md` und `~/.claude/skills` mit. Abschalten: `OPENCODE_DISABLE_CLAUDE_CODE=1`.

## Regeln für AGENTS.md

- Kurz: nur was der Agent nicht selbst aus dem Repo lesen kann (Befehle, harte Regeln, Verbote).
- Ordnerregeln in den Ordner (`src/AGENTS.md`), dann gelten sie nur dort.
- Jede Zeile muss einen Fehler verhindern, den wir gesehen haben. Sonst raus.
- Änderungen per Merge Request, wie Code.

## Übergabe ohne Chatverlauf

- `HANDOFF.md` (Vorlage `kurs/vorlagen/HANDOFF.md`): Ziel, Stand, Entscheidungen, nächster Schritt, Offen, Nicht anfassen.
- Neue Session: "Lies HANDOFF.md und mach beim nächsten Schritt weiter."
- Kennzahl: Übergabe ohne Chatverlauf geklappt: [ja/nein, nach wie vielen Rückfragen]

## Headless: `opencode run`

```bash
opencode run --format json --agent reviewer "Prüfe den letzten Commit" > lauf.ndjson; echo "Exit: $?"
opencode run --continue "Mach weiter"
```

- `--format json` liefert ein Ereignis pro Zeile (`step_start`, `tool_use`, `text`, `step_finish`, bei Fehlern `error`), jede mit `sessionID`.
- Exit-Code 0 heißt nur "Lauf beendet", nicht "Aufgabe gelöst". Fehlgeschlagene Tools ändern ihn nicht.
- Ohne `--auto` wird jedes "ask" im Skript abgelehnt.
- Vergleich: `claude -p --output-format json` in Claude Code.

## Der Nacht-Brief in 10 Teilen

Vorlage `kurs/vorlagen/nacht_brief.md`, Beispiel `briefs/nacht_beispiel.md`:

1. Ziel und Fertig-Definition
2. Entscheidungen, die nicht neu verhandelt werden
3. geprüfte Umgebung und Smoke-Test
4. Zeitplan mit harten Stopps und Streichreihenfolge
5. Zustand in Dateien und Fortsetzen
6. Verträge vor dem Lauf
7. Prüfen statt glauben, unabhängiger Prüfer
8. Reihenfolge und Dateibesitz
9. Git- und Sicherheitsregeln
10. nie anhalten und fragen, ehrlicher Abschlussbericht
