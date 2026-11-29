#!/usr/bin/env bash
# Test discovery without connecting to a browser or raising a consent prompt.
set -euo pipefail
helper="$(dirname "$0")/../packages/claude/scripts/browser-endpoint.sh"
fixture="$(mktemp -d)"
trap 'rm -rf "$fixture"' EXIT
export HELIUM_DEVTOOLS_PORT_FILE="$fixture/DevToolsActivePort"

reject() {
  if "$helper" >"$fixture/output" 2>/dev/null || [[ -s "$fixture/output" ]]; then
    echo "invalid port file produced an endpoint" >&2
    exit 1
  fi
}

reject
for port in 0 65536 invalid; do
  printf '%s\n/devtools/browser/abcd-1234\n' "$port" > "$HELIUM_DEVTOOLS_PORT_FILE"
  reject
done
printf '9222\n' > "$HELIUM_DEVTOOLS_PORT_FILE"
reject
printf '9222\n/devtools/browser/abcd-1234' > "$HELIUM_DEVTOOLS_PORT_FILE"
[[ "$("$helper")" == "ws://127.0.0.1:9222/devtools/browser/abcd-1234" ]]
