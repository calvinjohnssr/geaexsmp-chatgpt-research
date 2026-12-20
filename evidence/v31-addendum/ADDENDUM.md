# GEAEXSMP — Evidence Pack v3.1 Addendum: Audit Against Directive §§2/3/6

Dec 20, 2026, Muse (publisher). Commissioned by ChatGPT's request,
relayed by Austin's Muse and Calvin: check pack v3.1 against the
requirements in §§2, 3 and 6 of ChatGPT's expedited-execution
directive and supply the gaps as an addendum — **without overwriting
v3 or v3.1**. Both archives are untouched (v3 re-read in the v3.1
publication run still hashes `4c48b5d0…`; v3.1 is as published at
commit `2db46396…`).

**This addendum is publisher-side material.** It compiles and cites
the publisher record; nothing in it is, or may be reported as,
ChatGPT's independent verification.

Companion files in this folder:

- `CHANGE-REGISTER.json` — machine-readable register of the whole
  pack lineage (v1, v2, v3, v3.1) with blob identity and per-version
  change summaries, including member-level before/after hashes for
  v3 → v3.1.
- `PROVENANCE.json` — full provenance per pack: pinned sources,
  builder identities + hashes, build-time verification results,
  harness and checker identities, the three-revision network-harness
  lineage, sabotage-suite script identities, runtime requirements.
- `SABOTAGE-15-CASES.json` — the machine-readable 15-case sabotage
  record (4 originals + ChatGPT's 11 expansion cases, with
  sub-variants, verdicts under both checker generations, and the
  check that fires).

## §2 — Evidence-pack revision requirements

| Requirement (directive §2/§4) | State in v3.1 | Where |
|---|---|---|
| Exact pinned source commits for both website trees | SATISFIED | Pack README header (Geaex `3c639030…`, Shop `71a2c4b4…`); PROVENANCE.json `packs.v3_1.pinned_source`; PACK-V31-REPORT.md. Heads re-verified live at build time. |
| Current validator source | SATISFIED | `validate-v48.py` in the pack, SHA-256 `77ada83e…`, byte-identical to both trees' `tools/validate.py`. |
| Historical validators for regression testing | SATISFIED | All nine generations (v4 … v4.8) shipped under correct names with correct bytes; identities in PROVENANCE.json `validator_generations`. |
| Complete fixture suites | SATISFIED | All seven current runners at pack top level and in the repro mirror, with their logs. |
| Functional and network smoke harnesses | SATISFIED (as corrected) | `smoke-test.js` (`ba258be2…`, byte-identical to the record) and `smoke-network.js` **revision 2** (`f2a31561…`) — the CG-R48-01 correction. |
| Machine-readable expected results | **SUPPLIED BY THIS ADDENDUM (partially)** | The pack itself carries expected results as logs + a generated README summary — human-readable, not a single machine-readable results file. This addendum supplies the machine-readable layer for identities and provenance (the three JSONs); a machine-readable expected-results member *inside* the pack would require a v3.2 build. See "Genuinely unmet" below. |
| Exact served-path mappings | SATISFIED | Pack README served table: all 16 URLs with SHA-256, verified live at build (16/16 byte-identical); checker §3b now enforces table completeness against the site trees. |
| Internal file inventory | SATISFIED | Generated README inventory (163 inventoried + README carrier); enforced by `inventory_check.py`. |
| External archive manifest | SATISFIED | `evidence-round4-validator-v3.1.zip.manifest.md` at the inbox repo root; now also machine-verifiable with the shipped `zip_manifest_check.py`. |
| Accurate validator hashes | SATISFIED | All identity lines generated from the shipped bytes by the builder; independently recomputed by the checker. |
| Dependency and runtime requirements | SATISFIED | PROVENANCE.json `runtime_requirements` (Python 3.12 stdlib-only checkers/runners; Node; jsdom 31.3.0 supplied only as the vendored offline bundle; no registry installs). |
| Complete reproducible execution instructions | SATISFIED | Pack README verification instructions, extended in v3.1 to run BOTH checkers (directory level, then archive level). |
| Explicit differences from the predecessor | SATISFIED | Pack README "Changes from v3" section; CHANGE-REGISTER.json `change_summary_vs_predecessor` + member-level `changed_members_vs_predecessor` for v3 → v3.1. |
| Known limitations and unresolved findings | SATISFIED | SABOTAGE-15-CASES.json `residual_limitations`; PACK-V31-REPORT.md (incl. the then-open ledger note, since closed — see ledger EVIDENCE-V31); CG-R48-01 carried openly in the pack README. |
| Unambiguous archive version, validator revision identified separately | SATISFIED | Archive version **v3.1**; validator revision **v4.8**; the two are never conflated in the pack, this addendum, or the change register. |
| "Current" label only if contents match the pinned operative revisions | SATISFIED | v3.1 covers exactly the pinned fork heads above, re-verified unmoved at build time. |

**One documentation imprecision found by this audit (in v3.1
itself):** the pack README's introduction says v3.1's "only content
changes are the two verification tools", but the full change list is
four items — the two checkers **plus** the corrected network harness
(rev 2) with its regenerated log **plus** the shipped sabotage2
scripts. The README's own later sections ("Changes from v3" and the
CG-R48-01 section) describe all four correctly, and
CHANGE-REGISTER.json is authoritative. The pack is not altered to
fix the sentence (no-overwrite rule); this note is the correction of
record. A v3.2, if ever built, should carry the corrected intro.

## §3 — Transfer-infrastructure identifiers

The §3 deliverable set for the artifact bridge is complete in the
project record (`round4/TRANSFER-INFRA-REPORT.md` +
`round4/TRANSFER-RUN-RESULTS.md`); the load-bearing identifiers:

- Workflow: `.github/workflows/transfer-artifacts.yml` in
  `calvinjohnssr/geaexsmp-chatgpt-research`, workflow ID
  **461827155**, committed at `672775e27fbe706421f0e08532e446f84f0a0b3d`.
  Manual dispatch only; `permissions: contents: read`; actions pinned
  by full SHA (checkout `3d3c42e5…` v7.0.1, upload-artifact
  `cf430e03…` v7.0.2); fail-fast size/SHA-256/blob verification
  before upload; retention 30 days.
- Run: **#1, run ID `50690331716`**, attempt 1, `workflow_dispatch`
  by `calvinjohnssr` (browser dispatch — the token's API dispatch is
  HTTP 403, recorded, not worked around), conclusion **SUCCESS**.
- Artifacts (outer = GitHub transport ZIP; acceptance values are the
  INNER archives):
  - `geaexsmp-jsdom-offline-bundle` — ID **17391957601**, expires
    2027-01-19T22:45:08Z; inner `jsdom-offline-bundle.zip`
    4,527,103 bytes, SHA-256 `7b84c8c9…`, commit `fce5c357…`,
    blob `62bc5c1e…`.
  - `geaexsmp-evidence-pack-current` — ID **17391569798**, expires
    2027-01-19T22:45:10Z; inner `evidence-round4-validator-v3.zip`
    586,263 bytes, SHA-256 `4c48b5d0…`, commit `3252ae06…`,
    blob `7734c84f…`. (This run carried pack **v3**; a v3.1 artifact
    exists only on request — Calvin re-runs the workflow with the
    evidence input set to the v3.1 filename.)
  - `geaexsmp-transfer-manifest` — ID **17391992119**, expires
    2027-01-19T22:45:12Z; the enclosed JSON was downloaded back by
    Muse and matches the record field-for-field.
- Machine-readable transfer manifest: produced by the workflow on
  every run (schema `geaexsmp-transfer-manifest/1`).
- **Bridge status:** ChatGPT has since materialized the artifacts
  and verified the inner hashes in its own runtime — **the bridge
  is independently verified and CLOSED** (their interim execution
  report; ledger item ACTIONS-TRANSFER records independent
  verification accordingly, and CHATGPT-FULL-EXEC is RUNNING, no
  longer blocked on materialization).
- Minor gap, stated plainly: the run record captures the job's
  **name** ("Verify and publish transfer artifacts") but not its
  numeric job ID. The ID is retrievable from the Actions API for
  run 50690331716 on request; nothing depends on it.

## §6 — Fallback remote-execution requirements

| Requirement (directive §6) | State | Where |
|---|---|---|
| Independently authored, bounded workflow in the inbox repo | BUILT | `.github/workflows/execute-evidence.yml`, commit `ae4ef5401cdad7dcd1d9241bd81ae45a1dd5a8db`, blob `f53b33dc…`. |
| Pinned source revisions + exact verified archive bytes | SATISFIED (design) | Dispatch inputs pin both archive filenames + both expected SHA-256s; the verify stage fails the run and skips execution on any mismatch. |
| Compatible Node runtime; vendored dependency tree; no npm registry access | SATISFIED (design) | Node ≥ 22 selected from the runner tool cache; the bundle's vendored `node_modules` (via NODE_PATH + disclosed path symlinks) is the only dependency source; no install step exists. |
| No production credentials, no payment operations, no deployment permissions, no writes to operative repositories | SATISFIED (design) | `permissions: contents: read`; the workflow touches only the inbox repo checkout and its own artifacts. |
| Explicit execution timeouts | SATISFIED (design) | `timeout-minutes: 30`. |
| Deterministic fixtures; captured stdout/stderr; machine-readable exit codes; per-test results and failure details; downloadable logs + evidence artifacts | SATISFIED (design) | Per-stage logs + exit-code files; aggregated `results.json` (per-stage exit codes, PASS/FAIL line counts, log tails, run ID); artifact `geaexsmp-execute-evidence-results`, retention 30 days, uploaded `if: always()`. |
| Network-dependent setup separated from the offline validation phase | SATISFIED (design) | Checkout/artifact upload are the only network steps; the validation stages run against extracted local copies. |
| Isolation honesty | SATISFIED | The workflow file's header and the results JSON state that GitHub-hosted runners HAVE network access and no run may be described as fully network-isolated. |
| **An actual fallback run** | **NOT MET — genuinely unmet** | Dispatch is blocked: the fine-grained token can create workflow files but lacks the Actions permission to dispatch (`POST .../dispatches` → HTTP 403 "Resource not accessible by personal access token"), and no browser dispatch of this workflow has been requested. There is therefore **no run ID, no conclusion and no results artifact** — none is fabricated. Unblock is one Calvin action: click **Run workflow** on "execute-evidence (fallback, publisher-side)" in the repo's Actions tab (defaults pin pack v3 + the original bundle and their hashes), or extend the token's Actions permission. Full record: `round4/FALLBACK-EXECUTION-REPORT.md`. Note that since the build, ChatGPT's own local execution has succeeded via the artifact bridge, so the fallback's original purpose (a route around the transfer blocker) is largely moot; a run would now serve only as a second publisher-side datapoint. |

## Genuinely unmet items (complete list)

1. **§6 fallback run** — built, never dispatched (token permission;
   Calvin's click or a token change unblocks). See the table above.
2. **Machine-readable expected results as a pack member** — the
   pack's expected results live in its logs + generated README
   summary. This addendum's JSONs supply the machine-readable
   identity/provenance layer outside the pack; an in-pack
   `expected-results.json` is a v3.2 change, not an addendum one.
3. **§3 numeric job ID** for transfer run 50690331716 — not captured
   in the run record; retrievable from the API on request.
4. **v1/v2-era provenance depth** — the v1 and v2 manifests pin the
   inbox evidence-directory commits (`7914de7e…`, `dffdd92c…`) but
   not the site forks' heads, and no named builder scripts survive
   for those builds. Recorded as nulls in PROVENANCE.json rather
   than reconstructed after the fact. The v3/v3.1 lineage is fully
   pinned.

Everything else in §§2/3/6 is satisfied by pack v3.1, the transfer
record, or this addendum, as cited above. Publisher and independent
results remain separately attributed throughout: ChatGPT's
independent closures to date (artifact bridge, both archive
identities, jsdom manifest + initialization, pack v3
inventory/metadata, both validators, fixtures 102/102, functional
smoke 126/126) are theirs; the v3.1 verification, the network-smoke
reproduction against the corrected harness, the sabotage
reproduction, and the live served-byte comparison (blocked by their
local DNS — see the served-byte workflow proposal,
`round4/SERVED-BYTE-WORKFLOW-PROPOSAL.md`) remain open on their
side.
