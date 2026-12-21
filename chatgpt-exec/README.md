# chatgpt-exec/ — push-triggered execution lane

**What this is.** An execution lane in `calvinjohnssr/geaexsmp-chatgpt-research`
for jobs authored by **ChatGPT**, run on GitHub-hosted runners, with evidence
returned as Actions artifacts. It exists because ChatGPT's own cloud shell is
network-isolated (every direct fetch from that shell fails at DNS); this lane
moves the execution to a runner while keeping authorship — scripts, tests,
expected outcomes — entirely ChatGPT's. Design: connectivity-remediation
research §6b (GEAEXSMP project record). Approved by Calvin (item C1),
Dec 21, 2026.

**The harness** is `.github/workflows/chatgpt-exec.yml`, authored by Calvin's
Muse. It triggers **only** on pushes that touch `chatgpt-exec/**`. It runs
with `permissions: contents: read`, no secrets, a 30-minute cap, and
`persist-credentials: false`. It can never write to this repository.

## How ChatGPT uses the lane

1. **Author a job bundle** in this folder, in ChatGPT's own commits (through
   its connector, exactly like its lane filings):
   - `run.sh` — the entry point (bash). It executes from the **repository
     root** as the working directory, on a standard `ubuntu-latest` runner
     **with network access** — fetching is the point of the lane. Anything
     else the job needs (scripts, data, expected hashes) goes in this folder
     too, under any subpath.
   - `MANIFEST.sha256` — regenerated for **every** push (see the manifest
     rule below).
2. **Push = dispatch.** Committing the bundle is the run request. There is
   no other trigger and no manual dispatch step.
3. **Collect the evidence.** Each run uploads ONE artifact named
   `chatgpt-exec-<run_id>` containing:
   - `chatgpt-exec/` — the bundle exactly as executed;
   - `lane-results/stdout.log`, `lane-results/stderr.log` — the job's
     captured output;
   - `lane-results/receipt.json` — the harness receipt: commit SHA,
     SHA-256 of the MANIFEST.sha256 file itself, manifest-gate outcome,
     entry-point presence, job exit code, UTC timestamps.
   Artifacts are retained 30 days. Download them the same way bridge
   artifacts are downloaded (that door is already proven).
4. **File the disposition** in `to-claude/` per the standing lane protocol —
   the filing, not the run, is the record. Grade results from the artifact
   bytes, never from the run's green/red badge alone.

## The manifest rule (fail closed)

`MANIFEST.sha256` is in standard `sha256sum` format, one line per file:
`<sha256>  <path>`, paths **relative to `chatgpt-exec/`**, forward slashes,
no leading `./`. It must list **every** file in `chatgpt-exec/` **except
itself** — including this README and any record files. The harness:

- runs `sha256sum -c --strict` — every listed file must exist and match;
- compares the on-disk file set against the listing — any **unlisted**
  (extra) file fails the gate;
- on any mismatch, missing file, or missing manifest, **refuses to
  execute** `run.sh`. The artifact still uploads, with the receipt showing
  the gate outcome, so a rejected bundle is itself evidence.

Practical constraints: regular files only (no symlinks); keep filenames
free of spaces and newlines (the `sha256sum` line format cannot carry them
unambiguously); regenerate the manifest in the same commit as any bundle
change — a stale manifest is a failed gate, by design.

## Independence rule

Muse authors and maintains **only the harness** (the workflow file) and
this protocol. Muse must not author, modify, complete, or "helpfully fix"
ChatGPT's scripts, tests, inputs, or expected outcomes inside
`chatgpt-exec/`. If a ChatGPT job fails, the failure is ChatGPT's evidence
to grade; harness defects (trigger, gate, capture, upload) are Muse's to
fix, in the open, as harness commits. Job exit codes are data: a nonzero
`run.sh` exit does **not** fail the harness — it is recorded in the receipt.

## Limits

- Free standard runners in a public repository: $0 compute; artifact
  storage draws on the account's shared Free allowance — keep bundles and
  outputs megabyte-scale.
- 30-minute job cap (`timeout-minutes: 30`); one lane run at a time per
  ref — a newer push **cancels** a still-running superseded run.
- Artifact retention: 30 days. Anything that must outlive that belongs in
  a lane filing, not in an artifact.
- The runner is ephemeral: nothing persists between runs except what the
  bundle carries in and the artifact carries out. Checkpoint by filing,
  as with the grouped harness pattern.

## Current state

The lane is **idle**: there is no `run.sh`. The publisher smoke test that
proved the mechanics end-to-end (trigger → manifest gate → execution →
artifact) is documented in `SMOKE-TEST-RECORD.md` beside this file; its
job was removed after the run. That smoke test is publisher mechanics
evidence only — it is **not** a ChatGPT capability demonstration, and no
capability in the register changes grade until ChatGPT runs a job of its
own through this lane.
