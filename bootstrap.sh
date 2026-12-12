#!/usr/bin/env bash
# New-Mac bootstrap: Xcode CLT -> Homebrew -> Determinate Nix -> clone dotfiles
# -> darwin-rebuild switch (packages + dotfile links + macOS defaults in one
# shot) -> harness links -> tools -> doctor. Idempotent; every step checks first.
#
# Preferred invocation (sudo prompts clash with curl|bash sharing stdin):
#   curl -fsSL https://raw.githubusercontent.com/sanketsudake/dotfiles/main/bootstrap.sh -o /tmp/bootstrap.sh
#   bash /tmp/bootstrap.sh
#
# The host name selects the darwinConfigurations entry; on a new machine, add
# an entry for its LocalHostName in flake.nix (macHosts) before running.
set -euo pipefail

if [ "$(uname -s)" != Darwin ]; then
  echo "bootstrap.sh is macOS-only; on Omarchy (Arch Linux) run bootstrap-omarchy.sh" >&2
  exit 1
fi

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/personal/dotfiles}"
DOTFILES_HTTPS="https://github.com/sanketsudake/dotfiles.git"
NIX_HOST="$(scutil --get LocalHostName)"

step() { printf '\n==> %s\n' "$*"; }

# Load brew into this shell from whichever prefix exists (Apple Silicon/Intel).
brew_env() {
  local p
  for p in /opt/homebrew /usr/local; do
    if [ -x "$p/bin/brew" ]; then
      eval "$("$p/bin/brew" shellenv)"
      return 0
    fi
  done
  return 1
}

step "Xcode Command Line Tools"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  echo "CLT install dialog opened — finish it, then re-run this script."
  exit 0
fi
echo "ok: $(xcode-select -p)"

step "Homebrew"
# nix-darwin's homebrew module drives brew but does not install it.
if ! brew_env; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  brew_env
fi
echo "ok: $(brew --prefix)"

step "Determinate Nix"
if [ ! -x /nix/var/nix/profiles/default/bin/nix ]; then
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install --no-confirm
fi
# shellcheck disable=SC1091
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
echo "ok: $(nix --version)"

step "Dotfiles repo"
if [ ! -d "$DOTFILES_DIR/.git" ]; then
  mkdir -p "$(dirname "$DOTFILES_DIR")"
  # A longer match overrides any old global GitHub SSH rewrite for this clone.
  git -c "url.$DOTFILES_HTTPS.insteadOf=$DOTFILES_HTTPS" clone "$DOTFILES_HTTPS" "$DOTFILES_DIR"
fi
cd "$DOTFILES_DIR"
echo "ok: $DOTFILES_DIR"

make setup-check

# Check the host and build the first system before moving any shell files.
darwin_rebuild=/run/current-system/sw/bin/darwin-rebuild
if [ ! -x "$darwin_rebuild" ]; then
  step "Build first system for $NIX_HOST"
  nix build "$DOTFILES_DIR#darwinConfigurations.$NIX_HOST.system"
fi

step "System switch (packages, dotfile links, macOS defaults)"
# Move any pre-existing real file at a managed path aside so home-manager
# links cleanly. End state: the repo's configs live, originals preserved.
backup_dir="$HOME/.dotfiles-backup-$(date +%s)"
while IFS= read -r rel; do
  target="$HOME/$rel"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    mkdir -p "$backup_dir/$(dirname "$rel")"
    mv "$target" "$backup_dir/$rel"
    echo "moved aside: ~/$rel -> $backup_dir/$rel"
  fi
done < <(scripts/managed-targets.sh)
# Stock /etc shell files block nix-darwin's managed copies on first switch.
for f in /etc/zshenv /etc/zprofile /etc/zshrc /etc/bashrc; do
  if [ -f "$f" ] && [ ! -L "$f" ]; then
    sudo mv "$f" "$f.before-nix-darwin"
    echo "moved aside: $f -> $f.before-nix-darwin"
  fi
done
if [ -x "$darwin_rebuild" ]; then
  make nix-switch
else
  sudo ./result/sw/bin/darwin-rebuild switch --flake "$DOTFILES_DIR#$NIX_HOST"
  make home-switch
fi
if [ -d "$backup_dir" ]; then
  echo "!! Pre-existing files were moved to $backup_dir — port anything you need"
  echo "!! into ~/.config/zsh/90-local.zsh (untracked local file), then delete the backup."
fi

source scripts/bootstrap-steps.sh
run_step skills-restore
run_step herdr-install

run_step go-install
run_step npm-install
run_step pipx-install
run_step macos-apply

run_step doctor
run_step onboarding
finish_bootstrap
