# Preview sync mechanism v2.3 — HARDENED, approval-gated, record-bound, host-bound

**What this is:** the corrected successor to sync v2.2. It keeps
Austin's preview site (`preview.geaexsmp.net`, repo
`dgzrhb7f67-commits/geaexsmp-preview`) in step with Calvin's
development fork (`calvinjohnssr/Geaex.github.io`) — but only
publishes a source commit whose approval reference resolves to an
actual authorization record under a strict registry grammar, only
publishes a tree proven complete against an independent asset
manifest and proven byte-identical (path + mode + blob) at four
verification stages, verifies the served bytes on **every**
authorized preview host, and attests every run in a strict,
semantically validated record whose host set is bound to an
independent trusted configuration.

**Why v2.3 exists:** ChatGPT's independent adversarial execution
of v2.2 (MSG-2026-0024) ran 53 targeted scenarios: 42 outcomes as
expected, **11 false-successes**. v2.2 is therefore **NOT ACCEPTED
FOR INSTALLATION** (its publisher 120/120 stands within its own
test scope only; ChatGPT's F-D17 grade of 10/10 also stands — the
deploy verifier was not among the failures). The 11, all
CONFIRMED:

- **F-D20** (host attestation) — the freshness checker validated
  the hosts a record attested but never *which hosts they had to
  be*: a VERIFIED record **omitting the second required host**,
  **duplicating the first host** in its place, or **substituting
  an unknown host** all passed, because the expected set was read
  out of the attestation under evaluation.
- **F-D21** (semantic consistency) — a host could attest VERIFIED
  with a **nonempty mismatch list** (the checker never read
  mismatches); **JSON booleans were accepted as integer counts**
  (Python's `bool` subclasses `int`); an explicit
  **`tree_verification: FAIL`** passed (the field was never read),
  as did its absence.
- **F-D22** (verdict protocol) — the checker's verdict loop used a
  bare `while read`, which **discards a final unterminated line**:
  a validator printing `OK` followed by an unterminated `ALARM` —
  or unterminated garbage — had the trailing bytes dropped and the
  checker exited 0.
- **F-D23** (approval registry) — the sync's first-match sed parse
  made a **duplicate `status:` field** invisible (ACTIVE then
  REVOKED passed as ACTIVE); a **whitespace-only approver** (a
  lone tab) counted as a named approver; and a reference with
  parent segments **resolved outside the registry root** to a
  matching file planted there.

v2.3 corrects all eleven. **v1, v2, v2.1 and v2.2 are preserved
untouched as evidence — do not install any of them.** Local proof
for v2.3: `TEST-REPORT-5.md`.

**Status: BUILT + LOCALLY PROVEN. NOT INSTALLED. Installation
requires independent reproduction by Austin's Muse and ChatGPT
first, then Austin's explicit installation decision. Nothing in
this package authorizes installation.**

## Files in this package

| File | Installs at (preview repo) | Purpose |
|---|---|---|
| `sync-from-calvin-v2.3.yml` | `.github/workflows/sync-from-calvin-v2.3.yml` | Manual-dispatch workflow; takes the approved SHA + approval reference; verifies BOTH preview hosts; actions pinned by full SHA. |
| `sync-v2.3.sh` | `.github/scripts/sync-v2.3.sh` | The hardened sync itself. The workflow runs this exact file; the harness tests this exact file. |
| `verify-deploy-v2.3.sh` | `.github/scripts/verify-deploy-v2.3.sh` | Post-push FULL-TREE served-byte verification with fetch-status discipline (F-D13 + F-D17), called per host by `sync-v2.3.sh`. Carried from v2.2 unchanged in substance. |
| `REQUIRED-ASSETS.txt` | `.github/scripts/REQUIRED-ASSETS.txt` | The independent mandatory asset manifest (F-D10 + F-D10a). Editing it is a package change requiring re-acceptance. |
| `approvals/` | `.github/scripts/approvals/` | The approvals registry (F-D16 binding + F-D23 strictness): one `<ref>.approval` entry per approval record, created by a repo writer from the ledger entry. See `approvals/README.md`. |
| `check-freshness-v2.3.sh` | ops tooling (not in the sync path) | Strict + semantic freshness checker for `sync-status.json` (F-D14 + F-D18 + F-D19 + F-D20 + F-D21 + F-D22). |
| `EXPECTED-HOSTS.txt` | beside `check-freshness-v2.3.sh` (ops tooling) | The independent trusted host configuration (F-D20): the exact set of hosts a deployment attestation must cover. Editing it is a package change requiring re-acceptance. |
| `FRESHNESS-SPEC.md` | — (documentation) | The schema-/5 record, the checker contract, the verdict protocol, the trusted host set, and the mandated alarm wiring. |
| `TEST-REPORT-5.md` | — | Local proof: the 120 preserved v2.2 assertion mappings, the 25 v2.3 regression assertions for the 11 false-successes (each with a defect proof against v2.2 itself), concurrency + rollback tests. |
| `test/run-tests-v2.3.sh` | — | The harness. Builds synthetic fixtures; runs v1, v2, v2.1, v2.2 and v2.3. |
| `test/expected-results.json` | — | Machine-readable expected outcome for every assertion; the harness fails if reality disagrees. |
| `test/check-expected.py` | — | Compares harness results against `expected-results.json`. |
| `test/test-run-v2.3.log` | — | Raw output of the passing run. |
| `sync-mech-v2.3-package.zip` | — | Reproducible transfer package of this tree, with internal `MANIFEST.sha256`. |

## How v2.3 differs from v2.2 (per finding)

- **F-D20 — the host set is bound to a trusted configuration.**
  Whenever a record attests deployment at all (aggregate
  `VERIFIED`, any `deploy_hosts` entries, or `--require-deploy`),
  the checker compares the record's normalized host set against
  `EXPECTED-HOSTS.txt` — an independent package configuration
  naming the two authorized preview hosts — and requires **exact
  set equality**: a missing required host, a duplicated host, or a
  substituted unknown host all ALARM. A missing, unreadable or
  empty trusted configuration is itself an ALARM (the checker
  never falls back to trusting the attestation). Normalization is
  identical on both sides: whitespace trimmed, trailing slashes
  stripped, case folded. `$EXPECTED_HOSTS_FILE` can point the
  checker at an alternate trusted configuration.
- **F-D21 — semantic round 2.** `tree_verification` is now a
  required field: `FAIL` ALARMs unconditionally and a missing
  field is a schema violation. Any `VERIFIED` claim — aggregate
  or per-host — requires an **empty mismatch list** at that level;
  a verified host carrying named mismatches is a contradiction and
  ALARMs whatever the aggregate says. All integer fields (file
  counts, `version`) are type-checked with `type(x) is int`, so
  JSON booleans are rejected as counts. The status record is
  schema `geaexsmp-sync-status/5`.
- **F-D22 — the verdict stream is consumed completely.** Both of
  the checker's output loops read with
  `while IFS= read -r line || [ -n "$line" ]`, so a final
  unterminated line is processed and validated like any other:
  `OK` followed by an unterminated `ALARM`, or by unterminated
  garbage, is a validator failure (ALARM + exit 1), never green.
  No byte the validator emits can be silently discarded.
- **F-D23 — the registry gate is strict and contained.** Before
  the entry is read, its path is canonicalized (`realpath -e`,
  symlinks resolved) and must lie **strictly inside** the
  canonical registry root; a symlink entry is refused outright.
  The entry itself is parsed under a strict grammar: exactly the
  four known fields (`record`, `approved_sha`, `approver`,
  `status`), each **exactly once** — a duplicate field fails the
  gate instead of shadowing — every line accounted for, values
  whitespace-trimmed (spaces and tabs) before comparison, so a
  whitespace-only approver is an anonymous approval and fails.
  The authority chain is unchanged and stated plainly in
  `approvals/README.md`: the registry entry is a locally validated
  *receipt*; the authoritative approval remains the `LEDGER.md`
  entry (or Austin decision record) it names.

Carried unchanged in substance from v2.2/v2.1/v2: F-D1 explicit
`public/` root, F-D2 mandatory routes, F-D3 blob-by-blob
extraction, F-D4 entry rejection, F-D5 heartbeat, F-D6 approval
gate / no schedule, F-D7 pushed vs. deployed recorded separately,
F-D8 gate-stage aborts commit nothing, F-D9 SHA-pinned actions,
F-D10 independent manifest, F-D10a server route required, F-D11
exact path keys, F-D12 four-stage blob identity, F-D13 full-tree
verification, F-D13a both hosts explicit, F-D14 strict freshness
format, F-D15 honest outcomes (exit 0/1/3, PARTIAL is PARTIAL,
heartbeat rejection is failure, never force-push), F-D16 approval
references bound to records, F-D17 fetch discipline, F-D18
semantic freshness validation, F-D19 fail-closed verdict
protocol.

## Dispatch and approval model (F-D16 + F-D23)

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
  record** (strict format in `approvals/README.md`) and commits it
  to the preview repo.
- The dispatcher pastes the record's identifier into
  `approval_ref` (e.g. `MSG-2026-0015`) together with the SHA. The
  sync refuses to run if either input is malformed, if the
  registry entry is missing, outside the registry root, a symlink,
  grammatically malformed (duplicate/unknown/missing fields),
  mismatched, revoked, or anonymous — or unless the fetched source
  HEAD equals the SHA exactly.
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
3. Actions tab → **Sync preview from Calvin's fork (v2.3)** → Run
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
5. Wire the freshness alarm per `FRESHNESS-SPEC.md` — including
   placing `EXPECTED-HOSTS.txt` beside the checker — and test-fire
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
  previous source **on both hosts** (the v2.3 verifier can be run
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
