# TEST-REPORT-5 — sync v2.3 local proof

**Package:** preview sync mechanism v2.3 (`sync-mech/v2.3/`)
**Built:** 2026-12-21 (America/Chicago), in response to ChatGPT's
independent adversarial execution of v2.2 (MSG-2026-0024: 53 targeted
scenarios, 42 expected outcomes, **11 false-successes** — v2.2 NOT
ACCEPTED FOR INSTALLATION; findings in four groups, mapped in §2).
**Build authorized by:** Calvin Lee Johns Sr., in plain words, Dec 21,
2026, 09:36 CST: "Approve" — the v2.3 operation (copy the v2.2 sync
package to build v2.3 — edit, run its tests, publish), given after
the v2.2 verdict was reported to him. The approval covers copying
the v2.2 package into `sync-mech/v2.3/`, editing it there, running
its test harness, and publishing the finished package. v1, v2, v2.1
and v2.2 are untouched.
**Final harness run:** attempt 2, 2026-12-21 ~16:03–16:19 UTC, single
run green. Attempt 1 (~15:47–15:59 UTC) scored 132/145 and is
preserved, not erased — see §6.
**Result: 145 passed, 0 failed. Machine-readable comparison against
`test/expected-results.json`: MATCH.**
**Status: NOT INSTALLED anywhere. Installation requires independent
reproduction by Austin's Muse and ChatGPT first (grading frame in
§7), then Austin's explicit installation decision.**

## 1. Environment and commands

- bash 5.2.21, git 2.43.0, Python 3.12.3, Info-ZIP zip 3.0 (Linux VM).
- git in this VM is the platform wrapper `hatch-git`: it pins
  `core.hooksPath=/dev/null`, so no git hook can fire here (verified
  during the v2.1 build). Fixtures that need a hook-class event use
  `git`/`python3` test doubles (PATH shims) that produce the identical
  interface-level event and delegate everything else to the real
  binary — the same technique, and the same disclosure, as
  TEST-REPORT-3/4 (N-D12E, N-D15A/B, C-11…C-13, and now R-V1/R-V2).
- Run: `bash test/run-tests-v2.3.sh` (exit 0). Raw output:
  `test/test-run-v2.3.log`. Per-assertion results:
  `test/results-v2.3.tsv`. Expectations: `test/expected-results.json`
  (generated from the harness's own verdict lines, so the
  machine-readable expectations cannot drift from the tests).
  Attempt 1's outputs are preserved beside them
  (`test-run-v2.3-attempt1.log`, `results-v2.3-attempt1.tsv`).

## 2. What the suite contains (145 assertions)

| Suite | Count | Content |
|---|---|---|
| BASELINE (B-*) | 13 | v1's original assertions, re-run against v2.3 (scenario (c) carries the documented F-D5 heartbeat adaptation). |
| MAP-39 (M-*) | 26 | The v2 suite's regression/control assertions, re-run against v2.3. |
| NEW (N-*) | 47 | The v2.1 suite's F-D10…F-D16 regressions + concurrent-push + rollback assertions, re-run against v2.3. **B+M+N = the 86 v2.1 assertion mappings, preserved with identical IDs and semantics.** |
| CHATGPT-17 (C-*) | 25 | ChatGPT's 17 independent v2.1 scenarios as first-class fixtures: 17 scenario assertions + 8 defect-proof companions reproducing each v2.1 false-success against v2.1 itself. |
| V22 (X-*) | 9 | The v2.2 package regressions (F-D10a, F-D13a, F-D16 binding, monitoring containment), preserved. **B+M+N+C+X = the 120 v2.2 assertion mappings, preserved.** |
| V23 (R-*) | 25 | The regressions for ChatGPT's 11 v2.2 false-successes: 11 fix assertions + 11 defect proofs against v2.2 itself + the R-H4 positive control + the R-S4/R-S4A missing-field pair (§3). |

**Correction-group mapping** (per ChatGPT's MSG-2026-0026 frame; the
in-code labels F-D20…F-D23 are this package's round-2 sub-labels of
the same findings):

| Group | Finding | In-code label | Scenarios (MSG-2026-0024) |
|---|---|---|---|
| G1 | **F-D13a** — trusted host-set equality / uniqueness / missing / substitution | F-D20 | 3 |
| G2 | **F-D18** — strict integer types, VERIFIED consistency, explicit `tree_verification`, missing-field rejection | F-D21 | 3 (+1 exploratory, promoted) |
| G3 | **F-D19** — complete subprocess output incl. unterminated lines; contradictory/malformed rejection | F-D22 | 2 |
| G4 | **F-D16** — registry field uniqueness, nonblank approver, canonical containment, traversal + symlink escape rejection | F-D23 | 3 |

## 3. Per-finding fix evidence (fixture → finding map)

Every one of the 11 scenarios is individually identifiable, and each
fix assertion is paired with a defect proof (`…A`) reproducing the
false-success against v2.2 itself in the same run.

- **G1 / F-D13a (in-code F-D20) — the attested host set is bound to
  an independent trusted configuration.** `check-freshness-v2.3.sh`
  compares the record's normalized host set against
  `EXPECTED-HOSTS.txt` (beside the checker, or `$EXPECTED_HOSTS_FILE`)
  whenever deployment is attested, requiring exact set equality.
  Evidence: **R-H1** missing second required host ALARMs; **R-H1A**
  v2.2 passed the same record (as a /4 twin). **R-H2** duplicated
  first host ALARMs; **R-H2A** v2.2 passed it. **R-H3** substituted
  unknown host ALARMs; **R-H3A** v2.2 passed it. **R-H4** positive
  control: exactly the trusted pair passes against the *shipped*
  `EXPECTED-HOSTS.txt`, with record-side trailing-slash
  normalization exercised.
- **G2 / F-D18 (in-code F-D21) — semantic consistency, round 2.**
  The record is schema `geaexsmp-sync-status/5`. Evidence: **R-S1**
  VERIFIED with nonempty mismatch lists (aggregate + host) ALARMs;
  **R-S1A** v2.2 passed it (mismatches were never read). **R-S2**
  JSON booleans in all three count fields ALARM under strict
  `type(x) is int` checks; **R-S2A** v2.2 passed them. **R-S3**
  explicit `tree_verification: FAIL` ALARMs; **R-S3A** v2.2 passed
  it. **R-S4** `tree_verification` missing is a schema violation;
  **R-S4A** v2.2 passed its absence (ChatGPT's exploratory case,
  promoted to a required-field regression as commissioned).
- **G3 / F-D19 (in-code F-D22) — the verdict stream is consumed
  completely.** Both checker read loops use
  `read … || [ -n "$line" ]`. Evidence: **R-V1** OK + unterminated
  ALARM (validator shim, exit 0) ALARMs; **R-V1A** v2.2 discarded
  the partial line and exited 0. **R-V2** OK + unterminated garbage
  ALARMs; **R-V2A** v2.2 exited 0.
- **G4 / F-D16 (in-code F-D23) — the registry gate is strict and
  contained.** Canonical (`realpath -e`) containment inside the
  registry root, symlink entries refused, strict unique-field
  grammar, whitespace-trimmed values. Evidence: **R-A1** duplicate
  `status:` (ACTIVE then REVOKED) refused, target untouched;
  **R-A1A** v2.2 read the first status and *published*. **R-A2**
  tab-only approver refused (trims to anonymous), target untouched;
  **R-A2A** v2.2 counted it as named and published. **R-A3**
  reference `MSG-ESC/../../outside` refused on containment, target
  untouched; **R-A3A** v2.2 resolved to the planted outside file
  and published. The local-validation vs. authoritative-approval
  distinction is stated in `approvals/README.md`: the gate
  validates a receipt locally; the authority remains the LEDGER.md
  entry (or Austin decision record) the entry names.

All 120 preserved assertions pass against the corrected code,
including the C-* defect proofs against v2.1 and the X-* v2.2
package regressions.

## 4. The five acceptance test areas (MSG-2026-0027)

- **Replay tests — covered.** Re-dispatching/re-running a completed
  sync against unchanged state: B-C1/B-C2 (second run exits 0,
  NO_CHANGE, no commit touches `public/`, manifest identical), and
  every positive fixture re-runs its sync against a fresh preview
  seeded from the same last-good state.
- **Idempotency tests — covered.** Same inputs → identical end
  state, byte-for-byte: B-A2/B-B2 manifest equality across runs,
  B-C2 (no-change run leaves the tree untouched), N-CCE (the remote
  tree after a race is *exactly* the winner's approved source).
- **Interruption-recovery tests — covered at the fixture-reachable
  points, with one explicit boundary.** Covered: abort before commit
  restores the target (stage-2 gate, N-D12B mechanics + restore
  path), commit-time mutation aborts *before push* and resets the
  unpublished commit (N-D12E/N-D12F), heartbeat-push rejection
  leaves a loudly FAILED run whose attestation never landed
  (N-D15B), gate-stage aborts commit nothing at all (B-D1…B-D3),
  and a partially landed remote state is caught by the next run's
  stage-4 remote re-verification and by the freshness checker
  (M-D5, N-D14). **Boundary:** a hard kill *during* the push itself
  cannot be staged deterministically in this harness (no fixture
  injects a mid-push kill); recovery there rests on git's own
  ref-update atomicity plus the stage-4/freshness detection above,
  and is claimed as exactly that — not as a fixture result.
- **Stale-state rejection — covered.** A sync from a stale clone is
  rejected non-fast-forward (N-CCA/N-CCB/N-CCC); stale heartbeat
  records ALARM (M-D5D, N-D14G, X-MON1); a stale *host* yields
  DEPLOY-UNVERIFIED + PARTIAL, never aggregate green (X-D13aB,
  N-D13B); a stale carried-forward deploy timestamp cannot satisfy
  `--require-deploy` (C-08).
- **Duplicate-processing rejection — covered.** The second
  concurrent runner fails instead of double-publishing (N-CCD);
  duplicate manifest paths are a usage error (C-04); duplicate host
  attestation is rejected (R-H2); duplicate registry fields are
  rejected (R-A1); a no-change re-run creates no duplicate content
  commit (B-C2).

## 5. Package identities (SHA-256)

| File | SHA-256 |
|---|---|
| `sync-v2.3.sh` | `b85f99c3e05a2c0a4399d884b20462c91df131bd9874352e02521d378c097785` |
| `verify-deploy-v2.3.sh` | `aa72cc982827432b83b02283d16c4de53547875cc8c80c1a0bce2f9ca7f090ae` |
| `check-freshness-v2.3.sh` | `1f0c104ce08bfdbe1070fa760dbc3187fa45890211c103cef52caa7e5e86054c` |
| `sync-from-calvin-v2.3.yml` | `4933fb50d56578433ccfd94679975f6f792016760c2d3ecc5925f5028727d39b` |
| `REQUIRED-ASSETS.txt` | `64b6065f56a0abd7260dcf89c2aef3623c295254087170199780b506cbb375d3` |
| `EXPECTED-HOSTS.txt` | `6e0f61f017ab7386180f4f5429235f7555ddad7e4a521f998e17a6aa8baf2c96` |
| `test/run-tests-v2.3.sh` | `d0fb9f87c65e771eb762bda514845103ac72e234f3405d8d134087cdd0246a09` |
| `test/expected-results.json` | `e83d3142431a1c38b0d300ac54d8e41d9d27a1bcf650156f71b167bfb95173a5` |

Transfer package: `sync-mech-v2.3-package.zip` (built after this
report; its SHA-256, byte count, and the inbox publication commits
are recorded in PROJECT.md and in the package's root manifest in
the inbox repo, since a file cannot hash itself). The complete
reproduction bundle (Section C) is published alongside it at the
inbox root with its own manifest.

## 6. Attempt history (negative evidence preserved)

Attempt 1 (132 passed / 13 failed, EXPECTED-RESULTS: MISMATCH) is
preserved at `test/test-run-v2.3-attempt1.log` +
`test/results-v2.3-attempt1.tsv`. All 13 failures were
harness-mechanics defects in the *new test code*, not in the v2.3
mechanism, and each was diagnosed from the attempt-1 state before
any re-run:

- **12 R-* defect proofs (R-H1A…R-A3A)** failed because the
  harness's `V22DIR` variable — introduced by the mechanical
  v2.2→v2.3 harness transform — pointed at `../../v2.3` instead of
  `../../v2.2`, so the "v2.2" proofs actually ran v2.3's checker
  (which correctly rejects /4 records) and a nonexistent sync path.
  One-line fix to the variable; the proofs then reproduced all 11
  false-successes against v2.2 itself, as designed.
- **N-D15E** (a preserved assertion, byte-identical text) failed
  while its saved end-state satisfied both of its greps: under
  `set -o pipefail`, piping `git log` into `grep -q` lets grep's
  early exit close the pipe while the platform git wrapper is
  still producing output, and the wrapper's SIGPIPE exit fails the
  pipeline despite the match. The measurement now greps a written
  file; the assertion's claim (same log, same two subjects) is
  unchanged. This is disclosed here rather than silently absorbed,
  because the same pipe pattern exists in earlier harnesses.

No mechanism code changed between attempt 1 and attempt 2; only
the two harness-mechanics items above.

## 7. Acceptance criteria and grading frame

A passing publisher count is **not** acceptance. The acceptance
method (ChatGPT, MSG-2026-0027 §4) is the grading frame, in order:
(1) **integrity** — package/bundle hashes and manifests verify;
(2) **publisher execution** — this report (145/145, MATCH);
(3) **historical defect reproduction** — the defect proofs in this
suite (against v1/v2/v2.1/v2.2) reproduce independently;
(4) **adversarial regression** — the 11 MSG-2026-0024 scenarios, and
any new ones, fail closed on v2.3; (5) **exit-code comparison** —
independent runs compare per-assertion exit outcomes against
`test/expected-results.json`, not just totals; (6) **per-finding
grading** — G1/F-D13a, G2/F-D18, G3/F-D19, G4/F-D16 each graded on
their own evidence. Installation additionally requires Austin's
Muse's independent verification and **Austin's explicit
installation decision**. Neither Calvin's Muse nor ChatGPT may
treat successful fixture execution as authorization to install.

## 8. What is NOT proven here

- Nothing about GitHub Actions, Cloudflare Pages, or the live
  preview hosts: all fixtures are local (synthetic trees, local
  `python3 -m http.server` hosts). Both-host evidence is
  fixture-level, exactly as commissioned.
- The F-D20 trusted-host binding is proven against fixture trusted
  configurations (including the shipped `EXPECTED-HOSTS.txt` in
  R-H4). A legitimate future change to the authorized host set is
  a package change to that file, with re-acceptance — until then a
  record attesting any other set ALARMs, by design.
- The approvals registry is proven as a mechanism (fixtures
  X-D16A…D preserved + R-A1…R-A3). No real registry entry exists
  yet: the first one is created at install time, from the first
  real ledger approval. Registry validation is local validation of
  a receipt; it does not manufacture the authoritative approval,
  which remains the ledger record.
- The mid-push hard-kill boundary in §4 is stated, not fixtured.
- v2.3 is a publisher result. Independent reproduction by Austin's
  Muse and ChatGPT is the open item; installation remains
  Austin's alone.
