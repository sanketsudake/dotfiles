#!/usr/bin/env bash
# Check the selected host before bootstrap moves any existing files.
set -eu
for tool in git make curl; do
  command -v "$tool" >/dev/null || { echo "Missing $tool" >&2; exit 1; }
done
case "$(uname -s)" in
  Darwin)
    xcode-select -p >/dev/null
    command -v brew >/dev/null || echo "Homebrew will be installed by bootstrap.sh"
    ;;
  Linux)
    test -r /usr/share/omarchy/default/bash/env-bootstrap && command -v yay >/dev/null ||
      { echo "Omarchy and yay are required" >&2; exit 1; }
    ;;
  *) echo "Unsupported operating system" >&2; exit 1 ;;
esac
if [ -x "$1" ]; then
  "$1" eval --raw ".#homeConfigurations.\"$2\".activationPackage.drvPath" >/dev/null ||
    { echo "Cannot evaluate $2. Check the host and profile in flake.nix." >&2; exit 1; }
  echo "Home Manager profile $2 is available."
else
  echo "Bootstrap will install Nix. Run make setup-check again to verify $2."
fi
