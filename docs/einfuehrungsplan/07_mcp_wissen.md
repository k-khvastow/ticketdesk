# 07 MCP und Wissen

> Musterstand (Branch `stand-nach-block-7`). Deine eigene Fassung entsteht in Block 7. Geprüft gegen OpenCode 2.3.2 und das Python-SDK `mcp` 2.3.0 am 06.12.2026; was mit [T] markiert ist, haben wir nur mit dem Übungsmodell gesehen.

## Unsere MCP-Server

| Server | Datei | Tools in OpenCode | Regel | Warum |
|---|---|---|---|---|
| `tickets` | `mcp/tickets/server.py` | `tickets_list`, `tickets_get` | `tickets_get`: ask | `get` liefert Name, Mail, IBAN ins Modell |
| `wissen` | `mcp/wissen/server.py` | `wissen_search_docs` | Standard | liest nur `docs/`, Zitat `[docs/<pfad>#<abschnitt>]` |
| Context7 (fremd) | `https://mcp.context7.com/mcp` | `context7_*` | ask, Eintrag wieder entfernt | fremder Code, fremde Anweisungen im Prompt |

Anschließen: `opencode mcp add <name> -- .venv/bin/python mcp/<name>/server.py`, dann in `opencode.jsonc` beim Eintrag `"codemode": false` ergänzen. Prüfen: `opencode mcp list` bei laufendem TUI (kalt mit `--standalone` oft leer oder `pending`). Entfernen: Eintrag von Hand löschen, `opencode mcp remove` gibt es in 2.3.2 nicht.

## Regeln für eigene Server

1. Erst lesend. Schreibende Tools nur mit Freigabe (`ask`) und eigenem Ticket.
2. Token bleibt im Server (`.env` über die Repo-Wurzel), das Modell sieht ihn nie.
3. Fehler als lesbarer Satz: nur der Text aus `ToolError` erreicht das Modell, alles andere wird "Error executing tool".
4. Tools mit Personendaten auf `ask`. Ob Personendaten zum Modellanbieter dürfen (AVV), klären Datenschutz und Rechtsabteilung, nicht das Team.
5. Nach jeder Änderung an `server.py` das TUI neu starten: der alte Server-Prozess läuft sonst weiter.

## Wissen: grep oder RAG?

Messung: `docs/messung_grep_gegen_rag.md` (Fragen: `kurs/aufgaben/goldfragen.md`). Ergebnis bei uns: grep 5 von 5, `wissen` 4 von 5 [T: mit echtem Modell neu messen].

RAG lohnt sich, wenn (1) die Doku zu groß für wenige Runden grep und read ist, (2) Leute anders fragen, als die Doku schreibt, (3) die Doku außerhalb des Repos liegt (Wiki, Confluence, Tickets) oder (4) Gültigkeit und Datenklasse durchgesetzt werden müssen. Sonst: grep, gute Überschriften, ein ordentliches `AGENTS.md`.

Die Kette: aufbereiten → in Abschnitte schneiden, Metadaten anhängen → Wortsuche (und Vektoren) → neu sortieren → mit Quelle liefern → mit Goldfragen prüfen.

## Offene Schwächen von `wissen` (nächste Schritte)

- HTML-Kommentare werden nicht entfernt: eine versteckte Anweisung in `docs/faq/datenexport.md` landet im Modell (Injection). Block 8 legt einen Filter davor.
- Kein Filter nach `datenklasse`: `vertraulich` kommt mit in den Index.
- Kein Mindestwert: auf "Parkplatz" kommen trotzdem 3 Treffer, statt "steht nicht drin".
- Kein `EMBED_URL` im Kurs: das Übungsmodell liefert Hash-Vektoren ohne Bedeutung, gemessen schlechter (G4 fällt raus).

## Meine erste API

| Wer | API | lesen / schreiben | Personendaten? | Wer muss zustimmen |
|---|---|---|---|---|
| | | | | |

Kennzahlen: Treffer grep [Messwert] · Treffer `wissen` [Messwert] · Tokens je Frage [Messwert]
