#!/usr/bin/env python3
"""Self-contained expected-ID/status comparator candidate, Python standard library only.

Usage: check-expected.py RESULTS.tsv EXPECTED.json [GROUPS]
GROUPS is a comma-separated subset of assertion prefixes, for example J or H,I,J.
Exit 0 requires an exact selected ID/status match; invalid data or a mismatch exits 1.
This is a separately reviewed candidate, not the frozen v2.7 package comparator.
"""
import json
import math
from pathlib import Path
import sys

STATUSES = frozenset(("PASS", "FAIL"))


def unique_object(pairs):
    value = {}
    for key, item in pairs:
        if key in value:
            raise ValueError(f"duplicate JSON key: {key!r}")
        value[key] = item
    return value


def reject_constant(value):
    raise ValueError(f"nonfinite JSON constant: {value}")


def finite_float(value):
    number = float(value)
    if not math.isfinite(number):
        raise ValueError(f"JSON number exceeds finite float range: {value}")
    return number


def assertion_id(value):
    if not isinstance(value, str) or not value or any(c in value for c in "\t\r\n"):
        raise ValueError("assertion ID must be a nonempty string without TSV delimiters")
    return value


def load_expected(path, selection):
    document = json.loads(
        Path(path).read_text(encoding="utf-8"),
        object_pairs_hook=unique_object,
        parse_constant=reject_constant,
        parse_float=finite_float,
    )
    if not isinstance(document, dict) or not isinstance(document.get("assertions"), list):
        raise ValueError("expected JSON must be an object with an assertions array")
    expected = {}
    for entry in document["assertions"]:
        if not isinstance(entry, dict) or "id" not in entry or "expected" not in entry:
            raise ValueError("each expected assertion requires id and expected fields")
        aid = assertion_id(entry["id"])
        if aid in expected:
            raise ValueError(f"duplicate expected assertion ID: {aid}")
        status = entry["expected"]
        if not isinstance(status, str) or status not in STATUSES:
            raise ValueError(f"invalid expected status for {aid}: {status!r}")
        expected[aid] = status
    if not expected:
        raise ValueError("expected assertions must not be empty")
    if selection is not None:
        parts = [part.strip() for part in selection.split(",")]
        if not all(parts):
            raise ValueError("group selection contains an empty group")
        groups = set(parts)
        available = {aid.split("-", 1)[0] for aid in expected}
        if groups - available:
            raise ValueError(f"unknown assertion groups: {', '.join(sorted(groups - available))}")
        expected = {aid: status for aid, status in expected.items() if aid.split("-", 1)[0] in groups}
    return expected


def load_actual(path):
    actual = {}
    for number, line in enumerate(Path(path).read_text(encoding="utf-8").splitlines(), 1):
        if not line:
            continue
        fields = line.split("\t")
        if len(fields) != 2:
            raise ValueError(f"result line {number} must contain exactly two TSV fields")
        aid, status = fields
        assertion_id(aid)
        if aid in actual:
            raise ValueError(f"duplicate actual assertion ID: {aid}")
        if status not in STATUSES:
            raise ValueError(f"invalid actual status for {aid}: {status!r}")
        actual[aid] = status
    return actual


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    if len(argv) not in (2, 3):
        print("usage: check-expected.py RESULTS.tsv EXPECTED.json [GROUPS]", file=sys.stderr)
        return 2
    try:
        expected = load_expected(argv[1], argv[2] if len(argv) == 3 else None)
        actual = load_actual(argv[0])
    except (OSError, UnicodeError, ValueError) as exc:
        print(f"expected-results comparison FAILED: {exc}")
        return 1
    problems = []
    for aid, wanted in sorted(expected.items()):
        if aid not in actual:
            problems.append(f"MISSING  {aid}: expected {wanted}, not run")
        elif actual[aid] != wanted:
            problems.append(f"MISMATCH {aid}: expected {wanted}, got {actual[aid]}")
    for aid in sorted(actual.keys() - expected.keys()):
        problems.append(f"UNKNOWN  {aid}: ran but not in expected-results.json")
    if problems:
        print("expected-results comparison FAILED:")
        for problem in problems:
            print(" ", problem)
        return 1
    print(f"expected-results comparison OK: {len(expected)} assertions, all as expected")
    return 0


if __name__ == "__main__":
    sys.exit(main())
