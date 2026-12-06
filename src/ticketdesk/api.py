"""HTTP API of ticketdesk. Start: uvicorn ticketdesk.api:app --app-dir src"""

from datetime import datetime

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

from . import __version__, sla, store
from .priority import priority

app = FastAPI(title="ticketdesk", version=__version__)
TICKETS = store.load()


class NewTicket(BaseModel):
    title: str
    text: str
    category: str


def public(t) -> dict:
    """Ticket without personal data (no e-mail, no IBAN)."""
    return {
        "id": t.id,
        "created": t.created.isoformat(),
        "title": t.title,
        "category": t.category,
        "status": t.status,
        "priority": t.priority,
        "due": sla.due(t.created, t.priority).isoformat(),
    }


@app.get("/health")
def health() -> dict:
    return {"status": "ok"}


@app.get("/version")
def version() -> dict:
    return {"version": __version__}


@app.get("/tickets")
def list_tickets(status: str | None = None, category: str | None = None) -> list[dict]:
    return [
        public(t)
        for t in TICKETS.values()
        if (status is None or t.status == status) and (category is None or t.category == category)
    ]


@app.get("/tickets/{ticket_id}")
def get_ticket(ticket_id: str) -> dict:
    t = TICKETS.get(ticket_id.upper())
    if t is None:
        raise HTTPException(status_code=404, detail="ticket not found")
    return public(t)


@app.get("/stats")
def stats() -> dict:
    """Number of tickets per priority."""
    counts = {p: 0 for p in ("P1", "P2", "P3", "P4")}
    for t in TICKETS.values():
        counts[t.priority] += 1
    counts["gesamt"] = len(TICKETS)
    return counts


@app.post("/tickets/triage")
def triage(new: NewTicket) -> dict:
    p = priority(new.title, new.text)
    return {"priority": p, "due": sla.due(datetime.now(), p).isoformat()}
