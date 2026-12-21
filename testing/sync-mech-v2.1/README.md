# Preview sync mechanism v2.1 — HARDENED, approval-gated, receipt-bound

**What this is:** the corrected successor to sync v2. It keeps Austin's
preview site (`preview.geaexsmp.net`, repo
`dgzrhb7f67-commits/geaexsmp-preview`) in step with Calvin's development
fork (`calvinjohnssr/Geaex.github.io`) — but only publishes a source
commit that was explicitly approved AND receipted, only publishes a
tree proven complete against an independent asset manifest and proven
byte-identical (path + mode + blob) at four verification stages, and
attests every run in a strict, machine-checkable record.

**Why v2.1 exists:** ChatGPT's independent acceptance tests against v2
confirmed the F-D1/F-D3/F-D4/F-D6/F-D8/F-D9 fixes and the 39-assertion
publisher suite — and then found **F-D10…F-D16** against v2: a source
missing a required asset passed v2's completeness gate (F-D10 HIGH);
mandatory-route membership was tested against a space-delimited string
and could be spoofed by a crafted path (F-D11 HIGH); `git add` could
transform approved bytes via target attributes/filters before commit
(F-D12 HIGH); the deploy verifier checked only four HTML routes and
attested success over stale JavaScript (F-D13 HIGH); the freshness
record/checker conflated attempt/push/deploy and trusted a grep
(F-D14 HIGH); partial outcomes were reported as success (F-D15
MEDIUM); and a typed SHA proved selection, not approval (F-D16
OBSERVATION). **v1 and v2 are preserved untouched as evidence — do not
install either.** Local proof for v2.1: `TEST-REPORT-3.md`.

**Status: BUILT + LOCALLY PROVEN. NOT INSTALLED. Installation requires
Austin's Muse's independent acceptance first, then Austin's explicit
installation decision. Nothing in this package authorizes installation.**

## Files in this package

| File | Installs at (preview repo) | Purpose |
|---|---|---|
| `sync-from-calvin-v2.1.yml` | `.github/workflows/sync-from-calvin-v2.1.yml` | Manual-dispatch workflow; takes the approved SHA + approval reference; actions pinned by full SHA. |
| `sync-v2.1.sh` | `.github/scripts/sync-v2.1.sh` | The hardened sync itself. The workflow runs this exact file; the harness tests this exact file. |
| `verify-deploy-v2.1.sh` | `.github/scripts/verify-deploy-v2.1.sh` | Post-push FULL-TREE served-byte verification (F-D13), called by `sync-v2.1.sh`. |
| `REQUIRED-ASSETS.txt` | `.github/scripts/REQUIRED-ASSETS.txt` | The independent mandatory asset manifest (F-D10). Editing it is a package change requiring re-acceptance. |
| `check-freshness-v2.1.sh` | ops tooling (not in the sync path) | Strict freshness checker for `sync-status.json` (F-D14). |
| `FRESHNESS-SPEC.md` | — (documentation) | The schema-v3 record, the checker contract, and the mandated alarm wiring. |
| `TEST-REPORT-3.md` | — | Local proof: baseline mapping (13), v2-suite mapping (39 total), F-D10…F-D16 regressions, concurrency + rollback tests. |
| `test/run-tests-v2.1.sh` | — | The harness. Builds synthetic fixtures; runs v1, v2 and v2.1. |
| `test/expected-results.json` | — | Machine-readable expected outcome for every assertion; the harness fails if reality disagrees. |
| `test/check-expected.py` | — | Compares harness results against `expected-results.json`. |
| `test/test-run-v2.1.log` | — | Raw output of the passing run. |
| `sync-mech-v2.1-package.zip` | — | Reproducible transfer package of this tree, with internal `MANIFEST.sha256`. |

## How v2.1 differs from v2 (per finding)

- **F-D10 — independent asset manifest.** Completeness is no longer
  "whatever the source contains, mirrored faithfully". The package
  ships `REQUIRED-ASSETS.txt` — routes plus their page/script/style/
  media dependencies, defined by the package, not the source. Every
  listed path must exist in the approved source tree (exact key)
  before staging; a missing payment script or stylesheet aborts the
  run with the last good preview untouched. Optional files are not
  restricted: adding or deleting a non-required file syncs normally.
- **F-D11 — exact path keys.** Route/asset membership is an exact
  associative-array key lookup populated from NUL-delimited
  `git ls-tree -z`. There is no delimited-string membership test
  anywhere. Paths with control characters, backslashes or double
  quotes are rejected as unsafe.
- **F-D12 — four-stage blob identity.** The approved (path, mode,
  blob) manifest must be reproduced EXACTLY by (1) the source tree,
  (2) the staged target index after `git add`, (3) the final target
  commit, and (4) the remote committed revision re-read after push.
  Stages 2–3 abort before publication (index mismatch → target
  restored; commit mismatch → unpublished commit reset). Stage 4
  mismatch → the run is PARTIAL, never success. Staging is also
  byte-preserving by construction: `info/attributes` pins
  `-text -filter` for the mirror tree and `core.autocrlf=false` is
  set, so target `.gitattributes` rules cannot normalize the bytes —
  and if anything still transforms them, the blob gate catches it.
- **F-D13 — full-tree deploy verification.** After the push, EVERY
  file in the committed tree is fetched from the preview host and
  byte-compared. `deploy_status: VERIFIED` requires all of them;
  the status record carries `deploy_scope: FULL_TREE`, the number of
  files checked, and the mismatch list.
- **F-D14 — strict freshness.** The status record is schema
  `geaexsmp-sync-status/3` and separates `last_attempt_utc`,
  `last_successful_push_utc` (stage-4-confirmed) and
  `last_verified_deploy_utc`, the latter two carried forward honestly
  across runs that don't re-achieve them. The checker parses real
  JSON, validates the schema strictly, prints the three ages, and
  alarms on malformed/stale/future/PARTIAL/DEPLOY-UNVERIFIED records.
  Alarm delivery is a defined, locally-proven mechanism (`ALARM_CMD`)
  with a mandated production wiring — see `FRESHNESS-SPEC.md`.
- **F-D15 — honest outcomes.** Exit codes: `0` success/no-change with
  deploy verified or not-applicable; `1` hard failure (nothing new
  published, or the heartbeat push failed after a content push — the
  message says which); `3` PARTIAL (published, but remote-tree or
  deploy verification did not fully pass; the status record says
  PARTIAL). The sync NEVER force-pushes. Rollback is `git revert` +
  verified redeployment (below).
- **F-D16 — approval receipt.** Dispatch requires `approval_ref` as
  well as the SHA (see the dispatch model below). It is recorded in
  every status record.

Carried from v2: F-D1 explicit `public/` root, F-D2 mandatory routes,
F-D3 blob-by-blob extraction (no `git archive`), F-D4 entry rejection,
F-D5 heartbeat, F-D6 approval gate / no schedule, F-D7 pushed vs.
deployed recorded separately, F-D8 gate-stage aborts commit nothing,
F-D9 SHA-pinned actions.

## Dispatch and approval model (F-D16)

- The workflow runs ONLY on manual `workflow_dispatch`. GitHub
  restricts dispatch to users with write access to the preview repo;
  the workflow's token has `contents: write` on that repo only.
- Before dispatching, the approver records the approval: an entry in
  `LEDGER.md` in `calvinjohnssr/geaexsmp-ai-collaboration` (the
  project's single ledger) or an Austin decision record, naming the
  exact source SHA being approved.
- The dispatcher pastes that record's identifier into `approval_ref`
  (e.g. `MSG-2026-0015`) together with the SHA. The sync refuses to
  run if either is missing/malformed, and refuses unless the fetched
  source HEAD equals the SHA exactly.
- After the run, `sync-status.json` on the preview repo's `main`
  records `source_sha`, `approved_sha` and `approval_ref` — anyone can
  audit "who approved what got published" from the repo alone.
- A SHA without a pre-existing approval record must not be dispatched.
  The receipt requirement exists because a typed SHA proves a human
  selected a commit; the ledger entry proves a human APPROVED it.

## Installation (ONLY after independent acceptance + Austin's decision)

1. In `dgzrhb7f67-commits/geaexsmp-preview`, add the four code files at
   the paths in the table above (workflow + two scripts + manifest).
2. Actions tab → **Sync preview from Calvin's fork (v2.1)** → Run
   workflow → paste the approved full SHA and its approval reference →
   Run.
3. Read the run's attestation: the new `sync-status.json` in the repo
   root. `result: SUCCESS` (or `NO_CHANGE`) with
   `deploy_status: VERIFIED` and `tree_verification: PASS` is a
   complete, honest success. `PARTIAL` (exit code 3 in the run log)
   means content was published but verification did not fully pass —
   investigate before dispatching again. A failed run (exit 1)
   published nothing new, except where its message explicitly says a
   content push landed but the heartbeat did not.
4. Wire the freshness alarm per `FRESHNESS-SPEC.md`, and test-fire it
   once; record the test in the install report.
5. **Report the run ID back to Calvin's side**, as with v1/v2.

Permissions: the workflow needs only `contents: write` on the preview
repo. No secrets, no tokens: Calvin's fork is public, the fetch is
anonymous. `python3` is used opportunistically by the sync (status
carry-forward) and required by the freshness checker.

## Rollback / last-good procedure (F-D15)

The preview repo's git history is the rollback mechanism; every sync
commit message carries the full source SHA it published, and
`sync-status.json` records what was pushed and what was verified.

- **Bad sync commit, not yet or wrongly deployed:** in the preview
  repo, `git revert <sync-commit>` and push — Cloudflare redeploys
  the previous tree. Then confirm the served bytes match the previous
  source (the v2.1 verifier can be run by hand against a manifest of
  the old tree). NEVER force-push a rollback as a routine move:
  force-push is reserved as an explicit, separately-authorized owner
  decision (it rewrites shared history and destroys the audit trail
  the revert preserves).
- **DEPLOY-UNVERIFIED / PARTIAL that does not resolve:** check the
  Cloudflare Pages deployment for the pushed commit. If the deployment
  failed, retry it in Cloudflare; if the deployed content is wrong,
  revert as above. Do NOT dispatch another sync until the deployed
  state is understood — stacking syncs on an unverified deploy hides
  the fault.
- **Source-side mistake (bad commit approved by accident):** fix
  forward in Calvin's fork, record a new approval, dispatch the new
  SHA with its new approval reference. The gate means a bad
  *unapproved* commit can never reach the preview.

## The one standing warning

`public/` in the preview repo is a **mirror**. Anything hand-edited or
hand-added inside `public/` is overwritten or deleted by the next sync
— by design, so the preview can never silently drift from Calvin's
fork. Site changes are made in Calvin's fork, never in the preview
repo. Files outside `public/` (README, `sync-status.json`, `.github/`)
are not touched by the sync.
