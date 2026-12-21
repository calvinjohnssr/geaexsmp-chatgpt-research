# TEST-REPORT-3 — sync v2.1 local proof

**Package:** preview sync mechanism v2.1 (`sync-mech/v2.1/`)
**Built:** 2026-12-20 (America/Chicago) / 2026-12-21 UTC, in response to
ChatGPT's independent acceptance directive on v2 (relayed by Calvin,
Dec 20 19:43 CST): v2 NOT ACCEPTED, findings F-D10…F-D16.
**Final harness run:** 2026-12-21T02:29–02:32Z (attempt 4, see §7 —
earlier attempts and their failures are recorded, not erased).
**Result: 86 passed, 0 failed. Machine-readable comparison against
`test/expected-results.json`: MATCH.**
**Status: NOT INSTALLED anywhere. Installation requires Austin's
Muse's independent acceptance first, then Austin's explicit
installation decision.**

## 1. Environment and commands

- bash 5.2.21, git 2.43.0, Python 3.12.3, Info-ZIP zip 3.0 (Linux VM).
- git in this VM is the platform wrapper `hatch-git`
  (`/usr/bin/git` → `/usr/lib/git-core/hatch-git`): it pins
  `core.hooksPath=/dev/null` and strips repo-config keys that could
  select code to run. Consequence, verified directly during
  development: **no git hook (client or server side) can fire in this
  environment.** Two fixtures therefore use `git` test doubles (PATH
  shims) that produce the identical interface-level event a hook would
  — see §5, N-D12E and N-D15A/B. The shims delegate all other calls to
  the stock `/usr/bin/git`; the wrapper's real binary was NOT used to
  circumvent it.
- Run: `bash test/run-tests-v2.1.sh` (exit 0). Raw output of the
  passing run: `test/test-run-v2.1.log`. Per-assertion results:
  `test/results-v2.1.tsv`. Expectations: `test/expected-results.json`,
  enforced by `test/check-expected.py` (any missing, unexpected, or
  mismatched assertion fails the run).
- The harness builds all fixtures synthetically (local bare remotes,
  local `python3 -m http.server` deploy mocks). It runs v1's script
  (extracted mechanically from `../sync-from-calvin.yml`), v2's
  shipped scripts (`../v2/`), and v2.1's shipped scripts — the exact
  files in this package. v1 and v2 were not modified.

## 2. What v2.1 changes, per finding

| Finding | Severity (ChatGPT) | v2.1 correction |
|---|---|---|
| F-D10 missing required assets pass the completeness gate | HIGH | Independent `REQUIRED-ASSETS.txt` shipped in the package (14 paths: 4 routes + 404 + status.json + CSS + 4 JS incl. payment scripts + QR library + 3 media). Validated by exact key against the approved tree before any target mutation; any missing asset aborts with last-good preserved. Optional files unrestricted. |
| F-D11 route membership via space-delimited string (spoofable) | HIGH | Exact associative-array key lookup over NUL-delimited `git ls-tree -z`; no delimited-string membership anywhere; unsafe paths (control chars, backslash, quote) rejected. |
| F-D12 approved bytes can change during staging/commit | HIGH | Four-stage (path, mode, blob) identity: (1) approved source tree, (2) staged target index, (3) final target commit, (4) remote committed revision re-read after push. Stages 2–3 abort before publication; stage-4 mismatch = PARTIAL, never success. Staging is byte-preserving by construction (`info/attributes` pins `-text -filter` for the mirror; `core.autocrlf=false`). |
| F-D13 deploy verifier checks only 4 HTML routes | HIGH | `verify-deploy-v2.1.sh` byte-compares EVERY file in the committed tree against the preview host; VERIFIED requires all; the record carries `deploy_scope: FULL_TREE`, files checked, and the mismatch list. |
| F-D14 freshness record/checker conflates attempt/push/deploy, grep-trusting | HIGH | Schema `geaexsmp-sync-status/3`: separate `last_attempt_utc`, `last_successful_push_utc` (stage-4-confirmed), `last_verified_deploy_utc`, carried forward honestly. Checker strictly parses JSON, validates the schema, prints the three ages separately, alarms on malformed/missing-field/PARTIAL/DEPLOY-UNVERIFIED/future/stale records and on v2-format records. Alarm delivery via `ALARM_CMD` is exercised by the harness (fires on malformed + stale, silent on valid). Production wiring is mandated in `FRESHNESS-SPEC.md`; no schedule is enabled by this package. |
| F-D15 partial outcomes reported as success; rollback underspecified | MEDIUM | Exit codes 0/1/3; PARTIAL is a distinct recorded result; a rejected heartbeat push exits 1 with an explicit message that the content landed but the attestation did not. The sync never force-pushes. Rollback = `git revert` + verified redeployment (runbook in README.md); force-push documented as owner-authorized exception only. |
| F-D16 a typed SHA proves selection, not approval | OBSERVATION | Dispatch requires `approval_ref` (a LEDGER.md entry or Austin decision record naming the exact SHA) alongside `approved_sha`; both are recorded in every status record; the dispatch-permission model is documented in README.md. |

Carried unchanged from v2: F-D1 explicit `public/` root, F-D2
mandatory routes, F-D3 blob-by-blob extraction, F-D4 entry rejection,
F-D5 heartbeat, F-D6 approval gate / dispatch-only, F-D7 pushed vs.
deployed recorded separately, F-D8 gate-stage aborts commit nothing,
F-D9 SHA-pinned actions (`actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683`, v4.2.2).

## 3. Counts by group

| Group | Assertions | Result |
|---|---|---|
| Baseline (v1's 13, re-run on v2.1) | 13 | 13 PASS |
| MAP-39 regression (v2's 26, re-run on v2.1) | 26 | 26 PASS |
| NEW (F-D10…F-D16 + concurrency + rollback) | 47 | 47 PASS |
| **Total** | **86** | **86 PASS, 0 FAIL** |

## 4. Mapping tables

### 4a. The 13 baseline assertions (from v1's TEST-REPORT.md)

| v1 assertion | v2.1 ID | Disposition |
|---|---|---|
| a1 first sync exits 0 | B-A1 | carried |
| a2 public/ byte-identical | B-A2 | carried |
| a3 stale file removed | B-A3 | carried |
| b1 change sync exits 0 | B-B1 | carried |
| b2 byte-identical after change | B-B2 | carried |
| b3 deletion propagates | B-B3 | **adapted-with-reason**: v1 deleted `status.json`; under F-D10 that file is a REQUIRED asset whose deletion must now abort (proven by N-D10B–E). Deletion propagation is asserted on an optional file instead. |
| b4 addition propagates | B-B4 | carried |
| b5 edit present | B-B5 | carried |
| c1 no-change run exits 0 | B-C1 | carried |
| c2 HEAD unchanged on no-change | B-C2 | **adapted-with-reason** (as in v2): the F-D5 heartbeat legitimately commits `sync-status.json`; asserted as "no commit touches `public/`; public/ manifest identical". |
| d1 broken source fails loudly | B-D1 | carried |
| d2 HEAD unchanged after abort | B-D2 | carried (v2.1 writes no heartbeat on gate-stage aborts — the refusal itself must not look fresh) |
| d3 public/ untouched after abort | B-D3 | carried |

### 4b. The 39-assertion mapping (13 baseline + 26 v2 regression)

The 26 v2 regression/control assertions were re-run against v2.1 as
M-D1a–c, M-D2a–c, M-D3a–b, M-D4a–c, M-D5a–e, M-D6a–c, M-D7a–c,
M-D9a–b, M-D8a–b. **All 26 carried; all PASS.** Each M-D* group keeps
its v1-defect half (the defect still reproduces on v1) and its v2.1
half (the v2 fix still holds). Two implementation adaptations, neither
changing what is asserted:

- M-D5 (freshness): the stale-record fixture now ages ALL `*_utc`
  fields. A v3 record tracks attempt/push/deploy separately, so aging
  only `run_utc` (the v2 fixture) no longer makes a record stale —
  that is the F-D14 improvement operating as designed. The checker
  assertions run against `check-freshness-v2.1.sh` and the v3 record.
- M-D7 (pushed ≠ deployed): same fixtures; v2.1's verification is
  full-tree rather than routes-only (the F-D13 strengthening), and
  the record fields asserted are the v3 equivalents of v2's.

No v2 assertion was superseded: every property v2 proved is still
required and still proven under v2.1.

## 5. NEW fixtures — per finding (defect on v2, correction on v2.1)

- **F-D10** (N-D10A–G): v2 published a source missing
  `assets/shop.js` and deleted the asset from the preview (defect
  reproduced). v2.1 aborts on a missing payment script, stylesheet,
  or logo image, target untouched in each case; an optional file's
  deletion still syncs and propagates.
- **F-D11** (N-D11A–C): v2's space-delimited route check accepted a
  crafted `zz shop/index.html` path and published a tree with NO real
  `/shop/` route (defect reproduced). v2.1's exact-key lookup aborts;
  target untouched.
- **F-D12** (N-D12A–F): with target `.gitattributes` set to normalize
  JS line endings, v2 committed a shop.js blob DIFFERENT from the
  approved blob while exiting 0 (defect reproduced). v2.1 publishes
  the exact approved blob (byte-preserving staging + stage gates);
  stage 4 confirms the remote committed revision carries the exact
  blob; an executable-mode source file (100755) propagates with its
  mode verified; a commit-time index mutation (test-double shim —
  real hooks cannot fire under this VM's git wrapper, §1) is caught
  at stage 3, aborting before push with the remote HEAD unchanged.
- **F-D13** (N-D13A–E): v2 attested deploy VERIFIED while
  `assets/shop.js` served stale bytes (defect reproduced). v2.1
  records DEPLOY-UNVERIFIED, result PARTIAL, exit 3, and names the
  mismatched asset; positive control: a fully fresh tree verifies
  with `deploy_files_checked: 14`, `deploy_scope: FULL_TREE`.
- **F-D14** (N-D14A–L): checker accepts a valid fresh v3 record;
  alarms (exit 1) on malformed JSON, a missing required field, a
  PARTIAL record, a DEPLOY-UNVERIFIED record, a future-dated success
  timestamp, a stale record, and a v2-format record; prints the three
  ages separately; `ALARM_CMD` delivery demonstrably fires on
  malformed and stale records and does not fire on a valid record.
- **F-D15** (N-D15A–E): with the run's second push rejected
  (test-double shim, §1), v2 exited 0 (defect reproduced); v2.1 exits
  1 with an explicit "content pushed, attestation not landed"
  message. Rollback: after two syncs, `git revert` of the second sync
  commit + push succeeds, the preview tree is byte-identical to the
  first synced source, and both the sync commit and its revert remain
  in history (non-destructive).
- **F-D16** (N-D16A–D): v2.1 refuses an empty approval reference;
  the reference is recorded in `sync-status.json`; the workflow
  declares `approval_ref` a required input; v2's workflow has no such
  input (context).
- **Concurrency / non-fast-forward** (N-CCA–E): a sync from a stale
  clone is rejected non-fast-forward, exits 1, and the remote is left
  exactly at the external commit with no sync commit present. Two
  runners started from the same base with different approved sources:
  the first wins, the second fails, and the remote tree is exactly
  the winner's approved source. (Simulated deterministically with
  stale clones run sequentially — true parallel execution against one
  local remote exercises the same non-fast-forward path; hosted
  concurrency is additionally serialized by the workflow's
  concurrency group with `cancel-in-progress: false`.)

## 6. Package contents and SHA-256

| File | SHA-256 |
|---|---|
| `sync-from-calvin-v2.1.yml` | `874dfe2b74e6dae817c8f38ffee4136bf9604a18e8950decbd256927eced77e5` |
| `sync-v2.1.sh` | `23dfa89a72da65051adacd66a6b4b6cd99467faed6d3cca1bd30704577face45` |
| `verify-deploy-v2.1.sh` | `ed6e25fae28984e33522232ad8e40bb56fe1090040177db989f403a071995951` |
| `check-freshness-v2.1.sh` | `4e070a4fc5f904538e355f347618ac8badecbdd2d2847dab368dd48f446771d4` |
| `REQUIRED-ASSETS.txt` | `63ac6168b9def563aa42530bf71a9239bd887431c2b6ce4d68424e75631f170c` |
| `FRESHNESS-SPEC.md` | `f5c24be011c9fd7948de06b9baf412f21bee8e9fdafacd661c0f44424550194a` |
| `test/run-tests-v2.1.sh` | `ef17a162dcc62b3c7e794733e704f82b92d13631e205c48a5b8afd57b148c615` |
| `test/expected-results.json` | `1b1d5232b39d2421c2bb49f687f9215c426b89e4baf054da58d46067907df8af` |
| `test/check-expected.py` | `589bbf2d79c38a2ae2a65ba6d5ad2754841f4bb468456b9d2036a91c15637749` |
| `test/results-v2.1.tsv` | `43fa0652e6d8befddea9bc570ffa9dd4ccd8e32950db39c924366826c1426f7f` |
| `test/test-run-v2.1.log` | `54510b7779e53a0b36b6a8b80481ff7b41fb6f06c47fb732298cfabe37760eb4` |

This report cannot hash itself; `README.md`'s hash is recorded in the
publish read-back in the inbox repo. The transfer ZIP
(`sync-mech-v2.1-package.zip`, built after this report) carries an
internal `MANIFEST.sha256` covering every packaged file except the
manifest itself; the ZIP's own SHA-256 is recorded in the project
record (PROJECT.md) and the publish read-back.

## 7. Development history — failures recorded, not erased

- **Attempt 1 (56/86):** every v2.1 happy-path run aborted at stage 2.
  Root cause: in `tree_manifest`, dependent expansions were written in
  single `local` statements (`local m=… rest=… b="${rest%% *}"`); bash
  expands all right-hand sides before assigning any, so `b` received
  the PREVIOUS entry's `rest` — blob IDs shifted by one, first entry
  literally "blob". Fixed by splitting into sequential statements,
  with a comment in the code. The stage gates caught the defect
  exactly as designed (nothing was ever published by a mismatched
  run). Log preserved: `test/test-run-v2.1-attempt1.log`.
- **Attempt 2:** killed mid-run by a service restart (14/86 recorded,
  0 failures at the cut). Log preserved:
  `test/test-run-v2.1-attempt2-partial.log`.
- **Attempt 3 (80/86):** six failures, four root causes, all in the
  harness or the environment rather than the sync: (i) the platform
  git wrapper disables hooks, so the pre-commit and pre-receive
  fixtures could not fire — replaced with PATH test doubles
  (N-D12E/F, N-D15A/B) that produce the identical interface events;
  (ii) the rollback fixture approved an old commit after the source
  branch had moved — the gate correctly refused; fixture reordered
  so each sync runs while its commit is HEAD; (iii) the race-check
  clone could not check out (bare remote's HEAD pointed at a
  nonexistent default branch) — remote created with `-b main` and
  the check clone pinned to `main`; (iv) the N-D14I greps expected
  wording the checker never printed — greps aligned to the checker's
  actual labels. Log preserved: `test/test-run-v2.1-attempt3.log`.
- **Attempt 4: 86/86 PASS, expected-results MATCH.** This is the run
  whose log ships in the package (`test/test-run-v2.1.log`).

## 8. Coverage exclusions (honest limits)

- Hosted GitHub Actions execution of the workflow file is not locally
  testable; the workflow runs the same shipped script the harness
  tests, and its YAML is limited to dispatch inputs, the pinned
  checkout, and the script invocation.
- Real Cloudflare Pages deployment behavior is not locally testable;
  deploy verification is proven against a local HTTP server serving
  controlled bytes (fresh, stale, and mixed trees).
- True parallel processes racing one remote are simulated with stale
  clones (same non-fast-forward path); see §5.
- Commit-time mutation and remote push rejection are exercised via
  test doubles because this VM's git wrapper disables hooks (§1);
  the scripts' handling of the resulting events (stage-3 mismatch,
  push failure) is fully exercised.
- The production freshness alarm channel (e.g. `gh issue create`) is
  specified and its delivery mechanism is proven locally with a sink;
  a production test-fire is an install-time step, not claimed here.

## 9. Reproduce

```bash
cd sync-mech/v2.1/test
bash run-tests-v2.1.sh        # exit 0; writes results-v2.1.tsv
python3 check-expected.py results-v2.1.tsv expected-results.json
```

## 10. Gate

v2.1 is published to the project inbox for independent review.
**Do not install** until (1) Austin's Muse independently accepts
v2.1 and (2) Austin gives the explicit installation decision. v1 and
v2 remain preserved, uninstalled, as evidence.
