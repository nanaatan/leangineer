# Install

Leangineer runs on Claude Code via its native plugin and hook system, and ships [`AGENTS.md`](AGENTS.md) for any other coding agent.

## Prerequisites

- **Node.js** (18+) on your non-interactive shell `PATH` for the Claude Code lifecycle hooks (`SessionStart`, `SubagentStart`, `UserPromptSubmit`).
- **Lean 4** (`lean`) on `PATH` when checking or rendering the system model in `template/Model.lean`.

## Claude Code (per user)

Add the marketplace and install the plugin (as two separate prompts in Claude Code):

```text
/plugin marketplace add nanaatan/leangineer
```

```text
/plugin install leangineer@leangineer
```

If you fork it, use your own repository path. Start a new session and the `SessionStart` hook activates Leangineer automatically.

## Claude Code (per project via `.claude/settings.json`)

To make a repository declare Leangineer so teammates get prompted to install and enable it automatically when they open the project, commit a `.claude/settings.json` file to the project root:

```json
{
  "extraKnownMarketplaces": {
    "leangineer": {
      "source": {
        "source": "github",
        "repo": "nanaatan/leangineer"
      }
    }
  },
  "enabledPlugins": {
    "leangineer@leangineer": true
  }
}
```

> **Not yet verified:** the project-level declaration has not been tried end to end in Claude Code. Check it on one machine before relying on it for a team.

If you host the plugin in a local checkout or private Git repository, check whether your Claude Code version accepts a `url` source entry (e.g. `"source": "git", "url": "https://example.com/team/leangineer.git"`).

## Toggle & settings

Leangineer is active by default on every new session and injected into spawned subagents.

- **Pause for the current session:** `/leangineer off` (or send `stop leangineer`).
- **Resume for the current session:** `/leangineer on` (or `/leangineer`).
- **Change the default for future sessions:** `/leangineer default off` or `/leangineer default on`.

Default mode resolution order (highest priority first):

1. `LEANGINEER_DEFAULT_MODE` environment variable (`on` or `off`).
2. Config file default:
   - `$XDG_CONFIG_HOME/leangineer/config.json` (when `XDG_CONFIG_HOME` is set)
   - `~/.config/leangineer/config.json` (Linux / macOS)
   - `%APPDATA%\leangineer\config.json` (Windows)
   ```json
   { "defaultMode": "off" }
   ```
3. Built-in default: `on`.

### Scoping subagent injection

By default, `SubagentStart` injects the entry rules into every spawned subagent while Leangineer is active. To limit injection to matching subagent types, set `LEANGINEER_SUBAGENT_MATCHER` to an unanchored, case-insensitive regular expression tested against `agent_type` (for example, `^general$|coder`). Unset means inject into all subagents.

## Other coding agents

Agents that read a root rules file (such as Codex, OpenCode, Cursor, Windsurf, Cline, Copilot, Amp, or Gemini CLI) can use [`AGENTS.md`](AGENTS.md) directly by copying it into your project root. Agents that support `SKILL.md` directories can also load the six folders under [`skills/`](skills/).

## Uninstall

In Claude Code:

```text
/plugin remove leangineer
```

To remove the small state files written outside the plugin directory, delete `~/.claude/.leangineer-active`, `~/.claude/leangineer-modes/`, and (if created) `~/.config/leangineer/config.json` (or under `$CLAUDE_CONFIG_DIR` / `$XDG_CONFIG_HOME` if overridden).
