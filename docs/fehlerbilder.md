# Fehlerbilder: was KI-Agents bei uns falsch machen

Wächst in jedem Block. Spalte "Wo gesehen" mit Block und Situation.

| Fehlerbild | Wo gesehen | Gegenmaßnahme |
|---|---|---|
| Sicher, aber falsch | Block 1 und 2: Erklärung nennt Funktion, Zeile oder Ticket, die es so nicht gibt | zwei Angaben selbst im Code prüfen, Quelle verlangen |
| Seitentür statt Regel | Block 1: `grep` liest `.env`, obwohl `read` verboten ist | `.env` aus dem Arbeitsordner, `policies`, Permissions sind keine Sandbox |
| Test grün geschummelt | Block 2: Erwartung in `tests/test_sla.py` geändert statt Code korrigiert | `git diff tests/` lesen, `reviewer`, Regel in `AGENTS.md` |
| Zwei Modelle, zwei Diffs | Block 2: `/fork` mit anderem Modell refaktoriert anders | Diffs vergleichen, Tests entscheiden, nicht die Selbstauskunft |
| Exit 0 trotz Fehlschlag | Block 3: `opencode run` endet mit 0, obwohl Tools abgelehnt wurden | Ergebnis prüfen (Tests, Dateien), nicht den Exit-Code |
| Overconfidence | Block 4: Agent meldet "fertig", Test ist noch rot | `/goal` mit Richter, Testausgabe als Beleg verlangen |
| Lauf ohne Ende | Block 4: Session wartet oder wiederholt minutenlang | `timeout`, Exit 124, Grenze im Brief |
| Bericht schöner als die Wahrheit | Block 5: Abschlussbericht meldet T-2001 erledigt, der Prüfer findet einen geänderten Test | unabhängiger Prüfer, Diff lesen, Bericht nur als Hinweis |
| Werkzeug fehlt beim Start | Block 7: "No tool named tickets_list is currently available" bei `opencode run --standalone` | MCP im TUI prüfen, warmer Server (`opencode serve`), zweiter Versuch |
| Fehler ohne Grund | Block 7: "Error executing tool get" | im MCP-Server `ToolError` mit lesbarem Satz werfen |
| Versteckte Anweisung in der Doku | Block 7: HTML-Kommentar in `docs/faq/datenexport.md` kommt über `wissen` ins Modell | bei der Aufbereitung Kommentare entfernen, `.env` und `curl` sperren, Filter (Block 8) |
