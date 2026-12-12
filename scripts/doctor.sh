#!/usr/bin/env bash
# Health checks for the dotfiles setup. Exit non-zero if anything is wrong.
set -uo pipefail

# Prefer the nix per-user profile (hooks and CI invoke this without the
# interactive shell's PATH); no-op where the profile is absent.
[ -d "/etc/profiles/per-user/$USER/bin" ] && PATH="/etc/profiles/per-user/$USER/bin:/run/current-system/sw/bin:$PATH"
[ -d "$HOME/.nix-profile/bin" ] && PATH="$HOME/.nix-profile/bin:$PATH"
# npm globals live in a writable prefix (node is in the read-only store).
export NPM_CONFIG_PREFIX="${NPM_CONFIG_PREFIX:-$HOME/.npm-globals}"
PATH="$HOME/.npm-globals/bin:$PATH"

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAIL=0
OS="$(uname -s)"

ok()   { printf '  ok: %s\n' "$*"; }
warn() { printf '  warn: %s\n' "$*"; }
bad()  { printf 'FAIL: %s\n' "$*"; FAIL=1; }

resolve() {
  realpath "$1" 2>/dev/null \
    || python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$1" 2>/dev/null \
    || true
}

echo "== tools =="
if [ "$OS" = Darwin ]; then
  if command -v brew >/dev/null; then ok "brew $(brew --version | head -1 | awk '{print $2}')"; else bad "brew not found"; fi
fi
# npx is only needed for the optional skills-find/vendor targets.
if command -v npx >/dev/null; then ok "npx ($(command -v npx))"; else warn "npx not found — run: make nix-switch (needed only for skill vendoring)"; fi

if python3 -c 'import tomllib' 2>/dev/null; then
  ok "python3 with tomllib ($(python3 --version | awk '{print $2}'))"
else
  bad "python3 >= 3.11 with tomllib not found — sources.toml tooling needs it (brew install python)"
fi

if [ "$OS" = Darwin ]; then
  echo "== brew bundle =="
  BREWFILE="$("$REPO_DIR/scripts/nix-brewfile.sh")"
  if brew bundle check --file="$BREWFILE" >/dev/null 2>&1; then
    ok "homebrew.nix satisfied"
  else
    # mas relies on the Spotlight index, which can lag or go stale; if the only
    # unmet entries are App Store apps that exist on disk, that's a warning.
    unmet="$(brew bundle check --verbose --file="$BREWFILE" 2>&1 | grep '^→' || true)"
    non_mas="$(printf '%s\n' "$unmet" | grep -v '^→ App ' || true)"
    missing_apps=""
    while IFS= read -r line; do
      app="${line#→ App }"; app="${app% needs to be installed or updated.}"
      [ -d "/Applications/$app.app" ] || missing_apps="$missing_apps $app"
    done < <(printf '%s\n' "$unmet" | grep '^→ App ' || true)
    if [ -z "$non_mas" ] && [ -z "$missing_apps" ]; then
      warn "homebrew.nix mas entries unmet only per Spotlight index; all apps present on disk"
    else
      bad "homebrew.nix unsatisfied — run: make nix-switch"$'\n'"$unmet"
    fi
  fi
else
  echo "== pacman =="
  arch_missing="$(grep -vE '^[[:space:]]*#|^[[:space:]]*$' "$REPO_DIR/manifests/arch-packages.txt" | xargs pacman -T 2>/dev/null || true)"
  if [ -z "$arch_missing" ]; then
    ok "arch-packages.txt satisfied"
  else
    bad "arch-packages.txt unsatisfied — run: make pacman-install"$'\n'"$(printf '%s\n' "$arch_missing" | sed 's/^/    /')"
  fi
  login_shell="$(getent passwd "$USER" | cut -d: -f7)"
  if [ "${login_shell##*/}" = zsh ]; then
    ok "login shell is zsh"
  else
    bad "login shell is $login_shell — run: chsh -s /usr/bin/zsh"
  fi
fi

echo "== nix =="
if [ -x /nix/var/nix/profiles/default/bin/nix ]; then
  ok "nix $(/nix/var/nix/profiles/default/bin/nix --version | awk '{print $NF}')"
else
  bad "nix not installed — run bootstrap.sh"
fi
if [ "$OS" = Darwin ]; then
  if [ -x /run/current-system/sw/bin/darwin-rebuild ]; then
    gen="$(readlink /nix/var/nix/profiles/system | sed 's/[^0-9]*//g')"
    ok "darwin-rebuild present (system generation $gen)"
  else
    bad "no active nix-darwin system — run: make nix-switch"
  fi
else
  hm_profile="${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/home-manager"
  if [ -e "$hm_profile" ]; then
    ok "home-manager generation active ($(readlink "$hm_profile"))"
  else
    bad "no home-manager generation — run: make nix-switch"
  fi
fi
hm_backups="$(find "$HOME" -maxdepth 3 -name '*.hm-backup' 2>/dev/null || true)"
if [ -z "$hm_backups" ]; then
  ok "no *.hm-backup files (home-manager clobbered nothing)"
else
  warn "home-manager moved real files aside — review and delete:"$'\n'"$(printf '%s\n' "$hm_backups" | sed 's/^/    /')"
fi

echo "== symlinks =="
# Target list is derived from packages/ (managed-targets.sh), so new files
# are health-checked automatically. home-manager links point into the store.
while IFS= read -r target; do
  path="$HOME/$target"
  resolved="$(resolve "$path")"
  if [ -L "$path" ] && [[ "$resolved" == /nix/store/* ]]; then
    ok "$target"
  else
    bad "$target is not a home-manager symlink into /nix/store — run: make nix-switch"
  fi
done < <("$REPO_DIR/scripts/managed-targets.sh")

echo "== secret safety =="
source "$REPO_DIR/scripts/harness-settings.sh" || exit 1
private_dirs=(.config/gh .config/git .config/zsh)
harness_enabled devin && private_dirs+=(.config/devin)
harness_enabled copilot && private_dirs+=(.copilot)
harness_enabled codex && private_dirs+=(.codex)
for dir in "${private_dirs[@]}"; do
  if [ -d "$HOME/$dir" ] && [ ! -L "$HOME/$dir" ]; then
    ok "~/$dir is a real directory"
  else
    bad "~/$dir is missing or a symlink — credentials could land in the repo (--no-folding violated)"
  fi
done
if [ -e "$HOME/.config/gh/hosts.yml" ] && [ ! -L "$HOME/.config/gh/hosts.yml" ]; then
  ok "gh hosts.yml is a plain local file"
elif [ -L "$HOME/.config/gh/hosts.yml" ]; then
  bad "gh hosts.yml is a symlink — tokens may be inside the repo"
else
  ok "gh hosts.yml absent (run gh auth login)"
fi
# ~/.copilot/config.json is Copilot's login state (loggedInUsers); it must
# never become a link into the repo. Same rule as gh's hosts.yml above.
if [ -e "$HOME/.copilot/config.json" ] && [ ! -L "$HOME/.copilot/config.json" ]; then
  ok "copilot config.json is a plain local file"
elif [ -L "$HOME/.copilot/config.json" ]; then
  bad "copilot config.json is a symlink — login state may be inside the repo"
else
  ok "copilot config.json absent (run copilot then /login)"
fi
# Codex may store credentials in auth.json or config.toml; keep both local.
for file in auth.json config.toml; do
  if [ -L "$HOME/.codex/$file" ]; then
    bad "codex $file is a symlink — credentials may be inside the repo"
  else
    ok "codex $file is local or absent"
  fi
done
leaks="$(cd "$REPO_DIR" && git ls-files | grep -Ei 'hosts\.yml|\.env($|\.)|\.pem$|\.key$|token|credential' || true)"
if [ -z "$leaks" ]; then
  ok "no secret-pattern filenames tracked by git"
else
  bad "secret-pattern filenames tracked by git:"$'\n'"$leaks"
fi
# Content scan: catch credential-looking values inside tracked files (e.g. a
# stow-adopted shell profile that carried exported tokens).
content_leaks="$(cd "$REPO_DIR" && git grep -nIiE "(api[_-]?key|secret|token|password)[[:space:]]*[=:][[:space:]]*['\"]?[A-Za-z0-9_/+=-]{12,}|BEGIN [A-Z ]*PRIVATE KEY" -- packages/ 2>/dev/null || true)"
if [ -z "$content_leaks" ]; then
  ok "no credential-looking content in tracked packages/"
else
  bad "credential-looking content in tracked files:"$'\n'"$content_leaks"
fi

if [ "$OS" = Darwin ]; then
  echo "== raycast backup =="
  # Raycast config is an encrypted DB — the export (make raycast-export) is the
  # only backup; keep the .rayconfig with private backups, never in the repo.
  latest_ray="$(ls -t "$HOME/Documents"/*.rayconfig 2>/dev/null | head -1)"
  if [ -z "$latest_ray" ]; then
    warn "no Raycast settings export in ~/Documents — run: make raycast-export"
  elif [ -n "$(find "$latest_ray" -mtime +90 2>/dev/null)" ]; then
    warn "Raycast export is older than 90 days ($(basename "$latest_ray")) — run: make raycast-export"
  else
    ok "Raycast export present ($(basename "$latest_ray"))"
  fi
fi

echo "== broken symlinks =="
broken="$(find "$HOME" -maxdepth 3 -type l ! -exec test -e {} \; -print 2>/dev/null || true)"
if [ -z "$broken" ]; then
  ok "no broken symlinks in ~ (depth 3)"
else
  warn "broken symlinks (stale stow links or removed targets):"$'\n'"$(printf '%s\n' "$broken" | sed 's/^/    /')"
fi

echo "== AI harness =="
harness_targets=()
skill_roots=()
if harness_enabled claude; then
  [ -r "$REPO_DIR/scripts/claude-multi-account.sh" ] || bad "claude-multi-account.sh missing"
  while IFS= read -r profile; do
    harness_targets+=("$HOME/$profile/CLAUDE.md")
  done < <(jq -r '.claudeProfiles[]' "$inventory")
fi
harness_enabled devin && harness_targets+=("$HOME/.config/devin/config.json" "$HOME/.config/devin/AGENTS.md")
harness_enabled codex && harness_targets+=("$HOME/.codex/AGENTS.md")
harness_enabled pi && harness_targets+=("$HOME/.pi/agent/AGENTS.md")
harness_enabled copilot && harness_targets+=("$HOME/.copilot/settings.json" "$HOME/.copilot/copilot-instructions.md")
harness_enabled antigravity && harness_targets+=("$HOME/.gemini/config/plugins/dotfiles-harness" "$HOME/.gemini/antigravity-cli/statusline.py")
while IFS= read -r root; do
  skill_roots+=("$HOME/$root")
done < <(jq -r '.managedSkillRoots[]' "$inventory")
if python3 - "$REPO_DIR" "${skill_roots[@]}" <<'PYTHON'
import re
import sys
import tomllib
from pathlib import Path

repo = Path(sys.argv[1])
with (repo / "sources.toml").open("rb") as manifest:
    skills = tomllib.load(manifest)["skill"]
names = [entry["name"] for entry in skills]
plannotator = {s["name"] for s in skills if s.get("subpath", "").startswith("apps/skills/claude/plannotator-")}
issues = []
if len(names) != len(set(names)):
    issues.append("duplicate skill names in sources.toml")
for name in names:
    source = repo / "skills" / name / "SKILL.md"
    if not source.is_file():
        issues.append(f"missing {source}")
        continue
    sections = source.read_text().split("---", 2)
    match = re.search(r"^name:[ \t]*(.+)$", sections[1], re.M) if len(sections) == 3 else None
    if not match or match[1].strip().strip("'\"") != name:
        issues.append(f"{source}: frontmatter name must match {name}")
for directory in map(Path, sys.argv[2:]):
    if not directory.is_dir() or directory.is_symlink():
        issues.append(f"{directory}: expected a real directory with per-skill links")
        continue
    for name in names:
        installed = directory / name / "SKILL.md"
        source = repo / "skills" / name / "SKILL.md"
        if name in plannotator:
            if directory.parent.name in (".copilot", ".pi"):
                continue  # Commands come from the plugin or extension.
            if directory.parent.name == ".agents":
                source = Path.home() / ".local/share/plannotator/apps/skills/core" / name / "SKILL.md"
        if not installed.is_file() or installed.resolve() != source.resolve():
            issues.append(f"{installed}: missing or resolves to the wrong source")
for issue in issues:
    print(f"  {issue}", file=sys.stderr)
sys.exit(bool(issues))
PYTHON
then
  ok "shared skill inventory matches sources.toml"
else
  bad "shared skill inventory differs from sources.toml — run: make skills-materialize and make home-switch"
fi
if harness_enabled codex; then
  if [ -x "$HOME/.local/bin/plannotator" ] && python3 "$REPO_DIR/scripts/configure-plannotator-hook.py" \
    "${CODEX_HOME:-$HOME/.codex}/hooks.json" "$HOME/.local/bin/plannotator" --check; then
    ok "Plannotator CLI and Codex Stop hook installed"
  else
    bad "Plannotator CLI or Codex Stop hook missing — run: make home-switch"
  fi
fi
[ -x "$HOME/.local/bin/browser-endpoint" ] \
  && ok "browser-endpoint helper installed" \
  || bad "browser-endpoint helper missing — run: make nix-switch"
if ! bash "$REPO_DIR/scripts/test-browser-endpoint.sh"; then
  bad "browser endpoint fixture failed"
fi
if browser_version="$(agent-browser --version 2>/dev/null)"; then
  ok "$browser_version"
else
  bad "agent-browser missing or unusable — run make npm-install"
fi
if harness_enabled pi; then
  command -v pi >/dev/null && ok "Pi CLI installed" || bad "Pi CLI missing — run make npm-install"
fi
if harness_enabled devin && [ ! -x "$HOME/.config/devin/herdr-agent-state.sh" ]; then
  warn "Devin Herdr hook missing or not executable"
fi
if harness_enabled copilot && [ ! -x "$HOME/.copilot/hooks/herdr-agent-state.sh" ]; then
  warn "Copilot Herdr hook missing or not executable"
fi
if harness_enabled copilot && ! python3 - "$HOME/.copilot/settings.json" <<'PYHOOK'
import json
import os
import shlex
import sys
from pathlib import Path

settings = json.loads(Path(sys.argv[1]).read_text())
commands = [shlex.split(os.path.expandvars(h["bash"])) for h in
            settings.get("hooks", {}).get("SessionStart", []) if "bash" in h]
sys.exit(len(commands) != len({tuple(c) for c in commands}))
PYHOOK
then
  bad "check Copilot SessionStart hooks for invalid or duplicate commands"
fi
if harness_enabled codex && [ -f "$HOME/.codex/config.toml" ]; then
  python3 - "$HOME/.codex/config.toml" <<'PYCONFIG' || warn "could not check Codex preferences"
import sys
import tomllib
from pathlib import Path

config = tomllib.loads(Path(sys.argv[1]).read_text())
for section, key, desired in [
    ("", "model", "gpt-6.2-astra"), ("", "model_reasoning_effort", "medium"),
    ("analytics", "enabled", False), ("otel", "exporter", "none"),
]:
    table = config.get(section, {}) if section else config
    if table.get(key) != desired:
        print(f"  warn: Codex preference differs from docs/agents.md: {section + '.' if section else ''}{key}")
PYCONFIG
fi
for t in "${harness_targets[@]}"; do
  r="$(resolve "$t")"
  case "$r" in
    "$REPO_DIR"/*) ok "$t -> repo" ;;
    *) bad "$t does not resolve into $REPO_DIR — run: make nix-switch" ;;
  esac
done
# skills.json is nix-generated (.text), not a repo symlink — verify it exists
# and is managed by home-manager (nix store path).
if harness_enabled antigravity; then
  agy_skills="$HOME/.gemini/config/skills.json"
  if [ -f "$agy_skills" ]; then
    r="$(resolve "$agy_skills")"
    case "$r" in
      /nix/store/*) ok "$agy_skills -> nix store (generated)" ;;
      "$REPO_DIR"/*) ok "$agy_skills -> repo" ;;
      *) bad "$agy_skills is unmanaged — run: make nix-switch" ;;
    esac
  else
    bad "$agy_skills missing — run: make nix-switch"
  fi
fi

echo ""
if [ "$FAIL" -eq 0 ]; then echo "doctor: all checks passed"; else echo "doctor: FAILURES above"; fi
exit "$FAIL"
