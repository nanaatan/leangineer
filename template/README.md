# System Model Template (Lean 4)

`Model.lean` is a working, zero-dependency Lean 4 model for an invented example (**LockerPing**, a parcel-locker pickup notification service). Copy it into your repository as a starting point for a whole-system specification covering all 16 scopes and both loops.

## Two loops modeled in `Model.lean`

- **Release loop:** `proposal (approved) -> slices -> release report (accepted)`. Shared up-front foundations (`Data Model`, `API`, `Security`, `SRE`, plus cross-cutting architecture, operations, risks, and cost) are marked `.shared`; release gates live in `Approvals`.
- **Slice loop:** one thin end-to-end feature (`design -> build -> test -> slice report`) tracked in `Slices.all`, with slice-local design items marked `.slice "<sliceId>"` and gaps/amendments bound to `LoopControl`.
- **Sessions:** a session is not a loop — keep it while cache is warm and context small, end it at an approval wait, slice end, or bloated context. This Lean model, the code, and recorded test results hold state in the repository across sessions.

## What it checks

Running `lean template/Model.lean` evaluates every `#guard` in `namespace Checks`. The build fails if any rule breaks:

1. **Canonical facts & placeholder drift checks**
   - `uniqueFactKeys` and `uniqueFactSubjectProperty` fail if two facts share a `key` or share the same `(subject, property)` pair.
   - `allPlaceholdersValid` parses every `{fact_key}` placeholder in raw prose and fails on malformed braces or any unknown key.
   - `noUnusedFacts` fails if a declared fact in `Facts.all` is never referenced by a `{fact_key}` placeholder.
   - `noRawDigitsInProse` fails if any digit is typed by hand in raw prose outside a small explicit allowlist (`Prose.allowedLiteralTokens`: `p95`, `p99`, `v1`, `SHA-256`; plus ID tokens like `REQ-01`, `DES-UI-01`, `ADR-01`, `TST-01`, `SLC-01`, `GAP-01`).
2. **Two-loop structure**
   - `sharedScopesDesignedUpFront` enforces that shared scopes (`Data Model`, `API`, `Security`, `SRE`) are designed up front (`.shared`).
   - `uniqueSliceIds`, `designSliceRefsValid`, `sliceRefsValid`, `everyMustReqInDoneSlice`, and `doneSlicesHavePassingTests` verify slice references and completion.
3. **Requirement coverage**
   - `everyReqHasDesign`, `everyReqHasTest`, `everyTestHasResult`, and `everyMustReqPasses` fail if a requirement lacks a design item, a test case, a result entry, or if any `must` requirement does not pass.
4. **Loop control**
   - `amendmentsWithinLimit`, `onlyBlockingDesignGapsAmend`, `strictlyDecreasing`, and `gapAndAmendmentSlicesValid` enforce at most 2 amendments per release, allow only blocking design gaps to reopen the proposal, and require open blocking gaps to decrease each round.

Lean checks links, placeholders, and internal consistency, not runtime behaviour. Measured results in `Results.all` must come from real tests.

## Commands

```bash
# Type-check and evaluate all #guard assertions (exit 0 = pass, non-zero = fail)
lean template/Model.lean

# Print every canonical fact and every prose location where it is used
lean --run template/Model.lean facts

# Generate a Markdown specification & release report with placeholders substituted
lean --run template/Model.lean > SYSTEM.md
```

## Scaling to multiple files

`Model.lean` groups the 16 scopes and two-loop scaffolding into namespaces (`Facts`, `Requirements`, `UIUX`, `DataModel`, `API`, `Architecture`, `Security`, `PrivacyLegal`, `Accessibility`, `SRE`, `Tests`, `Operations`, `Risks`, `Cost`, `Slices`, `Approvals`, `Results`, `ChangeHistory`, `LoopControl`, `Prose`, `Checks`, and `Render`). When a project grows, move each namespace into its own `.lean` file under a `Model/` directory and wire them with a `lakefile.toml`.
