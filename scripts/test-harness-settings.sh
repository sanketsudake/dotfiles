#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp"
mkdir -p "$HOME/.config/dotfiles" "$HOME/bin"
cat > "$HOME/.config/dotfiles/harnesses.json" <<'JSON'
{"enabled":{"claude":false,"antigravity":false,"codex":true,"pi":true,"devin":true,"copilot":true},
 "managedSkillRoots":[".agents/skills",".copilot/skills",".pi/skills"],"claudeProfiles":[]}
JSON
source scripts/harness-settings.sh
harness_enabled pi
if harness_enabled claude; then exit 1; fi
printf '#!/bin/sh\necho "$@"\n' > "$HOME/bin/rex"
chmod +x "$HOME/bin/rex"
setup="$(PATH="$HOME/bin:$PATH" make -s --no-print-directory UNAME_S=Darwin NIX_HOST=test rex-agent-setup DRY_RUN=1)"
[[ "$setup" == 'skill setup --dry-run --agent codex --agent pi' ]]
make -n home-switch NIX_HOST=test PROFILE=lean | grep -F '@test-lean'
echo '{}' > "$inventory"
if source scripts/harness-settings.sh 2>/dev/null; then exit 1; fi
