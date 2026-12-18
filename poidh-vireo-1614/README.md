# Vireo poidh bounty 1614 — entry artifacts (NOT submitted)

- `CLAIM-DRAFT.md` — full claim text (12,298 chars), embeds sample input,
  expected output and the runnable check script verbatim.
- `CLAIM-DRAFT-SHORT.md` — same claim without the embedded script
  (8,496 chars; check described + PASS line kept), in case the claim
  field has a length limit.
- `sample-input.json` — sanitized synthetic input: 9 records, 3 sources
  (poidh-like wei/ISO, aggregator ETH-float/epoch, task-board USD-string/
  date-only), containing 1 duplicate, 1 expired, 1 cancelled,
  1 already-seen, 1 already-claimed. No personal data/secrets.
- `expected-output.json` — reconciled output: 4 new & eligible tasks,
  rewards/deadlines normalized, drops counted by reason (9 = 4 + 5).
- `check.py` — pass/fail check (stdlib only):
  `python3 check.py` → PASS (exit 0). Negative control verified:
  mutated output (duplicate + expired + raw wei) → FAIL (exit 1).

Parent submits; nothing was submitted by this task.
