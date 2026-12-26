# Coding agents and skills

[Home](../README.md) · [Skill catalog](../skills/README.md) · [Suites](../suites/README.md)

To use one skill without Home Manager,
pick a skill from the catalog and review its source.
For example, run `npx skills add sanketsudake/dotfiles --skill debug-ci`
from your target project with Git and Node.js available.
For skills hosted elsewhere, use the upstream source linked in the catalog.

## Restore skills

On a [configured machine](setup.md),
run these commands from `~/personal/dotfiles`.

```sh
make skills-restore
make home-switch
make doctor
```

Use `make home-switch PROFILE=lean` for the lean profile.
The first command installs the pinned SkillSpector release.
It scans each new download before it restores the revision pinned in [sources.toml](../sources.toml).
A failed scan or download makes the command fail.
It skips skills already at the pinned revision.
Retry one with `make skills-restore NAME=deslop`.
Run `make skills-list` to distinguish a missing pinned skill from a local one.

Home Manager links each skill by name.
Edits to existing files are visible through the links.
Switch again when you add, rename or remove a skill.
Start a new agent session after a switch.

## Check what loaded

| Agent | Skill location | Check |
| --- | --- | --- |
| Codex | `~/.agents/skills` | Use `/skills` or invoke `$debug-ci`. |
| Devin | `~/.agents/skills` | Run `devin skills list`, `devin rules list` or `devin doctor`. |
| Copilot CLI | `~/.copilot/skills` | Use `/skills list` and `/settings`. |
| Pi | `~/.pi/skills` | Use `/skill:debug-ci` and see the [Pi guide](../packages/pi/README.md). |
| Claude Code | Each profile's `skills/` directory | Start `pclaude` or `wclaude` and try `/debug-ci`. |
| Antigravity | `~/.gemini/config/skills.json` | Run `agy plugin list` and check the [plugin](../packages/antigravity/plugins/dotfiles-harness/README.md). |

The [shared rules](../packages/agents/AGENTS.md) apply to Codex, Pi, Devin,
Copilot and the Antigravity plugin.
Devin and Copilot also share [subagent definitions](../packages/claude/agents/).
Codex does not register those files as agent roles.

## Keep the Mac awake

On macOS, `pcodex`, `pclaude` and `wclaude` prevent idle sleep until they exit,
even when they wait for input.
The display can sleep.
Keep the lid open.
Use `COFFEE=0 pcodex` to skip this for one invocation.
Use `coffee run <command>` for other tools.

Run `coffee status` to see active sessions and time left.
Use `coffee status --json` for scripts.
Times are in seconds and timestamps use Unix time.
Start a timer with `coffee 1h30m` and add time with `coffee extend 30m`.
Use `coffee -d 1h` to keep the display on too.
Use `coffee watch PID` for an existing process.
Run `coffee stop` to end the manual session or `coffee stop --all` to release all coffee sessions.
Both commands leave the jobs running.

## Codex

Run `codex` for the standard CLI
or `pcodex` for the repository's launch settings.
The wrapper passes `--approve-for-me` for automatic approval review
and `--disable tui_workspace` to hide the docked task list.
It accepts normal arguments such as `pcodex resume --last`.

Run `make npm-install` for the optional ccusage footer.
It shows an estimated API cost from session usage.
Your subscription bill can differ.
Without ccusage the wrapper uses the built-in footer.

Keep sign-in, trust decisions and `~/.codex/config.toml` local.
The following preferences are optional.
`make doctor-verbose` lists differences.

```toml
model = "gpt-6.2-astra"
model_reasoning_effort = "medium"

[analytics]
enabled = false

[otel]
exporter = "none"
```

## Claude Code and Antigravity

The default profile includes their configuration.
The Mac Homebrew list omits both CLIs.
On macOS the Claude wrappers use separate personal and work directories.
Omarchy configures the personal profile only.

Use `make plugins-check` to compare installed Claude plugins with
[the manifest](../manifests/claude-plugins.txt).
`make plugins-sync` prints commands to run manually in each profile.
Keep hook settings in the profile's local `settings.json`.
Use the plugin checks in the Antigravity guide linked above.

## Review a plan

Plannotator opens locally with sharing and AI features disabled by default.
On macOS the default browser is Helium.

| Agent | Start a review |
| --- | --- |
| Codex | Inspect and approve the Plannotator Stop hook in `/hooks`, then use `/plan`. |
| Pi | Start `pi --plan` or use `/plannotator-plan-mode`. |
| Copilot CLI | Check `copilot plugin list` and select plan mode with Shift-Tab. |
| Claude Code | Add the `backnotprop/plannotator` marketplace and install `plannotator@plannotator` in that profile. |
| Devin or Antigravity | Ask the agent to review a saved Markdown plan with Plannotator. |

Use `plannotator review` for a worktree
or `plannotator annotate FILE` for a document.

## Connect Rex on macOS

Preview the local skill and hook changes with `make rex-agent-setup DRY_RUN=1`.
Run `make rex-agent-setup` to configure enabled Codex, Pi and Claude profiles.
Start a new session in Rex and inspect the startup hook in Codex with `/hooks`.
