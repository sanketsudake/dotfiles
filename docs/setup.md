# Set up a machine

[Home](../README.md) · [Everyday workflows](workflows.md) · [Recovery](maintenance.md#recover-a-previous-configuration)

If you only want a skill, start with the [suite installer](../suites/README.md).
You can use it without Nix or Home Manager.

## Adapt the checkout

These steps assume an Apple silicon Mac or an x86-64 Omarchy installation.
Keep a backup of your current settings.
Clone your fork into `~/personal/dotfiles`.
The [agent links](../nix/home/harness.nix)
and [shell](../packages/zsh/dot-config/zsh/00-env.zsh)
expect the checkout there.

1. Run `id -un` to get the login name.
   On macOS, get the host name with `scutil --get LocalHostName`.
   On Linux, use `uname -n`.
2. In [flake.nix](../flake.nix), use the exact Mac host name in `macHosts`.
   This sets the keys for both nix-darwin and Home Manager.
   On Linux, match the `homeProfiles` key to `user@hostname`.
3. On the Mac, edit the user and home directory
   in [core.nix](../nix/darwin/core.nix)
   and the screenshot path in [defaults.nix](../nix/darwin/defaults.nix).
   On Linux, edit [omarchy.nix](../nix/hosts/omarchy.nix).
4. Replace the [Git identity](../packages/git/dot-config/git/config-personal).
   Review the [Git settings](../packages/git/dot-gitconfig),
   and the [agent instructions](../packages/agents/AGENTS.md).
5. Check [CLI tools](../nix/home/packages.nix) and [manifests](../manifests/).
   On macOS, compare [Homebrew declarations](../nix/darwin/homebrew.nix)
   with the apps and extensions you want to keep.
   **The switch can uninstall undeclared packages.**

Stage new Nix files and their source files by explicit path before building.
The Git flake cannot see untracked files.

## Choose a profile

| Profile | What Home Manager configures |
| --- | --- |
| Default | Codex, Pi, Devin, Copilot, Claude Code and Antigravity |
| `PROFILE=lean` | Codex, Pi, Devin and Copilot, without the Claude wrappers or cc-proxy |

The personal Mac (`Sanket-Personal-Macbook-Air`) keeps Slack and manually installed Homebrew packages.
It skips Devin and WireGuard in both profiles.
The default profile on that Mac sets up only the personal Claude account.
Selecting a profile does not install every agent CLI
or change Homebrew declarations.
The profile argument applies to one Make invocation.
Repeat it on future switches to stay on lean.
Omit it to restore the default.

## First installation

Run the script for your platform **from the adapted checkout**.
Run `make setup-check` to check the tools and the selected host.
Before Nix is installed, this check covers only the tools.
Both scripts check the Home Manager profile after installing Nix
and before activating changes.
If you want lean on the first run, prefix the command with `PROFILE=lean`.

### macOS

```sh
cd ~/personal/dotfiles
bash bootstrap.sh
```

The [Mac script](../bootstrap.sh) installs missing command line tools,
Homebrew and Determinate Nix.
If the Xcode installer opens, finish it and rerun the script.
The first system switch requires administrator access.
The script moves existing managed files to `~/.dotfiles-backup-*`
and saves conflicting system shell files with a `.before-nix-darwin` suffix.

Sign in to the App Store for Mac App Store apps.
If apps are missing, rerun `make nix-switch` with your chosen profile.
Install Rex separately
to use the [project launcher](workflows.md#open-a-project).

### Omarchy

```sh
cd ~/personal/dotfiles
bash bootstrap-omarchy.sh
```

The [Omarchy script](../bootstrap-omarchy.sh) uses `yay` for the
[system packages](../manifests/arch-packages.txt) and Nix for user tools.
It removes the global mise Node.js selection when detected
and selects Zsh as the login shell.
Log out and back in.
Omarchy still manages the desktop, Docker and drivers.

## Verify the installation

Open a fresh terminal in `~/personal/dotfiles`.
Run `gh auth login` for GitHub, `git lfs install` for Git LFS
and `atuin login` if you use history sync.
Keep account credentials and machine-specific overrides outside the checkout.

```sh
make doctor
make drift
```

Run `make onboarding` to see the manual steps again.
Git uses HTTPS and the GitHub CLI credential helper by default.
To use SSH after you set up your keys,
add this rule to `~/.config/git/config-local`.

```gitconfig
[url "ssh://git@github.com/"]
    insteadOf = https://github.com/
```

After activation, bootstrap continues with independent steps if a command fails.
It lists the commands to retry and exits with an error.
Check the output and review any `.hm-backup` files before removing them.
See [troubleshooting](maintenance.md#troubleshoot)
for missing skills or broken links.
