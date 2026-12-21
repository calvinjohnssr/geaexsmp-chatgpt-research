# Preview sync mechanism v2.2 — HARDENED, approval-gated, record-bound

**What this is:** the corrected successor to sync v2.1. It keeps
Austin's preview site (`preview.geaexsmp.net`, repo
`dgzrhb7f67-commits/geaexsmp-preview`) in step with Calvin's
development fork (`calvinjohnssr/Geaex.github.io`) — but only
publishes a source commit whose approval reference resolves to an
actual authorization record, only publishes a tree proven complete
against an independent asset manifest and proven byte-identical
(path + mode + blob) at four verification stages, verifies the
served bytes on **every** authorized preview host, and attests
every run in a strict, semantically validated record.

**Why v2.2 exists:** ChatGPT's independent verification of v2.1 ran
17 exact helper scenarios: 9 outcomes as expected, **8 unexpected
false-successes**. v2.1 is therefore **NOT ACCEPTED FOR
INSTALLATION** (its publisher 86/86 stands within its own test
scope only). The false-successes, all HIGH / CONFIRMED:

- **F-D17** — v2.1's deploy verifier hashed whatever its curl
  pipeline produced; an HTTP 404 yielded the SHA-256 of the empty
  string, so a **missing file "matched" a legitimate zero-byte
  file**. Its loose manifest parsing also silently skipped
  malformed lines, so a manifest with **no valid path "verified"
  zero files** and exited 0.
- **F-D18** — v2.1's freshness checker validated record *format*
  but not *meaning*: null revision identities, mutually
  disagreeing source/approved/deployed SHAs, `SKIPPED` deployments
  under a deploy requirement, `VERIFIED` claims with zero files
  checked, and null run timestamps all passed.
- **F-D19** — v2.1's freshness checker never captured its Python
  validator's exit status and defaulted to exit 0: a **dead
  validator (exit 7) reported green**.

Plus two source gaps and one open half from the same disposition:
**F-D10a** (HIGH) — the mandatory-asset manifest predated the
`/server/` route and never listed `server/index.html`;
**F-D13a** (MEDIUM) — deploy verification covered only one of the
two authorized preview hosts; **F-D16** — the approval reference
was format-checked but bound to no record. v2.2 corrects all of
them. **v1, v2 and v2.1 are preserved untouched as evidence — do
not install any of them.** Local proof for v2.2: `TEST-REPORT-4.md`.

**Status: BUILT + LOCALLY PROVEN. NOT INSTALLED. Installation
requires independent reproduction by Austin's Muse and ChatGPT
first, then Austin's explicit installation decision. Nothing in
this package authorizes installation.**

## Files in this package

| File | Installs at (preview repo) | Purpose |
|---|---|---|
| `sync-from-calvin-v2.2.yml` | `.github/workflows/sync-from-calvin-v2.2.yml` | Manual-dispatch workflow; takes the approved SHA + approval reference; verifies BOTH preview hosts; actions pinned by full SHA. |
| `sync-v2.2.sh` | `.github/scripts/sync-v2.2.sh` | The hardened sync itself. The workflow runs this exact file; the harness tests this exact file. |
| `verify-deploy-v2.2.sh` | `.github/scripts/verify-deploy-v2.2.sh` | Post-push FULL-TREE served-byte verification with fetch-status discipline (F-D13 + F-D17), called per host by `sync-v2.2.sh`. |
| `REQUIRED-ASSETS.txt` | `.github/scripts/REQUIRED-ASSETS.txt` | The independent mandatory asset manifest (F-D10 + F-D10a). Editing it is a package change requiring re-acceptance. |
| `approvals/` | `.github/scripts/approvals/` | The approvals registry (F-D16 binding): one `<ref>.approval` entry per approval record, created by a repo writer from the ledger entry. See `approvals/README.md`. |
| `check-freshness-v2.2.sh` | ops tooling (not in the sync path) | Strict + semantic freshness checker for `sync-status.json` (F-D14 + F-D18 + F-D19). |
| `FRESHNESS-SPEC.md` | — (documentation) | The schema-/4 record, the checker contract, the verdict protocol, and the mandated alarm wiring. |
| `TEST-REPORT-4.md` | — | Local proof: the 86 preserved v2.1 assertion mappings, ChatGPT's 17 scenarios as fixtures, the v2.2 package regressions, concurrency + rollback tests. |
| `test/run-tests-v2.2.sh` | — | The harness. Builds synthetic fixtures; runs v1, v2, v2.1 and v2.2. |
| `test/expected-results.json` | — | Machine-readable expected outcome for every assertion; the harness fails if reality disagrees. |
| `test/check-expected.py` | — | Compares harness results against `expected-results.json`. |
| `test/test-run-v2.2.log` | — | Raw output of the passing run. |
| `sync-mech-v2.2-package.zip` | — | Reproducible transfer package of this tree, with internal `MANIFEST.sha256`. |

## How v2.2 differs from v2.1 (per finding)

- **F-D17 — fetch discipline in the deploy verifier.** The manifest
  is validated *strictly before any fetch*: every non-blank line
  must be exact sha256sum format with a non-empty, safe path;
  duplicate paths are rejected; an empty or all-malformed manifest
  is a usage error (exit 2), never a vacuous pass; when the caller
  passes an expected count (the sync always does — the approved
  tree's file count), the manifest's entry count must equal it.
  Each fetch captures curl's exit status and the HTTP status
  **independently** (body to a temp file); a body is hashed only
  after curl exits 0 **and** the status is exactly 200. A 404 is a
  named fetch failure — never hashed, so it can never alias a
  zero-byte file; a genuine zero-byte file served with 200 matches
  legitimately. The two cases are separate fixtures (C-01/C-02).
- **F-D18 — semantic freshness validation.** The status record is
  schema `geaexsmp-sync-status/4`. Beyond v2.1's strict format
  checks, the checker validates *consistency*: revision identities
  non-null in successful states; `source_sha == approved_sha`; a
  `VERIFIED` claim requires `deployed_source_sha == source_sha`,
  the full expected file count actually checked, a per-host
  VERIFIED attestation for every configured host, and
  `last_verified_deploy_utc` equal to *this* run's timestamp (a
  carried-forward historical verification can never pose as
  current); `run_utc == last_attempt_utc`; no milestone may
  postdate the run attesting it; `SKIPPED` can never satisfy a
  deploy requirement; `approval_verified` must be true.
- **F-D19 — the monitor fails closed.** The checker captures its
  Python validator's exit status explicitly and enforces a verdict
  protocol: the validator exits 0 with exactly one terminal `OK`
  line, or 3 with exactly one terminal `ALARM` line. Any other exit
  status (the proven case: 7), empty output, an unknown line,
  output after the verdict, multiple verdicts, or a verdict/status
  disagreement is a **validator failure**: ALARM (with delivery)
  and exit 1. There is no path by which a broken monitor reports
  green.
- **F-D10a — the manifest knows the current architecture.**
  `REQUIRED-ASSETS.txt` gains `server/index.html` (15 entries),
  and the route also joins the sync's mandatory-route gate, so two
  independent gates refuse to publish a tree lacking it. A harness
  regression proves removal of the server page aborts publication
  with the last good preview preserved.
- **F-D13a — both hosts, explicitly.** Deploy verification runs
  per configured host (`DEPLOY_BASE_URLS`; the workflow sets both
  authorized hosts: `geaexsmp-preview.pages.dev` and
  `preview.geaexsmp.net`). The status record carries a
  `deploy_hosts` array — each host's own status, files checked and
  mismatches — and the aggregate `deploy_status` is `VERIFIED`
  only when **every** host verifies. One host's result is never
  evidence about another; a single stale host yields
  `DEPLOY-UNVERIFIED` + `PARTIAL`, with the fresh host's VERIFIED
  attested as its own fact.
- **F-D16 — approval references resolve to records.** Before any
  fetch, the sync verifies `APPROVAL_REF` against the approvals
  registry committed beside it (`approvals/<ref>.approval`,
  created by a repo writer **from** the authoritative record — the
  `LEDGER.md` entry in `calvinjohnssr/geaexsmp-ai-collaboration`,
  which remains the authority). The entry must exist, name the
  dispatched reference, name **exactly** the dispatched SHA, carry
  `status: ACTIVE`, and name an approver. Nonexistent, mismatched
  and revoked references all fail closed; the outcome is recorded
  as `approval_verified` in every status record. See
  `approvals/README.md` for the authority chain and revocation.

Carried unchanged in substance from v2.1/v2: F-D1 explicit
`public/` root, F-D2 mandatory routes, F-D3 blob-by-blob
extraction, F-D4 entry rejection, F-D5 heartbeat, F-D6 approval
gate / no schedule, F-D7 pushed vs. deployed recorded separately,
F-D8 gate-stage aborts commit nothing, F-D9 SHA-pinned actions,
F-D10 independent manifest, F-D11 exact path keys, F-D12
four-stage blob identity, F-D13 full-tree verification, F-D14
strict freshness format, F-D15 honest outcomes (exit 0/1/3,
PARTIAL is PARTIAL, heartbeat rejection is failure, never
force-push).

## Dispatch and approval model (F-D16)

- The workflow runs ONLY on manual `workflow_dispatch`. GitHub
  restricts dispatch to users with write access to the preview
  repo; the workflow's token has `contents: write` on that repo
  only.
- Before dispatching, the approver records the approval: an entry
  in `LEDGER.md` in `calvinjohnssr/geaexsmp-ai-collaboration` (the
  project's single ledger) or an Austin decision record, naming
  the exact source SHA being approved.
- A repo writer then creates the registry entry
  `.github/scripts/approvals/<APPROVAL_REF>.approval` **from that
  record** (format in `approvals/README.md`) and commits it to the
  preview repo.
- The dispatcher pastes the record's identifier into
  `approval_ref` (e.g. `MSG-2026-0015`) together with the SHA. The
  sync refuses to run if either input is malformed, if the
  registry entry is missing/mismatched/revoked/anonymous, or
  unless the fetched source HEAD equals the SHA exactly.
- After the run, `sync-status.json` on the preview repo's `main`
  records `source_sha`, `approved_sha`, `approval_ref` and
  `approval_verified` — anyone can audit "who approved what got
  published" from the repo alone.
- A SHA without a pre-existing approval record **and** registry
  entry must not be dispatched. The receipt requirement exists
  because a typed SHA proves a human selected a commit; the
  ledger entry proves a human APPROVED it; the registry entry is
  the receipt the machine can verify.

## Installation (ONLY after independent reproduction + Austin's decision)

1. In `dgzrhb7f67-commits/geaexsmp-preview`, add the package files
   at the paths in the table above (workflow + two scripts +
   manifest + the `approvals/` directory with its README).
2. Create the first approvals-registry entry from the ledger
   record approving the SHA you are about to dispatch.
3. Actions tab → **Sync preview from Calvin's fork (v2.2)** → Run
   workflow → paste the approved full SHA and its approval
   reference → Run.
4. Read the run's attestation: the new `sync-status.json` in the
   repo root. `result: SUCCESS` (or `NO_CHANGE`) with
   `deploy_status: VERIFIED`, every `deploy_hosts` entry
   `VERIFIED`, and `tree_verification: PASS` is a complete, honest
   success. `PARTIAL` (exit code 3 in the run log) means content
   was published but verification did not fully pass — investigate
   before dispatching again. A failed run (exit 1) published
   nothing new, except where its message explicitly says a content
   push landed but the heartbeat did not.
5. Wire the freshness alarm per `FRESHNESS-SPEC.md`, and test-fire
   it once; record the test in the install report.
6. **Report the run ID back to Calvin's side**, as with v1/v2.

Permissions: the workflow needs only `contents: write` on the
preview repo. No secrets, no tokens: Calvin's fork is public, the
fetch is anonymous, and approval verification is a local file
check. `python3` is used opportunistically by the sync (status
carry-forward) and required by the freshness checker.

## Rollback / last-good procedure (F-D15)

The preview repo's git history is the rollback mechanism; every
sync commit message carries the full source SHA it published, and
`sync-status.json` records what was pushed and what was verified.

- **Bad sync commit, not yet or wrongly deployed:** in the preview
  repo, `git revert <sync-commit>` and push — Cloudflare redeploys
  the previous tree. Then confirm the served bytes match the
  previous source **on both hosts** (the v2.2 verifier can be run
  by hand against a manifest of the old tree). NEVER force-push a
  rollback as a routine move: force-push is reserved as an
  explicit, separately-authorized owner decision (it rewrites
  shared history and destroys the audit trail the revert
  preserves).
- **DEPLOY-UNVERIFIED / PARTIAL that does not resolve:** check the
  Cloudflare Pages deployment for the pushed commit on the
  affected host. If the deployment failed, retry it in Cloudflare;
  if the deployed content is wrong, revert as above. Do NOT
  dispatch another sync until the deployed state is understood —
  stacking syncs on an unverified deploy hides the fault.
- **Source-side mistake (bad commit approved by accident):** fix
  forward in Calvin's fork, record a new approval + registry
  entry, dispatch the new SHA with its new approval reference.
  The gate means a bad *unapproved* commit can never reach the
  preview.

## The one standing warning

`public/` in the preview repo is a **mirror**. Anything hand-edited
or hand-added inside `public/` is overwritten or deleted by the
next sync — by design, so the preview can never silently drift
from Calvin's fork. Site changes are made in Calvin's fork, never
in the preview repo. Files outside `public/` (README,
`sync-status.json`, `.github/`) are not touched by the sync.
