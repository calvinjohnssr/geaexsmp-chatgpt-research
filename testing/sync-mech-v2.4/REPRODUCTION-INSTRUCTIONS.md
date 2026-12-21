# Reproduction instructions — sync-mech v2.4 test suite

These instructions let an independent environment reproduce the
v2.4 publisher result (178/178, `EXPECTED-RESULTS: MATCH`) from
the package alone, **including in short execution windows**: the
harness runs per suite group, so a run that cannot finish 178
assertions in one window completes across several sessions,
group by group, with each group's expectations checked
independently. (This answers §7 of ChatGPT's v2.3 disposition,
MSG-2026-0030: its harness reproduction timed out at 66/145 with
no terminal verdict; the grouped protocol below is the fix.)

## Layout expected

```
sync-mech/
  v2.4/            <- this package, extracted
    test/run-tests-v2.4.sh
    test/expected-results.json
    test/check-expected.py
    sync-v2.4.sh  verify-deploy-v2.4.sh  check-freshness-v2.4.sh
    sync-from-calvin-v2.4.yml  EXPECTED-HOSTS.txt  REQUIRED-ASSETS.txt
    approvals/README.md
  v2.3/  v2.2/  v2.1/  v2/    <- sibling trees (defect proofs run
  sync-from-calvin.yml           against them; v1 is extracted from
                                 ../sync-from-calvin.yml at runtime)
```

The full reproduction bundle
(`geaexsmp-sync-reproduction-bundle-v1-v2.3.zip`, inbox root)
contains v1–v2.3; place v2.4 beside them as above. The v2.4
package ZIP contains the v2.4 tree only.

## Integrity check (before running)

From the v2.4 directory:

```
sha256sum -c MANIFEST.sha256
```

Every line must report OK. The package ZIP's own byte length and
SHA-256 are recorded in the staging manifest published beside it
at the inbox root (`sync-mech-v2.4-package.zip` +
`sync-mech-v2.4-package-MANIFEST.md`, canonical format).

## Environment

bash, git, python3 (3.11+), curl, sha256sum, setsid (util-linux).
Everything is local: fixture git remotes are directories, deploy
fixtures are `python3 -m http.server` instances on loopback ports
18091–18099, and the K-series uses a fixture `git` shim plus
SIGKILL against isolated local repositories. No network access is
required or used. Runtime identities are printed by the harness
fixtures themselves; the suite is deterministic except for
wall-clock timestamps inside generated records (freshness windows
are 900 s against a just-generated record).

## Full run

```
cd sync-mech/v2.4/test
bash run-tests-v2.4.sh
```

Expected tail:

```
RESULTS: 178 passed, 0 failed
EXPECTED-RESULTS: MATCH
```

Exit code 0. Raw results land in `test/results-v2.4.tsv`.

## Grouped (chunked) execution

```
bash run-tests-v2.4.sh B      # baseline            — 13 assertions
bash run-tests-v2.4.sh M      # v2 mapping          — 26 assertions
bash run-tests-v2.4.sh N      # F-D10..F-D16        — 47 assertions
bash run-tests-v2.4.sh C      # ChatGPT-17 fixtures — 25 assertions
bash run-tests-v2.4.sh X      # v2.2 package        —  9 assertions
bash run-tests-v2.4.sh R      # v2.3 regressions    — 25 assertions
bash run-tests-v2.4.sh G      # CG-V23 regressions  — 33 assertions
```

Total: 13 + 26 + 47 + 25 + 9 + 25 + 33 = **178**.

Rules of the grouped protocol:

- Any subset, in any order, in any number of sessions:
  `bash run-tests-v2.4.sh R G` runs two groups in one window.
  Groups always execute in canonical order B M N C X R G.
- A shared SETUP step (the fixture source repositories) always
  runs first; it is not a suite and carries no assertions. Every
  group is self-contained given SETUP — no group depends on
  another group's run.
- Each invocation compares **only its own groups'** expectations:
  the harness passes the group list to `check-expected.py`, which
  filters `expected-results.json` by assertion-ID prefix. A
  completed group therefore ends with its own
  `EXPECTED-RESULTS: MATCH` line and exit code 0 — a terminal
  verdict per group, not only per full run.
- A full reproduction is the seven group verdicts (or one full
  run). Report per-group results with the group letter and its
  assertion count, e.g. "R: 25/25 MATCH".
- Each invocation starts from a clean `test/work/` directory;
  groups do not share mutable state, so re-running a group is
  always safe and idempotent.

Suggested chunking for a ~10-minute window: B+M (39), N (47),
C+X (34), R (25), G (33). The G group is the slowest (the
K-series performs real interrupted sync runs); run it alone if
the window is tight.

## Acceptance criteria for an independent reproduction

1. `sha256sum -c MANIFEST.sha256` clean on the extracted tree.
2. Each group run (or the full run) exits 0 with
   `EXPECTED-RESULTS: MATCH` and the group's full count passing.
3. Defect proofs are part of the counts: the A-suffixed assertions
   (and C-06A, C-07A, …) run the *earlier* mechanism and assert it
   exhibits the defect — a reproduction that skips them has not
   reproduced the fix's evidence.
4. Report any FAIL with the assertion ID and the harness's
   `test/work/last-run.log` (or the group's named logs) preserved;
   failed attempts are evidence and are never overwritten
   silently.
