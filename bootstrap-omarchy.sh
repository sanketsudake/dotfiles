#!/usr/bin/env bash
# Omarchy (Arch Linux) bootstrap: zsh via yay -> Determinate Nix -> clone
# dotfiles -> home-manager switch (CLI packages + dotfile links + harness
# links) -> vendored skills -> tools -> zsh login shell -> doctor.
# Idempotent; every step checks first. The macOS counterpart is bootstrap.sh.
#
#   curl -fsSL https://raw.githubusercontent.com/sanketsudake/dotfiles/main/bootstrap-omarchy.sh -o /tmp/bootstrap-omarchy.sh
#   bash /tmp/bootstrap-omarchy.sh
#
# The home config is selected as <user>@<hostname>; on a new machine, add a
# homeConfigurations entry (mkHomeHost + nix/hosts/<host>.nix) before running.
set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/personal/dotfiles}"
DOTFILES_HTTPS="https://github.com/sanketsudake/dotfiles.git"

step() { printf '\n==> %s\n' "$*"; }

[ -r /usr/share/omarchy/default/bash/env-bootstrap ] || {
  echo "this is not an Omarchy install; on macOS use bootstrap.sh" >&2
  exit 1
}

step "Dotfiles repo"
if [ ! -d "$DOTFILES_DIR/.git" ]; then
  mkdir -p "$(dirname "$DOTFILES_DIR")"
  # A longer match overrides any old global GitHub SSH rewrite for this clone.
  git -c "url.$DOTFILES_HTTPS.insteadOf=$DOTFILES_HTTPS" clone "$DOTFILES_HTTPS" "$DOTFILES_DIR"
fi
cd "$DOTFILES_DIR"
echo "ok: $DOTFILES_DIR"

step "System packages (manifests/arch-packages.txt)"
make pacman-install

step "Determinate Nix"
if [ ! -x /nix/var/nix/profiles/default/bin/nix ]; then
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install --no-confirm
fi
# shellcheck disable=SC1091
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
echo "ok: $(nix --version)"

make setup-check

step "Home switch (CLI packages, dotfile links, harness links)"
# home-manager moves any real file at a managed path aside as *.hm-backup
# (make nix-switch passes -b hm-backup); doctor lists the leftovers.
make nix-switch

source scripts/bootstrap-steps.sh
run_step skills-restore

step "Node from nix, not mise"
# Omarchy installs node through mise; nix's nodejs is the one both hosts use.
if command -v mise >/dev/null && mise ls --global --current node 2>/dev/null | grep -q node; then
  mise rm -g node
fi
echo "ok: node from nix"

run_step go-install
run_step npm-install
run_step pipx-install

step "Login shell"
if [ "$(getent passwd "$USER" | cut -d: -f7)" != /usr/bin/zsh ]; then
  chsh -s /usr/bin/zsh
fi
echo "ok: zsh"

run_step doctor
run_step onboarding
finish_bootstrap
