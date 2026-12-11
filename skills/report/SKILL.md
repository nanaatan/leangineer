---
name: report
description: >
  Produce a verified slice report or release report from the Lean system model
  and real test runs. Use when closing a slice loop or wrapping up a release
  for human acceptance.
license: MIT
---

# Results Report

Generate slice reports and release reports from the Lean model after updating `Results` and `Slices` with real, measured outputs. Never invent numbers or hide skipped checks.

## Slice report vs release report

- **Slice report (end of a slice loop):** concise summary of one thin end-to-end feature (`design -> build -> test -> slice report`), its measured test outputs, any gaps found by class, and updated slice status in the Lean model. End the session once the slice report is saved in the repo so the next slice starts clean.
- **Release report (end of the release loop):** complete acceptance report covering all slices, all requirements, total actuals vs approved time/cost box, deferred items, and rollback steps.

## Required sections (release report)

1. **Abstract & verdict (~10 lines).** Plain-language summary of what shipped, whether every `must` requirement passed, actual time/cost vs the approved box, and the decision needed.
2. **Slices & requirements traceability.** Table tracing every slice and requirement -> design -> test -> measured result (`PASS`, `FAIL`, or `NOT RUN`) with command and run evidence.
   - **Done** means every `must` requirement is `PASS` and its slice is `DONE`.
   - Every `FAIL` or `NOT RUN` item states why and who owns next steps.
3. **Deferred & non-`must` items.** List every deferred slice, `should` / `nice` requirement, and `nice-to-have` gap moved to the backlog so nothing disappears silently.
4. **Loop-control summary.** List gaps found by class (`bug`, `design gap`, `goal change`, `nice-to-have`), amendments used out of 2, and remaining open blocking gaps.
5. **Deviations, risks, and rollback.** Note any approved deviations from the proposal, known limits, and exact rollback steps.
6. **Short retrospective.** Estimates vs actuals, unused artifacts to drop next time, and any new `#guard` added from review feedback.

## Gate

- Run `lean <model>.lean` before presenting; confirm exit 0.
- End with: `Awaiting APPROVE / CHANGE / REJECT.`
- Acceptance of this report does **not** authorize push, release, deploy, or publish; ask separately before executing those actions.
