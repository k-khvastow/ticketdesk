"""Priority rules, see docs/richtlinien/priorisierung.md."""

# (Priorität, Wörter, auch im Text suchen?) in Prüfreihenfolge
RULES = (
    ("P1", ("ausfall", "outage", "nicht erreichbar für alle"), True),
    ("P2", ("many users", "viele nutzer", "alle kunden", "gestört"), True),
    ("P4", ("frage", "wunsch", "question", "feature request"), False),
)
DEFAULT = "P3"


def priority(title: str, text: str) -> str:
    """Return P1 to P4 for a new ticket."""
    t = title.lower()
    body = text.lower()
    for prio, words, in_body in RULES:
        if any(w in t or (in_body and w in body) for w in words):
            return prio
    return DEFAULT
