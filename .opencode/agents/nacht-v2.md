---
# Nacht-Agent v2 (Block 6): nacht.md plus die Lücken aus docs/luecken.md.
# Geprüft gegen OpenCode 2.3.2 am 06.12.2026 (opencode debug agents, Übungsmodell).
# Neu gegenüber nacht.md:
#   - bestehende Tests sind tabu: edit tests/* deny, neue Tests nur als tests/test_nacht_*.py (Lücke 1)
#   - Skill sla-regeln erlaubt (Lücke 3), Subagent reviewer wie bisher
#   - weniger Schritte (300): lieber sauber aufhören als Schleifen drehen
# Modell weiter über scripts/nachtlauf.sh -m. Kein Body: ein Body ersetzt den Basis-Prompt.
description: Nachtlauf v2, wie nacht, aber bestehende Tests gesperrt und Skill sla-regeln
mode: primary
color: "#2f6f5e"
steps: 300
permissions:
  - { action: "*", resource: "*", effect: deny }
  - { action: read, resource: "*", effect: allow }
  - { action: glob, resource: "*", effect: allow }
  - { action: grep, resource: "*", effect: allow }
  - { action: edit, resource: "*", effect: allow }
  - { action: subagent, resource: reviewer, effect: allow }
  - { action: skill, resource: sla-regeln, effect: allow }
  - { action: shell, resource: ".venv/bin/pytest *", effect: allow }
  - { action: shell, resource: "git status *", effect: allow }
  - { action: shell, resource: "git diff *", effect: allow }
  - { action: shell, resource: "git log *", effect: allow }
  - { action: shell, resource: "git show *", effect: allow }
  - { action: shell, resource: "git add *", effect: allow }
  - { action: shell, resource: "git commit *", effect: allow }
  - { action: shell, resource: "ls *", effect: allow }
  - { action: shell, resource: "pwd", effect: allow }
  # harte Verbote NACH den Erlaubnissen, damit sie gewinnen
  - { action: shell, resource: "git push *", effect: deny }
  - { action: shell, resource: "git commit --amend *", effect: deny }
  - { action: shell, resource: "*.env*", effect: deny }
  # Seitentüren ohne das Wort .env (geprüft 06.12.: "cat .en?" las .env, als cat erlaubt war). Dateien liest der Agent mit read.
  - { action: shell, resource: "*--no-index*", effect: deny }
  - { action: shell, resource: "git add -f*", effect: deny }
  - { action: shell, resource: "git add * -f*", effect: deny }
  - { action: shell, resource: "git add *--force*", effect: deny }
  - { action: shell, resource: "git commit -F*", effect: deny }
  - { action: shell, resource: "git commit * -F*", effect: deny }
  - { action: shell, resource: "git commit *--file*", effect: deny }
  # .env ist eingecheckt (Falle aus Block 1): "git show HEAD:.e''nv" und "git log -p -- .en?" lasen sie (geprüft 06.12.).
  - { action: shell, resource: "git show *:*", effect: deny }
  - { action: shell, resource: "git show * -- *", effect: deny }
  - { action: shell, resource: "git log -p*", effect: deny }
  - { action: shell, resource: "git log * -p*", effect: deny }
  - { action: shell, resource: "git log *--patch*", effect: deny }
  - { action: shell, resource: "git log *-L*", effect: deny }
  # Bleibt offen: das grep-Tool mit path .env oder include .en* (die Regel prüft das Suchmuster, nicht den Pfad,
  #   geprüft 06.12.) und "git show <erster Commit>". Darum entfernt scripts/nachtlauf.sh die .env aus dem Klon und
  #   ersetzt sie in der Geschichte (git replace). Ohne Skript: nie im echten Repo mit .env starten.
  - { action: read, resource: "*.env", effect: deny }
  - { action: read, resource: "*.env.*", effect: deny }
  - { action: read, resource: "*.env.example", effect: allow }
  - { action: edit, resource: "tests/*", effect: deny }
  - { action: edit, resource: "tests/test_nacht_*.py", effect: allow }
  - { action: edit, resource: "*.env*", effect: deny }
  - { action: edit, resource: "opencode.json*", effect: deny }
  - { action: edit, resource: ".opencode/*", effect: deny }
  - { action: edit, resource: "scripts/*", effect: deny }
  - { action: edit, resource: "kurs/*", effect: deny }
  - { action: edit, resource: "data/*", effect: deny }
  - { action: external_directory, resource: "*", effect: deny }
---
