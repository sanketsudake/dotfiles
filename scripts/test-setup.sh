#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp" XDG_STATE_HOME="$tmp/state"
export GIT_CONFIG_GLOBAL="$PWD/packages/git/dot-gitconfig"
mkdir -p "$HOME/.config/git" "$HOME/.config/dotfiles" "$HOME/bin"
url=https://github.com/example/test.git
[[ "$(git ls-remote --get-url "$url")" == "$url" ]]
git config --file "$HOME/.config/git/config-local" url.ssh://git@github.com/.insteadOf https://github.com/
[[ "$(git ls-remote --get-url "$url")" == ssh://git@github.com/example/test.git ]]
[[ "$(git -c "url.$url.insteadOf=$url" ls-remote --get-url "$url")" == "$url" ]]

source scripts/bootstrap-steps.sh
step() { :; }
make() { echo "$*" >> "$tmp/steps"; [[ "$1" == doctor ]]; }
finish_bootstrap
run_step skills-restore
run_step tools-install
run_step doctor
if finish_bootstrap 2>"$tmp/errors"; then exit 1; fi
grep -q 'make skills-restore' "$tmp/errors"
grep -q 'make tools-install' "$tmp/errors"
[[ "$(tail -1 "$tmp/steps")" == doctor ]]
unset -f make
echo "setup tests passed"
