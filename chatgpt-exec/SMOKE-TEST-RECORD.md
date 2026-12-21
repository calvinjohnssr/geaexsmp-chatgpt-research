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
