---
name: lean
description: >
  Lean-first specification rules: single source of truth in Lean 4, facts
  declared once and referenced via {fact_key} placeholders, #guard checks for
  coverage and claim drift, facts usage listing, generated docs, and turning
  every reviewer correction into a permanent guard.
license: MIT
---

# Lean-First Modeling

The Lean model is the single source of truth for system definitions. Documents and diagrams are generated from it.

## Workflow

1. **Edit Lean first.** Never edit generated Markdown, diagrams, or rendered files by hand. Start from `template/Model.lean` if the repository has no model yet.
2. **Declare every fact once and reference it with `{fact_key}`.** Put shared numbers, thresholds, retention windows, SLOs, and budgets in `Facts.all` (each with a unique `key` and unique `(subject, property)` pair). Write raw prose with `{fact_key}` placeholders substituted at render time — never type raw numbers into prose by hand.
3. **Check links and drift with `#guard`.** Require the build to fail when:
   - two facts declare the same `key` or the same `(subject, property)` pair,
   - a `{fact_key}` placeholder references an unknown key or has malformed braces,
   - any declared fact is unused in prose,
   - any digit is typed by hand in raw prose outside a small explicit allowlist (such as IDs like `REQ-01` and technical names like `p95`, `v1`, `SHA-256`),
   - a shared up-front scope (`Data Model`, `API`, `Security`, `SRE`) is not marked shared, or a slice/design reference is broken,
   - any requirement lacks a linked design item or test case, any test lacks a result, or any `must` requirement (or `done` slice) does not pass,
   - amendment count exceeds 2 per release, a non-blocking gap reopens the proposal, or open blocking gaps fail to decrease.
4. **Verify, inspect facts, and render.** Run `lean <model>.lean` first; only after exit 0:
   - run `lean --run <model>.lean facts` to inspect every fact and where it is used,
   - run `lean --run <model>.lean` to regenerate the rendered document and read the output before showing it.
5. **Turn every rejection into a check.** When a reviewer rejects or corrects something, fix the model **and** add a `#guard` (or a skill rule if it cannot be formalized) in the same turn so the mistake cannot repeat.

## What Lean does not check

Lean verifies structure, links, placeholder resolution, and internal consistency — not runtime behaviour or writing quality.
- Test results in the model must come from executing real tests.
- Re-read generated prose yourself: remove generic filler that could fit any project, and verify every factual claim against its source.
