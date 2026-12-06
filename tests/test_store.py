from ticketdesk.store import load

KOPF = "id,erstellt,titel,text,kategorie,kunde_name,kunde_email,kunde_iban,status\n"


def test_load_strips_title_and_category(tmp_path):
    csv_file = tmp_path / "tickets.csv"
    csv_file.write_text(
        KOPF + 'T-9001,2026-12-01T09:00,"  VPN geht nicht ",Token abgelaufen., NET-VPN ,Test Person,test@hafenblick.example,,offen\n',
        encoding="utf-8",
    )
    t = load(csv_file)["T-9001"]
    assert t.title == "VPN geht nicht"
    assert t.category == "NET-VPN"
