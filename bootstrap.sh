#!/usr/bin/env bash
# Minimal setup: Xcode CLT, checkout, and personal Git identity.
# Full setup: Xcode CLT -> clone dotfiles -> Homebrew -> Determinate Nix
# -> darwin-rebuild switch (packages + dotfile links + macOS defaults in one
# shot) -> harness links -> tools -> doctor. Idempotent; every step checks first.
#
# Preferred invocation (sudo prompts clash with curl|bash sharing stdin):
#   curl -fsSL https://raw.githubusercontent.com/sanketsudake/dotfiles/main/bootstrap.sh -o /tmp/bootstrap.sh
#   bash /tmp/bootstrap.sh
#
# For full setup the host name selects the darwinConfigurations entry; add
# an entry for its LocalHostName in flake.nix (mkDarwinHost) before running.
set -euo pipefail

case "${1:-}" in
  ""|--full) profile=full ;;
  --minimal) profile=minimal ;;
  *) echo "Usage: bash bootstrap.sh [--minimal|--full]" >&2; exit 2 ;;
esac
if [ "$#" -gt 1 ]; then
  echo "Usage: bash bootstrap.sh [--minimal|--full]" >&2
  exit 2
fi

if [ "$(uname -s)" != Darwin ]; then
  echo "bootstrap.sh is macOS-only; on Omarchy (Arch Linux) run bootstrap-omarchy.sh" >&2
  exit 1
fi

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/personal/dotfiles}"
DOTFILES_SSH="git@github.com:sanketsudake/dotfiles.git"
DOTFILES_HTTPS="https://github.com/sanketsudake/dotfiles.git"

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

step "Dotfiles repo"
# Minimal setup uses HTTPS so a new Mac can start before SSH keys exist.
if [ ! -d "$DOTFILES_DIR/.git" ]; then
  mkdir -p "$(dirname "$DOTFILES_DIR")"
  if [ "$profile" = minimal ]; then
    GIT_CONFIG_GLOBAL=/dev/null git clone "$DOTFILES_HTTPS" "$DOTFILES_DIR"
  else
    git clone "$DOTFILES_SSH" "$DOTFILES_DIR" 2>/dev/null \
      || GIT_CONFIG_GLOBAL=/dev/null git clone "$DOTFILES_HTTPS" "$DOTFILES_DIR"
  fi
fi
cd "$DOTFILES_DIR"
echo "ok: $DOTFILES_DIR"

if [ "$profile" = minimal ]; then
  identity="$(pwd -P)/packages/git/dot-config/git/config-personal"
  if ! git config --local --get-all include.path | grep -Fxq -- "$identity"; then
    git config --local --add include.path "$identity"
  fi
  echo "Minimal setup complete. Personal Git identity enabled for this checkout."
  exit 0
fi

NIX_HOST="$(scutil --get LocalHostName)"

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
if [ -x /run/current-system/sw/bin/darwin-rebuild ]; then
  make nix-switch
else
  # First activation: darwin-rebuild is not on the system yet; build the
  # pinned system from the flake and use its own darwin-rebuild.
  nix build "$DOTFILES_DIR#darwinConfigurations.$NIX_HOST.system"
  sudo ./result/sw/bin/darwin-rebuild switch --flake "$DOTFILES_DIR#$NIX_HOST"
  make home-switch
fi
if [ -d "$backup_dir" ]; then
  echo "!! Pre-existing files were moved to $backup_dir — port anything you need"
  echo "!! into ~/.config/zsh/90-local.zsh (untracked local file), then delete the backup."
fi

step "AI harness (claude profiles + pi)"
make skills-materialize harness-link || {
  echo "!! harness link failed (skills materialize needs network)."
  echo "!! Re-run: make skills-materialize harness-link"
}

step "Tools (go/npm/pipx manifests)"
# Home Manager's Node.js is available after the switch above.
make tools-install || true

step "Helium browser defaults"
make macos-apply || true

step "Doctor"
make doctor || true

cat <<'EOF'

Bootstrap complete. Manual steps that need your credentials:
  1. gh auth login
  2. atuin login   (history sync)
  3. git lfs install
  4. App Store sign-in, then: make nix-switch   (installs the mas apps)
  5. Restore any machine-private ~/.ssh/config entries (host aliases, keys).
  6. Open a new terminal so zsh picks up the managed config.
EOF
