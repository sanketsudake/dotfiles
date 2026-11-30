"""Merge the Plannotator Stop hook into Codex's user-owned hooks.json."""

import argparse
import json
import os
from pathlib import Path
import shlex
import stat
import tempfile


def configure(path, binary, check):
    try:
        original = path.read_bytes()
    except FileNotFoundError:
        original = None
    config = json.loads(original) if original is not None else {}
    groups = config.setdefault("hooks", {}).setdefault("Stop", [])
    command = shlex.quote(str(binary))
    # Recognize both the upstream installer and the Nix-managed command.
    aliases = {"plannotator", str(binary), command, str(Path.home() / ".nix-profile/bin/plannotator")}
    matches = [
        hook for group in groups if group.get("matcher") in (None, "", "*")
        for hook in group["hooks"] if hook.get("type") == "command" and hook.get("command") in aliases
    ]
    if len(matches) > 1:
        raise ValueError(f"{path} contains multiple Plannotator Stop hooks.")
    desired = {"type": "command", "command": command, "timeout": 345600}
    if matches and desired.items() <= matches[0].items():
        return True
    if check:
        return False
    if path.is_symlink():
        raise ValueError(f"{path} is a symlink. Add the Stop hook to its source.")
    if matches:
        matches[0].update(desired)
    else:
        groups.append({"hooks": [desired]})
    path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as pending:
        temp = Path(pending.name)
    try:
        temp.write_text(json.dumps(config, indent=2, ensure_ascii=False) + "\n")
        if original is not None:
            temp.chmod(stat.S_IMODE(path.stat().st_mode))
        if (path.read_bytes() if path.exists() else None) != original:
            raise ValueError(f"{path} changed during activation. Retry the switch.")
        os.replace(temp, path)
    finally:
        temp.unlink(missing_ok=True)
    return True


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("path", type=Path)
    parser.add_argument("binary", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    try:
        ok = configure(args.path, args.binary, args.check)
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as error:
        parser.exit(1, f"Cannot configure Codex Plannotator hook: {error}\n")
    raise SystemExit(0 if ok else 1)
