---
name: proposal
description: >
  Draft or amend a Lean-backed release proposal before implementation. Use when
  starting a new feature, change, specification, or design amendment, or when
  framing requirements, shared up-front foundations, slice plan, and approval gates.
license: MIT
---

# Proposal

Write proposals in the project's Lean model first, then generate the readable document. No production code is written until the proposal is approved.

## Structure

1. **Plain-language abstract** before any table of contents so a newcomer can decide from the first screen (~10 lines: what, why, decision needed, time/cost box, top risks).
2. **Problem framing.** State what is weak now, then list numbered **questions** ending in `?` (measured outcomes first, blockers next). Do not restate spec duties or use bare topic titles as problem questions.
3. **Real data and baseline.** Show actual measurements (counts, latencies, schemas, nulls, error rates) computed from the project or sample inputs — never guessed.
4. **Viable options only.** Compare alternatives that could each plausibly win, backed by evidence. Drop straw-man options.
5. **Design up front only what slices share.** At proposal time, lock down shared foundations — **data model, contracts (API/interfaces), security, and SLOs** — plus requirements, risks, and the time/cost box. Leave slice-local details to each slice's own `design -> build -> test -> slice report` loop.
6. **Traceable design & slice plan.** Every component names the requirement or decision it satisfies, and slices partition delivery into thin end-to-end features. Delete any paragraph that cannot answer "which requirement or component needs this?".
7. **Whole-system scopes.** Account for all 16 scopes (mark unused scopes explicitly out-of-scope rather than silently omitting them):
   - Requirements, UI/UX design guideline, Data model, API contracts, Architecture & decisions, Security, Privacy/legal, Accessibility, SRE (SLI/SLO), Tests, Deployment/operations, Risks, Cost, Approvals, Results, Change history.
8. **Time/cost box and gate.** Set explicit engineering time and operating-cost bounds using `{fact_key}` placeholders, list at most 5 open questions ordered by impact, and end with: `Awaiting APPROVE / CHANGE / REJECT.` End the session while waiting for approval; the repo holds the state.

## Amendments during a slice

- Only reopen the proposal for a **design gap** blocking a `must` requirement or an SLO.
- Amend **only** the affected scope and increment the amendment round in the Lean model.
- Check the loop limit (`<= 2` amendments per release, strictly fewer open blocking gaps) before asking for re-approval.
