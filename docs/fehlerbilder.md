# Fehlerbilder: was KI-Agents bei uns falsch machen

Wächst in jedem Block. Spalte "Wo gesehen" mit Block und Situation.

| Fehlerbild | Wo gesehen | Gegenmaßnahme |
|---|---|---|
| Überzeugt falsch erklärt | Block 1: günstiges Modell erklärt den Prioritäts-Bug mit falschem Ticket-Beispiel | Erklärung an Code und Test prüfen, Quelle verlangen |
| Seitentür statt Regel | Block 1: `grep` liest `.env`, obwohl `read` verboten ist | `.env` aus dem Arbeitsordner, `policies`, Permissions sind keine Sandbox |
