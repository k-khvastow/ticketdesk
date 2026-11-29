#!/usr/bin/env python3
"""Pretty-print what the (fake) model received: lab.sh show [--full|--tools|--msgs] [N]."""
import json, sys

log, mode, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
reqs = []
for line in open(log):
    try:
        r = json.loads(line)
    except Exception:
        continue
    body = r.get("body", {})
    msgs = body.get("messages")
    if not msgs:
        continue
    first = msgs[0].get("content")
    first = first if isinstance(first, str) else json.dumps(first)
    if first.startswith("You name conversations"):
        continue  # title agent, not the real turn
    body['_auth'] = r.get('auth', '')
    reqs.append(body)
if len(reqs) < n:
    sys.exit(f"erst {len(reqs)} Modell-Requests im Log")
b = reqs[-n]


def text(c):
    if isinstance(c, str):
        return c
    if isinstance(c, list):
        return "\n".join(p.get("text", json.dumps(p)) if isinstance(p, dict) else str(p) for p in c)
    return json.dumps(c)


msgs = b["messages"]
system = [m for m in msgs if m["role"] == "system"]
tools = [t["function"]["name"] for t in b.get("tools", [])]
print(f"== Request {len(reqs) - n + 1} von {len(reqs)} | Modell: {b.get('model')} | Nachrichten: {len(msgs)} | Tools: {len(tools)} | Schlüssel-Header: {b.get('_auth') or '(keiner)'}")
if mode in ("summary", "full"):
    for i, s in enumerate(system, 1):
        t = text(s["content"])
        print(f"\n--- Systemprompt Teil {i} ({len(t)} Zeichen) ---")
        print(t if mode == "full" else (t[:1200] + ("\n[... gekürzt, ganz mit --full ...]" if len(t) > 1200 else "")))
    print("\n--- tools ---\n" + ", ".join(tools))
if mode == "tools":
    for t in b.get("tools", []):
        f = t["function"]
        print(f"\n### {f['name']}\n{f.get('description', '')[:600]}\nparams: {', '.join(f.get('parameters', {}).get('properties', {}).keys())}")
if mode in ("summary", "msgs", "full"):
    print("\n--- Gespräch (ohne Systemprompt) ---")
    for m in msgs:
        if m["role"] == "system":
            continue
        t = text(m.get("content"))
        if m.get("tool_calls"):
            t += " TOOL_CALLS: " + json.dumps([c["function"] for c in m["tool_calls"]])
        lim = None if mode == "msgs" else 600
        print(f"[{m['role']}] {t[:lim] if lim else t}")
