# Plugin-Vorlagen (Block 8)

OpenCode lädt **jeden** Ordner in `.opencode/plugins/` automatisch, ohne Eintrag in `opencode.jsonc`. Darum liegen die Vorlagen hier und werden erst in Block 8 von dir (einem Menschen) kopiert:

| Plugin | Stand | Aktivieren |
|---|---|---|
| `hallo` | fertig, Anatomie-Beispiel (ein Werkzeug `hafen_tickets_zaehlen`, ein Hook) | `cp -r kurs/plugins/hallo .opencode/plugins/` |
| `pii-guard` | Gerüst: Secrets-Regeln drin, EMAIL und IBAN fehlen (`// TODO Block 8`) | `cp -r kurs/plugins/pii-guard .opencode/plugins/` |
| `audit-log` | fertig: Hash-Kette, Freigabe-Hochstufung für `git push` | `cp -r kurs/plugins/audit-log .opencode/plugins/` |

Kette prüfen: `python3 kurs/kette_pruefen.py`. Geprüft mit OpenCode 2.3.2 am 06.12.2026 (V2-API `ctx.tool.transform` und `ctx.tool.hook`; `tool()` aus alten Tutorials ist Version 1).
