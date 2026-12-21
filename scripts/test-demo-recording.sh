#!/usr/bin/env bash
# Runs the demo-recording self-test (synthetic fixture, no ASR) when its tools are present,
# and skips cleanly otherwise so `make test` stays green on a machine without ffmpeg or uv.
set -euo pipefail
[ -d "/etc/profiles/per-user/$USER/bin" ] && PATH="/etc/profiles/per-user/$USER/bin:$PATH"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
for t in ffmpeg ffprobe uv python3; do
  command -v "$t" >/dev/null || { echo "skip: $t not installed"; exit 0; }
done
bash "$REPO_ROOT/skills/demo-recording/scripts/selftest.sh"
uv run --with 'pillow>=10' --with numpy "$REPO_ROOT/skills/demo-recording/scripts/test_story.py"
