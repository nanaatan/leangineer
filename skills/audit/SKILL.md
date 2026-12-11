---
name: audit
description: >
  One-shot, read-only audit for claim drift, requirement-to-result coverage
  gaps, unverified claims, filler prose, and loop-control violations across the
  Lean model and project docs. Changes nothing.
license: MIT
---

# Leangineer Audit

Inspect the project's Lean model, generated docs, specs, tests, and reports without modifying any file. Every finding requires a concrete location and conflict or missing link — no vague warnings or style opinions.

## What to check

1. **Claim drift.** Find any fact (number, threshold, window, SLO, name, scope) stated two ways in two places. Run `lean <model>.lean` and `lean --run <model>.lean facts` if available to verify placeholder resolution, unused facts, duplicate `(subject, property)` pairs, and disallowed raw digits. Remember: guards catch declared models, not unlinked docs, code constants, or prose written in words ("once per hour" vs a rate-limit fact) — compare claim pairs on the same subject manually too.
2. **Traceability & slices.** Verify shared up-front scopes (`Data Model`, `API`, `Security`, `SRE`) are marked shared, every requirement links to design, slice, test, and result, and every `must` requirement has a verified `PASS` result.
3. **Unverified claims.** Flag facts presented as verified without a cited source, measurement script, or test run.
4. **Filler & orphan sections.** Flag sections or components that trace to no requirement or decision.
5. **Loop control.** Check that only blocking design gaps triggered amendments, amendments are `<= 2` per release, and open blocking gaps strictly decreased each round.

## Output format

Start with `Scope audited:` (files read and whether `lean` was run).

Group findings into **Must fix** (broken `must` coverage, claim drift on requirements/SLOs, loop-limit breach), **Should fix** (unverified claims, orphan design items, missing non-`must` links), and **Nice to have** (redundant prose). Skip empty groups.

For each numbered finding:
- **Location:** file and line/symbol
- **Conflict or gap:** exact values or missing link
- **Fix:** smallest change in the Lean source or test suite (and `#guard` to add)

End with:
- `Verdict:` healthy, or what to fix first.
- `Not checked:` files, commands, or tests you could not inspect or run.

One-shot report: change no files.
