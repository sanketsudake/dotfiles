#!/usr/bin/env python3
"""Add project, context and quota information to ccusage's Codex MCP footer."""

import json
import os
import re
import subprocess
import sys
import time
from functools import lru_cache
from pathlib import Path


@lru_cache(maxsize=1)
def project_label(cwd, refresh):
    """Refresh Git state every five seconds, including after a branch switch."""
    try:
        git = subprocess.run(
            ["git", "-C", cwd, "rev-parse", "--show-toplevel", "--abbrev-ref", "HEAD"],
            capture_output=True, text=True, timeout=0.2, check=True,
        )
        root, branch = git.stdout.splitlines()
        return f"{Path(root).name} · {branch}"
    except (OSError, subprocess.SubprocessError, ValueError):
        return Path(cwd).name or cwd


def details(state):
    thread = state.get("thread", {})
    fields = []
    if cwd := thread.get("workspace", {}).get("cwd"):
        fields.append(project_label(cwd, int(time.monotonic() // 5)))
    used = thread.get("usage", {}).get("context", {}).get("used_percentage")
    if used is not None:
        fields.append(f"context {used:.0f}%")
    for quota in state.get("account", {}).get("rate_limits", []):
        if quota["limit_id"] != "codex":
            continue
        for key in ("primary_limit", "secondary_limit"):
            window = quota.get(key)
            if window and (minutes := window.get("window_minutes")):
                label = {300: "5h", 10080: "7d"}.get(minutes, f"{minutes}m")
                fields.append(f"{label} {max(0, 100 - window['used_percent']):.0f}% left")
        break
    return " · ".join(fields)


def add_details(request, reply):
    state = request["params"].get("_meta", {}).get("com.openai/codex-statusline-state", {})
    for resource in reply.get("result", {}).get("contents", []):
        usage = json.loads(resource["text"])
        if usage is None or not (line := details(state)):
            continue
        version = re.match(r"(\d+)\.(\d+)", state.get("app", {}).get("cli_version", ""))
        if version and tuple(map(int, version.groups())) >= (0, 174):
            footer = {
                "type": "col",
                "props": {"gap": 0},
                "children": [
                    {"type": "text", "children": [usage]},
                    {"type": "text", "children": [line]},
                ],
            }
        else:
            footer = f"{usage} | {line}"
        resource["text"] = json.dumps(footer, ensure_ascii=False)


def main():
    # ccusage owns the MCP handshake, thread selection and background cost cache.
    with subprocess.Popen(
        ["ccusage", "codex", "statusline", "--mcp"],
        env={**os.environ, "CCUSAGE_TELEMETRY_DISABLED": "1"},
        stdin=subprocess.PIPE, stdout=subprocess.PIPE,
    ) as provider:
        try:
            for raw in sys.stdin.buffer:
                provider.stdin.write(raw)
                provider.stdin.flush()
                request = json.loads(raw)
                if "id" not in request:
                    continue
                response = provider.stdout.readline()
                if not response:
                    break
                if request.get("method") == "resources/read":
                    reply = json.loads(response)
                    add_details(request, reply)
                    response = json.dumps(reply).encode() + b"\n"
                sys.stdout.buffer.write(response)
                sys.stdout.buffer.flush()
        finally:
            provider.stdin.close()


if __name__ == "__main__":
    main()
