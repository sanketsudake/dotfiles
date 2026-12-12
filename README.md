# Dotfiles for macOS and Omarchy

I use this repository to set up my shell, work on several Git branches at once,
and share coding agent skills
across an Apple silicon Mac and an Arch Linux laptop.
Home Manager configures both machines.
On the Mac, nix-darwin also manages system settings and Homebrew.

## Try one part

| I want to… | Start here |
| --- | --- |
| Open a project in Rex and return to the same panes | [Project launcher](docs/workflows.md#open-a-project) |
| Review a PR without switching branches | [Git worktrees](docs/workflows.md#review-a-pull-request) |
| Reuse a shell shortcut | [Zsh shortcuts](docs/workflows.md#shell-shortcuts) |
| Install a skill without changing my machine setup | [Skill catalog](skills/README.md) or [workflow suites](suites/README.md) |
| Share instructions across coding agents | [Agent setup](docs/agents.md) |

To try the [GitHub Actions troubleshooter](skills/debug-ci/SKILL.md),
run this command in your project with Git and Node.js installed.

```sh
npx skills add sanketsudake/dotfiles --skill debug-ci
```

## Set up a machine

**Read the [setup guide](docs/setup.md) before running an installer.**
The configuration uses my hostnames, accounts and Git identity.
A macOS system switch can uninstall Homebrew packages outside the declared list.

On a configured machine, run these checks from the repository root.

```sh
make help              # Find a task
make nix-build         # Build without activating
make doctor            # Check the active configuration
```

Use `make home-switch` for user settings.
On macOS, use `make nix-switch` to apply system settings too.
If you use the [lean profile](docs/setup.md#choose-a-profile),
pass `PROFILE=lean` to builds and switches.

See [maintenance and recovery](docs/maintenance.md) for updates and rollbacks,
or [contributing](CONTRIBUTING.md) to add a tool or skill.

[Apache 2.0](LICENSE).
Third-party skills and extensions retain their upstream licenses.
