#!/usr/bin/env python3
"""Prüft die Hash-Kette im Audit-Log: "prev" jeder Zeile muss sha256 der Zeile davor sein."""
import hashlib, json, sys

path = sys.argv[1] if len(sys.argv) > 1 else ".opencode/audit/tool-calls.jsonl"
lines = [l for l in open(path, encoding="utf8").read().split("\n") if l]
ok = True
for i in range(1, len(lines)):
    want = hashlib.sha256(lines[i - 1].encode()).hexdigest()
    got = json.loads(lines[i]).get("prev")
    if got != want:
        ok = False
        print(f"GEBROCHEN in Zeile {i + 1}: prev={str(got)[:12]}... erwartet {want[:12]}...")
print(f"{len(lines)} Zeilen, Kette {'OK' if ok else 'GEBROCHEN'}")
sys.exit(0 if ok else 1)
