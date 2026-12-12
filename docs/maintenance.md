# Maintenance and recovery

[Home](../README.md) · [Setup](setup.md) · [Contributing](../CONTRIBUTING.md)

Run commands from `~/personal/dotfiles`.
Use `make help Q=skills` to search task names and descriptions.
If you use the [lean profile](setup.md#choose-a-profile),
include `PROFILE=lean` on installs, builds and switches.

## Apply the smallest change

| What changed? | What to run |
| --- | --- |
| A linked agent rule or existing skill | Restart the agent to reload the file. |
| Shell, Git, Rex, user packages or skill names | `make home-switch`, then open a fresh shell. |
| Pinned skills after a pull | `make skills-restore`, then `make home-switch` if names changed. |
| Go, npm or pipx manifests | `make go-install`, `make npm-install` or `make pipx-install` |
| macOS system packages, defaults or Homebrew | Review `make drift`, then `make nix-build` and `make nix-switch`. |
| Omarchy system packages | Review [the manifest](../manifests/arch-packages.txt), then run `make pacman-install`. |

On an already bootstrapped machine, `make install` applies the configuration,
restores pinned skills and installs the tool manifests.
On macOS, the system switch uses sudo and then runs Home Manager as your user.
On Omarchy, `make nix-switch` runs Home Manager only.

**Check the Homebrew list before a Mac system switch.**
Run `make brew-dump` to save the installed inventory in `Brewfile.dump`.
Git ignores this file.
Add packages you want to keep to [homebrew.nix](../nix/darwin/homebrew.nix).
The cleanup policy can remove undeclared packages.

## Update dependencies

- Run `make nix-update` to update `flake.lock`.
  Review `git diff -- flake.lock` and build before switching.
- Run `make skills-refresh` to update upstream skill pins and both catalogs.
  If any upstream fails, the command reports an error.
  Successful updates can still change files, so review the diff before retrying.
- Run `make raycast-export` on macOS to save an encrypted settings backup.
  Keep it outside the repository.

## Troubleshoot

`make doctor` checks the active machine.
`make doctor-verbose` also shows optional settings and backup reminders.
On macOS, `make doctor-fix` runs `make herdr-install` and checks the machine again.
The installer adds missing Copilot and Devin hooks for enabled agents.
It restores execute permission on identical scripts and preserves custom scripts.
Use this target to keep Herdr from adding duplicate commands to linked settings.
`make preflight` checks the repository.
A clean checkout can pass preflight before any settings have been installed.

| Symptom | Check |
| --- | --- |
| No matching flake configuration | Compare your user and hostname with the [host keys](setup.md#adapt-the-checkout). |
| A tool is missing after bootstrap | Check the relevant manifest, rerun its installer and start a fresh shell. |
| Missing `harnesses.json` or an old profile | Run `make home-switch` with the intended profile, then `make doctor`. |
| Missing skill or broken agent link | Check the checkout path, restore [pinned skills](agents.md#restore-skills) and reapply the home profile. |
| A `.hm-backup` file blocks a switch | Compare the backup with the active file and preserve any local changes before moving it aside. |
| The catalog is stale | Run `make skills-catalog` and `make suites-catalog`, then review the generated diff. |
| Rex shortcuts did not change | Run `rex config check` and `make rex-reload` on the Mac. |

## Recover a previous configuration

System and home changes have separate histories.

- On macOS, run `make nix-rollback` to restore the previous system generation.
- For Home Manager on either host, run `nix run .#home-manager -- generations`.
  Choose the previous store path and run its `activate` script.
  On Linux, `make nix-rollback` prints these instructions.

Files linked directly into the working tree still reflect the current checkout.
Use Git to recover their contents after saving any local edits.
Check Homebrew and separately installed tools with `make drift`.
Run `make doctor` after recovery.

`make uninstall` prints removal instructions.
It does not undo the installation or restore your original files.
