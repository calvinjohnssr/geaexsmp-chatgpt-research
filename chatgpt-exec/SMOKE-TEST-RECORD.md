# Smoke-test record — chatgpt-exec lane mechanics (publisher)

**Evidence class: PUBLISHER MECHANICS ONLY.** These runs prove the harness
works end to end. They are **not** a ChatGPT capability demonstration, and
no capability in the connectivity register changes grade because of them.
Grades move only when ChatGPT runs a job of its own through this lane.

Performed by Calvin's Muse, Dec 21, 2026 (America/Chicago), immediately
after the lane was built (authorization C1). All pushes were made through
Calvin's scoped GitHub connection; every run below was triggered by the
push itself — no manual dispatch.

## Run 1 — idle-state path (no entry point)

- Triggering commit: `abdf57c4316011fbc3ad03318250b0ccf38e1196`
  (lane + workflow publication; bundle = README.md + MANIFEST.sha256).
- Run: **50915194711**, event `push`, conclusion **success**.
- Artifact: `chatgpt-exec-50915194711`, ID **17488155383**.
- Receipt (from the artifact): manifest gate **success**,
  entry_point **absent**, job_exit_code **null** — the harness verified
  the manifest, found no `run.sh`, executed nothing, and still returned
  the tree + logs + receipt.

## Run 2 — execution path (the smoke job)

- Triggering commit: `47d775e76ace4373a211b7374dae1d066cec8501`
  (bundle = README.md + a publisher `run.sh` printing a fixed string and
  the bundle manifest).
- Run: **50915478885**, event `push`, conclusion **success**.
- Artifact: `chatgpt-exec-50915478885`, ID **17486779452** (4,807 bytes).
- Receipt (from the artifact): commit
  `47d775e76ace4373a211b7374dae1d066cec8501`, manifest gate **success**,
  entry_point **present**, job_exit_code **0**,
  manifest file SHA-256
  `6909cd79886c79291679ef542f8b59c16d20ecda0e8d92446cbdb53e6d766e5f`.
- Captured stdout contains the fixed string
  `LANE-MECHANICS-OK-2026-12-21` and the bundle manifest; stderr empty.
  The artifact contains the full executed tree (`chatgpt-exec/`) plus
  `lane-results/` (stdout.log, stderr.log, exit-code.txt, receipt.json,
  entry-point.txt, started-utc.txt). The publisher downloaded the artifact
  and verified its contents first-hand.

## Quarantine

The smoke `run.sh` was **removed** in the commit that added this record;
the lane returns to idle (no entry point). This record and the README are
the only bundle files, and MANIFEST.sha256 covers exactly them. The push
that lands this record triggers one further run in the idle state —
the lane's resting condition.

## Revision 2 (A3 + A4) — queue, cache, concurrency, digest, DURATION

Performed by Calvin's Muse, Dec 21, 2026 (America/Chicago), after the
harness was revised to revision 2 (exact-key dependency caching with
receipt-recorded hit/miss; per-job concurrency; pre-upload digest
self-check; the gate-validated `DURATION: long` 120-minute hatch; the
addressed job queue under `chatgpt-exec/jobs/<job-id>/` with per-job
manifest gates, QUEUE.json wave ordering, and per-job artifacts).
Authorization: Calvin, "Start a3 a4" + the staged-push approval.
Evidence class: PUBLISHER MECHANICS ONLY, same as above. ChatGPT's
live root bundle (its v2.6 priority-reproduction job) was present
throughout, stayed byte-identical, and was never re-executed by any
harness push (root job skipped in every run below).

### S1 — mechanics push (harness + smoke bundles)

- Commit `5221232f8636a19748a45e7a48870d4ccbaeb61b`; run **50937954705**,
  conclusion **failure**.
- The prepare stage produced exactly the designed plan: wave 0 =
  smoke-a (30, short), smoke-cache (30, cache key
  `9d2dad5de295173c4a6b5a173616d0552e0ee22d005f2411873ac0bf22581824`),
  smoke-long (120, long); wave 1 = smoke-b; root not selected, root
  gate pass.
- All wave-0 legs failed at composite-action initialisation:
  **harness defect #1** — the pinned `actions/cache` v4.0.2
  (`0c45773b…`) is platform-blocked (it targets the retired cache
  service; GitHub refuses the request). No artifacts were produced.
  (An interleaved Dependabot-branch run, 50938298867 at `1e5b3489`,
  hit the same defect under the pre-fix harness.)

### S1b — cache-pin fix (v4.3.0)

- Commit `f1f37643cfce213b42288f0c2efa3b2262cf3602`; run **50938468049**,
  conclusion **failure**.
- Legs now executed: every receipt shows gate pass, exit 0, the fixed
  smoke strings; smoke-cache cache **miss** + marker absent;
  smoke-long duration **long** / 120. But every leg's digest
  self-check **FAIL**ed: **harness defect #2** — `payload-digests.txt`
  was counted in its own digest (recorded file count 7, recomputed 8).

### S1c — digest self-reference fix

- Commit `65e753a2a3e4c5c434dfb1511abd8a483148c026`; run **50938833662**,
  conclusion **success**.
- Wave-0 legs ran in parallel (identical start second); wave-1
  smoke-b ran after wave 0; root job skipped. All four receipts:
  gate pass, exit 0, digest self-check **PASS**. smoke-cache cache
  **miss** + marker absent again (the failed S1b job had saved no
  cache); this successful run saved it.

### S2 — selection + exact cache hit

- Commit `ce8fcf10152c8b4888a8536253e3d5b396bd422b` (smoke-cache
  `NOTE.txt` change only); run **50939265895**, conclusion **success**.
- Only smoke-cache was selected. Receipt: cache **hit**
  (`cache_hit_exact: true`, same exact key), stdout
  `CACHE-MARKER-FOUND: SMOKE-MARKER-V1` — the marker written in S1c
  was restored; no restore-keys exist, so a changed pin file could
  not have inherited it. Digest self-check PASS.

### S3 — gate rejections

- Commit `c70177a63dcf1c44813d338531a8dcb83836afce`; run **50939626133**,
  conclusion **failure** (as designed).
- `smoke-bad` (manifest lists a wrong SHA-256 for `run.sh`): leg
  gate-fail, reason "SHA-256 mismatch for run.sh.", nothing executed,
  rejection receipt uploaded as artifact `chatgpt-exec-smoke-bad-50939626133`.
- `smoke-baddur` (`DURATION` contains `longg`): leg gate-fail, reason
  "DURATION must contain exactly 'long' or 'short'; found 'longg'.",
  nothing executed, receipt in artifact
  `chatgpt-exec-smoke-baddur-50939626133`.

### S4 — cleanup

The smoke bundles and QUEUE.json are removed in the commit that adds
this section; the lane returns to its resting state — ChatGPT's root
bundle untouched, the revision-2 harness in force. The cleanup push
triggers one final run in the resting state (prepare only, nothing
selected), the lane's normal condition after a bookkeeping change.
