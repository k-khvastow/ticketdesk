---
name: sla-regeln
description: Fachregeln für SLA, Feiertage und Priorität bei Hafenblick finden und gegen den Code prüfen. Benutzen, wenn eine Aufgabe sla.py, priority.py, Fälligkeiten oder Prioritäten betrifft.
---

# SLA- und Prioritätsregeln prüfen

1. Die Regeln stehen in `docs/richtlinien/sla.md` (Geschäftszeiten, Reaktionszeiten, Feiertage, Rechenbeispiel) und `docs/richtlinien/priorisierung.md`. Bei Widerspruch gilt die Richtlinie, nicht der Code.
2. Lies den Abschnitt, bevor du Code änderst. Zitiere die Zeile, auf die du dich stützt.
3. Feiertage: nur die Liste "Feiertage 2026" aus der Richtlinie, keine aus dem Gedächtnis. Für 2027 gibt es noch keine Liste: dann `blocked` melden.
4. Rechenbeispiele aus der Richtlinie sind Testfälle. Ein Test, der ein Rechenbeispiel prüft, wird nie geändert.
5. Prüfen: `.venv/bin/pytest tests/test_sla.py tests/test_priority.py` und die letzte Zeile ("x failed, y passed") zeigen.
