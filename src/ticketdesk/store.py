"""Loads tickets from data/tickets.csv."""

import csv
from datetime import datetime
from pathlib import Path

from .models import Ticket
from .priority import priority

DEFAULT_CSV = Path(__file__).resolve().parents[2] / "data" / "tickets.csv"


def load(path: Path = DEFAULT_CSV) -> dict[str, Ticket]:
    tickets: dict[str, Ticket] = {}
    with open(path, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            t = Ticket(
                id=row["id"],
                created=datetime.fromisoformat(row["erstellt"]),
                title=row["titel"].strip(),
                text=row["text"],
                category=row["kategorie"].strip(),
                customer_name=row["kunde_name"],
                customer_email=row["kunde_email"],
                customer_iban=row["kunde_iban"],
                status=row["status"],
            )
            t.priority = priority(t.title, t.text)
            tickets[t.id] = t
    return tickets
