# Preview sync mechanism — install + operate

**What this is:** a single GitHub Actions workflow that keeps Austin's
preview site (`preview.geaexsmp.net`, repo
`dgzrhb7f67-commits/geaexsmp-preview`) in step with Calvin's development
fork (`calvinjohnssr/Geaex.github.io`).

**Why it works this way:** the preview repo is an *import copy* — it has
an independent git history, so Calvin's fork can never be merged into
it. Instead, every 3 hours the workflow fetches Calvin's (public) fork,
copies its site tree over the preview's `public/` directory wholesale
(additions, edits **and deletions** all propagate), and commits + pushes
only if something actually changed. Cloudflare Pages auto-deploys on
that push. Locally proven 13/13 — see `TEST-REPORT.md`.

**Files in this package**

| File | Purpose |
|---|---|
| `sync-from-calvin.yml` | The workflow. Installs at `.github/workflows/sync-from-calvin.yml` in the preview repo. |
| `TEST-REPORT.md` | The local proof: four scenarios, real fork tree, all passing. |
| `test/` | The proof harness (`run-tests.sh`, `run-locally.sh`) and its fixture repos. |
| `CHECKPOINT.md` | Build log. |

---

## Installation — Route A (Austin's side installs it)

1. In `dgzrhb7f67-commits/geaexsmp-preview`, create the file
   **`.github/workflows/sync-from-calvin.yml`** with the exact contents
   of `sync-from-calvin.yml` from this package (GitHub web UI: Add file →
   Create new file, or push it from a local clone).
2. Go to the repo's **Actions** tab → **Sync preview from Calvin's fork**
   → **Run workflow** (manual first run).
3. **Report the run ID back to Calvin's side.** A green run that ends in
   either a "Sync preview from Calvin's fork (…)" commit or the line
   "No changes — preview already matches" means the mechanism is live.
4. Nothing else to configure: no secrets, no tokens, no settings.
   Calvin's fork is public, so the fetch is anonymous; the workflow's
   only permission is `contents: write` on the preview repo itself.

## Installation — Route B (Calvin's side installs it)

1. Austin adds **calvinjohnssr** as a collaborator on
   `geaexsmp-preview` (Settings → Collaborators → Add people).
2. Calvin's side pushes the workflow file, runs it once manually, and
   verifies the sync commit + the deployed preview before reporting done.
3. Austin can remove the collaborator afterwards if he prefers — the
   workflow runs under the repo's own Actions token, not Calvin's
   access. (Keeping access just makes future fixes faster.)

---

## Operating notes

**Healthy looks like:** the preview repo's commit history gains a
`Sync preview from Calvin's fork (<hash>)` commit whenever Calvin's fork
changes (the hash is Calvin's source commit — the two sides can always
be compared at a glance), and the Actions tab shows a run every 3 hours
(at :17 past). Runs with nothing to do finish green with "No changes" —
that is normal, not a failure.

**A failed (red) run means** the sync refused to touch the site, on
purpose. The two designed failure causes, both printed in the run log:
- *Fetch failed* — GitHub/network trouble or Calvin's fork unreachable.
  Usually transient; the next scheduled run retries.
- *Source tree has no index.html* — Calvin's fork is in a broken state.
  The workflow fails **before** staging anything, so the last good
  preview stays live. This is the guard working, not the sync breaking.
Either way: a red run never publishes anything. Check the log's
`::error::` line for which one fired.

**Pause it:** repo → Actions → **Sync preview from Calvin's fork** →
the `···` menu → **Disable workflow**. Re-enable the same way. (Deleting
the YAML file also stops it permanently.)

**The one standing warning:** `public/` in the preview repo is a
**mirror**. Anything hand-edited or hand-added inside `public/` is
overwritten or deleted by the next sync — by design, so the preview can
never silently drift from Calvin's fork. Site changes are made in
Calvin's fork, never in the preview repo. Files *outside* `public/`
(e.g. the repo README) are not touched by the sync.
