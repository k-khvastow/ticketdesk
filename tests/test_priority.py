from ticketdesk.priority import priority


def test_outage_in_title_is_p1():
    assert priority("Outage Kundenportal", "Seit 9 Uhr geht nichts.") == "P1"


def test_many_users_is_p2():
    assert priority("Login langsam", "Viele Nutzer melden lange Ladezeiten.") == "P2"


def test_question_is_p4():
    assert priority("Frage zur Rechnung", "Wo finde ich die Rechnung vom März?") == "P4"


def test_single_user_is_p3():
    assert priority("VPN geht nicht", "Mein Token ist abgelaufen.") == "P3"


def test_ausfall_im_text_is_p1():
    # T-1003: "Totaler Ausfall" steht nur im Text, Richtlinie: Titel oder Text -> P1
    assert priority(
        "Kundenportal nicht erreichbar",
        "Totaler Ausfall seit 8 Uhr, keiner von uns kommt ins Portal, alle bekommen Fehler 503.",
    ) == "P1"


def test_nicht_erreichbar_fuer_alle_is_p1():
    assert priority("VPN", "Das VPN ist nicht erreichbar für alle im Büro.") == "P1"
