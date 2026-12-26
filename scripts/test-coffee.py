"""Exercise coffee with isolated state. Use real sleep assertions only on macOS."""
import io
import json
import os
from pathlib import Path
import runpy
import subprocess
import sys
import tempfile
import time
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
COFFEE = ROOT / "packages/bin/dot-local/bin/coffee"
api = runpy.run_path(str(COFFEE))


class Coffee(unittest.TestCase):
    def test_duration(self):
        parse = api["duration"]
        for value, expected in [("1h30m5s", 5405), ("08m", 480), ("90", 90)]:
            self.assertEqual(parse(value), expected)
        for value in ["", "0", "-1", "1h30", "1m1m", "2+2", "x3s", "999999999h"]:
            with self.assertRaises(ValueError):
                parse(value)

    def test_countdown(self):
        timer = dict(name="manual", identity="stamp", pid=123, display=False,
                     started=100, expires=200, target=None)
        with patch("time.time", return_value=125), patch("sys.stdout", new_callable=io.StringIO) as out:
            api["show"]([timer], True)
            row, = json.loads(out.getvalue())
            self.assertEqual(row["elapsed"], 25)
            self.assertEqual(row["remaining"], 75)
        with patch("time.time", return_value=125), patch("sys.stdout", new_callable=io.StringIO) as out:
            api["show"]([timer], False)
            self.assertIn("1m 15s left", out.getvalue())

    def test_reused_pid(self):
        with patch.dict(api["stop"].__globals__, identity=lambda pid: "new"), patch("os.kill") as kill:
            api["stop"]({"pid": 123, "identity": "old"})
            kill.assert_not_called()

    @unittest.skipUnless(sys.platform == "darwin", "macOS power assertions")
    def test_sessions(self):
        with tempfile.TemporaryDirectory() as tmp:
            env = dict(os.environ, XDG_STATE_HOME=tmp)

            def coffee(*args):
                return subprocess.check_output([COFFEE, *args], env=env, text=True)

            def sessions(count):
                for _ in range(30):
                    rows = json.loads(coffee("status", "--json"))
                    if len(rows) == count:
                        return rows
                    time.sleep(.1)
                self.fail(rows)

            proc = subprocess.Popen([COFFEE, "run", "sleep", "30"], env=env)
            try:
                coffee("-d", "1m")
                coffee("extend", "1m")
                timer = next(row for row in sessions(2) if row["name"] == "manual")
                self.assertTrue(timer["display"])
                self.assertGreater(timer["remaining"], 60)
                coffee("stop")
                self.assertEqual(sessions(1)[0]["target"], proc.pid)
                coffee("stop", "--all")
                sessions(0)
                self.assertIsNone(proc.poll())
                coffee("watch", str(proc.pid))
                sessions(1)
                proc.terminate()
                proc.wait()
                sessions(0)
            finally:
                proc.terminate()
                proc.wait()
                coffee("stop", "--all")


if __name__ == "__main__":
    unittest.main()
