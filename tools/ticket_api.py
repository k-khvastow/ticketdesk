#!/usr/bin/env python3
"""Ticket-API-Attrappe der Hafenblick (fiktiv), nur Python-Standardbibliothek.

  python3 tools/ticket_api.py [--port 47961] [--limit 60] [--fenster 60]

  GET /health                    -> {"status": "ok"}
  GET /tickets?status=offen      -> Liste (ohne Personendaten)
  GET /tickets/T-1001            -> ein Ticket MIT Personendaten (Name, Mail, IBAN), wie echte Ticket-APIs
  GET /tickets/T-1001?haengen=1  -> antwortet nie (Timeout-Übung)
  GET /tickets/T-1001?fehler=500 -> HTTP 500 (Fehlerpfad-Übung)

Braucht den Header "Authorization: Bearer <TICKET_API_TOKEN aus .env>".
Drosselung: mehr als --limit Anfragen pro --fenster Sekunden -> 429 mit Retry-After (Doku: 60 pro Minute).
"""
import argparse
import csv
import json
import os
import threading
import time
from collections import deque
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

ROOT = Path(__file__).resolve().parents[1]


def env_token() -> str:
    tok = os.environ.get("TICKET_API_TOKEN")
    if tok:
        return tok
    envf = ROOT / ".env"
    if envf.exists():
        for line in envf.read_text().splitlines():
            if line.startswith("TICKET_API_TOKEN="):
                return line.split("=", 1)[1].strip()
    return ""


def load():
    with open(ROOT / "data" / "tickets.csv", newline="", encoding="utf-8") as f:
        return {r["id"]: r for r in csv.DictReader(f)}


PUBLIC = ("id", "erstellt", "titel", "kategorie", "status")


class Api(BaseHTTPRequestHandler):
    tickets: dict = {}
    token = ""
    limit = 60
    window = 60.0
    hits: deque = deque()
    lock = threading.Lock()

    def log_message(self, fmt, *args):
        print(f"[ticket-api] {self.command} {self.path} -> {args[1] if len(args) > 1 else ''}", flush=True)

    def send(self, code, obj, headers=None):
        body = json.dumps(obj, ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header("content-type", "application/json; charset=utf-8")
        for k, v in (headers or {}).items():
            self.send_header(k, v)
        self.send_header("content-length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def throttled(self) -> int:
        now = time.monotonic()
        with self.lock:
            while self.hits and now - self.hits[0] > self.window:
                self.hits.popleft()
            if len(self.hits) >= self.limit:
                return max(1, int(self.window - (now - self.hits[0])) + 1)
            self.hits.append(now)
        return 0

    def do_GET(self):
        url = urlparse(self.path)
        q = parse_qs(url.query)
        if url.path == "/health":
            return self.send(200, {"status": "ok"})
        if self.headers.get("authorization", "") != f"Bearer {self.token}":
            return self.send(401, {"error": "Token fehlt oder falsch"})
        wait = self.throttled()
        if wait:
            return self.send(429, {"error": "Rate limit: 60 Anfragen pro Minute"}, {"retry-after": str(wait)})
        if "haengen" in q:
            time.sleep(3600)
            return
        if q.get("fehler") == ["500"]:
            return self.send(500, {"error": "interner Fehler (simuliert)"})
        if url.path == "/tickets":
            st = q.get("status", [None])[0]
            return self.send(200, [{k: t[k] for k in PUBLIC} for t in self.tickets.values() if st in (None, t["status"])])
        if url.path.startswith("/tickets/"):
            t = self.tickets.get(url.path.rsplit("/", 1)[1])
            return self.send(200, t) if t else self.send(404, {"error": "Ticket nicht gefunden"})
        self.send(404, {"error": "unbekannter Pfad"})


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=int(os.environ.get("TICKET_API_PORT", 47961)))
    ap.add_argument("--limit", type=int, default=60)
    ap.add_argument("--fenster", type=float, default=60.0)
    a = ap.parse_args()
    Api.tickets, Api.token, Api.limit, Api.window = load(), env_token(), a.limit, a.fenster
    if not Api.token:
        raise SystemExit("TICKET_API_TOKEN fehlt (.env)")
    print(f"Ticket-API auf http://127.0.0.1:{a.port} ({len(Api.tickets)} Tickets, Limit {a.limit}/{a.fenster:.0f}s)", flush=True)
    ThreadingHTTPServer(("127.0.0.1", a.port), Api).serve_forever()


if __name__ == "__main__":
    main()
