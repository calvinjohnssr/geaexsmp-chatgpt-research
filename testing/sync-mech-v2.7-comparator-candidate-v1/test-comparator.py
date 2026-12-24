#!/usr/bin/env python3
"""Focused CLI acceptance and rejection cases for the dependency repair candidate."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile


def doc(*pairs):
    return json.dumps({"assertions": [{"id": aid, "expected": status} for aid, status in pairs]})


BASE = doc(("J-01", "PASS"), ("J-02", "PASS"), ("I-01", "PASS"))
GOOD = "J-01\tPASS\nJ-02\tPASS\n"
CASES = [
    ("selected exact match", BASE, GOOD, "J", 0),
    ("row order does not matter", BASE, "J-02\tPASS\nJ-01\tPASS\n", "J", 0),
    ("full map exact match", BASE, GOOD + "I-01\tPASS\n", None, 0),
    ("multiple groups", BASE, GOOD + "I-01\tPASS\n", "I,J", 0),
    ("explicit matching FAIL expectation", doc(("J-01", "FAIL")), "J-01\tFAIL\n", "J", 0),
    ("blank rows and final no newline", BASE, "\nJ-01\tPASS\n\nJ-02\tPASS", "J", 0),
    ("missing assertion", BASE, "J-01\tPASS\n", "J", 1),
    ("duplicate actual ID same status", BASE, GOOD + "J-01\tPASS\n", "J", 1),
    ("duplicate actual ID different status", BASE, GOOD + "J-01\tFAIL\n", "J", 1),
    ("extra assertion", BASE, GOOD + "J-03\tPASS\n", "J", 1),
    ("unselected assertion is extra", BASE, GOOD + "I-01\tPASS\n", "J", 1),
    ("FAIL against PASS expectation", BASE, GOOD.replace("J-02\tPASS", "J-02\tFAIL"), "J", 1),
    ("PASS against FAIL expectation", doc(("J-01", "FAIL")), "J-01\tPASS\n", "J", 1),
    ("invalid actual status", BASE, GOOD.replace("J-02\tPASS", "J-02\tSKIP"), "J", 1),
    ("invalid expected status", doc(("J-01", "SKIP")), "J-01\tSKIP\n", "J", 1),
    ("boolean expected status", doc(("J-01", True)), "J-01\tPASS\n", "J", 1),
    ("duplicate expected ID", doc(("J-01", "PASS"), ("J-01", "PASS")), "J-01\tPASS\n", "J", 1),
    ("duplicate expected outside selected group", doc(("J-01", "PASS"), ("I-01", "PASS"), ("I-01", "PASS")), "J-01\tPASS\n", "J", 1),
    ("malformed JSON", '{"assertions": [', GOOD, "J", 1),
    ("duplicate top-level JSON key", '{"assertions":[],"assertions":[{"id":"J-01","expected":"PASS"}]}', "J-01\tPASS\n", "J", 1),
    ("duplicate nested JSON key", '{"assertions":[{"id":"J-01","expected":"FAIL","expected":"PASS"}]}', "J-01\tPASS\n", "J", 1),
    ("NaN metadata", BASE[:-1] + ',"extra":NaN}', GOOD, "J", 1),
    ("Infinity metadata", BASE[:-1] + ',"extra":Infinity}', GOOD, "J", 1),
    ("negative Infinity metadata", BASE[:-1] + ',"extra":-Infinity}', GOOD, "J", 1),
    ("numeric overflow metadata", BASE[:-1] + ',"extra":1e999}', GOOD, "J", 1),
    ("missing TSV delimiter", BASE, GOOD.replace("J-02\tPASS", "J-02 PASS"), "J", 1),
    ("extra TSV field", BASE, GOOD.replace("J-02\tPASS", "J-02\tPASS\textra"), "J", 1),
    ("empty results", BASE, "", "J", 1),
    ("empty expected assertions", doc(), "", None, 1),
    ("wrong top-level JSON type", "[]", "", None, 1),
    ("missing expected field", '{"assertions":[{"id":"J-01"}]}', "J-01\tPASS\n", "J", 1),
    ("empty group", BASE, GOOD, "", 1),
    ("unknown group", BASE, "", "Z", 1),
    ("empty group component", BASE, GOOD, "J,", 1),
    ("non-string assertion ID", doc((1, "PASS")), "1\tPASS\n", None, 1),
]


def main():
    checker = Path(__file__).with_name("check-expected.py")
    outcomes = []
    with tempfile.TemporaryDirectory(prefix="gea-v27-comparator-tests-") as temporary:
        root = Path(temporary)
        for name, expected, actual, group, wanted in CASES:
            (root / "expected.json").write_text(expected, encoding="utf-8")
            (root / "actual.tsv").write_text(actual, encoding="utf-8")
            command = [sys.executable, str(checker), str(root / "actual.tsv"), str(root / "expected.json")]
            if group is not None:
                command.append(group)
            run = subprocess.run(command, text=True, capture_output=True, timeout=5)
            outcomes.append({"case": name, "expected_exit": wanted, "actual_exit": run.returncode,
                             "pass": run.returncode == wanted, "stdout": run.stdout.strip(), "stderr": run.stderr.strip()})
    print(json.dumps({"cases": outcomes, "passed": sum(x["pass"] for x in outcomes), "failed": sum(not x["pass"] for x in outcomes)}, indent=2))
    return int(any(not x["pass"] for x in outcomes))


if __name__ == "__main__":
    sys.exit(main())
