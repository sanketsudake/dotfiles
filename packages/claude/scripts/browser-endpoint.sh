#!/usr/bin/env bash
# Print the CDP browser WebSocket endpoint of the user's browser (Helium).
#
# Helium is a Chromium fork; its remote-debugging port file is its own, not
# Chrome's, so tools that default to Chrome's path fail with connection_failed.
# The port file appears only after the user enables the toggle at
# helium://inspect/#remote-debugging (no restart; tabs and logins survive).
# That toggle serves no /json discovery, so port-only attach (--cdp 9222,
# --auto-connect) times out; pass this endpoint explicitly instead.
#
# Usage:
#   EP="$(browser-endpoint)" || ask the user to enable the toggle
#   agent-browser --cdp "$EP" --pin-tab tab list
#
# Exit 1 with a message on stderr when the port file is absent.
set -euo pipefail

case "$(uname -s)" in
  Darwin) profile_dir="$HOME/Library/Application Support/net.imput.helium" ;;
  *) profile_dir="${XDG_CONFIG_HOME:-$HOME/.config}/net.imput.helium" ;;
esac
PORT_FILE="${HELIUM_DEVTOOLS_PORT_FILE:-$profile_dir/DevToolsActivePort}"

if [ ! -s "$PORT_FILE" ]; then
  echo "browser-endpoint: no port file at $PORT_FILE" >&2
  echo "browser-endpoint: ask the user to enable helium://inspect/#remote-debugging" >&2
  exit 1
fi

port="$(head -1 "$PORT_FILE")"
path="$(sed -n 2p "$PORT_FILE")"
if ! [[ "$port" =~ ^[0-9]{1,5}$ && "$path" =~ ^/devtools/browser/[a-zA-Z0-9-]+$ ]] || (( 10#$port < 1 || 10#$port > 65535 )); then
  echo "browser-endpoint: invalid DevToolsActivePort file" >&2
  exit 1
fi
echo "ws://127.0.0.1:${port}${path}"
