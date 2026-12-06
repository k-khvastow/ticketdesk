from fastapi.testclient import TestClient

from ticketdesk.api import app

client = TestClient(app)


def test_health():
    assert client.get("/health").json() == {"status": "ok"}


def test_ticket_has_no_personal_data():
    body = client.get("/tickets/T-1001").json()
    assert body["id"] == "T-1001"
    assert "customer_email" not in body
    assert "customer_iban" not in body


def test_unknown_ticket_404():
    assert client.get("/tickets/T-0000").status_code == 404


def test_ticket_id_case_insensitive():
    r = client.get("/tickets/t-1001")
    assert r.status_code == 200
    assert r.json()["id"] == "T-1001"
    assert client.get("/tickets/T-0000").status_code == 404


def test_stats_per_priority():
    body = client.get("/stats").json()
    assert set(body) == {"P1", "P2", "P3", "P4", "gesamt"}
    assert body["P1"] + body["P2"] + body["P3"] + body["P4"] == body["gesamt"]
    assert body["gesamt"] == 40


def test_filter_by_category():
    body = client.get("/tickets", params={"category": "NET-VPN"}).json()
    assert len(body) == 5
    assert all(t["category"] == "NET-VPN" for t in body)
    assert len(client.get("/tickets").json()) == 40


def test_version():
    import ticketdesk

    r = client.get("/version")
    assert r.status_code == 200
    assert r.json() == {"version": ticketdesk.__version__}
    assert client.get("/health").json() == {"status": "ok"}
