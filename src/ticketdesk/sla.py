"""Reaction times, see docs/richtlinien/sla.md."""

from datetime import date, datetime, timedelta

OPEN_HOUR = 8
CLOSE_HOUR = 18

# Hamburger Feiertage 2026, siehe docs/richtlinien/sla.md
HOLIDAYS = {
    date(2026, 1, 1), date(2026, 4, 3), date(2026, 4, 6), date(2026, 5, 1), date(2026, 5, 14),
    date(2026, 5, 25), date(2026, 10, 3), date(2026, 10, 31), date(2026, 12, 25), date(2026, 12, 26),
}


def is_business_day(d: datetime) -> bool:
    return d.weekday() < 5 and d.date() not in HOLIDAYS


def add_business_days(start: datetime, days: int) -> datetime:
    current = start
    added = 0
    while added < days:
        current += timedelta(days=1)
        if is_business_day(current):
            added += 1
    return current


def add_business_hours(start: datetime, hours: int) -> datetime:
    current = start
    remaining = hours * 60
    while remaining > 0:
        current += timedelta(minutes=1)
        if is_business_day(current) and OPEN_HOUR <= current.hour < CLOSE_HOUR:
            remaining -= 1
    return current


def due(created: datetime, priority: str) -> datetime:
    """When the first reaction is due."""
    if priority == "P1":
        return created + timedelta(hours=1)
    if priority == "P2":
        return add_business_hours(created, 4)
    if priority == "P3":
        return add_business_days(created, 2)
    if priority == "P4":
        return add_business_days(created, 5)
    raise ValueError(f"unknown priority: {priority}")
