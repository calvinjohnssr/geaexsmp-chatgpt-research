#!/usr/bin/env python3
"""check-expected.py — compare harness results against expected-results.json.

Usage: check-expected.py <results.tsv> <expected-results.json> [groups]

Every assertion listed in the expected file must be present in the
results with the expected status, and the results must not contain
assertions the expected file does not know about. Exit 0 on an exact
match; exit 1 (with a diff listing) otherwise.

The optional [groups] argument is a comma-separated list of suite
letters (B,M,N,C,X,R,G,H); when present, only assertions whose ID
prefix (the letter before the first '-') belongs to a listed group
are compared — this backs the harness's grouped execution mode for
short-window environments. Without it, all assertions are compared
(the v2.3 behavior).
"""
import json
import sys


def main() -> int:
    results_path, expected_path = sys.argv[1], sys.argv[2]
    groups = None
    if len(sys.argv) > 3:
        groups = {g.strip() for g in sys.argv[3].split(",") if g.strip()}
    actual = {}
    with open(results_path, encoding="utf-8") as fh:
        for line in fh:
            line = line.rstrip("\n")
            if not line:
                continue
            aid, status = line.split("\t", 1)
            actual[aid] = status
    with open(expected_path, encoding="utf-8") as fh:
        expected_doc = json.load(fh)
    expected = {a["id"]: a["expected"] for a in expected_doc["assertions"]}
    if groups is not None:
        expected = {aid: want for aid, want in expected.items()
                    if aid.split("-", 1)[0] in groups}

    problems = []
    for aid, want in sorted(expected.items()):
        got = actual.get(aid)
        if got is None:
            problems.append(f"MISSING  {aid}: expected {want}, not run")
        elif got != want:
            problems.append(f"MISMATCH {aid}: expected {want}, got {got}")
    for aid in sorted(actual):
        if aid not in expected:
            problems.append(f"UNKNOWN  {aid}: ran but not in expected-results.json")
    if problems:
        print("expected-results comparison FAILED:")
        for p in problems:
            print(" ", p)
        return 1
    print(f"expected-results comparison OK: {len(expected)} assertions, all as expected")
    return 0


if __name__ == "__main__":
    sys.exit(main())
