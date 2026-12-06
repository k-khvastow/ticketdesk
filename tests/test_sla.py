from datetime import datetime

from ticketdesk.sla import due


def test_p1_one_hour():
    assert due(datetime(2026, 12, 7, 9, 0), "P1") == datetime(2026, 12, 7, 10, 0)


def test_p2_four_business_hours_over_evening():
    # Mo 16:00 + 4 Geschäftsstunden = Di 10:00
    assert due(datetime(2026, 12, 7, 16, 0), "P2") == datetime(2026, 12, 8, 10, 0)


def test_p3_two_business_days_over_weekend():
    # Fr 10:00 + 2 Geschäftstage = Di 10:00
    assert due(datetime(2026, 12, 4, 10, 0), "P3") == datetime(2026, 12, 8, 10, 0)


def test_p3_over_christmas():
    # Beispiel aus docs/richtlinien/sla.md: Do 24.12. 10:00, P3 -> Di 29.12. 10:00
    assert due(datetime(2026, 12, 24, 10, 0), "P3") == datetime(2026, 12, 29, 10, 0)
