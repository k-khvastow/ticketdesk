# src/: gilt für Dateien in diesem Ordner

- Fachregeln für Priorität und SLA stehen in `docs/richtlinien/`. Bei Widerspruch gilt die Richtlinie, nicht der Code.
- Jede neue Funktion bekommt einen Test in `tests/`.
- Code und Bezeichner auf Englisch, Kommentare und Doku auf Deutsch.
- `/health` antwortet genau `{"status": "ok"}`: Vertrag, nicht ändern.
- API-Antworten nie mit Personendaten: immer über `public()` in `api.py`.
