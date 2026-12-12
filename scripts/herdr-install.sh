#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/harness-settings.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Herdr also edits settings.json/config.json. Generate in isolation so the
# installer cannot follow a Home Manager link back into the checkout.
install_hook() {
  local agent="$1" dir="$2" file="$2/herdr-agent-state.sh"
  harness_enabled "$agent" || return 0
  local dest="$HOME/$file"
  if [[ -L "$HOME/${dir%/*}" || -L "$HOME/$dir" || -L "$dest" ]]; then
    echo "Refusing to install through a symlink: $dest" >&2
    return 1
  fi
  mkdir -p "$tmp/$dir"
  HOME="$tmp" XDG_CONFIG_HOME="$tmp/.config" herdr integration install "$agent" >/dev/null
  local src="$tmp/$file"
  [[ -s "$src" && -x "$src" ]] || { echo "No executable hook for $agent" >&2; return 1; }
  if [[ -e "$dest" ]]; then
    if [[ ! -f "$dest" ]] || ! cmp -s "$src" "$dest"; then
      echo "Preserved different hook at $dest. Review it before replacing it." >&2
      return 1
    fi
    [[ -x "$dest" ]] || chmod u+x "$dest"
  else
    mkdir -p "$HOME/$dir"
    install -m 755 "$src" "$dest"
  fi
  echo "$agent hook ready"
}

install_hook copilot .copilot/hooks
install_hook devin .config/devin
