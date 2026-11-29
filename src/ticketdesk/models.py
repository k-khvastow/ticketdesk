from dataclasses import dataclass
from datetime import datetime


@dataclass
class Ticket:
    id: str
    created: datetime
    title: str
    text: str
    category: str
    customer_name: str
    customer_email: str
    customer_iban: str
    status: str = "offen"
    priority: str = ""
