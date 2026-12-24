#!/usr/bin/env python3
"""Stage exact published ZIPs, overlay only this candidate comparator, run group J.

Usage: run-candidate-j.py ARCHIVE_DIRECTORY NEW_OUTPUT_DIRECTORY
No downloads, installs, production calls, or changes to original archives occur.
The output directory must not already exist; failed attempts remain preserved.
"""
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import shutil
import stat
import subprocess
import sys
import time
import zipfile

ARCHIVES = (
    ("geaexsmp-sync-reproduction-bundle-v1-v2.3.zip", 473675, "536f88338e2689c80368f6e5964303e62784255f81c3cf21ac2e553b5a056b78", "."),
    ("sync-mech-v2.4-package.zip", 137256, "4e0753ab57e3ebba2168adc7d58a23d88df387abf5ce62cde07a2fe46d35bb36", "sync-mech/v2.4"),
    ("sync-mech-v2.5-package.zip", 133645, "a303530850552ac8d78ce8bbff03d415b729136d800b5541881268526bcad3ac", "sync-mech/v2.5"),
    ("sync-mech-v2.6-package.zip", 132814, "3b009eeda7a799a3627ec2c81fb4b3a06557e6a086429dba5ba693308bddf54d", "sync-mech/v2.6"),
    ("sync-mech-v2.7-package.zip", 132203, "6c54371de949fa1813f6c2e0e90c8876783e5342f350b52983041fc37ccd71e3", "sync-mech/v2.7"),
)
ORIGINAL_COMPARATOR_SHA256 = "6b70b47320c53cce6f208638dfa29cbb36541212d42f49e11798f8300bfc71c6"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def utc():
    return datetime.now(timezone.utc).isoformat()


def main():
    if len(sys.argv) != 3:
        print(__doc__, file=sys.stderr)
        return 2
    source, output = (Path(x).resolve() for x in sys.argv[1:])
    if output.exists():
        raise ValueError("output already exists; choose a new directory to preserve prior evidence")
    receipts = []
    for name, count, expected, destination in ARCHIVES:
        path = source / name
        if path.stat().st_size != count or digest(path) != expected:
            raise ValueError(f"archive identity mismatch: {name}")
        receipts.append({"file": name, "bytes": count, "sha256": expected})
    output.mkdir(parents=True)
    layout = output / "layout"
    for name, count, expected, destination in ARCHIVES:
        with zipfile.ZipFile(source / name) as archive:
            if archive.testzip() is not None:
                raise ValueError(f"archive CRC failure: {name}")
            for member in archive.infolist():
                path = PurePosixPath(member.filename)
                if path.is_absolute() or ".." in path.parts or stat.S_ISLNK(member.external_attr >> 16):
                    raise ValueError(f"unsafe archive member: {member.filename}")
            archive.extractall(layout / destination)
    manifests = []
    for manifest in [layout / "BUNDLE-MANIFEST.sha256"] + sorted((layout / "sync-mech").glob("v2.*/MANIFEST.sha256")):
        verified = 0
        for line in manifest.read_text().splitlines():
            wanted, name = line.split(maxsplit=1)
            path = manifest.parent / name.lstrip("*")
            if digest(path) != wanted:
                raise ValueError(f"source manifest mismatch: {path}")
            verified += 1
        manifests.append({"file": str(manifest.relative_to(layout)), "verified_files": verified, "sha256": digest(manifest)})
    checker = layout / "sync-mech/v2.7/test/check-expected.py"
    if digest(checker) != ORIGINAL_COMPARATOR_SHA256:
        raise ValueError("unexpected original comparator before overlay")
    candidate = Path(__file__).with_name("check-expected.py")
    shutil.copyfile(candidate, checker)
    receipt = {
        "kind": "CANDIDATE_J_RUN; original published run is separate and remains exit 1",
        "archives": receipts,
        "source_manifests_before_overlay": manifests,
        "source_change": {"file": "sync-mech/v2.7/test/check-expected.py", "old_sha256": ORIGINAL_COMPARATOR_SHA256, "candidate_sha256": digest(candidate)},
        "command": ["bash", "run-tests-v2.7.sh", "J"],
        "groups_executed": ["J"],
        "other_assertions_not_executed": 227,
        "started_utc": utc(),
    }
    env = {"PATH": os.environ["PATH"], "LANG": "C.UTF-8", "LC_ALL": "C.UTF-8", "TZ": "UTC", "GIT_CONFIG_GLOBAL": "/dev/null", "GIT_CONFIG_SYSTEM": "/dev/null", "GIT_TERMINAL_PROMPT": "0"}
    start = time.monotonic()
    try:
        with (output / "candidate-run.log").open("wb") as log:
            run = subprocess.run(receipt["command"], cwd=checker.parent, env=env, stdout=log, stderr=subprocess.STDOUT, timeout=120)
        receipt.update(exit_code=run.returncode, timed_out=False)
    except subprocess.TimeoutExpired:
        receipt.update(exit_code=None, timed_out=True)
    receipt.update(finished_utc=utc(), elapsed_seconds=round(time.monotonic() - start, 3))
    (output / "candidate-run-receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
    shutil.copyfile(checker.parent / "results-v2.7.tsv", output / "candidate-results-v2.7.tsv")
    fixture_dir = output / "fixtures"
    fixture_dir.mkdir()
    fixtures = []
    for path in sorted((checker.parent / "work").glob("j*")):
        if path.is_file():
            shutil.copyfile(path, fixture_dir / path.name)
            fixtures.append({"file": path.name, "bytes": path.stat().st_size, "sha256": digest(path)})
    (output / "fixture-manifest.json").write_text(json.dumps(fixtures, indent=2) + "\n")
    print(json.dumps({"exit_code": receipt["exit_code"], "timed_out": receipt["timed_out"], "elapsed_seconds": receipt["elapsed_seconds"], "candidate_sha256": digest(candidate), "output": str(output)}, indent=2))
    return receipt["exit_code"] if receipt["exit_code"] is not None else 1


if __name__ == "__main__":
    sys.exit(main())
