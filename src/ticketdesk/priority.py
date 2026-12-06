"""Priority rules, see docs/richtlinien/priorisierung.md."""

P1_WORDS = ("ausfall", "outage", "nicht erreichbar für alle")
P2_WORDS = ("many users", "viele nutzer", "alle kunden", "gestört")
P4_WORDS = ("frage", "wunsch", "question", "feature request")


def priority(title: str, text: str) -> str:
    """Return P1 to P4 for a new ticket."""
    t = title.lower()
    body = text.lower()

    if any(w in t or w in body for w in P1_WORDS):
        return "P1"
    if any(w in t or w in body for w in P2_WORDS):
        return "P2"
    if any(w in t for w in P4_WORDS):
        return "P4"
    return "P3"
