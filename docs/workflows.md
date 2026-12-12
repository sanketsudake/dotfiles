# Everyday workflows

[Home](../README.md) · [Setup](setup.md) · [Agent setup](agents.md)

Open a fresh Zsh session after `make home-switch`.
The directory picker and Git worktrees work on both platforms.
Opening tabs and panes requires a running Rex session.

## Open a project

Run `project` to search recent Git checkouts and repositories under
`~/personal`, `~/work` and `~/src`.
Use `project dotfiles` for a known name or `project .` from inside a checkout.
The tab belongs to the checkout path, so two worktrees have separate tabs.

A new tab starts [pcodex](agents.md#codex) when available
and opens a shell beside it.
Use `project --shell .` to start with a shell.
Repeating either command focuses the existing tab.
Use `cproject` to change directory in the current shell instead.

Set `PROJECT_ROOTS` to replace the search directories.
For example, put `export PROJECT_ROOTS="$HOME/src:$HOME/work"` in
`~/.config/zsh/90-local.zsh`.

To open a third pane with LazyGit, add a table to
`~/.config/project/layouts.toml` using the absolute checkout path.

```toml
["/absolute/path/to/repo"]
tools = ["lazygit"]
```

The first item is the executable.
Each additional item is one argument.
Use `single = true` in the table to skip both side panes.
Changes apply to new tabs.

## Start a parallel branch

From a repository with an `origin` remote, run the following.

```sh
wt new fix/login
wt list
wt switch fix/login
```

`wt new` fetches the default branch from `origin`
and creates a separate checkout.
Your original branch and uncommitted files stay in place.
Run `wt switch` without a name to pick a worktree interactively.

Outside Rex, the command prints a path.
To change directory in any shell, use `cd "$(wt switch fix/login --path)"`.
Set `WT_ROOT` to override the default location, `~/.local/share/worktrees`.

## Review a pull request

Run `wt review 116` with the PR number from the GitHub repository on `origin`.
The command checks out the PR commit with a detached HEAD.
In Rex it opens a shell for review.
A new revision gets a separate checkout,
so you can compare it with the previous one.

After the branch merges, run `wt clean` from another checkout.
It lists clean worktrees under the managed root
if the default branch includes their commits.
Close any panes using the worktree.
To remove one, use `wt clean NAME --apply` with its directory name.
The branch stays in Git.

Locked worktrees, local changes and ignored files prevent cleanup.
A squash merge can also leave a worktree off the list
because the original commit differs.

## Shell shortcuts

| Task | Keys or command |
| --- | --- |
| Search all history or only this workspace | Ctrl-R or Ctrl-X then Ctrl-R |
| Pick a file or directory and toggle the preview | Ctrl-T or Alt-C, then Ctrl-/ |
| Jump to a frequent directory | `z name` or `zi` |
| Split a Rex pane right or down | Cmd-D or Cmd-Shift-D |
| Copy text or paste it into a pipeline | `clipcopy` or `clippaste` |
| Inspect PRs, checks or the diff | `gh prs`, `gh checks`, `gh review-diff` |
| Create a draft PR | `gh draft` |
| Select a Kubernetes context or namespace | `kubectx` or `kubens` |
| Pick a pod and follow its logs | `kpodlogs` |

Git prunes stale remote references on fetch
and sets the upstream on the first default push.
It remembers conflict resolutions and leaves reused changes unstaged for review.

## Project environments

For a repository with a Nix development shell, add `use flake` to `.envrc`.
Review the file and its dependencies before running `direnv allow`.
Direnv loads the approved environment on entry
and restores the previous one on exit.

The [Starship prompt](../packages/starship/dot-config/starship/dotfiles.toml)
shows Git status, detected runtimes and long command times.
It adds Kubernetes context in directories with markers such as
`Chart.yaml`, `k8s/` or `.show-kube`.
Set `STARSHIP_CONFIG` before shell startup to use another prompt file.
