---
name: help
description: >
  Quick reference card for leangineer two-loop workflow, sessions, skills,
  commands, loop control, and on/off toggles. One-shot display; changes nothing.
license: MIT
---

# Leangineer Help

Display this reference card as a one-shot reply. Do not change mode, edit files, or persist state.

## Two loops & sessions

- **Release loop:** `proposal (approved) -> slices -> release report (accepted)`
  - Design up front only what slices share: data model, contracts, security, SLOs.
- **Slice loop (one thin end-to-end feature):** `design -> build -> test -> slice report`
  - Every `must` requirement must trace `requirement -> design -> slice -> test -> PASS`.
  - Gaps get one class: `bug` (fix in code), `design gap` (amend only that scope), `goal change` (new proposal), `nice-to-have` (backlog).
  - Only a gap blocking a `must` requirement or SLO reopens the proposal. Max **2 amendments per release**, and open blocking gaps must strictly decrease each round.
- **Sessions:** a session is not a loop — keep it while cache is warm and context small; end it at an approval wait, a slice end, or bloated context; the repo holds the state.

## Commands & skills

| Command | What it does |
|---------|--------------|
| `/leangineer [on \| off]` | Check status, turn on, or pause leangineer for the current session. |
| `/leangineer default [on \| off]` | Set whether new sessions start with leangineer enabled. |
| `/leangineer:proposal` | Draft or amend a Lean-backed release proposal and stop at the approval gate. |
| `/leangineer:lean` | Apply Lean-first rules: `{fact_key}` placeholders, `#guard` checks, `facts` usage, doc generation. |
| `/leangineer:report` | Produce a slice report or verified release report for human acceptance. |
| `/leangineer:audit` | Read-only check for claim drift, missing coverage links, and loop limits. |
| `/leangineer:help` | Show this reference card. |

## Toggle & settings

- Pause for this session: `/leangineer off` or say `stop leangineer`.
- Resume anytime: `/leangineer on` or `/leangineer`.
- Default for new sessions (highest priority first):
  1. `LEANGINEER_DEFAULT_MODE=off` (or `on`) environment variable.
  2. `~/.config/leangineer/config.json` (`%APPDATA%\leangineer\config.json` on Windows): `{ "defaultMode": "off" }`.
  3. Default: `on`.
- Scope subagent injection with `LEANGINEER_SUBAGENT_MATCHER` (case-insensitive regex on `agent_type`; unset = inject into all subagents).
