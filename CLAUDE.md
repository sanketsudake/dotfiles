# Repository instructions for Claude Code

Follow [AGENTS.md](AGENTS.md).
Use [Contributing](CONTRIBUTING.md) to locate sources and check changes.
For installation, profiles and recovery, start with the [README](README.md).

## Keep local state private

- Link managed files individually in directories where tools write state.
  Never link an entire configuration directory to capture local changes.
- Keep `gh/hosts.yml`, gcloud, 1Password, GitHub Copilot credentials,
  `~/.copilot/config.json`, `~/.codex/auth.json`
  and `~/.codex/config.toml` local.
  Leave the generated Herdr state scripts alone.
- Home Manager links agent files directly into the checkout.
  Inspect the diff for changes written by tools before staging.
  Leave runtime files in `skills/bin/` and `skills/synced/` out of Git.

## Preserve platform behavior

- Use `pkgs.stdenv.hostPlatform.isDarwin` or `isLinux` for platform packages
  and [host options](nix/home/options.nix) for host-specific behavior.
  Guard optional shell tools and platform-specific health checks.
- Keep Omarchy's Hyprland, Git, btop and bundled skill files intact.
  Link the Hyprland input override through the Nix store
  so a checkout cannot break it.
- Before merging a Nix change, compare the Mac system derivation with `main`.
  Confirm that any difference is intentional.

```sh
nix eval --raw .#darwinConfigurations.Sankets-MacBook-Air.system.drvPath
```

## Maintain agents and skills

- Keep [global Claude instructions](packages/claude/CLAUDE.md)
  profile independent.
  Use `$CLAUDE_CONFIG_DIR/scripts/` in hook references.
  Configure hooks in each profile's local `settings.json`.
  Check `CLAUDE_CONFIG_DIRS` in the Makefile when adding a profile.
- Update Antigravity's separate agent definitions when changing shared behavior.
  See the
  [plugin guide](packages/antigravity/plugins/dotfiles-harness/README.md).
- Treat imported skill directories
  and upstream [Pi extensions](packages/pi/README.md)
  as read-only.
  If a local fork is necessary, track the files, remove the ignore rule
  and replace the upstream fields in `sources.toml`
  with a note about the fork point.
  Contribute fixes upstream and restore the pin when possible.
- Keep each skill usable on its own.
  Reference other skills by name and put shared logic in scripts.
  Follow the [skill checks](CONTRIBUTING.md#check-the-change) before committing.
- For Plannotator updates,
  check the [binary and hash](nix/home/plannotator.nix),
  the Pi package, the plugin and hook versions,
  and all three skill pins together.
  Keep sharing, remote access and AI features disabled by default.

Run `make preflight` and `make test` before committing.
Review the staged diff for secrets and unrelated files.
