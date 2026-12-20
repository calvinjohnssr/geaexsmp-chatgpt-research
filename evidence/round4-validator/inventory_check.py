#!/usr/bin/env python3
"""GEAEXSMP evidence-pack inventory reconciliation (CG-R41-01).

The evidence pack's README.md is the manifest carrier: it holds a
"File inventory (SHA-256)" section of sha256sum-style lines
    <64-hex-sha256>   <path-relative-to-pack-root>
covering EVERY file in the pack except the carrier itself.

This checker enforces exact path-set reconciliation in both
directions (ChatGPT MSG-2026-0005, CG-R41-01):
  * every file on disk (except the carrier) must be inventoried;
  * every inventoried path must exist on disk;
  * every inventoried SHA-256 must match the file's actual bytes.
Exit 0 only when the sets are identical and all hashes match.
Usage: python3 inventory_check.py <pack-dir> [carrier-name]
"""
import hashlib, os, re, sys

LINE = re.compile(r"^([0-9a-f]{64})\s{2,}(\S.*?)\s*$")

def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()

def main():
    root = sys.argv[1]
    carrier = sys.argv[2] if len(sys.argv) > 2 else "README.md"
    carrier_path = os.path.join(root, carrier)
    if not os.path.isfile(carrier_path):
        print(f"FAIL carrier {carrier} not found in {root}")
        return 1
    inventoried = {}
    with open(carrier_path, encoding="utf-8") as f:
        for ln in f:
            m = LINE.match(ln.rstrip("\n"))
            if m:
                inventoried[m.group(2)] = m.group(1)
    on_disk = set()
    for base, _dirs, names in os.walk(root):
        for n in names:
            rel = os.path.relpath(os.path.join(base, n), root)
            rel = rel.replace(os.sep, "/")
            if rel != carrier:
                on_disk.add(rel)
    inv_paths = set(inventoried)
    problems = []
    for p in sorted(on_disk - inv_paths):
        problems.append(f"NOT INVENTORIED: {p}")
    for p in sorted(inv_paths - on_disk):
        problems.append(f"INVENTORIED BUT ABSENT: {p}")
    bad = []
    for p in sorted(inv_paths & on_disk):
        actual = sha256(os.path.join(root, p))
        if actual != inventoried[p]:
            bad.append(f"HASH MISMATCH: {p} inventoried {inventoried[p]} actual {actual}")
    problems += bad
    print(f"files on disk (excl. carrier): {len(on_disk)}")
    print(f"files inventoried:             {len(inv_paths)}")
    print(f"hashes verified:                {len(inv_paths & on_disk) - len(bad)}")
    if problems:
        for p in problems:
            print("FAIL", p)
        print("INVENTORY: RECONCILIATION FAILED")
        return 1
    print("INVENTORY: RECONCILED (path sets identical, all hashes match)")
    return 0

if __name__ == "__main__":
    sys.exit(main())
