"""Correct T3's Pi speed labels. Without flags, preview only."""

import argparse
import hashlib
import json
import os
import shutil
import sqlite3
import tempfile
import time
from contextlib import closing
from pathlib import Path

# TODO: Retire when https://github.com/pingdotgg/t3code/blob/main/packages/provider-pi/src/server/usage.ts
# reads Pi's service tier. Never infer new Fast usage from a model or price.
HOME = Path.home()
STATE = HOME / ".t3/userdata"
PRIVATE = HOME / ".local/share/t3-fast"
LOCK = STATE / "server-owner.sqlite"
RUNTIME = STATE / "server-runtime.json"
MANIFEST = PRIVATE / "approved.json"
DIGEST = PRIVATE / "approved.sha256"
STAMP = PRIVATE / "last-sync"
CUTOFF = 1797628140000  # Approved historical window ends Dec 18, 2026 at 13:09 Pacific.


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def approved_costs():
    if not MANIFEST.exists() and not DIGEST.exists():
        return {}
    raw = MANIFEST.read_bytes()
    require(
        hashlib.sha256(raw).hexdigest() == DIGEST.read_text().strip(),
        "Approval list changed",
    )
    return json.loads(raw)


def recorded_fast(files):
    db_uri = (STATE / "statev2.sqlite").as_uri() + "?mode=ro"
    with closing(sqlite3.connect(db_uri, uri=True)) as db:
        paths = db.execute("""
            SELECT DISTINCT json_extract(payload_json,'$.nativeThreadRef.nativeId')
            FROM orchestration_v2_projection_provider_threads
            WHERE json_extract(payload_json,'$.nativeThreadRef.driver')='pi'
        """).fetchall()
    sessions = (HOME / ".pi/agent/sessions").resolve()
    keys = set()
    for (name,) in paths:
        entry = files.get(name)
        if (
            not entry
            or entry["p"] != "pi"
            or not any(r[0] >= CUTOFF for r in entry["r"] + entry["t"])
        ):
            continue
        path = Path(name).resolve()
        if not path.is_relative_to(sessions) or not path.is_file():
            continue
        with path.open("rb") as stream:
            for line in stream:
                if b'"serviceTier"' not in line or not line.endswith(b"\n"):
                    continue
                item = json.loads(line)
                if item.get("type") != "message":
                    continue
                msg = item["message"]
                if msg.get("role") != "assistant":
                    continue
                usage = msg.get("usage") or {}
                if not all(
                    usage.get(k) in ("priority", "fast")
                    for k in ("requestedServiceTier", "serviceTier")
                ):
                    continue
                model = (
                    msg["provider"] + "/" + (msg.get("responseModel") or msg["model"])
                )
                keys.add(
                    json.dumps(
                        ["pi", item["id"], item["timestamp"], model],
                        separators=(",", ":"),
                        ensure_ascii=False,
                    )
                )
    return keys


def corrections(docs, approved):
    # A matching delta replaces whole files but has its own model and session indexes.
    files = {name: e for doc in docs.values() for name, e in doc["files"].items()}
    fast = recorded_fast(files)
    changed = set()
    updates = {}
    for path, doc in docs.items():
        dirty = False
        for entry in doc["files"].values():
            if entry["p"] != "pi":
                continue
            for row in entry["r"] + entry["t"]:
                require(12 <= len(row) <= 15, "Unexpected Pi cache layout")
                key, cost, speed = row[8:11]
                if key in approved:
                    require(row[0] < CUTOFF, "Historical cutoff mismatch")
                    # Always derive from the frozen original, never from a previous correction.
                    target = [approved[key] * 2, 1]
                    require(
                        [cost, speed] in ([approved[key], 0], target),
                        "Historical cost conflict",
                    )
                elif row[0] >= CUTOFF and key in fast and speed == 0:
                    target = [cost, 1]  # The extension already priced this message.
                else:
                    continue
                require(json.loads(key)[3] == doc["models"][row[1]], "Model mismatch")
                if row[9:11] != target:
                    row[9:11] = target
                    changed.add(key)
                    dirty = True
        if dirty:
            updates[path] = json.dumps(
                doc, ensure_ascii=False, separators=(",", ":"), allow_nan=False
            ).encode()
            require(json.loads(updates[path]) == doc, "Serialization failed")
    return updates, len(changed)


def fingerprint(paths):
    parts = []
    for p in paths:
        require(not p.is_symlink(), "Unexpected symlink")
        if p.exists():
            stat = p.stat()
            parts.append((p.name, stat.st_ino, stat.st_size, stat.st_mtime_ns))
    return json.dumps(parts)


def sync(args):
    if args.auto and (RUNTIME.exists() or not LOCK.exists()):
        return
    # An older-format server can leave a newer, inactive snapshot on disk.
    base = max(
        STATE.glob("usage-scan-cache-v*.json"),
        key=lambda p: p.stat().st_mtime_ns,
        default=None,
    )
    if not base:
        return
    version = {"usage-scan-cache-v11.json": 11, "usage-scan-cache-v21.json": 21}.get(
        base.name
    )
    require(version, "Unsupported T3 cache; check its schema before syncing")
    delta = base.with_suffix(".json.changes")
    paths = [base, delta, MANIFEST, DIGEST]
    signature = fingerprint(paths)
    if args.auto and STAMP.exists() and STAMP.read_text() == signature:
        return
    originals = {base: base.read_bytes()}
    if delta.exists():
        require(version == 21, "Unexpected delta")
        originals[delta] = delta.read_bytes()
    docs = {p: json.loads(raw) for p, raw in originals.items()}
    require(
        all(d["version"] == version for d in docs.values()), "Cache version mismatch"
    )
    if version == 21:
        require(
            docs[base].get("baseId")
            and all(d["baseId"] == docs[base]["baseId"] for d in docs.values()),
            "Cache baseId mismatch",
        )
    updates, count = corrections(docs, approved_costs())
    if not args.auto or count:
        print(f"{count:,} unique Pi requests to update")
    if not args.auto and not args.apply:
        return
    PRIVATE.mkdir(mode=0o700, parents=True, exist_ok=True)
    require(not STAMP.is_symlink(), "Unexpected stamp symlink")
    # Only hold T3's ownership lock for the final check and renames, not transcript scans.
    with (
        tempfile.TemporaryDirectory(dir=STATE) as tmp,
        tempfile.TemporaryDirectory(dir=PRIVATE) as staging,
    ):
        if updates:
            saved = Path(staging) / "backup"
            saved.mkdir()
            for p, raw in originals.items():
                with (saved / p.name).open("xb") as f:
                    f.write(raw)
                    f.flush()
                    os.fsync(f.fileno())
                require(
                    (saved / p.name).read_bytes() == raw, "Backup verification failed"
                )
        for path, raw in updates.items():
            with (Path(tmp) / path.name).open("xb") as f:
                f.write(raw)
                f.flush()
                os.fsync(f.fileno())
        require(not LOCK.is_symlink(), "Unexpected lock path")
        with closing(
            sqlite3.connect(LOCK.as_uri() + "?mode=rw", uri=True, timeout=0)
        ) as db:
            try:
                db.execute("BEGIN EXCLUSIVE")
            except sqlite3.OperationalError as e:
                if args.auto and e.sqlite_errorcode == sqlite3.SQLITE_BUSY:
                    return
                raise
            if RUNTIME.exists() or signature != fingerprint(paths):
                if args.auto:
                    return
                raise SystemExit("T3 active or cache changed; retry after quitting")
            if updates:
                backup = PRIVATE / f"sync-{time.time_ns()}"
                saved.rename(backup)
                for p in updates:
                    os.replace(Path(tmp) / p.name, p)
                print(f"Backup: {backup}")
            stamp = Path(staging) / "stamp"
            stamp.write_text(fingerprint(paths))
            stamp.replace(STAMP)
    if updates:
        for old in sorted(PRIVATE.glob("sync-[0-9]*"))[:-3]:
            if old.is_dir() and old.name[5:].isdigit():
                shutil.rmtree(old)


if __name__ == "__main__":
    os.umask(0o077)
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--apply", action="store_true", help="apply with T3 closed")
    mode.add_argument(
        "--auto", action="store_true", help="skip active or unchanged caches"
    )
    sync(parser.parse_args())
