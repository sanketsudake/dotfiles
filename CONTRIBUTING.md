# Contribute to the dotfiles

[Home](README.md) · [Setup](docs/setup.md) · [Apply a change](docs/maintenance.md#apply-the-smallest-change)

Use `make help` to list tasks or `make help Q=skills` to filter them.
Run commands from the repository root.
For agent-specific rules, see [AGENTS.md](AGENTS.md) and [CLAUDE.md](CLAUDE.md).

## Find the source

| Change | Edit |
| --- | --- |
| Host name, user or profile | [flake.nix](flake.nix) and [host modules](nix/hosts/) |
| CLI packages for both systems | [packages.nix](nix/home/packages.nix) |
| Mac apps or system settings | [Homebrew list](nix/darwin/homebrew.nix) or [Darwin modules](nix/darwin/) |
| Omarchy packages or local overrides | [Arch package list](manifests/arch-packages.txt) or [Omarchy module](nix/home/omarchy.nix) |
| Go, npm or pipx tools | [Tool manifests](manifests/) |
| Shell functions and shortcuts | [Zsh modules](packages/zsh/dot-config/zsh/) |
| Agent instructions and links | [Shared rules](packages/agents/AGENTS.md) and [harness.nix](nix/home/harness.nix) |
| Skill and agent sources | [sources.toml](sources.toml) and [resource manager](scripts/resource-manager.sh) |

## Add a tool configuration

1. Copy only the settings you want to share into `packages/<tool>/`.
   Use `dot-` for a leading dot.
   For example, [the GitHub CLI module](nix/home/gh.nix) maps
   `packages/gh/dot-config/gh/config.yml` to `~/.config/gh/config.yml`.
2. Declare one `home.file` entry per file in `nix/home/<tool>.nix`.
   Leave the directory writable
   so the tool can store local state beside the links.
   Keep credentials and login files such as `gh/hosts.yml` out of the package.
3. Import the module in [default.nix](nix/home/default.nix).
   Add the package name to `HM_PACKAGES` in the [Makefile](Makefile)
   so `make doctor` checks its links.
4. Stage the new paths explicitly so Nix can see them.
   Run `make nix-build` on a configured host before you apply the change.

Use platform checks for Mac or Linux packages.
Set host options in [nix/hosts](nix/hosts/)
and guard shell commands if a tool is optional.
Leave Omarchy's files in place.
Use its per-file override mechanism for Hyprland.

## Add or update a skill

**Write a skill here** when you maintain it in this repository.
Create `skills/<name>/SKILL.md`
with a name, description and `license: Apache-2.0`.
Keep the skill focused on one task.
Add a `[[skill]]` entry with `name` and `category`
in [sources.toml](sources.toml).
See [debug-ci](skills/debug-ci/SKILL.md) for an example.

**Import an upstream skill** when another repository maintains it.
Use `make skills-find Q=term` to search.
Replace the example values and choose one import method.

```sh
make skills-add SOURCE=owner/repo@skill CATEGORY=group
make skills-fetch REPO=owner/repo SUBPATH=skills/skill CATEGORY=group
```

The import records the source, revision and category in the manifest.
Commit the manifest and the generated ignore rules.
Keep the downloaded directory and its `.source.json` out of Git.
Local edits there can disappear on the next update.

Run `make skills-update NAME=skill` to change one pin.
Use `make skills-refresh` to update all upstream skills
and rebuild both catalogs.
For a fresh checkout,
[restore the existing pins](docs/agents.md#restore-skills).

For a subagent, use a single Markdown file
in [packages/claude/agents](packages/claude/agents/)
and a matching `[[agent]]` entry.
Use `make help Q=agents` for import and update commands.

## Add a suite

1. Create `suites/<name>/suite.json` with a title, a short tagline
   and an ordered list of skill names.
   See the [PR suite](suites/pr-shepherding/suite.json).
2. In the same directory, write a `README.md`
   with prerequisites and an example task.
   Put these two comments on separate lines
   where the skill table and commands belong.

   ```html
   <!-- suite-skills:begin -->
   <!-- suite-skills:end -->
   ```

3. Run `make suites-catalog`.
   Check the new guide and its entry in the [suite index](suites/README.md).
   For each install source,
   use `npx skills add SOURCE --list` to verify the names.

## Check the change

For skill changes, run `make skills-scan NAME=skill` and review the findings.
Fix real issues and record the reason for each accepted false positive.
Run `make skills-catalog` and `make suites-catalog`
after changing skill metadata.
Edit the generator for shared text in the catalogs.

```sh
make preflight
make test
git diff --cached --check
git diff --cached
```

Run `make doctor` on the active installation.
Stage only the paths for this change
and review the full staged diff before committing.
Never commit a `.env` file, token, password or private key.
