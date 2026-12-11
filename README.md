# Leangineer

A self-contained Claude Code plugin for gated software engineering backed by a single-source-of-truth Lean 4 system model. The model can stay on your machine only, live in the project repository, or have a documents repository of its own.

## Modes

- **local:** solo, in an ignored `.leangineer/` folder; nothing is committed.
- **in-repo:** collaborate in the project repository (`docs/model/`).
- **separate:** collaborate in a separate documents repository.

## Why Leangineer

Coding agents move fast, which makes specification drift, untested assumptions, and runaway rework loops expensive. Leangineer puts two lightweight guardrails in front of every session:

1. **Two gated loops with bounded loop control:**
   - **Release loop:** `proposal (approved) -> slices -> release report (accepted)` — design up front only what slices share (data model, contracts, security, SLOs).
   - **Slice loop (one thin end-to-end feature):** `design -> build -> test -> slice report` — gap limits apply inside every slice and across the release.
2. **One Lean 4 system model as source of truth:** declare facts once with a unique `key` and `(subject, property)`, write prose with `{fact_key}` placeholders substituted at render time, and fail the build on unknown keys, unused facts, duplicate `(subject, property)`, hand-typed digits in raw prose, missing coverage links, or failing `must` tests.

Lean checks links, placeholders, and internal consistency, not runtime behaviour. Measured results always come from real tests.

## Two loops & sessions

```mermaid
flowchart TD
  subgraph release[Release loop]
    P[Proposal: shared foundations] --> S[Slices] --> R[Release report]
  end
  subgraph slice[Slice loop]
    D[Design] --> B[Build] --> T[Test] --> SR[Slice report]
    T -->|bug| B
    T -->|blocking design gap, max 2 per release| D
  end
  S --> D
  SR --> S
  T -->|goal change| P
  T -->|nice to have| BL[Backlog]
```

- **Start light:** tiny, low-risk changes use a short 2-gate brief; escalate to a full release proposal only when crossing interfaces, touching many components, hard to reverse, security-sensitive, or not yet understood.
- **Design up front only what slices share:** data model, contracts, security, and SLOs (plus requirements, risks, slice plan, and time/cost box).
- **Sessions are not loops:** keep a session while its prompt cache is warm and context is small; end it at an approval wait, a slice end, or bloated context. The repository holds the state.
- **Done:** every `must` requirement passes its test and its slice is done; non-`must` and deferred items are listed explicitly in the release report.
- **Loop limit:** at most **2 amendments per release**, and open blocking gaps must strictly decrease each round. Otherwise the agent stops so the human chooses: cut scope, accept the gap, or restart.
- **Approval != authorization:** approving a proposal or report never authorizes push, deploy, publish, delete, migrate, or spending money.

## Automatic activation

Lifecycle hooks (`SessionStart`, `SubagentStart`, and `UserPromptSubmit`) load the entry rules from [`skills/leangineer/SKILL.md`](skills/leangineer/SKILL.md) automatically on every session and spawned subagent — no manual trigger needed.

Pause for the current session anytime with `/leangineer off` and resume with `/leangineer on`.

## Skills & commands

| Command | Skill | Purpose |
|---------|-------|---------|
| `/leangineer [on \| off \| default on \| default off]` | [`skills/leangineer/SKILL.md`](skills/leangineer/SKILL.md) | Entry rules, release/slice loops, sessions, loop control, and on/off toggle. |
| `/leangineer:proposal` | [`skills/proposal/SKILL.md`](skills/proposal/SKILL.md) | Draft or amend a Lean-backed release proposal (shared foundations + slice plan) and pause at the approval gate. |
| `/leangineer:lean` | [`skills/lean/SKILL.md`](skills/lean/SKILL.md) | Lean-first modeling rules: `{fact_key}` placeholders, `#guard` checks, `facts` usage, doc generation. |
| `/leangineer:report` | [`skills/report/SKILL.md`](skills/report/SKILL.md) | Generate a verified slice report or release report from real test outputs and the Lean model. |
| `/leangineer:audit` | [`skills/audit/SKILL.md`](skills/audit/SKILL.md) | Read-only audit for claim drift, broken coverage links, and loop limits. |
| `/leangineer:help` | [`skills/help/SKILL.md`](skills/help/SKILL.md) | One-shot quick reference card. |

## Lean 4 system model template

[`template/Model.lean`](template/Model.lean) ships a working, zero-dependency Lean 4 model using an invented example (**LockerPing**, a parcel-locker pickup notification service) covering all 16 whole-system scopes and both loops:

- Requirements, UI/UX design guideline, Data model, API contracts, Architecture & decisions, Security, Privacy/legal, Accessibility, SRE (SLI/SLO), Tests, Deployment/operations, Risks, Cost, Approvals, Results, Change history.

Verify all guards, inspect fact usage, and render the Markdown specification:

```bash
lean template/Model.lean
lean --run template/Model.lean facts
lean --run template/Model.lean
```

See [`template/README.md`](template/README.md) for details on the `#guard` checks and splitting modules as a project grows.

## Install

See **[INSTALL.md](INSTALL.md)** for Claude Code installation, team-shared `.claude/settings.json` setup, configuration options, and using [`AGENTS.md`](AGENTS.md) with other coding agents.

## Testing

```bash
# Run hook, manifest, and Lean template tests
node --test tests/*.test.js
```

## Repository layout

```text
.claude-plugin/     Claude Code plugin and marketplace manifests
.github/workflows/  CI workflow running Node hook tests and Lean template guards
commands/           Slash-command definitions (*.toml)
hooks/              SessionStart, SubagentStart, and UserPromptSubmit Node.js hooks
skills/             Six short, sharp SKILL.md modules
template/           Working generic Lean 4 model (Model.lean) and guide
tests/              Automated tests for hooks, manifests, and Lean template guards
AGENTS.md           Standalone always-on ruleset for other agents
INSTALL.md          Installation, team config, and settings guide
```

## License

[MIT](LICENSE)
