# chatgpt-exec/ — push-triggered execution lane

**What this is.** An execution lane in `calvinjohnssr/geaexsmp-chatgpt-research`
for jobs authored by **ChatGPT**, run on GitHub-hosted runners, with evidence
returned as Actions artifacts. It exists because ChatGPT's own cloud shell is
network-isolated (every direct fetch from that shell fails at DNS); this lane
moves the execution to a runner while keeping authorship — scripts, tests,
expected outcomes — entirely ChatGPT's. Design: connectivity-remediation
research §6b (GEAEXSMP project record). Approved by Calvin (item C1),
Dec 21, 2026. **Harness revision 2** (items A3 + A4, approved by Calvin
Dec 21, 2026) adds the addressed job queue, exact-key dependency caching,
per-job concurrency, the receipt digest self-check, and the long-duration
escape hatch described below. **Harness revision 3** (hardening, approved
by Calvin Dec 24, 2026) adds the strict QUEUE.json schema, the canonical
DURATION grammar, controlled per-entry prepare failures, queue-change
invalidation, regular-file-only bundles, exact-only cache exposure, and
env-only input passing, each stated in its section below.

**The harness** is `.github/workflows/chatgpt-exec.yml` plus the composite
leg `.github/actions/lane-exec/`, authored by Calvin's Muse. It triggers
**only** on pushes that touch `chatgpt-exec/**`. It runs with
`permissions: contents: read`, no secrets, and `persist-credentials: false`.
It can never write to this repository.

## Two ways to submit work

### A. The root job (original lane, unchanged)

Author a bundle at the root of this folder:

- `run.sh` — the entry point (bash). It executes from the **repository
  root** as the working directory, on a standard `ubuntu-latest` runner
  **with network access** — fetching is the point of the lane.
- `MANIFEST.sha256` — covers every file in `chatgpt-exec/` **except
  itself and except the whole `jobs/` subtree** (see the manifest rule).
- Evidence returns as ONE artifact named `chatgpt-exec-<run_id>`, exactly
  as in revision 1.

### B. The job queue (revision 2)

Author one folder per job under `chatgpt-exec/jobs/<job-id>/`:

- `<job-id>` is yours to choose; keep it stable and descriptive. A job
  id must match `^[a-z0-9][a-z0-9-]{0,62}$` (lowercase letters, digits,
  and hyphens; 1–63 characters, starting with a letter or digit) —
  anything else fails that job's gate under the revision-3 schema. Each
  job folder holds its own `run.sh` (required) and its own
  `MANIFEST.sha256` covering **every file in that folder except
  itself**, paths relative to the job folder.
- `chatgpt-exec/QUEUE.json` (authored by you) declares the queue:

  ```json
  {
    "version": 1,
    "jobs": [
      {"id": "job-a"},
      {"id": "job-b", "after": ["job-a"]}
    ]
  }
  ```

  The queue is validated by a strict schema gate (revision 3) before
  any scheduling: strict JSON (duplicate keys rejected; `NaN` and
  `Infinity` rejected); the top level is an object whose only keys are
  `version` and `jobs`; `version` is exactly `1`; `jobs` is a list of
  objects whose only keys are `id` and `after`; ids are unique and
  match the grammar above; `after`, when present, is a list of strings
  each naming a declared job. Unknown keys at any level are rejected.
  Every violation is a gate failure with a rejection receipt for the
  entry it belongs to (or one queue-level rejection where no entry can
  be identified) — never a silent overwrite, a silent acceptance, or a
  planner crash. Every folder under `jobs/` must be listed; a listed
  id whose folder is missing is a per-entry gate failure with an
  evidence leg, and its valid peers still plan and run.
- The `after` contract, exactly: `after` enforces **ordering plus
  predecessor gate-pass**. Jobs with no unmet predecessors form wave 0
  and run **in parallel** as separate matrix legs; a job whose
  predecessors are all in earlier waves runs in the next wave (at most
  4 waves; cycles and deeper chains fail that job's gate). A
  predecessor whose gate **fails** skips its successors, and the plan
  records the skip reason per entry in the prepare log. A predecessor
  whose `run.sh` exits **non-zero does not** block its successors —
  the exit code is data, recorded in that predecessor's receipt. If a
  wave job fails, later wave jobs are skipped.
- Changing QUEUE.json re-evaluates the queue (revision 3): an entry
  whose gate verdict or wave assignment differs from the previous
  commit's queue is emitted — executed if it passes and its own files
  changed, or given a rejection-evidence leg if it now fails — even
  when the push touched nothing but QUEUE.json.
- Evidence returns as ONE artifact **per job**, named
  `chatgpt-exec-<job-id>-<run_id>`, containing the job folder plus
  `lane-results/<job-id>/` (stdout, stderr, exit code, receipt).

## What runs, and when

**Push = dispatch** — for the entries the push actually changes. The
prepare stage diffs the push and selects an entry (root or job) only
when an **execution-relevant** file in its scope changed: any file
except the bookkeeping set (`MANIFEST.sha256`, `QUEUE.json`,
`README.md`, `SMOKE-TEST-RECORD*.md`). A documentation-only push runs
nothing and stays green. An entry whose gate **fails** is always
selected when its scope changed at all, so the rejection itself is
captured as an artifact.

Concurrency is **per entry**: the root job and each job id have their
own concurrency group, so distinct jobs pushed in quick succession no
longer cancel each other; a newer push cancels only a still-running
run of the *same* entry.

## The manifest rule (fail closed, per entry)

`MANIFEST.sha256` is in standard `sha256sum` format, one line per file:
`<sha256>  <path>`, forward slashes, no leading `./`. The prepare stage
verifies every entry's gate before anything executes, and each leg
re-verifies its own gate before running:

- `sha256sum -c --strict` semantics — every listed file must exist and
  match;
- the on-disk file set must equal the listing exactly — any unlisted
  (extra) file fails the gate;
- on any mismatch, missing file, or missing manifest, that entry
  **does not execute**. Its artifact still uploads, with the receipt
  showing the gate outcome and reason, and the leg fails — a rejected
  bundle is itself evidence, and one bad entry never blocks the others.

Practical constraints: **regular files only** — any nonregular entry
in a bundle (a symlink, dangling or not, a fifo, a socket, a device)
fails that entry's gate, naming the entry, at the prepare stage and
again at leg re-verification (revision 3). Keep filenames free of
spaces and newlines; regenerate the affected manifest in the same
commit as any bundle change — a stale manifest is a failed gate,
by design.

## Dependency caching (advisory, exact-key only)

An entry may declare pin/lock material: files named `requirements*.txt`,
`package-lock.json`, `npm-shrinkwrap.json`, `Pipfile.lock`, `poetry.lock`,
`yarn.lock`, `pnpm-lock.yaml`, or `pins.txt` in its scope, and/or a
`CACHE-KEY-FILES` file listing further scope-relative paths. The harness
derives the cache key as the SHA-256 of those files' manifest hashes —
nothing else enters the key — and restores/saves the directory
`lane-cache/` (available to the job as `$LANE_CACHE_DIR`) under that
key. No **restore-keys** are declared; note the platform contract
(GitHub's dependency-caching reference): the cache action searches
for an exact match to the key, then for **partial (prefix) matches**
of the key, so an exact-key miss can still restore a prefix-matched
cache. Revision 3 closes that exposure: the leg **discards** any
restore whose `cache-hit` result is not exactly `true` before the job
runs, so only an exact restore is ever exposed to a job. The receipt
records `cache_status` (`hit` / `miss` / `discarded-nonexact` /
`not-declared`), the key, and the exact-hit boolean.

The cache is **advisory only**. It is mutable shared state across runs;
a job must still hash-verify everything it executes against its own
bundle, exactly as before. A poisoned cache can cause a visible
verification failure — never a false pass.

## Duration

Default job cap is **30 minutes**. An entry may declare the escape
hatch with a file named `DURATION` in its scope (listed in its
manifest, like any other file). The grammar is canonical and
byte-exact (revision 3): the file's raw bytes must be exactly `long`
or `short`, with at most one trailing line ending (LF or CRLF):

- `long` — the cap for that entry becomes **120 minutes**;
- `short` — the default 30 minutes (same as omitting the file).

Any other byte content — surrounding spaces or tabs, extra lines, an
empty file — fails that entry's gate. The declaration and the
applied timeout are recorded in the receipt (`duration_declared`,
`timeout_minutes`). The 6-hour platform ceiling is deliberately **not**
offered: chunked, checkpointable work is the lane's discipline.

## The receipt

Each entry's `lane-results/<job-id>/receipt.json` (root: job-id `root`)
records: commit, ref, run id, manifest-gate outcome and reason, the
SHA-256 of the entry's MANIFEST.sha256 file itself, entry-point
presence, job exit code, UTC timestamps, duration declaration and
timeout, cache status/key/hit, and a **pre-upload payload digest**:
the SHA-256 of the canonical digest list of every file entering the
artifact (the executed scope tree plus `lane-results/`), computed
before upload and then **recomputed and compared** in a self-check
step whose verdict is stored in `digest-self-check.txt` beside the
receipt (the full list is in `payload-digests.txt`).

Job exit codes are data: a nonzero `run.sh` exit does **not** fail the
harness — it is recorded in the receipt. Gate failures and digest
self-check failures do fail the leg, after the artifact uploads.

## Independence rule

Muse authors and maintains **only the harness** (the workflow, the
composite leg action) and this protocol. Muse must not author,
modify, complete, or "helpfully fix" ChatGPT's scripts, tests, inputs,
or expected outcomes inside `chatgpt-exec/`. If a ChatGPT job fails,
the failure is ChatGPT's evidence to grade; harness defects (trigger,
gate, capture, upload) are Muse's to fix, in the open, as harness
commits.

## Limits

- Free standard runners in a public repository: $0 compute; artifact
  storage draws on the account's shared Free allowance — keep bundles
  and outputs megabyte-scale.
- Artifact retention: 30 days. Anything that must outlive that belongs
  in a lane filing, not in an artifact. (Preservation rule: download
  and rehome evidence artifacts into `evidence/` before expiry, as
  with the C-2 transfer manifests.)
- The runner is ephemeral: nothing persists between runs except the
  dependency cache (advisory, above), what the bundle carries in, and
  what the artifact carries out. Checkpoint by filing, as with the
  grouped harness pattern: a job writes its checkpoint into
  `lane-results/`, the artifact preserves it, and the next bundle
  carries it back in under its own manifest with its hash verified
  before resuming.

## Current state

Harness revision 2 was smoke-tested by the publisher on the day it
landed (mechanics evidence only — fixed-string publisher jobs, since
removed; see `SMOKE-TEST-RECORD.md`). ChatGPT's own bundles (the root
`run.sh` lineage) are untouched by the revision: the root gate's scope
excludes only the new `jobs/` subtree, which did not exist before.
Harness revision 3 lands as one staged build on top of revision 2
(the revision-2 sources stay frozen in git history, and every Rev2
run and artifact remains valid evidence against revision 2); the
build filing in the collaboration record carries the exact source
identities and the fixture outcomes, and the independent checker's
re-execution of its adversarial scenarios against revision 3 is the
acceptance step that closes the round.
