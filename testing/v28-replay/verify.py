"""Offline replay of GitHub run 51610478493. Only the pinned package supplies executable code."""
import hashlib
import io
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[2]
BASE = "lane-results/v28-grouped-independent/"
RUN = "2519b26e776db6565f43787d875f18b2e6126a21f07d8293ec410224d0b5046e"
PACKAGE = "f1ac3a9f29af4e0320320a517ea85832334e8654e68af024f007f0def69e5aa0"
COUNTS = dict(J=10, B=13, M=26, N=47, C=25, X=9, R=25, G=33, H=38, I=11)


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def pinned(path, identity):
    data = Path(path).read_bytes()
    require(digest(data) == identity, f"wrong SHA-256 for {path}")
    return zipfile.ZipFile(io.BytesIO(data))


def check_rows(raw, expected):
    require(raw.endswith(b"\n") and all(c in (9, 10) or 32 <= c <= 126 for c in raw),
            "invalid TSV encoding or line ending")
    rows = [line.split("\t") for line in raw.decode("ascii").splitlines()]
    require(all(len(row) == 2 for row in rows), "invalid TSV row")
    require(len(rows) == len(expected) and dict(rows) == expected, "ID/status mismatch or duplicate")


def replay(archive, package, tmp):
    receipt = json.loads(archive.read(BASE + "receipt.json"))
    require(receipt["run_id"] == "51610478493" and receipt["job_exit_code"] == 0
            and receipt["commit"] == "59e1a0e9b5c80e09a17852dd1d17dc02b6ed6bf4"
            and receipt["manifest_gate_outcome"] == "pass", "unexpected receipt")
    manifest = archive.read(BASE + "payload-digests.txt")
    require(digest(manifest) == receipt["payload_digest_sha256"], "payload manifest mismatch")
    entries = manifest.decode().splitlines()
    require(len(entries) == receipt["payload_file_count"], "payload count mismatch")
    for line in entries:
        sha, name = line.split("  ", 1)
        require(digest(archive.read(name)) == sha, name)

    def result(name):
        return archive.read(BASE + "results/" + name)

    raw = package.read("test/expected-results.json")
    require(raw == result("expected-results.json"), "expected data changed")
    assertions = json.loads(raw)["assertions"]
    require(len(assertions) == sum(COUNTS.values()), "unexpected assertion count")
    checker = tmp / "check-expected.py"
    checker.write_bytes(package.read("test/check-expected.py"))
    expected = tmp / "expected.json"
    expected.write_bytes(raw)
    actual = tmp / "actual.tsv"
    for group, count in COUNTS.items():
        want = {a["id"]: a["expected"] for a in assertions if a["id"].startswith(group + "-")}
        require(len(want) == count and set(want.values()) == {"PASS"}, group)
        require(result(group + ".exit").strip() == b"0", group + " exit")
        require(result(group + ".log").rstrip().endswith(b"EXPECTED-RESULTS: MATCH"), group + " log")
        rows = result(group + ".tsv")
        check_rows(rows, want)
        actual.write_bytes(rows)
        subprocess.run([sys.executable, "-I", str(checker), str(actual), str(expected), group],
                       check=True, timeout=10, capture_output=True)
    return dict(run=receipt["run_id"], commit=receipt["commit"], artifact_sha256=RUN,
                package_sha256=PACKAGE, payload_files=len(entries), verified=COUNTS,
                total=sum(COUNTS.values()), scope="Archived evidence replay only")


if __name__ == "__main__":
    with pinned(sys.argv[1], RUN) as run, pinned(ROOT / "sync-mech-v2.8-package.zip", PACKAGE) as pkg:
        with tempfile.TemporaryDirectory() as work:
            print(json.dumps(replay(run, pkg, Path(work)), indent=2))
