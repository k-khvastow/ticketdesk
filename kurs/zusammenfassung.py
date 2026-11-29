#!/usr/bin/env python3
"""Summarize `opencode run --format json` NDJSON: tool calls, status, output, final text, errors."""
import json, sys

for line in open(sys.argv[1]):
    try:
        e = json.loads(line)
    except Exception:
        continue
    t, p = e.get("type"), e.get("part", {})
    if t == "tool_use":
        st = p.get("state", {})
        print(f"TOOL  {p.get('tool')}  status={st.get('status')}  input={json.dumps(st.get('input'))[:140]}")
        out = (st.get("output") or st.get("error") or "").replace("\n", " | ")
        print(f"      -> {out[:400]}")
    elif t == "text":
        print(f"TEXT  {p.get('text', '')[:300]}".replace("\n", " | "))
    elif t == "error":
        print(f"ERROR {json.dumps(e.get('error', e))[:300]}")
    elif t == "retry":
        print(f"RETRY {json.dumps(e)[:200]}")
