# Preview sync mechanism v2.5 — HARDENED, approval-gated, record-bound, host-bound

**What this is:** the corrected successor to sync v2.4. It keeps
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

**Why v2.5 exists:** ChatGPT's disposition of v2.4
(MSG-2026-0042) returned an integrity PASS and **NOT ACCEPTED**,
with five component findings from its adversarial testing; the
publisher reproduced all five independently before building
(`round4/CG-V24-PUBLISHER-EVALUATION.md`) — **all five CONFIRMED
at the mechanism level, none a demonstrated production exploit**:

- **F-D31** (manifest byte handling, MEDIUM-LOW) — the deploy
  verifier parsed the manifest with bash `read`, which silently
  deletes NUL bytes: a NUL inside a digest or a filename produced
  a different manifest that then verified byte-clean.
- **F-D32** (canonical paths, MEDIUM-LOW) — a manifest path of
  exactly `..` matched neither the unsafe-path case list nor the
  canonical-form case list; curl normalized `$BASE/..` and the
  PARENT resource's bytes "verified" the entry.
- **F-D33** (count comparison, LOW) — an expected file count
  beyond bash's integer range made the `[` comparison return an
  error status that the `||` guard read as "counts equal"; the
  strict F-D17 count check evaporated.
- **F-D34** (polling tunables, LOW, diagnostic) — overflow
  `DEPLOY_POLL_ATTEMPTS` / `DEPLOY_HTTP_TIMEOUT` values bypassed
  preflight by the same error-status mechanism (false FAILURE of
  a conforming deployment; per-file curl errors instead of the
  specified usage error), and set-but-empty tunables silently
  selected defaults — semantics the spec never specified.
- **F-D35** (host-URL grammar, LOW, governance) — the checker's
  URL predicate accepted empty userinfo, empty interior DNS
  labels, label-edge hyphens, and empty port/fragment delimiters
  whenever the same string appeared on both sides of the F-D20
  binding (the F-D27 register grade).

v2.5 corrects all five. **v1, v2, v2.1, v2.2, v2.3 and v2.4 are
preserved untouched as evidence — do not install any of them.**
Local proof for v2.5: `TEST-REPORT-7.md`. (One documentation
defect in v2.4 is recorded there and deliberately NOT fixed in
place: v2.4's shipped README was the v2.3 README verbatim. This
file is written for v2.5.)

**Status: BUILT + LOCALLY PROVEN. NOT INSTALLED. Installation
requires independent reproduction by Austin's Muse and ChatGPT
first, then Austin's explicit installation decision. Nothing in
this package authorizes installation.**

## Files in this package

| File | Installs at (preview repo) | Purpose |
|---|---|---|
| `sync-from-calvin-v2.5.yml` | `.github/workflows/sync-from-calvin-v2.5.yml` | Manual-dispatch workflow; takes the approved SHA + approval reference; verifies BOTH preview hosts; actions pinned by full SHA. |
| `sync-v2.5.sh` | `.github/scripts/sync-v2.5.sh` | The hardened sync itself. The workflow runs this exact file; the harness tests this exact file. |
| `verify-deploy-v2.5.sh` | `.github/scripts/verify-deploy-v2.5.sh` | Post-push FULL-TREE served-byte verification with fetch-status discipline (F-D13 + F-D17), called per host by `sync-v2.5.sh`; v2.5 adds the manifest raw-byte gate (F-D31), per-segment canonical paths (F-D32), exact count comparison (F-D33), and bounded, specified polling tunables (F-D34). |
| `REQUIRED-ASSETS.txt` | `.github/scripts/REQUIRED-ASSETS.txt` | The independent mandatory asset manifest (F-D10 + F-D10a). Editing it is a package change requiring re-acceptance. |
| `approvals/` | `.github/scripts/approvals/` | The approvals registry (F-D16 binding + F-D23 strictness + F-D25 byte-exact parsing): one `<ref>.approval` entry per approval record, created by a repo writer from the ledger entry. See `approvals/README.md`. |
| `check-freshness-v2.5.sh` | ops tooling (not in the sync path) | Strict + semantic freshness checker for `sync-status.json` (F-D14 + F-D18 + F-D19 + F-D20 + F-D21 + F-D22 + F-D24 + F-D27 + F-D28), with the shared host-URL grammar (F-D35). |
| `EXPECTED-HOSTS.txt` | beside `check-freshness-v2.5.sh` (ops tooling) | The independent trusted host configuration (F-D20): the exact set of hosts a deployment attestation must cover. Editing it is a package change requiring re-acceptance. |
| `FRESHNESS-SPEC.md` | — (documentation) | The schema-/7 record, the checker contract, the verdict protocol, the trusted host set, the shared host-URL grammar, the verifier's manifest contract and polling-tunable semantics, and the mandated alarm wiring. |
| `TEST-REPORT-7.md` | — | Local proof: the 178 preserved v2.4 assertion mappings plus the 38 v2.5 regression assertions for F-D31..F-D35 (each fix paired with a defect proof against v2.4 itself), the fix map, and the reconciliation against MSG-2026-0042 and MSG-2026-0044. |
| `test/run-tests-v2.5.sh` | — | The harness. Builds synthetic fixtures; runs v1, v2, v2.1, v2.2, v2.3, v2.4 and v2.5 (groups B M N C X R G H). |
| `test/expected-results.json` | — | Machine-readable expected outcome for every assertion; the harness fails if reality disagrees. |
| `test/check-expected.py` | — | Compares harness results against `expected-results.json`. |
| `test/test-run-v2.5.log` | — | Raw output of the passing run. |
| `sync-mech-v2.5-package.zip` | — | Reproducible transfer package of this tree, with internal `MANIFEST.sha256`. |

## How v2.5 differs from v2.4 (per finding)

- **F-D31 — the manifest is gated as raw bytes.** Before any
  parsing or fetch, the verifier validates the manifest's raw
  bytes (embedded python3 gate, the F-D25 construction): legal
  bytes are TAB, LF, printable ASCII, and bytes ≥ 0x80 (UTF-8
  filename bytes — the filename policy is unchanged). Any other
  byte is a usage error (exit 2) naming byte and offset.
- **F-D32 — paths are validated per segment.** After the carried
  case lists, every manifest path's `/`-separated segments must
  each be non-empty and not `.` or `..` — the bare `..` and any
  separator-boundary variant are refused (exit 2) by construction.
- **F-D33 — counts are compared exactly.** The expected count is
  compared as a normalized decimal string; no shell arithmetic
  is performed, so no error status can be mistaken for equality.
  Leading-zero forms are still accepted, as in v2.4.
- **F-D34 — tunables are bounded and specified.** All three
  polling tunables are validated before the first fetch by
  digit-length-bounded checks (attempts 1–1000; timeout 1–86400;
  interval 0–86400 — the two upper bounds are new). The spec now
  defines empty-vs-unset: **UNSET selects the default;
  SET-BUT-EMPTY is a usage error (exit 2)**.
- **F-D35 — one shared host-URL grammar.** The checker's
  predicate is a precise grammar (FRESHNESS-SPEC.md): https only;
  no userinfo at all; strict per-label DNS form (1–63 chars,
  alphanumeric ends, no empty labels, host ≤ 253); an empty port
  delimiter is rejected while an in-range explicit port stays
  accepted; any fragment and any query are rejected; paths remain
  permitted. The status record is schema
  `geaexsmp-sync-status/7`.

How v2.4 differed from v2.3 (summary; TEST-REPORT-6 is the full
record): F-D24 duplicate JSON keys rejected at every level;
F-D25 the approval receipt parsed byte-exactly; F-D26 the
manifest-path→URL mapping enforced as a bijection; F-D27 both
sides of the host binding validated; F-D28 the verdict stream
gated as raw bytes; F-D29 polling values validated before use;
F-D30 interruption boundaries specified and fixtured. The status
record moved /5 → /6 in v2.4 and /6 → /7 in v2.5, each time
because the checker's acceptance rules changed.

Carried unchanged in substance from v2.4/v2.3/v2.2/v2.1/v2:
F-D1 explicit `public/` root, F-D2 mandatory routes, F-D3
blob-by-blob extraction, F-D4 entry rejection, F-D5 heartbeat,
F-D6 approval gate / no schedule, F-D7 pushed vs. deployed
recorded separately, F-D8 gate-stage aborts commit nothing, F-D9
SHA-pinned actions, F-D10 independent manifest, F-D10a server
route required, F-D11 exact path keys, F-D12 four-stage blob
identity, F-D13 full-tree verification, F-D13a both hosts
explicit, F-D14 strict freshness format, F-D15 honest outcomes
(exit 0/1/3, PARTIAL is PARTIAL, heartbeat rejection is failure,
never force-push), F-D16 approval references bound to records,
F-D17 fetch discipline, F-D18 semantic freshness validation,
F-D19 fail-closed verdict protocol, F-D20 host-set binding,
F-D21 semantic round 2, F-D22 complete verdict consumption,
F-D23 strict contained registry gate, F-D24 duplicate-key
rejection, F-D25 byte-exact receipt, F-D26 path↔URL bijection,
F-D27 host validation, F-D28 verdict byte gate, F-D29 polling
validation (accepted domain unchanged; rejection path hardened
by F-D34), F-D30 interruption boundaries.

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
3. Actions tab → **Sync preview from Calvin's fork (v2.5)** → Run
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
carry-forward) and required by the freshness checker and by the
verifier's byte gates.

## Rollback / last-good procedure (F-D15)

The preview repo's git history is the rollback mechanism; every
sync commit message carries the full source SHA it published, and
`sync-status.json` records what was pushed and what was verified.

- **Bad sync commit, not yet or wrongly deployed:** in the preview
  repo, `git revert <sync-commit>` and push — Cloudflare redeploys
  the previous tree. Then confirm the served bytes match the
  previous source **on both hosts** (the v2.5 verifier can be run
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
