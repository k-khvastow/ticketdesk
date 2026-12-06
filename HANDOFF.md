# HANDOFF: Übergabe an eine neue Session

> Beispiel aus Block 3 (Musterstand). Neue Session starten und als Erstes sagen: "Lies HANDOFF.md und mach beim nächsten Schritt weiter."

## Ziel

Heute 15:30 startet ein Nachtlauf, der die Tickets aus `kurs/aufgaben/backlog.md` ohne Aufsicht abarbeitet. Dafür brauchen wir einen geprüften Brief `briefs/nacht_<name>.md`.

## Stand

- Branch: `stand-nach-block-3` · T-1003 ist erledigt: Fix test-first und Refactor als eigene Commits.
- Tests: `1 failed, 12 passed` (rot ist nur `test_p3_over_christmas`, das ist Ticket T-2001 für die Nacht).
- Erledigt: `AGENTS.md` gekürzt, Ordnerregeln nach `src/AGENTS.md` verschoben, Beispiel-Brief `briefs/nacht_beispiel.md`.

## Entscheidungen (nicht neu verhandeln)

- Nachtlauf nur mit Agent `nacht` (`.opencode/agents/nacht.md`): kein Push, kein `.env`, Shell nur Liste.
- Ein Commit pro Ticket, bestehende Tests bleiben unverändert.
- Günstiges Modell für die Nacht, Budget-Grenze am Schlüssel.

## Nächster Schritt

1. `cp kurs/vorlagen/nacht_brief.md briefs/nacht_<name>.md` und alle `<...>` füllen (Vorbild: `briefs/nacht_beispiel.md`).
2. Brief von einer zweiten Person gegenlesen lassen (Checkliste C4), dann 5-Minuten-Kurzlauf: `scripts/nachtlauf.sh --name <name> --uebung`.

## Offen und Risiken

- T-2007 ist unklar formuliert, T-2008 braucht einen Vertrag, der nicht im Repo liegt: der Brief muss sagen, was dann passiert.
- Läuft der Rechner über Nacht? Wachhalten und Strom prüfen.

## Nicht anfassen

- `.env*`, `opencode.jsonc`, `.opencode/`, `scripts/`, `kurs/`, bestehende Tests
