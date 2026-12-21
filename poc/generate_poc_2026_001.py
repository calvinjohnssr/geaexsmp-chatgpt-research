#!/usr/bin/env python3
"""Deterministic generator for poc-2026-001.bin (GEAEXSMP proof-of-capability
object, connectivity-remediation research section 8 / directive 2.2).

The object is 1,024 bytes: 32 consecutive SHA-256 blocks, where block i is
SHA-256(SEED || ":" || decimal(i)) for i = 0..31, SEED = b"geaexsmp-poc-2026-001".
Anyone can regenerate the object with this script and confirm the bytes are
the intended ones; the object's SHA-256 is pre-registered in the lane filing
that publishes it, before any retrieval attempt.

Usage: python3 generate_poc_2026_001.py [output-path]
"""
import hashlib
import sys

SEED = b"geaexsmp-poc-2026-001"
SIZE = 1024


def generate() -> bytes:
    out = bytearray()
    counter = 0
    while len(out) < SIZE:
        out += hashlib.sha256(SEED + b":" + str(counter).encode("ascii")).digest()
        counter += 1
    return bytes(out[:SIZE])


if __name__ == "__main__":
    path = sys.argv[1] if len(sys.argv) > 1 else "poc-2026-001.bin"
    data = generate()
    with open(path, "wb") as f:
        f.write(data)
    print(f"wrote {len(data)} bytes to {path}")
    print(f"sha256: {hashlib.sha256(data).hexdigest()}")
