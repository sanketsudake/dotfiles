#!/usr/bin/env python3
"""Regression tests for skill export filtering and baseline merging."""
import importlib.util
import json
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("skills_scan", HERE / "skills-scan.py")
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)

fixture = mod.SKILLS_DIR / "demo-recording" / "scripts" / "fixture"
fails = []
ignored = mod.export_ignore(str(fixture), [".work", "plan-v2.json", "__pycache__"])
if ignored != {".work", "__pycache__"}:
    fails.append(f"fixture dir: ignored {sorted(ignored)}, expected .work and __pycache__")
with tempfile.TemporaryDirectory() as tmp:
    other = Path(tmp) / "some-skill" / "scripts"
    other.mkdir(parents=True)
    (other / ".work").mkdir()
    ignored = mod.export_ignore(str(other), [".work", "run.py", "a.pyc"])
    if ignored != {"a.pyc"}:
        fails.append(f"other dir: ignored {sorted(ignored)}, expected only a.pyc (.work must be exported and scanned)")
    mod.BASELINE_DIR = Path(tmp)
    own = {"scanner_version": "2.14.0", "fingerprints": [{"hash": "example"}]}
    (mod.BASELINE_DIR / "example.json").write_text(json.dumps(own))
    shared = {"rules": [{"id": "LP1"}], "fingerprints": []}
    merged = json.loads(mod.merged_baseline("example", shared, Path(tmp)).read_text())
    if merged != {"version": 2, "rules": shared["rules"], **own}:
        fails.append("merged baseline lost shared rules or versioned fingerprints")
    try:
        mod.merged_baseline("example", {**own, "rules": [], "scanner_version": "2.13.0"}, Path(tmp))
    except ValueError:
        pass
    else:
        fails.append("merged fingerprints from different scanner versions")
if fails:
    print("\n".join("FAIL: " + f for f in fails))
    sys.exit(1)
print("skills-scan export filter and baselines: ok")
