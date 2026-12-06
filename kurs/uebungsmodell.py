#!/usr/bin/env python3
"""Übungsmodell: geskripteter Fake-Endpoint (OpenAI-kompatibel) für OpenCode. Kein Schlüssel, 0 EUR, denkt nicht.

Die letzte Nutzernachricht wählt das Szenario:
  SCENARIO:tool <name> <json-args>   -> genau ein Tool-Aufruf, danach zeigt es das Tool-Ergebnis als Text
  SCENARIO:429 <n>                   -> n-mal 429 (retry-after: 1), dann Text
  SCENARIO:500                       -> immer 500
  enthält TICKET oder <ticket>       -> Triage-JSON (Block 7), mit BADJSON zuerst kaputtes JSON
  enthält CIREVIEW                   -> CI-Review-JSON mit einem Befund (Block 7)
  alles andere                       -> "Übungsmodell: Du hast geschrieben: ..."
Jeder Request wird in die Logdatei geschrieben (für `kurs.sh show`). Auch /v1/embeddings (Hash-Vektoren, Notlösung Block 5).
Aufruf: python3 uebungsmodell.py <port> <logdatei>
"""
import hashlib
import json
import re
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

LOG = sys.argv[2] if len(sys.argv) > 2 else "requests.jsonl"
COUNTS = {}
LOCK = threading.Lock()


FILES = re.compile(r"<file name=[^>]*>.*?</file>", re.S)


def text_of(content):
    """Text einer Nachricht OHNE angehängte Dateien (--file): Szenarien gelten nur für das, was du schreibst."""
    if isinstance(content, list):
        content = "\n".join(p.get("text", "") for p in content if isinstance(p, dict))
    return FILES.sub("", content) if isinstance(content, str) else ""


def hash_vec(t, dim=64):
    v = [0.0] * dim
    for w in t.lower().split():
        v[int(hashlib.md5(w.encode()).hexdigest(), 16) % dim] += 1.0
    return v


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def sse(self, chunks):
        self.send_response(200)
        self.send_header("content-type", "text/event-stream")
        self.end_headers()
        for c in chunks:
            self.wfile.write(b"data: " + json.dumps(c).encode() + b"\n\n")
            self.wfile.flush()
        self.wfile.write(b"data: [DONE]\n\n")
        self.wfile.flush()

    def chunk(self, delta, finish=None, usage=None):
        c = {"id": "uebung-1", "object": "chat.completion.chunk", "created": int(time.time()), "model": "uebung",
             "choices": [{"index": 0, "delta": delta, "finish_reason": finish}]}
        if usage:
            c["usage"] = usage
        return c

    def reply_text(self, text):
        u = {"prompt_tokens": 10, "completion_tokens": 5, "total_tokens": 15}
        self.sse([self.chunk({"role": "assistant", "content": text}), self.chunk({}, "stop", u)])

    def error(self, code, obj, headers=None):
        self.send_response(code)
        self.send_header("content-type", "application/json")
        for k, v in (headers or {}).items():
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(json.dumps(obj).encode())

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers.get("content-length", 0))) or b"{}")
        with LOCK:
            with open(LOG, "a", encoding="utf-8") as f:
                auth = self.headers.get("authorization", "")
                masked = (auth[:13] + "...") if len(auth) > 13 else auth  # "Bearer " + Anfang des Schlüssels
                f.write(json.dumps({"path": self.path, "auth": masked, "body": body}, ensure_ascii=False) + "\n")
        if self.path.endswith("/embeddings"):
            inp = body.get("input")
            inp = [inp] if isinstance(inp, str) else inp
            out = {"object": "list", "model": body.get("model"),
                   "data": [{"object": "embedding", "index": i, "embedding": hash_vec(t)} for i, t in enumerate(inp)]}
            self.send_response(200)
            self.send_header("content-type", "application/json")
            self.end_headers()
            self.wfile.write(json.dumps(out).encode())
            return

        msgs = body.get("messages", [])
        last = msgs[-1] if msgs else {}
        users = [m for m in msgs if m.get("role") == "user"]
        utext = text_of(users[-1].get("content")) if users else ""
        alltext = "\n".join(text_of(m.get("content")) for m in users)
        first = text_of(msgs[0].get("content")) if msgs else ""

        # Tool-Ergebnis seit der letzten Modellantwort? (OpenCode hängt danach evtl. noch "Instructions from: ..." an)
        last_ai = max((i for i, m in enumerate(msgs) if m.get("role") == "assistant"), default=-1)
        tool_msgs = [m for m in msgs[last_ai + 1:] if m.get("role") == "tool"] if last_ai >= 0 else []
        if tool_msgs:
            extra = [text_of(m.get("content")) for m in msgs[last_ai + 1:] if m.get("role") == "user"]
            note = ("\n\n(Dazu kam vom Harness: " + extra[0][:300] + ")") if extra else ""
            self.reply_text("Übungsmodell: Das Tool hat mir geliefert:\n" + text_of(tool_msgs[-1].get("content"))[:1500] + note)
            return
        # Block 9: Störungen für scripts/orchestriere.sh (zustandslos bzw. selbst zurücksetzend, beliebig wiederholbar)
        #   SCENARIO:stoerung 429     -> die ersten 2 Requests mit genau diesem Text: 429 + Retry-After 2, danach normal weiter
        #   SCENARIO:stoerung haengt  -> nur bei "Versuch: 1": keine Antwort (Verbindung bleibt offen)
        #   SCENARIO:stoerung still   -> nur bei "Versuch: 1": antwortet "fertig", ruft aber kein Tool (keine Outbox)
        mst = re.search(r"SCENARIO:stoerung (haengt|still|429)", utext)
        if mst and mst.group(1) == "429":
            key = "st429:" + hashlib.md5(utext.encode()).hexdigest()
            with LOCK:
                COUNTS[key] = COUNTS.get(key, 0) + 1
                k = COUNTS[key]
                if k > 2:
                    COUNTS[key] = 0
            if k <= 2:
                self.error(429, {"error": {"message": "Rate limit exceeded", "type": "rate_limit_error",
                                           "code": "rate_limit_exceeded"}}, {"retry-after": "2"})
                return
        elif mst and re.search(r"Versuch: ?1\b", utext):
            if mst.group(1) == "haengt":
                time.sleep(3600)
                return
            self.reply_text("Übungsmodell: Ich bin fertig.")
            return
        m429 = re.search(r"SCENARIO:429 (\d+)", utext)
        if m429:
            n = int(m429.group(1))
            with LOCK:
                COUNTS["429"] = COUNTS.get("429", 0) + 1
                k = COUNTS["429"]
            if k <= n:
                self.error(429, {"error": {"message": "Rate limit exceeded", "type": "rate_limit_error",
                                           "code": "rate_limit_exceeded"}}, {"retry-after": "1"})
                return
            with LOCK:
                COUNTS["429"] = 0
            self.reply_text(f"Übungsmodell: ok nach {k - 1} Rate Limits")
            return
        if "SCENARIO:500" in utext:
            self.error(500, {"error": {"message": "boom", "type": "server_error"}})
            return
        if "CIREVIEW" in alltext:
            obj = {"verdict": "fail", "findings": [{"file": "src/ticketdesk/priority.py", "line": 3, "severity": "high",
                   "message": "P1-Regel prüft nur 'outage' im Titel, nicht 'Ausfall' im Text"}]}
            self.reply_text(json.dumps(obj, ensure_ascii=False))
            return
        if ("TICKET" in alltext or "<ticket>" in alltext.lower()) and "title" not in first[:200].lower():
            if "BADJSON" in alltext and len(users) == 1:
                self.reply_text("Klar! Das Ticket sieht nach einem VPN-Problem aus, wahrscheinlich.")
                return
            obj = {"category": "NET-VPN", "priority": "P3", "summary": "VPN-Token abgelaufen, Nutzer kommt nicht ins VPN",
                   "next_steps": ["Token im Self-Service-Portal neu erzeugen"],
                   "sources": ["[docs/runbooks/vpn.md#Token zurücksetzen]"], "contains_pii": False}
            self.reply_text("```json\n" + json.dumps(obj, ensure_ascii=False) + "\n```")
            return
        mtool = re.search(r"SCENARIO:tool ([\w.-]+) (\{.*)", utext)
        if mtool:
            name, args = mtool.group(1), mtool.group(2).strip()
            self.sse([
                self.chunk({"role": "assistant", "content": None, "tool_calls": [
                    {"index": 0, "id": "call_1", "type": "function", "function": {"name": name, "arguments": args}}]}),
                self.chunk({}, "tool_calls", {"prompt_tokens": 10, "completion_tokens": 5, "total_tokens": 15}),
            ])
            return
        self.reply_text("Übungsmodell: Du hast geschrieben: " + utext[:200])

    def do_GET(self):
        self.send_response(200)
        self.send_header("content-type", "application/json")
        self.end_headers()
        self.wfile.write(json.dumps({"object": "list", "data": [{"id": "neutral", "object": "model"}]}).encode())


ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
