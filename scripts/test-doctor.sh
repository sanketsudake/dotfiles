#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp" XDG_STATE_HOME="$tmp/state"
mkdir -p "$HOME/.config/dotfiles" "$HOME/bin"
source scripts/doctor-checks.sh
mkdir "$tmp/Numbers.app" "$HOME/.nix-defexpr"
app="→ App Numbers needs to be installed or updated."
apps_present "$app" "$tmp"
if apps_present "" "$tmp" || apps_present "$app" "$tmp/bin" ||
   apps_present "$app"$'\n→ Formula test' "$tmp"; then exit 1; fi
ln -s "$XDG_STATE_HOME/nix/profiles/channels" "$HOME/.nix-defexpr/channels"
ln -s "$HOME/missing" "$HOME/.nix-defexpr/channels_root"
legacy_channel "$HOME/.nix-defexpr/channels"
if legacy_channel "$HOME/.nix-defexpr/channels_root"; then exit 1; fi

export PATH="$tmp/bin:$PATH"
cat > "$HOME/.config/dotfiles/harnesses.json" <<'JSON'
{"enabled":{"claude":false,"antigravity":false,"codex":true,"pi":true,"devin":false,"copilot":true},
 "managedSkillRoots":[],"claudeProfiles":[]}
JSON
mkdir "$HOME/.copilot"
echo '{}' > "$tmp/managed"
ln -s "$tmp/managed" "$HOME/.copilot/settings.json"
cat > "$HOME/bin/herdr" <<'HERDR'
#!/bin/sh
set -eu
test "$*" = "integration install copilot"
echo changed > "$HOME/.copilot/settings.json"
echo hook > "$HOME/.copilot/hooks/herdr-agent-state.sh"
chmod +x "$HOME/.copilot/hooks/herdr-agent-state.sh"
HERDR
chmod +x "$HOME/bin/herdr"
hook="$HOME/.copilot/hooks/herdr-agent-state.sh"
bash scripts/herdr-install.sh
chmod -x "$hook"
bash scripts/herdr-install.sh
bash scripts/herdr-install.sh
[[ -x "$hook" && "$(cat "$tmp/managed")" == '{}' ]]
echo custom > "$hook"
if bash scripts/herdr-install.sh 2>/dev/null; then exit 1; fi
[[ "$(cat "$hook")" == custom ]]
echo "doctor tests passed"
