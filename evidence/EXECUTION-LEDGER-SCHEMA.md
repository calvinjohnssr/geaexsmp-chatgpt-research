# GEAEXSMP — Execution Ledger: schema note

`evidence/execution-ledger.json` is the machine-readable execution
ledger required by the Dec 20, 2026 execution directive (§9). It
**integrates with** the existing communications protocol — the
message ledger (`LEDGER.md`, in calvinjohnssr/geaexsmp-ai-collaboration)
remains the record of filings, and `PROJECT.md` remains the narrative
record. This ledger tracks *work items and their verification state*;
it is not a competing governance system.

## Fields (one object per item in `items[]`)

| Field | Meaning |
|---|---|
| `task_id` | Stable ID; never reused or renumbered. |
| `title` | What the item is. |
| `round` | Research/build round or register it belongs to. |
| `dependencies` | `task_id`s that must complete first. |
| `assigned_agent` | Muse / ChatGPT / Austin / a named lane. |
| `approval_status` | The gate, if any, and its state. Owner gates name Austin; build approvals name Calvin. |
| `pinned_inputs` | Exact revisions (commit SHAs, versions) the work ran against. |
| `input_hashes` | SHA-256 of pinned input artifacts. |
| `environment` | Where execution happened/will happen, with versions where known. |
| `status` | One of the enum below. |
| `attempt_count` | Recorded attempts (retries of an identical failed operation are not silently repeated — §10). |
| `last_verified_checkpoint` | The document/point where the item's state was last verified. |
| `outputs` | Artifact locations (repo@commit, repo paths, or local record paths). |
| `output_hashes` | SHA-256 of output artifacts. |
| `failure_reason` | For BLOCKED/FAILED: the exact blocker or error, never a euphemism. |
| `next_action` | The single next executable action. |
| `independent_verification` | `{status, by, evidence}` — see below. |

## Status enum (directive §9)

`PENDING, READY, RUNNING, BLOCKED, FAILED, PASSED,
INDEPENDENTLY_VERIFIED, SUPERSEDED`

**A publisher PASSED is not an independent verification.** An item
may carry `status: INDEPENDENTLY_VERIFIED` only when the *other*
agent executed/verified it and the evidence is on record; otherwise
the independent result lives in `independent_verification.status`:
`NOT_STARTED | PENDING | PARTIAL | CONFIRMED | NOT_APPLICABLE`,
with `by` and a one-line `evidence` pointer.

## Update discipline

- Update in place; never delete an item. Supersede, don't erase.
- Every status change should be traceable to a checkpoint document
  named in `last_verified_checkpoint`.
- Blocked owner gates stay BLOCKED with the gate named in
  `approval_status` and `failure_reason` until the owner acts —
  no other approval substitutes.
