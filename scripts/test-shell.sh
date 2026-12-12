#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 - <<'PY'
import tomllib
from pathlib import Path
prompt = tomllib.loads(Path("packages/starship/dot-config/starship/dotfiles.toml").read_text())
assert "$kubernetes" in prompt["format"]
assert "Chart.yaml" in prompt["kubernetes"]["detect_files"]
PY
if ! command -v zsh >/dev/null; then
  echo "skip Zsh checks (no zsh)"
  exit 0
fi
for module in packages/zsh/dot-zshrc packages/zsh/dot-zprofile packages/zsh/dot-config/zsh/*.zsh; do
  zsh -n "$module"
done
zsh -fc '
  source packages/zsh/dot-config/zsh/30-functions.zsh
  (( $+functions[clipcopy] && $+functions[clippaste] && $+functions[kpodlogs] && $+functions[cproject] ))
'
