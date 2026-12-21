#!/usr/bin/env python3
"""check-expected.py — compare harness results against expected-results.json.

Usage: check-expected.py <results.tsv> <expected-results.json>

Every assertion listed in the expected file must be present in the
results with the expected status, and the results must not contain
assertions the expected file does not know about. Exit 0 on an exact
match; exit 1 (with a diff listing) otherwise.
"""
import json
import sys


def main() -> int:
    results_path, expected_path = sys.argv[1], sys.argv[2]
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
