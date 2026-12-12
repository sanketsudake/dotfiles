# dotfiles

One repo for the whole machine: a Nix-declared macOS setup (nix-darwin + home-manager flake, Homebrew for casks, a one-shot bootstrap) **and** portable AI coding-harness configs — shared skills, commands, rules, agents, and settings — provisioned from **one source of truth** across multiple [Claude Code](https://claude.com/claude-code) profiles, [pi](https://github.com/badlogic/pi-mono), [Devin CLI](https://docs.devin.ai/cli/), [GitHub Copilot CLI](https://docs.github.com/en/copilot/concepts/agents/about-copilot-cli), [Codex](https://github.com/openai/codex), and [Antigravity](https://antigravity.google/) CLI & IDE.

A personal repo, published so others can borrow the architecture.
Paths are hardcoded to one machine — adapt before adopting (see [Adopt it](#adopt-it)).

## New Mac quick start

```sh
curl -fsSL https://raw.githubusercontent.com/sanketsudake/dotfiles/main/bootstrap.sh -o /tmp/bootstrap.sh
bash /tmp/bootstrap.sh
```

The script is idempotent: Xcode CLT, Homebrew, and Determinate Nix if missing, clone to `~/personal/dotfiles`, one `darwin-rebuild switch` (packages, dotfile links, macOS defaults; pre-existing files are moved to a timestamped `~/.dotfiles-backup-*` dir), harness links, tools, and `make doctor`.
Afterwards run the printed manual steps (`gh auth login`, `atuin login`, `git lfs install`) and open a new terminal.
On an existing machine, clone the repo and run `make install`.

## Omarchy (Arch Linux) quick start

```sh
curl -fsSL https://raw.githubusercontent.com/sanketsudake/dotfiles/main/bootstrap-omarchy.sh -o /tmp/bootstrap-omarchy.sh
bash /tmp/bootstrap-omarchy.sh
```

Same repo, same `make install`, different system layer — see [Omarchy host](#omarchy-host).

## Ideas worth stealing

- **One source of truth, many harnesses.**
  A single `skills/` tree feeds Claude Code, pi, Devin CLI, Copilot CLI, Codex, and Antigravity; edit once, every harness sees it immediately.
  Devin and Codex read `~/.agents/skills`, Copilot reads `~/.copilot/skills`, and Antigravity is handed the same tree through a generated `skills.json`.
  Devin and Copilot also share the Claude subagent files under the names each expects.
- **Two Claude profiles via `CLAUDE_CONFIG_DIR`.**
  `pclaude` / `wclaude` wrappers keep personal and work accounts isolated while sharing the same skills and rules.
- **Per-resource source tracking.**
  Every skill and agent source lives in one `sources.toml` manifest; vendored skills are pinned there (repo, subpath, commit) and materialized on install — so an upstream update is one command and a bare clone stays reproducible.
- **Generated catalog, enforced by a doctor.**
  `skills/README.md` is generated from that metadata; `make skills-doctor` fails when anything drifts.
- **Guardrails as code, not hope.**
  Extensions for pi confirm before destructive actions, block dirty-repo commits, and protect paths;
  a `PreToolUse` safety hook does the same for Claude Code and for Antigravity (deny/ask on dangerous shell, secrets, and VCS internals);
  `plugins.txt` declares the plugin set and `make plugins-check` reports drift per profile.
- **Skills are scanned before they land.**
  `make skills-scan` runs [NVIDIA SkillSpector](https://github.com/NVIDIA/skillspector) over every skill, `skills-fetch`/`skills-update` refuse a skill that fails, and accepted findings carry a reason in `skills/.security/skillspector/`.
- **Measured, not assumed.**
  `make context-budget` reports the always-loaded context per session (capped by the doctor), and a `SubagentStop`/`Stop` telemetry hook plus `make usage-report` show spend by agent type × model and cache-hit ratio.
  CI runs the doctor, catalog, script tests, and the security scan on every push.

## Layout

```
dotfiles/
├── Makefile        # primary interface — every <resource>-<action> target
├── CLAUDE.md       # guide for agents working IN this repo (full Makefile reference)
├── bootstrap.sh    # new-Mac entry point
├── flake.nix       # nix entry point; flake.lock pins nixpkgs/nix-darwin/home-manager
├── nix/            # darwin/ system config (defaults, homebrew) + home/ user env
├── manifests/      # non-brew tools: go-tools.txt, npm-globals.txt, pipx-tools.txt
├── macos/          # deliberately-changed macOS defaults (make macos-apply)
├── packages/       # dotfile sources for $HOME (zsh, git, atuin, btop, gh, bin), linked by home-manager
│   ├── agents/      #   AGENTS.md — global rules shared by Devin, Copilot, Codex, and Antigravity
│   ├── antigravity/ #   Antigravity plugin (rules, subagents, safety hook) + statusline
│   ├── copilot/     #   Copilot CLI settings.json
│   └── devin/       #   Devin CLI config.json
├── claude/         # Claude Code config, symlinked into both profiles
│   ├── CLAUDE.md   #   shared global user instructions
│   ├── commands/   #   slash commands
│   ├── agents/     #   subagents
│   ├── rules/      #   model routing, git hygiene, delegation
│   ├── scripts/    #   hooks (routing, safety guard, usage telemetry) + statusline
│   └── plugins.txt #   desired-state plugin list
├── skills/         # shared skills for Claude + pi — the source of truth
│   ├── README.md   #   generated catalog — start here
│   └── .security/  #   SkillSpector baselines (accepted findings, with reasons)
├── suites/         # curated skill-suite landing pages
├── pi/             # pi agent config, linked into ~/.pi
└── scripts/        # repo tooling (doctor, drift, resource manager — not symlinked)
```

`make install` links `skills/` and `claude/*` into both Claude profiles, `pi/` into `~/.pi`, and the shared skills, agents, and configs into Devin CLI, Copilot CLI, and Antigravity (home-manager out-of-store symlinks) — safe to re-run.
Because everything is symlinked, one edit here applies to every profile and every harness at once.

## What's inside

**Skills** — **[browse the catalog](skills/README.md)** (grouped by category, generated from each skill's metadata).
Most are authored here; the rest are vendored from [pi-skills](https://github.com/badlogic/pi-skills), [cursor-team-kit](https://github.com/cursor/plugins), [anthropics/skills](https://github.com/anthropics/skills), and the [skills.sh](https://www.skills.sh/) ecosystem — each linked to its upstream source at a pinned commit.

<!-- suites:begin -->
**Suites** — curated skill sets with their own landing pages:

- **[Go CI Health](suites/go-ci-health/)** — Keep a Go repo’s CI green, fast, and secure
- **[Agent-Maintained Hugo Site](suites/hugo-site/)** — Write, illustrate, verify, optimize, and measure a Hugo blog with an agent
- **[OSS Maintainer Copilot](suites/oss-maintainer/)** — Backlog triage, CodeQL remediation, and security advisories for repos you maintain
- **[PR Shepherding](suites/pr-shepherding/)** — Get a pull request from pushed to merged: clean diff, green CI, resolved reviews
- **[Second Brain](suites/second-brain/)** — An Obsidian knowledge base your agent maintains for you
<!-- suites:end -->

**Agents**

| Agent | Purpose |
|-------|---------|
| `plan-reviewer` | Pre-execution plan review against the actual codebase; APPROVE/REVISE with evidence. |
| `bulk-mechanic` | Haiku executor for mechanical, judgment-free batches. |
| `pr-shepherd` | Drives the push → CI → bot-review loop to green. |
| `skill-auditor` | Audits a skill directory against this repo's conventions. |

**Rules**

| Rule | Governs |
|------|---------|
| `model-routing.md` | Cheapest reliable model tier per task, and effort calibration. |
| `git-hygiene.md` | Staging, commit, and push discipline. |
| `delegation.md` | When to hand work to the agents above instead of doing it inline. |

Plus the shared `CLAUDE.md` (secrets hygiene, semantic-line-break markdown per [sembr.org](https://sembr.org/)), the `/history` command, helper scripts, and pi guardrail extensions vendored from [pi-mono](https://github.com/badlogic/pi-mono).

## Adopt it

Prerequisites: `git`, `jq` (plus `gh` / `python3` / `npx` for the skills that use them).

```sh
git clone https://github.com/sanketsudake/dotfiles.git
cd dotfiles
# Before installing:
#   1. Edit CLAUDE_CONFIG_DIRS in the Makefile (your profiles)
#   2. Copy the pclaude/wclaude snippets from scripts/claude-multi-account.sh into your shell profile
#   3. Make claude/CLAUDE.md yours — it's opinionated
#   4. Review nix/, manifests/, and packages/ — they describe one person's machine
make install      # nix-switch (packages + dotfiles + defaults + harness links) + skills-materialize + tools
make skills-list  # see each skill's source and status
```

`make uninstall` reverses it.

## Working with it

Everyday targets — `CLAUDE.md` carries the full `<resource>-<action>` reference, and every `skills-*` target has an `agents-*` twin.

| Target | Does |
|--------|------|
| `install` / `uninstall` | Apply the declared system and links, or reverse it. |
| `skills-find` / `skills-add` | Discover skills on [skills.sh](https://www.skills.sh/) and vendor them. |
| `skills-refresh` | Update vendored skills, regenerate both indexes and check the result. A partial update returns an error. |
| `skills-catalog` / `skills-doctor` | Regenerate the catalog / validate every skill and its freshness. |
| `skills-update[-all]` | Re-fetch vendored skills whose upstream moved. |
| `plugins-check` / `plugins-sync` | Report plugin drift per profile / emit the `/plugin install` lines. |

Two gotchas: vendored `skills/` and `packages/pi/extensions/` are overwritten on re-sync — diverge intentionally and note it durably; and use `SUBPATH=`, never `PATH=`, on fetch targets (the latter clobbers the shell `PATH`).
Plugin installation stays manual per profile — Claude Code has no headless `/plugin install`.

### Plan review with Plannotator

Run `make home-switch` to install the pinned Plannotator CLI, the Codex hook, and the Copilot marketplace.
Start a new terminal session to load the review defaults for Pi.
Reviews open on loopback with sharing and AI features disabled.
On macOS the default browser is Helium.
Set a `PLANNOTATOR_*` environment variable to override the corresponding default.

| Harness | Start a plan review |
| --- | --- |
| Claude Code | Use plan mode. Claude runs `plan-reviewer`, then the `plannotator@plannotator` plugin opens the plan on `ExitPlanMode`. For a new profile, use `/plugin marketplace add backnotprop/plannotator` and `/plugin install plannotator@plannotator`. |
| Codex | Restart Codex, review the Plannotator `Stop` hook in `/hooks`, and trust it to enable it. Use `/plan`. Plannotator opens when Codex finishes a plan turn. Feedback asks Codex to revise the plan in the same turn. |
| Pi | Start `pi --plan` or use `/plannotator-plan-mode`. Pi installs the configured extension on first use. The `plannotator_submit_plan` tool opens the plan for review. |
| Copilot CLI | Restart Copilot and use **Shift+Tab** to select plan mode. The `plannotator-copilot` plugin opens the plan when Copilot calls `exit_plan_mode`. Run `copilot plugin list` to check the active version. |
| Devin and Antigravity | Ask for a Plannotator review of a saved Markdown plan. The agent runs `plannotator annotate "$plan" --gate --json --require-approval` and waits for your decision. |

Choose **Send Feedback** to request changes or **Approve** to accept the plan.
When Claude revises a plan, the `+N/-M` badge shows what changed.
Open the Version Browser to compare earlier versions.
Claude's approval dialog also lets you select the permission mode for implementation.
Use `plannotator review` for a worktree or pull request and `plannotator annotate FILE` for document feedback.
Run `plannotator archive` to see past decisions.

## Machine setup

| Target | Does |
|--------|------|
| `install` | `nix-switch` + harness links + `tools-install` |
| `nix-switch` / `nix-build` | Apply the whole declared system / build-only preview |
| `home-switch` | Apply user packages, dotfiles, and shared skill links without sudo |
| `nix-check` / `nix-fmt` | Flake check + statix lint / format the nix files |
| `nix-update` | Bump `flake.lock`; review the diff like a Brewfile re-curation |
| `nix-rollback` | Switch back to the previous system generation |
| `tools-install` | `go-install` + `npm-install` + `pipx-install` from `manifests/` |
| `brew-check` | Verify installed brew state against the nix-generated brewfile |
| `brew-dump` | Regenerate gitignored `Brewfile.dump` to diff against `nix/darwin/homebrew.nix` |
| `cask-adopt` | Take over apps installed outside brew (pkg casks prompt for sudo) |
| `macos-apply` | Run `macos/defaults.sh` (Helium-only; system defaults live in nix) |
| `doctor` | Run all health checks |
| `drift` | Report divergence between recorded config and the live system, both directions |
| `raycast-export` | Open Raycast's encrypted settings export; save the file privately (never committed) |

### The nix model

On macOS, `make nix-switch` applies the system with sudo, then runs `make home-switch` as your user.
`flake.nix` pins nixpkgs, nix-darwin, and home-manager in `flake.lock`,
`nix/darwin/` declares the system (macOS defaults, and every brew/cask/mas/vscode entry via the homebrew module),
and `nix/home/` declares the user environment (dotfile links and CLI packages).
If you are upgrading from a configuration with Home Manager embedded in nix-darwin,
run `make nix-switch` once to move your home configuration to the standalone profile.
After that, use `make home-switch` for home and skill changes.
Dotfile sources stay in `packages/` with their `dot-` names;
home-manager links each file individually into `$HOME`,
so `~/.config/<tool>` stays a real directory and credential files written beside managed configs
(e.g. `gh`'s `hosts.yml`) can never land in the repo — the old `--no-folding` invariant, kept.
Never declare files from credential-bearing dirs (`gcloud`, `1Password`, `op`, `github-copilot`) or credential-bearing files (`gh/hosts.yml`, `~/.copilot/config.json`, `~/.codex/auth.json`, `~/.codex/config.toml`).
System and home switches have separate generations.
`make nix-rollback` rolls back the system, and `nix run .#home-manager -- generations` lists the home generations.
Homebrew remains for casks/taps/mas (declared in `nix/darwin/homebrew.nix`, applied by the same switch,
`cleanup = "uninstall"`: an undeclared install is removed on the next switch — promote keepers first).

Two rules with no exceptions:
flakes only see git-tracked files, so `git add` new `.nix` files before building;
and never let home-manager own a directory that holds mutable files.

### Omarchy host

A Linux laptop running [Omarchy](https://omarchy.org) is a `homeConfigurations."<user>@<hostname>"` entry (`mkHomeHost` in `flake.nix`, host module in `nix/hosts/`):
**standalone home-manager** on top of the distro, not NixOS and not a system module.
The split is deliberate:

- **Nix** (Determinate installer, as on the Mac) owns the user CLI set in `nix/home/packages.nix` and every dotfile/harness link — the same modules the Mac uses. Mac-only packages sit behind `pkgs.stdenv.hostPlatform.isDarwin`; `targets.genericLinux.enable` supplies the non-NixOS session glue.
- **pacman/yay and Omarchy** own the kernel, drivers, Hyprland and the desktop, GUI apps, docker, and the login shell. `manifests/arch-packages.txt` (`make pacman-install`) declares the few system packages this repo needs, starting with `zsh`.
- **mise** keeps Omarchy's `claude`/`codex`/`gh` CLIs, but not Node.js: node comes from nix on both hosts, so run `mise rm -g node` after an Omarchy install (and after `omarchy-install-dev-env`, which adds it back); `05-omarchy.zsh` activates it ahead of the nix profile and ports the rest of Omarchy's bash rc (env bootstrap, editor/browser exports, starship, eza aliases). The module is a no-op on macOS.

Omarchy-owned paths are never linked over: `~/.config/hypr` and the desktop, `~/.config/git/config` (Omarchy writes it; `~/.gitconfig` wins), and `btop.conf` (its theme switcher repoints `color_theme`) — `dotfiles.omarchy = true` skips btop and the macOS-only `bin/` helpers.
The exception is Omarchy's personal-override file `~/.config/hypr/input.lua` (Num Lock off at login), linked per file into the store by `nix/home/omarchy.nix` (edits apply on `make nix-switch`), which also runs the `lock-keys-osd` user service: an Omarchy OSD whenever Caps Lock or Num Lock changes.
Omarchy also seeds `~/.agents/skills` with its own skills, so there the skills are linked **per skill** (names from `sources.toml`, plus Omarchy's `omarchy` and `diagnose-crash`) into a directory that stays real; a newly fetched skill shows up after the next `make nix-switch`.
The Claude profiles are per host too (`dotfiles.claudeProfiles`); the laptop has only `~/.claude-personal`, and plain `claude` goes straight to it.

`make nix-switch` runs the flake-pinned home-manager (`switch -b hm-backup`), `make nix-build` previews, and `nix run .#home-manager -- generations` lists what to roll back to.
CI evaluates every `homeConfigurations` entry alongside the darwin hosts.

### Harness links

The harness targets (`~/.claude-*`, `~/.pi`, `~/.agents`, `~/.config/devin`, `~/.copilot`, `~/.codex`, `~/.gemini`) are home-manager **out-of-store** symlinks into the repo working tree (`nix/home/harness.nix`) —
the linked content stays mutable, so vendored skills materialize in place and repo edits apply live.
`~/.pi/agent`, `~/.pi/extensions`, and the Devin/Copilot agent dirs link per-file on purpose: those tools write state beside them,
and a whole-dir link would let a tool write into the repo.

Devin CLI and Codex read personal skills from `~/.agents/skills`; Copilot CLI 0.0.417 scans `~/.copilot/skills` (plus `~/.claude/skills` and the project dirs) and does not look at `~/.agents/skills` yet.
Home Manager links each skill in `sources.toml` into the managed discovery roots individually.
Run `make home-switch` after adding, renaming, or removing a manifest entry.
Each Claude profile has its own writable `skills/synced/` directory.
The old shared `skills/synced/` remains on disk outside managed discovery.
Claude may sync fresh copies into each profile.

Invoke a skill explicitly with `$skill-name` in Codex, `/skill-name` in Claude Code, or `/skill:skill-name` in Pi.
Use `pclaude` or `wclaude` to select the managed Claude profile from zsh.
The subagents in `packages/claude/agents/` link into `~/.config/devin/agents/<name>.md` and `~/.copilot/agents/<name>.agent.md` — same file, two names.
Global always-on rules come from `packages/agents/AGENTS.md`, linked as `~/.config/devin/AGENTS.md`, `~/.copilot/copilot-instructions.md`, `~/.codex/AGENTS.md`, and `~/.pi/agent/AGENTS.md`.
For Devin and Copilot, only the user-editable config is managed (`~/.config/devin/config.json`, `~/.copilot/settings.json`);
`~/.copilot/config.json` holds login state and the two `herdr-agent-state.sh` hook scripts are installed by herdr, so all three stay local files.

Codex is installed by the Homebrew cask on macOS and by Omarchy's mise setup on Linux.
After `make home-switch`, run `codex` and sign in when prompted.
Keep `~/.codex/config.toml`, credentials, project trust and Rex hook trust local.
To reproduce the preferred settings on a new host, merge these keys into its local TOML.

```toml
model = "gpt-6.2-astra"
model_reasoning_effort = "medium"

[analytics]
enabled = false

[otel]
exporter = "none"
```

The shared Claude subagents are not registered as Codex agent roles.
Use `/skills` in Codex to check skill discovery, and note that a local `~/.codex/AGENTS.override.md` takes precedence over the shared rules.
Run `pcodex` from zsh to launch Codex with the shared footer layout.
It passes `--disable tui_workspace` to turn off the docked task list.
It also passes `--approve-for-me` to route approval requests to automatic review in the workspace-write sandbox.
On Codex 0.174.0 or later, the first row shows the model, reasoning effort, estimated USD for this session and today, and session tokens.
The second row shows the project, Git branch, context used, and remaining rate limits when available.
The estimate uses local Codex logs and the API rates bundled with [ccusage](https://ccusage.com/guide/statusline).
On a ChatGPT subscription, the dollar figure is the estimated API price for that usage.
Run `make npm-install` to install ccusage and `make home-switch` to install the zsh function.
Without ccusage, `pcodex` uses the built-in footer.
The override applies to that launch and accepts normal Codex arguments, including `pcodex resume --last`.
Open `/status` for the full usage and rate-limit report.

Antigravity has no rules or agent path of its own: it loads the `dotfiles-harness` plugin, whose `rules/AGENTS.md` is a symlink to the shared `packages/agents/AGENTS.md`.
Its subagents are Antigravity copies under `packages/antigravity/plugins/dotfiles-harness/agents/` — the frontmatter differs (`subagent`, `mainAgent`, native `tools` names), so the Claude files cannot be linked in as-is.
`~/.gemini/config/skills.json` is **generated** by home-manager from the shared user skill discovery path, instead of a per-machine copy tracked in the repo.
The plugin also carries the `PreToolUse` safety gate (`scripts/safety-guard-hook.py`), which reads Antigravity's `toolCall` payload and answers `allow`/`ask`/`deny`.

#### Rex agent skill on macOS

Run `make rex-agent-setup DRY_RUN=1` to preview the skill and startup hook changes.
Run `make rex-agent-setup` to install the shared skill for Codex and Pi and set up each existing Claude profile.
Rex writes the skill into the local discovery directories and updates the local hook files.
The skill reads its guide from the installed Rex binary, so the guide follows Rex upgrades.
Start a new agent session inside Rex and approve the Codex startup hook with `/hooks`.
The [Rex agent docs](https://www.superlogical.com/rex/docs/automate/agent-skill) cover status checks and hook removal.

#### Verifying what each CLI actually loaded

`make doctor` checks that the links resolve into the repo; these commands check that the tools *use* them.

| Check | Devin CLI | Copilot CLI |
| --- | --- | --- |
| Subagents | `devin doctor` — lists the loaded profiles and warns on unknown frontmatter keys | `copilot --agent <name> -p 'reply OK'` — the run header names the agent |
| Skills | `devin skills list` — each skill with its `~/personal/dotfiles/skills/...` path | `/skills list` in an interactive session — it prints the dirs it scanned |
| Global rules | `devin rules list` — `AGENTS [Standard] always-on` | `copilot -s -p '…answer from your instructions only…'` — it answers from `copilot-instructions.md` |
| Own config | read at `~/.config/devin/config.json` (`--config` overrides it) | `/settings` in an interactive session |

Copilot has no `skill` subcommand and no non-interactive readback,
so `/skills list` inside a session is the check that counts —
its "No skills found" message names the dirs it scanned, which is how the `~/.copilot/skills` link was found to be necessary.
Do not trust the `~/.agents/skills` path from the GitHub docs alone; the running binary is the authority.
For the rest, `copilot --log-level debug --log-dir /tmp/cop -p 'hi'` is the ground truth:
the log warns per agent file on an unknown frontmatter key (`effort` is Claude-only, and both CLIs ignore it),
and records that `model: haiku` maps to `claude-haiku-4.5`.

Antigravity has its own readback: `agy plugin list` names the loaded components (`6 agents, 2 rules, 1 hook`),
and `agy plugin validate ~/.gemini/config/plugins/dotfiles-harness --strict` fails on a rule that can never apply or a hook that cannot load.

zsh keeps its drop-in idea: `~/.zshrc` is a thin loader sourcing `~/.config/zsh/*.zsh` in `NN-` prefix order,
and machine-local uncommitted overrides go in `~/.config/zsh/90-local.zsh`
(a plain untracked file; see `90-local.zsh.example`).

### Adding a new tool config

1. `mkdir -p packages/<tool>/dot-config/<tool>` and copy the non-secret config file(s) in, using `dot-` names for anything dotted.
2. Add a `home.file` entry for each file in a new `nix/home/<tool>.nix`, import it from `nix/home/default.nix`, and add `<tool>` to `HM_PACKAGES` in the Makefile (drives doctor's link checks).
3. `git add` the new files, `make home-switch`, review, then commit.

### Secrets policy

Nothing outside `packages/` is ever linked into `$HOME`, and no package references a credential-bearing file.
`.gitignore` blocks secret-like filenames as a second layer, and `make doctor` fails on secret-pattern filenames, credential-looking content in tracked files, or a `~/.config` dir that has become a symlink.
Nothing imports live machine files automatically any more; copy configs into `packages/` by hand and review `git diff` before committing.

## License

[Apache-2.0](LICENSE).
Vendored skills and extensions remain under their upstream licenses; see each resource's source metadata.

## Find a command

Run `make help` to list the available tasks.
Use `make help Q=skills` to search names and descriptions.
The npm manifest accepts package names and exact version pins, including scoped packages.

## Project navigation

After `make home-switch`, run `project` in Rex to pick a checkout with fzf.
Use `project dotfiles` or `project .` to open it directly.
The first launch opens a tab with `pcodex` and a shell.
Repeat the command to focus the tab in this Rex session.
Use `project --shell` to open a new workspace without Codex.
Use `cproject` to change directory in the current shell on either host.

The picker includes recent Git roots from zoxide and checkouts immediately under `~/personal`, `~/work` and `~/src`.
Set `PROJECT_ROOTS` to a colon-separated list to replace the search directories.

For an optional third pane, put a command and its arguments in `~/.config/project/layouts.toml`.
Use the full checkout path as the table name.
Set `single = true` to skip both side panes.

```toml
["/absolute/path/to/repo"]
tools = ["lazygit"]
```

## Work on parallel branches

Run these commands inside a Git checkout after `make home-switch`.

| Command | Result |
|---|---|
| `wt new fix/login` | Fetch the default branch from origin, create a worktree and open it in Rex with Codex. |
| `wt review 110` | Fetch the GitHub PR from origin into a detached checkout and open a shell for review. |
| `wt list` | List worktrees. |
| `wt switch` | Pick a worktree with fzf or supply a branch name or path. |
| `wt clean` | Preview clean worktrees whose commits are reachable from the default branch. |
| `wt clean NAME --apply` | Remove one eligible worktree by directory name and keep its branch. |

Outside Rex, the launcher prints the checkout path.
Use `--path` for this behavior inside Rex or `--shell` to skip Codex.
The default location is `~/.local/share/worktrees`.
Set `WT_ROOT` to change it.
A new PR revision gets its own checkout.
Close other panes using a worktree before removing it.
Cleanup skips the current checkout, locked trees, ignored files and local changes.
Squash merges may require manual review because the original commit is not on the default branch.

## Shell shortcuts

Run `make home-switch` and open a new shell.
The Starship prompt shows the branch, working tree changes, detected runtimes and long command duration.
Kubernetes context and namespace appear in directories with Kubernetes markers such as `Chart.yaml`, `k8s/` or `.show-kube`.
Set `STARSHIP_CONFIG` before shell startup to use another prompt file.

| Action | Shortcut |
|---|---|
| Search this Git workspace with Atuin | Ctrl-X then Ctrl-R |
| Search all history | Ctrl-R |
| Toggle previews inside the file or directory picker | Ctrl-/ after Ctrl-T or Alt-C |
| Copy or paste text | `clipcopy` and `clippaste` |
| Choose a Kubernetes context or namespace | `kubectx` and `kubens` |
| Select a pod and follow its logs | `kpodlogs` |
| Inspect PRs, checks or a diff | `gh prs`, `gh checks` or `gh review-diff` |
| Start a draft PR | `gh draft` |

Git prunes stale remote branches on fetch and sets the upstream on the first default push.
Git remembers conflict resolutions and leaves reused changes unstaged for review.

For a project with a Nix development shell, add `use flake` to its `.envrc`.
Inspect the file and its dependencies before you run `direnv allow`.
The shell loads approved environments automatically and restores the previous environment on exit.

## Choose a Home Manager profile

The default profile preserves all six agent configurations.
Run `make home-switch PROFILE=lean` on macOS or Omarchy to omit Claude Code and Antigravity links, Claude shell wrappers and the Claude proxy.
Use `make nix-build PROFILE=lean` to preview it.
Pass the same profile on subsequent switches.
Running `make home-switch` without a profile restores the default.
Open a fresh shell after a switch.

Both profiles keep shared agents for Devin and Copilot.
The profile controls Home Manager files and packages.
Homebrew casks, VS Code extensions, npm globals and user data are separate.
Disabling Codex stops management of its Plannotator hook and leaves any existing user hooks in place.

For a permanent host preference, set `dotfiles.harnesses.<name>.enable` in the host module.
Valid names are `antigravity`, `claude`, `codex`, `copilot`, `devin` and `pi`.
After the first switch, `make doctor` and `make rex-agent-setup` use the active inventory at `~/.config/dotfiles/harnesses.json`.
