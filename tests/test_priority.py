from ticketdesk.priority import priority


def test_outage_in_title_is_p1():
    assert priority("Outage Kundenportal", "Seit 9 Uhr geht nichts.") == "P1"


def test_many_users_is_p2():
    assert priority("Login langsam", "Viele Nutzer melden lange Ladezeiten.") == "P2"


def test_question_is_p4():
    assert priority("Frage zur Rechnung", "Wo finde ich die Rechnung vom März?") == "P4"


def test_single_user_is_p3():
    assert priority("VPN geht nicht", "Mein Token ist abgelaufen.") == "P3"
