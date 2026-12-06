# kurs/: Werkzeuge für den Kurs

| Datei | Wozu |
|---|---|
| `kurs.sh` | alle Kursbefehle (`./kurs/kurs.sh` ohne Argument zeigt die Hilfe) |
| `uebungsmodell.py` | Übungsmodell: antwortet geskriptet, ruft auf Kommando genau ein Tool auf, protokolliert jeden Request |
| `show.py` | zeigt, was das Modell bekommen hat (`kurs.sh show`) |
| `zusammenfassung.py` | fasst einen `opencode run --format json`-Lauf zusammen (`kurs.sh tool`) |
| `kette_pruefen.py` | prüft die Hash-Kette im Audit-Log (Block 8) |
| `aufgaben/` | Aufgabentexte für die Übungen, `backlog.md` = Tickets T-2001 bis T-2008 für den Nachtlauf |
| `vorlagen/` | `nacht_brief.md` (Brief in 10 Teilen), `PROGRESS.md`, `HANDOFF.md` zum Kopieren |

## Übungsmodell steuern

Was du in OpenCode schreibst, entscheidet, was das Übungsmodell tut:

| Du schreibst | Das Übungsmodell |
|---|---|
| irgendeinen Text | antwortet "Übungsmodell: Du hast geschrieben: ..." |
| `SCENARIO:tool read {"path":"README.md"}` | ruft genau dieses Tool mit diesen Argumenten auf und zeigt dir, was zurückkam |
| `SCENARIO:429 3` | antwortet dreimal mit "429 Rate limit", dann normal |
| `SCENARIO:500` | antwortet immer mit Serverfehler 500 |

Modelle: `uebung/neutral` (Standard), `uebung/claude-sim`, `uebung/gpt-6-sim`. Das Übungsmodell denkt nicht. Es zeigt dir, was OpenCode schickt und was die Werkzeuge tun.

Laufzeitdateien (Request-Log, PIDs) liegen in `kurs/.laufzeit/` (nicht in Git).
