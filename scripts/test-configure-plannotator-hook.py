"""Check the Codex hook migration against disposable user configurations."""

import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


class CodexHookTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.path = Path(temp.name) / ".codex" / "hooks.json"
        self.path.parent.mkdir()
        self.binary = str(Path(temp.name) / "bin" / "plannotator")

    def run_setup(self, *args):
        script = Path(__file__).with_name("configure-plannotator-hook.py")
        return subprocess.run([sys.executable, script, self.path, self.binary, *args],
                              capture_output=True, text=True).returncode

    def test_fresh_install_and_read_only_check(self):
        self.assertEqual(self.run_setup("--check"), 1)
        self.assertFalse(self.path.exists())
        self.assertEqual(self.run_setup(), 0)
        self.assertEqual(self.run_setup("--check"), 0)
        initial = self.path.stat()
        self.assertEqual(self.run_setup(), 0)
        self.assertEqual(self.path.stat().st_ino, initial.st_ino)
        self.assertEqual(initial.st_mode & 0o777, 0o600)

    def test_upstream_hook_and_unrelated_hooks(self):
        rex = [{"hooks": [{"type": "command", "command": "rex session-start"}]}]
        other = {"type": "command", "command": "echo done"}
        hook = {"type": "command", "command": "plannotator", "statusMessage": "Review"}
        hooks = {"SessionStart": rex, "Stop": [{"hooks": [other, hook]}]}
        self.path.write_text(json.dumps({"hooks": hooks, "description": "user hooks"}))
        self.assertEqual(self.run_setup(), 0)
        hook.update(command=self.binary, timeout=345600)
        self.assertEqual(json.loads(self.path.read_text()), {"hooks": hooks, "description": "user hooks"})

    def test_invalid_config_is_preserved(self):
        for value in ("", "{", '{"hooks":{"Stop":{}}}'):
            self.path.write_text(value)
            self.assertEqual(self.run_setup(), 1)
            self.assertEqual(self.path.read_text(), value)


if __name__ == "__main__":
    unittest.main()
