# 01 Werkzeug und Betrieb

> Musterstand (Branch `stand-nach-block-1`). Deine eigene Fassung entsteht in Block 1 mit deinen Messwerten. Befehle geprüft gegen OpenCode 2.3.2 am 06.12.2026.

## Modellwahl: eine Aufgabe, zwei Modellklassen

Aufgabe: `kurs/aufgaben/block1.txt` (Prioritäts-Bug finden, erklären, Fix vorschlagen, nichts ändern).

| Modell | Klasse | Zeit (s) | Kosten je Antwort (USD) | Bug gefunden? | Erklärung stimmt? |
|---|---|---|---|---|---|
| (günstig) | günstig | [Messwert] | [Messwert] | | |
| (stark) | stark | [Messwert] | [Messwert] | | |

Regel für unser Team:

- Standard: günstiges, tool-fähiges Modell für Routine (lesen, suchen, kleine Änderungen, Nachtlauf).
- Starkes Modell für Fehlersuche, Architektur, Review.
- Modell pro Agent festlegen, nicht pro Laune. Ein Modell, das keine Tools kann, ist für Agent-Arbeit wertlos.

| Datenklasse | US-Cloud | EU-Cloud | eigenes RZ | lokal |
|---|---|---|---|---|
| öffentlich | ja | ja | ja | ja |
| intern (Doku, Code) | nach Freigabe | ja | ja | ja |
| vertraulich (Tickets mit Kundendaten) | nein | nur mit AVV und Schwärzung | ja | ja |
| streng vertraulich (Secrets) | nein | nein | nein | nein: Secrets gehören nie in einen Prompt |

Kriterien: Datenschutz und AVV, Latenz, Kosten, Qualität, Betriebsaufwand. Klärung mit Datenschutz und Rechtsabteilung, keine Rechtsberatung.

## Version und Updates

- Team-Version: `@opencode/cli@2.3.2`, Installation nur mit `npm install -g @opencode/cli@2.3.2`.
- Nicht `curl opencode.ai/install` und nicht `opencode-ai`: das ist Version 1.
- `OPENCODE_DISABLE_AUTOUPDATE=1` in der Shell-Konfiguration aller Entwickler:innen. Der Schlüssel `"update": "disable"` wirkt nur in der globalen Konfiguration, nicht in `opencode.jsonc` im Repo.
- Update-Regel: neue Version erst nach Probelauf im Leitfall-Repo, dann Versionsnummer hier und in `opencode.jsonc` ändern.

## Wo OpenCode was ablegt

- `opencode debug paths`: Konfiguration, Daten, Log, Cache.
- `opencode debug config`: die zusammengeführte Konfiguration, wie OpenCode sie wirklich sieht.
- `opencode debug agents`: alle Agents mit ihren Regeln.
- Unsere Projekt-Konfiguration liegt in `opencode.jsonc` im Repo, Projektregeln in `AGENTS.md`.

## Schlüssel und Secrets

- Echte Schlüssel nur über `opencode auth login`, nie in `opencode.jsonc`, nie in Git.
- In Konfigurationsdateien Schlüssel nur als `{env:NAME}` oder `{file:pfad}`.
- Gratis-Modelle aus (`OPENCODE_DISABLE_FREE_MODELS=1`): sie schicken Prompts an einen fremden Dienst.

## Wer darf was (Permissions)

| Rolle | Agent | Darf | Darf nie |
|---|---|---|---|
| Entwickler:in | build | lesen, ändern, Tests, lesende Git-Befehle; Shell sonst mit Rückfrage | `.env` lesen, `git push`, `rm -rf`, `curl` |
| Planung | plan (eingebaut) | lesen, planen | Code ändern |
| Review | reviewer (`.opencode/agents/reviewer.md`) | lesen, suchen, `git diff/log/show/status` | ändern, Shell sonst, Projekt verlassen |
| Nachtlauf | nacht (`.opencode/agents/nacht.md`) | ändern, Tests, `git add/commit` | `git push`, `.env`, Konfiguration, Skripte |

Was hält, was nicht:

- Hält immer: `deny`-Regeln und `policies`, auch mit `--auto`.
- Hält nicht: "ask" in Skripten mit `--auto`; "Immer erlauben" speichert breite Regeln.
- **Seitentür (selbst geprüft):** `grep` mit `path=.env` zeigt den Inhalt, obwohl `read` auf `.env` verboten ist. Gegenmittel: `.env` gar nicht erst im Arbeitsordner (der Nachtlauf entfernt sie im Klon).
- **Seitentür über Platzhalter (selbst geprüft):** die Regel `*.env*` sieht nur den Befehlstext. `cat .en?` liest die Datei trotzdem, sobald `cat` erlaubt ist, ebenso `git diff --no-index /dev/null .en?`. Gegenmittel: keine lesenden Shell-Befehle freigeben (Dateien liest der Agent mit `read`), `*--no-index*` verbieten.
- Permissions sind Bedienkomfort, keine Sandbox.

Kennzahl: Seitentüren gefunden: [Messwert]

## Sessions und Spuren

- Weitermachen: `opencode --continue`, abzweigen: `/fork`, Sitzung weitergeben nur mit `opencode session export --sanitize <id>`.
- Parallel arbeiten ohne Konflikt: `opencode run --worktree ...` legt einen eigenen Git-Worktree an.
- Dateien mitgeben: `@datei` im Prompt, im Skript `--file`.
- Die Logdatei enthält Prompts aus der Kommandozeile: keine Secrets in Befehle.
