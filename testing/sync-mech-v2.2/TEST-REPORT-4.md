# TEST-REPORT-4 — sync v2.2 local proof

**Package:** preview sync mechanism v2.2 (`sync-mech/v2.2/`)
**Built:** 2026-12-20 (America/Chicago) / 2026-12-21 UTC, in response to
ChatGPT's independent verification of v2.1 (17 exact helper scenarios:
9 outcomes as expected, **8 unexpected false-successes** — v2.1 NOT
ACCEPTED FOR INSTALLATION; findings F-D17, F-D18, F-D19 HIGH /
CONFIRMED, F-D10a HIGH, F-D13a MEDIUM, F-D16 open half).
**Build authorized by:** Calvin Lee Johns Sr., in plain words, Dec 20,
2026, 21:47 CST: "Approve copying the v2.1 sync package to build v2.2
(edit, run its tests, publish)". The approval covers copying the
v2.1 package into `sync-mech/v2.2/`, editing it there, running its
test harness, and publishing the finished package — given knowingly
after the v2.1 tree tripped a runtime execution-risk check.
**Final harness run:** 2026-12-21T03:57–04:10Z, single run, no
re-runs needed (the first full run was green; there are no earlier
v2.2 attempts to preserve).
**Result: 120 passed, 0 failed. Machine-readable comparison against
`test/expected-results.json`: MATCH.**
**Status: NOT INSTALLED anywhere. Installation requires independent
reproduction by Austin's Muse and ChatGPT first, then Austin's
explicit installation decision.**

## 1. Environment and commands

- bash 5.2.21, git 2.43.0, Python 3.12.3, Info-ZIP zip 3.0 (Linux VM).
- git in this VM is the platform wrapper `hatch-git`: it pins
  `core.hooksPath=/dev/null`, so no git hook can fire here (verified
  during the v2.1 build). Fixtures that need a hook-class event use
  `git`/`python3` test doubles (PATH shims) that produce the identical
  interface-level event and delegate everything else to the real
  binary — the same technique, and the same disclosure, as
  TEST-REPORT-3 (N-D12E, N-D15A/B, and now C-11…C-13).
- Run: `bash test/run-tests-v2.2.sh` (exit 0). Raw output:
  `test/test-run-v2.2.log`. Per-assertion results:
  `test/results-v2.2.tsv`. Expectations: `test/expected-results.json`
  (generated from the harness's own verdict lines, so the
  machine-readable expectations cannot drift from the tests).

## 2. What the suite contains (120 assertions)

| Suite | Count | Content |
|---|---|---|
| BASELINE (B-*) | 13 | v1's original assertions, re-run against v2.2 (scenario (c) carries the documented F-D5 heartbeat adaptation). |
| MAP-39 (M-*) | 26 | The v2 suite's regression/control assertions, re-run against v2.2. |
| NEW (N-*) | 47 | The v2.1 suite's F-D10…F-D16 regressions + concurrent-push + rollback assertions, re-run against v2.2. **B+M+N = the 86 v2.1 assertion mappings, preserved with identical IDs and semantics.** |
| CHATGPT-17 (C-*) | 25 | ChatGPT's 17 independent v2.1 scenarios as first-class fixtures: 17 scenario assertions + 8 defect-proof companions (C-01A, C-03A, C-06A, C-07A, C-08A, C-09A, C-10A, C-11A) that reproduce each false-success against v2.1 itself before the v2.2 correction is asserted. |
| V22 (X-*) | 9 | Package regressions for the v2.2 changes: F-D10a (2), F-D13a (2), F-D16 binding (4), monitoring-failure containment (1). |

## 3. Per-finding fix evidence

- **F-D17 (HIGH) — deploy-verifier fetch discipline.**
  `verify-deploy-v2.2.sh` validates the manifest strictly *before*
  any fetch (exact sha256sum format, non-empty safe paths, no
  duplicates, entry count == the caller-supplied expected count —
  the sync passes the approved tree's file count) and captures
  curl's exit status and the HTTP status independently, hashing a
  body only after both prove a 200 fetch. Evidence: **C-01A**
  reproduces the v2.1 defect (a 404'd file "matched" the zero-byte
  hash; v2.1 verifier exit 0); **C-01** — v2.2 exit 1, the file
  named as `empty.txt (HTTP 404)`; **C-02** — a genuine zero-byte
  file served with HTTP 200 passes (the two cases are distinct);
  **C-03A/C-03** — a manifest whose lines carry no path: v2.1
  "verified" zero files (exit 0), v2.2 refuses it (exit 2);
  **C-04** — duplicate paths refused (exit 2); **C-05** — manifest
  count ≠ expected count refused (exit 2); **C-15** — a complete
  manifest at the expected count passes and the checked count is
  reported. All 86 preserved assertions (incl. the N-D13 full-tree
  suite) pass against the rewritten verifier.
- **F-D18 (HIGH) — freshness semantic consistency.** The status
  record is schema `geaexsmp-sync-status/4`;
  `check-freshness-v2.2.sh` validates consistency, not just
  presence (rules enumerated in its header and in
  FRESHNESS-SPEC.md). Evidence: **C-14** positive control (a fully
  self-consistent VERIFIED /4 record passes); **C-06/C-06A** null
  deployed identity (v2.1 passed it, v2.2 ALARMs); **C-07/C-07A**
  disagreeing SHAs; **C-08/C-08A** `SKIPPED` under
  `--require-deploy` with a fresh carried-forward deploy timestamp
  (v2.1 passed it, v2.2 ALARMs); **C-09/C-09A** VERIFIED with zero
  files checked; **C-10/C-10A** null `run_utc`; **C-17**
  `last_verified_deploy_utc` postdating its own run. The preserved
  N-D14 suite (12 assertions: malformed JSON, missing field,
  PARTIAL, DEPLOY-UNVERIFIED, future/stale timestamps, v2-format
  rejection, three-age reporting, alarm delivery) passes against
  the rewritten checker.
- **F-D19 (HIGH) — the monitor fails closed.** The checker captures
  its Python validator's exit status and enforces a verdict
  protocol (validator exits 0 + exactly one `OK` terminal line, or
  3 + exactly one `ALARM` terminal line; anything else is a
  validator failure → ALARM + delivery + exit 1). Evidence:
  **C-11A** reproduces the v2.1 defect (validator shim exits 7,
  v2.1 checker exits 0); **C-11** — v2.2 ALARMs and delivers via
  ALARM_CMD; **C-12** garbage output ALARMs; **C-13** two
  contradictory verdicts ALARM; **C-16** the genuine validator on
  a valid record passes with no alarm (no false alarms);
  **X-MON1** a failing ALARM_CMD is reported and the alarm still
  stands (exit 1).
- **F-D10a (HIGH) — manifest currency.** `REQUIRED-ASSETS.txt`
  gains `server/index.html` (15 entries); the route also joins the
  sync's mandatory-route gate. Evidence: **X-D10aB** (the entry is
  present), **X-D10aA** (a source missing the server page aborts
  publication, target HEAD + tree untouched). Fixture trees now
  carry 15 files; N-D13E's full-tree count updates 14 → 15.
- **F-D13a (MEDIUM) — both hosts, explicitly.** The sync verifies
  every host in `DEPLOY_BASE_URLS` (the workflow sets both
  authorized hosts) and records a per-host `deploy_hosts`
  attestation; aggregate VERIFIED requires all hosts. Evidence:
  **X-D13aA** (two fresh hosts: 2 × VERIFIED, 15 files each,
  run exit 0); **X-D13aB** (one stale host: aggregate
  DEPLOY-UNVERIFIED, result PARTIAL, exit 3 — and the fresh host's
  VERIFIED recorded as its own fact, not as evidence about the
  stale one). Single-host operation via `DEPLOY_BASE_URL` is
  unchanged (the whole preserved suite exercises it).
- **F-D16 (open half) — approval references bound to records.**
  The sync verifies `APPROVAL_REF` against the approvals registry
  (`approvals/<ref>.approval`, created by a repo writer from the
  LEDGER.md entry — the ledger remains the authority; see
  `approvals/README.md`) before any fetch: the entry must exist,
  name the dispatched reference, name exactly the dispatched SHA,
  be `ACTIVE`, and name an approver. The status record carries
  `approval_verified`. Evidence: **X-D16A** nonexistent reference
  refused (target untouched, F-D16 named in the log); **X-D16B**
  entry approving a different SHA refused; **X-D16C** `REVOKED`
  entry refused; **X-D16D** a verified approval recorded as
  `approval_verified: true`. The preserved N-D16 assertions
  (empty ref refused, ref recorded, workflow requires the input)
  pass unchanged in substance.
  *Design note:* the registry is the owner-controlled model the
  disposition asked to have "established and demonstrated": only
  preview-repo writers can create entries, every entry is a
  commit auditable back to the ledger record it names, and the
  sync needs no secrets and no private-repo token to verify it.
  The alternative (fetching the private collab ledger at sync
  time) would require putting a credential for a private repo
  into the preview repo's workflow — a worse posture than the
  registry's.

## 4. Package identities (SHA-256)

| File | SHA-256 |
|---|---|
| `sync-v2.2.sh` | `48228b8e769b59b5931b669b0ca73b436756a544cd95a64e613648d0456d0c64` |
| `verify-deploy-v2.2.sh` | `9a03a2a160b3482eb79545690790dc7481f50c4a0f60bd1d1c7c2fc13ea1a184` |
| `check-freshness-v2.2.sh` | `4f8d1148d08cdfec74839b9acf0d7a0fd7dd00b40c6cb5cb9963f25aa031acfe` |
| `sync-from-calvin-v2.2.yml` | `4a029b0eeaba6d7f1657d975c7542a0045fdc07b2cb2b9a295ae005cef114b2f` |
| `REQUIRED-ASSETS.txt` | `0ed138dee0298a3495a649649975741668a6556c3df483abaf754c7aaee3bdb0` |

Transfer package: `sync-mech-v2.2-package.zip` (built after this
report; its SHA-256 and the inbox publication commit are recorded
in PROJECT.md, since a file cannot hash itself).

## 5. What is NOT proven here

- Nothing about GitHub Actions, Cloudflare Pages, or the live
  preview hosts: all fixtures are local (synthetic trees, local
  `python3 -m http.server` hosts). Both-host evidence is
  fixture-level, exactly as commissioned.
- The approvals registry is proven as a mechanism (fixtures
  X-D16A…D). No real registry entry exists yet: the first one is
  created at install time, from the first real ledger approval.
- v2.2 is a publisher result. Independent reproduction by Austin's
  Muse and ChatGPT is the open item; installation remains
  Austin's alone.
