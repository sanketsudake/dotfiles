"""Exercise the project picker and Rex layout without changing a user's session."""
from pathlib import Path
import json
import os
import subprocess
import tempfile
import unittest


PROJECT = Path(__file__).resolve().parents[1] / "packages/bin/dot-local/bin/project"


class ProjectTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name).resolve()
        self.repo = self.home / "repo one"
        subprocess.run(["git", "init", "-q", self.repo], check=True)
        self.env = dict(os.environ, HOME=str(self.home), PROJECT_ROOTS=str(self.home),
                        PATH=f"{self.home}:{os.environ['PATH']}")
        for tool in ["codex", "zoxide", "rex"]:
            path = self.home / tool
            path.write_text("#!/bin/sh\nexit 0\n")
            path.chmod(0o755)
        (self.home / "rex").write_text("""#!/usr/bin/env python3
import json, sys
from pathlib import Path
args = sys.argv[1:]
with open(Path.home() / 'calls', 'a') as out:
    print(json.dumps(args), file=out)
state = Path.home() / 'state'
if args[:2] == ['window', 'ls']:
    print(state.read_text() if state.exists() else '{"windows":[]}')
elif args[:2] == ['window', 'new']:
    state.write_text(json.dumps({'windows':[{'label':args[2],'window_id':'id'}]}))
    print('{"block_ids":["initial"]}')
elif args[0] == 'split':
    print('{"block_ids":["side","initial"]}')
""")

    def test_open_and_resume(self):
        config = self.home / ".config/project/layouts.toml"
        config.parent.mkdir(parents=True)
        config.write_text(f'["{self.repo}"]\ntools = ["echo", "two words"]\n')
        for name in [self.repo.name, str(self.repo)]:
            subprocess.run([PROJECT, name], check=True, env=self.env)
        calls = [json.loads(row) for row in (self.home / "calls").read_text().splitlines()]
        self.assertEqual(len(calls), 6)
        self.assertIn(str(self.repo), calls[1])
        self.assertIn("pcodex", calls[1][-1])
        self.assertEqual(calls[2][2], "initial")
        self.assertEqual(calls[3][2], "side")
        self.assertEqual(calls[3][-2:], ["echo", "two words"])
        self.assertEqual(calls[-1], ["focus", "id"])

    def test_disabled_codex_opens_a_shell(self):
        inventory = self.home / ".config/dotfiles/harnesses.json"
        inventory.parent.mkdir(parents=True)
        inventory.write_text(json.dumps({"enabled": {"codex": False}}))
        subprocess.run([PROJECT, self.repo], check=True, env=self.env)
        calls = [json.loads(row) for row in (self.home / "calls").read_text().splitlines()]
        self.assertNotIn("--", calls[1])

    def test_print_does_not_launch(self):
        result = subprocess.check_output([PROJECT, "--print", self.repo], text=True, env=self.env)
        self.assertEqual(result.strip(), str(self.repo))
        self.assertFalse((self.home / "calls").exists())


if __name__ == "__main__":
    unittest.main()
