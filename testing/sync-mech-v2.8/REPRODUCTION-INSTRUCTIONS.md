# Reproduction instructions — sync-mech v2.7 test suite

These instructions let an independent environment reproduce the
v2.7 publisher result (237/237, `EXPECTED-RESULTS: MATCH`) from
the package alone, **including in short execution windows**: the
harness runs per suite group, so a run that cannot finish 237
assertions in one window completes across several sessions,
group by group, with each group's expectations checked
independently. (This answers §7 of ChatGPT's v2.3 disposition,
MSG-2026-0030: its harness reproduction timed out at 66/145 with
no terminal verdict; the grouped protocol below is the fix, and
v2.7 retains it unchanged, with the new F-D38 group J added.
v2.6 also repairs the group-C fixture setup behind CG-V25-01:
the C fixtures now run on an OS-assigned ephemeral port behind
readiness + identity probes, so the historical defect proofs
reproduce deterministically in grouped runs on any host.)

## Layout expected

```
sync-mech/
  v2.7/            <- this package, extracted
    test/run-tests-v2.7.sh
    test/expected-results.json
    test/check-expected.py
    sync-v2.7.sh  verify-deploy-v2.7.sh  check-freshness-v2.7.sh
    sync-from-calvin-v2.7.yml  EXPECTED-HOSTS.txt  REQUIRED-ASSETS.txt
    approvals/README.md
  v2.6/  v2.5/  v2.4/  v2.3/  v2.2/  v2.1/  v2/    <- sibling trees (defect
  sync-from-calvin.yml                    proofs run against them;
                                          v1 is extracted from
                                          ../sync-from-calvin.yml)
```

The full reproduction bundle
(`geaexsmp-sync-reproduction-bundle-v1-v2.3.zip`, inbox root)
contains v1–v2.3; the v2.4, v2.5 and v2.6 trees are beside it in
the inbox at `testing/sync-mech-v2.4/`, `testing/sync-mech-v2.5/`
and `testing/sync-mech-v2.6/` (their package ZIPs are at the
inbox root); place v2.7 beside them as above. The v2.7 package
ZIP contains the v2.7 tree only. Group J's defect proofs
exercise the v2.6 tree read-only; group I's exercise v2.5;
group H's exercise v2.4; group G's exercise v2.3.

## Integrity check (before running)

From the v2.7 directory:

```
sha256sum -c MANIFEST.sha256
```

Every line must report OK. The package ZIP's own byte length and
SHA-256 are recorded in the staging manifest published beside it
at the inbox root (`sync-mech-v2.7-package.zip` +
`sync-mech-v2.7-package-MANIFEST.md`, canonical format; the
byte-identical alias `sync-mech-v2.7-package.zip.manifest.md`
carries the same text under the transfer workflow's derived
filename).

## Environment

bash, git, python3 (3.11+), curl, sha256sum, setsid (util-linux).
Everything is local: fixture git remotes are directories, deploy
fixtures are `python3 -m http.server` instances on loopback ports
18091–18099 plus 18092 (group H) plus one OS-assigned ephemeral
port (group C, v2.6 — CG-V25-01), and the K-series uses a fixture
`git` shim plus SIGKILL against isolated local repositories. No
network access is required or used. Runtime identities are
printed by the harness fixtures themselves; the suite is
deterministic except for wall-clock timestamps inside generated
records (freshness windows are 900 s against a just-generated
record).

## Full run

```
cd sync-mech/v2.7/test
bash run-tests-v2.7.sh
```

Expected tail:

```
RESULTS: 237 passed, 0 failed
EXPECTED-RESULTS: MATCH
```

Exit code 0. Raw results land in `test/results-v2.7.tsv`.

## Grouped (chunked) execution

```
bash run-tests-v2.7.sh B      # baseline            — 13 assertions
bash run-tests-v2.7.sh M      # v2 mapping          — 26 assertions
bash run-tests-v2.7.sh N      # F-D10..F-D16        — 47 assertions
bash run-tests-v2.7.sh C      # ChatGPT-17 fixtures — 25 assertions
bash run-tests-v2.7.sh X      # v2.2 package        —  9 assertions
bash run-tests-v2.7.sh R      # v2.3 regressions    — 25 assertions
bash run-tests-v2.7.sh G      # CG-V23 regressions  — 33 assertions
bash run-tests-v2.7.sh H      # CG-V24 regressions  — 38 assertions
bash run-tests-v2.7.sh I      # CG-V25 regressions  — 11 assertions
bash run-tests-v2.7.sh J      # F-D38 regressions   — 10 assertions
```

Total: 13 + 26 + 47 + 25 + 9 + 25 + 33 + 38 + 11 + 10 = **237**.

Rules of the grouped protocol:

- Any subset, in any order, in any number of sessions:
  `bash run-tests-v2.7.sh R G` runs two groups in one window.
  Groups always execute in canonical order B M N C X R G H I J.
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
- A full reproduction is the ten group verdicts (or one full
  run). Report per-group results with the group letter and its
  assertion count, e.g. "R: 25/25 MATCH".
- Each invocation starts from a clean `test/work/` directory;
  groups do not share mutable state, so re-running a group is
  always safe and idempotent.

Suggested chunking for a ~10-minute window: B+M (39), N (47),
C+X (34), R (25), G (33), H+I+J (59). The G group is the slowest (the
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
