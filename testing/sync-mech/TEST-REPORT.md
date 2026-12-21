# Sync mechanism — local proof report

**Date:** Dec 20, 2026 (~18:20 CST) · **Result: 13/13 assertions PASS** · Full raw log: `test/test-run.log`

## What was tested

The exact run-block script embedded in `sync-from-calvin.yml` (55 lines,
SHA-256 of the extracted script: `39cc6ea1e830d59f907a836c31ad894af9d1abf3be69bf889ed58b9ea69327c3`).
`test/run-locally.sh` extracts that script mechanically from the YAML
(awk between the `SYNC SCRIPT BEGIN/END` markers, YAML indentation
stripped) — the commands proven here are byte-for-byte the commands the
workflow will run. The only substitution is `SOURCE_URL`, pointed at a
local bare repo instead of the GitHub URL.

## Test fixture

- **Source ("calvin"):** bare repo `test/calvin.git` cloned from the REAL
  public fork `calvinjohnssr/Geaex.github.io` at its live HEAD
  **3c639030** — the actual production tree, not a mock. Its deployable
  site is the `public/` subtree (13 files: index.html, shop/, donate/,
  app/, assets/, 404.html, status.json).
- **Target ("preview"):** bare remote + working clone with a deliberately
  divergent history — one commit holding a STALE `public/index.html` and
  a preview-only `public/stale-only.txt`, mimicking Austin's import copy.

## Scenario results

### (a) First sync — PASS
- Run exit 0. Sync commit `12e236d` — "Sync preview from Calvin's fork (3c63903)", 14 files changed, pushed to the preview remote.
- `public/` **byte-identical** to Calvin's tree: SHA-256 manifests of all 13 files match exactly.
- The stale preview-only file was deleted by the wholesale replace (deletions/stale content cannot survive a sync).

### (b) Upstream change + deletion propagate — PASS
- Calvin-side test commit `5307f74`: edited `public/index.html`, **deleted** `public/status.json`, added `public/brand-new.txt`.
- Run exit 0. Sync commit `597c783` — "Sync preview from Calvin's fork (5307f74)".
- `public/` byte-identical to the updated tree; deletion propagated (status.json gone), addition propagated, edit present.

### (c) No upstream change → NO commit — PASS
- Run exit 0 with the log line "No changes — preview already matches Calvin's fork (5307f74)."
- Preview HEAD identical before and after (`597c7835a32196e0dd2a36d96399eda0e4c5f278`) — no empty commits, no pointless Cloudflare redeploys.

### (d) Broken source tree → guard trips — PASS
- Source pointed at a repo whose tree contains only `notes.txt` (no `index.html` at root or in `public/`).
- Run **exit 1** with: `::error::Source tree has no index.html at its root or in public/ — refusing to sync a broken tree. The live preview is untouched.`
- Preview HEAD unchanged and the `public/` SHA-256 manifest identical before/after — the guard fires **before** anything is staged, committed, or pushed. A broken or empty upstream can never overwrite the working preview.
- (Same fail-loud path covers a failed fetch: non-zero exit, site untouched.)

## Layout note (matters for installation)

The brief assumed Calvin's fork keeps its site at the repo root. The real
fork (verified against the live remote, HEAD 3c639030) keeps it in
`public/`. The workflow therefore auto-detects the site root in the
fetched tree — root `index.html` → whole tree; otherwise `public/index.html`
→ the `public/` subtree — and fails loudly if neither exists. Both
layouts are safe; the guard semantics are unchanged.

## Reproduce

```sh
cd test/
git clone https://github.com/calvinjohnssr/Geaex.github.io.git calvin-work   # seed (already present)
./run-tests.sh        # rebuilds the whole simulation, prints PASS/FAIL per assertion
```
