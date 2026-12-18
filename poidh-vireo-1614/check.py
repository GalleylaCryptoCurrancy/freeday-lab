#!/usr/bin/env python3
"""Pass/fail check for the bounty-board reconciliation sample.

Verifies expected-output.json against sample-input.json:
  1. no duplicate tasks (same normalized title key twice)
  2. no expired or non-open tasks kept (deadline null is allowed,
     but only when flagged "no_deadline")
  3. every reward normalized: uppercase currency in {ETH, USD},
     amount a canonical decimal string (USD = 2 decimals,
     ETH = plain decimal, never raw wei, never "$25.00")
  4. bookkeeping adds up: kept + dropped == input records,
     and every kept source id exists in the input

Usage: python3 check.py [sample-input.json] [expected-output.json]
Exit code 0 = PASS, 1 = FAIL.
"""
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

here = Path(__file__).parent
inp_path = Path(sys.argv[1]) if len(sys.argv) > 1 else here / "sample-input.json"
out_path = Path(sys.argv[2]) if len(sys.argv) > 2 else here / "expected-output.json"

inp = json.loads(inp_path.read_text())
out = json.loads(out_path.read_text())
as_of = datetime.fromisoformat(out["as_of"].replace("Z", "+00:00"))
kept = out["new_and_eligible"]

failures = []

# 1. No duplicates
keys = [t["key"] for t in kept]
if len(keys) != len(set(keys)):
    failures.append(f"duplicate keys in output: {keys}")

# 2 + 3. Deadline/status and reward normalization, per task
for t in kept:
    if t["status"] != "open":
        failures.append(f"{t['key']}: status is {t['status']!r}, not 'open'")
    if t["deadline"] is None:
        if "no_deadline" not in t.get("flags", []):
            failures.append(f"{t['key']}: null deadline without 'no_deadline' flag")
    else:
        dl = datetime.fromisoformat(t["deadline"].replace("Z", "+00:00"))
        if dl <= as_of:
            failures.append(f"{t['key']}: deadline {t['deadline']} is not after as_of {out['as_of']}")
    amt, cur = t["reward"]["amount"], t["reward"]["currency"]
    if cur not in ("ETH", "USD"):
        failures.append(f"{t['key']}: currency {cur!r} not normalized to ETH/USD")
    if not isinstance(amt, str) or not re.fullmatch(r"\d+(\.\d+)?", amt):
        failures.append(f"{t['key']}: amount {amt!r} is not a plain decimal string")
    else:
        if cur == "USD" and not re.fullmatch(r"\d+\.\d{2}", amt):
            failures.append(f"{t['key']}: USD amount {amt!r} does not have exactly 2 decimals")
        if cur.upper() == "ETH" and float(amt) >= 1000:
            failures.append(f"{t['key']}: ETH amount {amt!r} looks like unconverted wei")

# 4. Bookkeeping: counts add up, sources exist
input_ids = set()
for source, records in inp["sources"].items():
    for r in records:
        rid = r.get("id", r.get("external_id", r.get("taskId")))
        input_ids.add(f"{source}:{rid}")
for t in kept:
    for s in t["sources"]:
        if s not in input_ids:
            failures.append(f"{t['key']}: source {s!r} not present in input")
summary = out["summary"]
if summary["kept"] != len(kept):
    failures.append(f"summary.kept={summary['kept']} but list has {len(kept)}")
total_dropped = sum(summary["dropped"].values())
if summary["kept"] + total_dropped != summary["input_records"]:
    failures.append(
        f"kept {summary['kept']} + dropped {total_dropped} != input {summary['input_records']}")
if summary["input_records"] != len(input_ids):
    failures.append(
        f"summary.input_records={summary['input_records']} but input has {len(input_ids)} records")

if failures:
    print("FAIL")
    for f in failures:
        print(" -", f)
    sys.exit(1)
print(f"PASS: {len(kept)} kept, no duplicates, no expired/non-open tasks, "
      f"all rewards normalized, counts add up ({summary['input_records']} in = "
      f"{summary['kept']} kept + {total_dropped} dropped)")
