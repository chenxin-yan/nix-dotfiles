import hashlib
import json
import os
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from contextlib import closing
from pathlib import Path


class OfflineSync(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.state = self.home / ".t3/userdata"
        self.history = self.home / ".local/share/t3-fast"
        self.cache = self.state / "usage-scan-cache-v21.json"
        self.delta = self.cache.with_suffix(".json.changes")
        self.lock = self.state / "server-owner.sqlite"
        self.transcript = self.home / ".pi/agent/sessions/project/new.jsonl"
        for folder in (self.state, self.history, self.transcript.parent):
            folder.mkdir(parents=True)
        self.lock.touch()
        self.model = "openai-codex/gpt-6.3-astra"
        self.time = "2026-12-19T02:00:00Z"
        with closing(sqlite3.connect(self.state / "statev2.sqlite")) as db:
            db.execute(
                "CREATE TABLE orchestration_v2_projection_provider_threads(payload_json TEXT)"
            )
            ref = {"driver": "pi", "nativeId": str(self.transcript)}
            db.execute(
                "INSERT INTO orchestration_v2_projection_provider_threads VALUES (?)",
                (json.dumps({"nativeThreadRef": ref}),),
            )
            db.commit()

    def run_sync(self, flag="--auto", success=True):
        result = subprocess.run(
            [
                sys.executable,
                "-I",
                "-B",
                str(Path(__file__).with_name("sync.py")),
                flag,
            ],
            env={**os.environ, "HOME": str(self.home)},
            check=False,
            text=True,
            capture_output=True,
        )
        self.assertEqual(result.returncode == 0, success, result.stderr)
        return result.stdout

    def row(self, name):
        key = json.dumps(["pi", name, self.time, self.model], separators=(",", ":"))
        return [1797645600000, 0, 0, 10, 0, 0, 1, 0, key, 1.5, 0, 0]

    def snapshot(self, version, rows):
        entry = {"p": "pi", "r": rows, "t": []}
        return {
            "version": version,
            "baseId": "a",
            "models": [self.model],
            "files": {str(self.transcript): entry},
        }

    def test_lock_and_exact_history_replay(self):
        self.cache = self.state / "usage-scan-cache-v11.json"
        row = self.row("old")
        row[0] = 1797620000000
        raw = json.dumps({row[8]: row[9]}).encode()
        (self.history / "approved.json").write_bytes(raw)
        (self.history / "approved.sha256").write_text(hashlib.sha256(raw).hexdigest())
        data = self.snapshot(11, [row, self.row("unknown")])
        self.cache.write_text(json.dumps(data))
        before = self.cache.read_bytes()
        with closing(sqlite3.connect(self.lock)) as db:
            db.execute("BEGIN EXCLUSIVE")
            self.run_sync()
            self.assertEqual(self.cache.read_bytes(), before)
        self.run_sync()
        row[9:11] = [3.0, 1]
        self.assertEqual(json.loads(self.cache.read_bytes()), data)
        self.run_sync("--apply")
        self.assertEqual(json.loads(self.cache.read_bytes()), data)
        backups = list(self.history.glob("sync-*/" + self.cache.name))
        self.assertEqual(len(backups), 1)
        self.assertEqual(backups[0].read_bytes(), before)

    def test_new_fast_label_only_in_matching_delta(self):
        self.cache.write_text(json.dumps(self.snapshot(21, [])))
        before = self.cache.read_bytes()
        rows = [self.row(name) for name in ("fast", "standard", "unknown")]
        data = self.snapshot(21, rows)
        with self.transcript.open("w") as stream:
            for name, tier in (("fast", "priority"), ("standard", "standard")):
                usage = {"requestedServiceTier": "priority", "serviceTier": tier}
                msg = {
                    "role": "assistant",
                    "provider": "openai-codex",
                    "model": self.model.split("/")[1],
                    "usage": usage,
                }
                print(
                    json.dumps(
                        {
                            "type": "message",
                            "id": name,
                            "timestamp": self.time,
                            "message": msg,
                        }
                    ),
                    file=stream,
                )
        self.delta.write_text(json.dumps({**data, "baseId": "stale"}))
        self.run_sync(success=False)
        self.assertEqual(self.cache.read_bytes(), before)
        self.delta.write_text(json.dumps(data))
        self.run_sync()
        rows[0][10] = 1
        self.assertEqual(json.loads(self.delta.read_bytes()), data)
        self.assertEqual(self.cache.read_bytes(), before)


if __name__ == "__main__":
    unittest.main()
