# Preview sync mechanism v2 — HARDENED, approval-gated

**What this is:** the corrected successor to the v1 sync workflow. It
keeps Austin's preview site (`preview.geaexsmp.net`, repo
`dgzrhb7f67-commits/geaexsmp-preview`) in step with Calvin's development
fork (`calvinjohnssr/Geaex.github.io`) — but only publishes a source
commit a human has explicitly approved, only publishes a complete and
verified tree, and attests every run.

**Why v2 exists:** ChatGPT's independent acceptance audit (filing
`MSG-2026-0000-consolidated-acceptance-audit-joint-directive`, body
SHA-256 `95787cd7c5ed1f0dea9451b9de905b93701e001311ce8f6fc001e2b8f804ddac`,
Section D) reproduced v1's 13/13 baseline and then broke it
adversarially: v1 could publish the wrong tree (F-D1), delete routes
(F-D2), silently omit tracked files (F-D3), publish a symlink (F-D4),
stall invisibly (F-D5), auto-publish unreviewed commits (F-D6), and
report a push as a deployment (F-D7), with a mutable action reference
(F-D9). **v1 is preserved untouched as evidence in `sync-mech/` — do not
install it.** Local proof for v2: `TEST-REPORT-2.md` (39/39).

**Status: BUILT + LOCALLY PROVEN. NOT INSTALLED. Installation requires
Austin's Muse's independent acceptance first, then Austin's explicit
installation decision. Nothing in this package authorizes installation.**

## Files in this package

| File | Installs at (preview repo) | Purpose |
|---|---|---|
| `sync-from-calvin-v2.yml` | `.github/workflows/sync-from-calvin-v2.yml` | Manual-dispatch workflow; takes the approved SHA; actions pinned by full SHA. |
| `sync-v2.sh` | `.github/scripts/sync-v2.sh` | The hardened sync itself. The workflow runs this exact file; the harness tests this exact file. |
| `verify-deploy.sh` | `.github/scripts/verify-deploy.sh` | Post-push served-byte verification (F-D7), called by `sync-v2.sh`. |
| `check-freshness.sh` | `.github/scripts/check-freshness.sh` (optional) | Freshness alarm reader for `sync-status.json` (F-D5). |
| `FRESHNESS-SPEC.md` | — (documentation) | How the heartbeat + alarm work and how to wire the alarm. Spec only; enables nothing. |
| `TEST-REPORT-2.md` | — | Local proof: 13 baseline + 26 regression/control assertions, all passing. |
| `test/run-tests-v2.sh` | — | The harness. Builds synthetic fixtures; runs both v1 and v2. |
| `test/test-run-v2.log` | — | Raw output of the passing run. |

## How v2 differs from v1 (per audit finding)

- **F-D1 — explicit root.** The site root is `public/` ONLY. A root-level
  `index.html` alongside `public/` is an ambiguity and aborts the run.
- **F-D2 — completeness gate.** Mandatory routes (`/`, `/shop/`,
  `/donate/`, `/app/`) must exist in the source tree, and the full tree
  manifest is validated, before anything is staged. An incomplete source
  can never replace the site.
- **F-D3 — no `git archive`.** Files are extracted blob-by-blob with
  `git cat-file` (immune to `export-ignore`), then the staged tree is
  verified file-by-file against the git tree manifest: identical paths,
  identical SHA-256 bytes, identical modes. Any drift aborts pre-staging.
- **F-D4 — no funny entries.** Symlinks (120000), submodules/gitlinks
  (160000), non-blob entries, unsupported modes, and unsafe paths abort
  the run before extraction.
- **F-D5 — heartbeat.** Every completed run commits `sync-status.json`
  (repo root, outside the site tree): run time (UTC), result, source SHA,
  approved SHA, pushed commit, deployed attestation. Aborted runs commit
  nothing — a stale heartbeat plus red runs is the stall signal, and
  `check-freshness.sh` alarms when the last success is > 6h old.
- **F-D6 — approval gate, no schedule.** The cron trigger is GONE. The
  workflow runs only on manual dispatch, and the dispatcher must supply
  `approved_sha` — the full SHA of the source commit a human approved.
  The script fetches the exact branch ref and aborts unless HEAD equals
  that SHA. Trade-off, stated plainly: freshness is now a deliberate
  human act; the heartbeat + alarm exist so a forgotten sync is visible.
- **F-D7 — push ≠ deploy.** After pushing, the sync polls the served
  routes and byte-compares them with the pushed tree. `sync-status.json`
  records `pushed_commit` and `deployed_source_sha`/`deploy_status`
  separately. If the served bytes don't match, the status is
  `DEPLOY-UNVERIFIED` — a warning state, never a success claim.
- **F-D9 — pinned actions.** `actions/checkout` is pinned to the full
  reviewed SHA of v4.2.2 (`11bd71901bbe5b1630ceea73d27597364c9af683`).

## Installation (ONLY after independent acceptance + Austin's decision)

1. In `dgzrhb7f67-commits/geaexsmp-preview`, add the three code files at
   the paths in the table above (workflow + both scripts).
2. Actions tab → **Sync preview from Calvin's fork (v2)** → Run
   workflow → paste the full SHA of Calvin's fork `main` that Austin
   approved → Run.
3. Read the run's attestation: the new `sync-status.json` in the repo
   root. `result: SUCCESS` (or `NO_CHANGE`), `deploy_status: VERIFIED`
   is a complete, honest success. `DEPLOY-UNVERIFIED` means the push
   landed but the served bytes had not caught up when polling ended —
   re-check the preview, and use the rollback procedure below if the
   served content is actually wrong.
4. Optionally wire the freshness alarm per `FRESHNESS-SPEC.md`.
5. **Report the run ID back to Calvin's side**, as with v1.

Permissions: the workflow needs only `contents: write` on the preview
repo. No secrets, no tokens: Calvin's fork is public, the fetch is
anonymous.

## Rollback / last-good procedure (F-D7)

The preview repo's git history is the rollback mechanism; every sync
commit message carries the full source SHA it published, and
`sync-status.json` records what was pushed and what was verified served.

- **Bad sync commit, not yet or wrongly deployed:** in the preview repo,
  `git revert <sync-commit>` (or reset to the previous sync commit and
  force-push, if Austin prefers) and push — Cloudflare redeploys the
  previous tree. Then verify the four routes serve the old bytes.
- **DEPLOY-UNVERIFIED that does not resolve:** check the Cloudflare
  Pages deployment for the pushed commit. If the deployment failed,
  retry it in Cloudflare; if the deployed content is wrong, revert as
  above. Do NOT dispatch another sync until the deployed state is
  understood — stacking syncs on an unverified deploy hides the fault.
- **Source-side mistake (bad commit approved by accident):** fix forward
  in Calvin's fork, approve the new SHA, dispatch again. The approval
  gate means a bad *unapproved* commit can never reach the preview.

## The one standing warning

`public/` in the preview repo is a **mirror**. Anything hand-edited or
hand-added inside `public/` is overwritten or deleted by the next sync —
by design, so the preview can never silently drift from Calvin's fork.
Site changes are made in Calvin's fork, never in the preview repo.
Files outside `public/` (README, `sync-status.json`, `.github/`) are
not touched by the sync.
