# Freshness monitoring spec — preview sync v2.2 (F-D5 + F-D14 + F-D18 + F-D19)

**Status: SPEC + CHECKER + LOCAL ALARM-DELIVERY PROOF. Nothing in
this package enables a schedule, a cron, or an alarm delivery by
itself.** Wiring the alarm is a separate, explicit decision by
Austin / Austin's Muse at install time — and v2.2 defines exactly
what "wired" must mean, because v2 left it vague and v2.1's
checker, for all its strictness, still manufactured two classes of
false green.

## What was wrong (audit findings F-D5 HIGH, F-D14 HIGH, F-D18 HIGH, F-D19 HIGH)

- v1 had no heartbeat at all: a stalled sync was invisible.
- v2 added a heartbeat but conflated three different facts into
  one timestamp, and its checker extracted the timestamp with
  `grep` — a malformed file containing the right substring passed
  as "fresh".
- v2.1 fixed the format problem (strict JSON, versioned schema,
  three separate ages) — but ChatGPT's independent scenarios then
  proved **semantic** false greens (F-D18): records that were
  format-valid yet attested nothing (null revision identities,
  disagreeing SHAs, skipped deployments, zero-file verifications,
  null run timestamps). And the checker **never looked at its own
  validator's exit status** (F-D19): when the Python subprocess
  died with exit 7, its empty output flowed through and the
  checker exited 0. A monitor that cannot detect its own death is
  worse than no monitor.

## The v2.2 record (schema `geaexsmp-sync-status/4`)

Every sync run that reaches the publication stage commits
`sync-status.json` (preview repo root, outside the mirror tree)
with, among the audit fields carried from v2/v2.1:

| Field | Meaning |
|---|---|
| `last_attempt_utc` | When this run ran. Every recorded run updates it. Always equals `run_utc`. |
| `last_successful_push_utc` | The last run whose pushed content was confirmed, by re-reading the remote, to be exactly the approved tree (stage-4 verification). Carried forward unchanged by runs that do not re-achieve it. `null` until first achieved. |
| `last_verified_deploy_utc` | The last run whose post-push check proved EVERY served file byte-matches the approved tree **on every configured host**. Carried forward unchanged otherwise. `null` until first achieved. |
| `result` | `SUCCESS` / `NO_CHANGE` / `PARTIAL` (F-D15: partial is never spelled success). |
| `approval_ref` / `approval_verified` | The approval record that authorized this exact source SHA (F-D16), and whether the sync verified it against the approvals registry (always `true` in a genuine v2.2 record). |
| `deploy_status` / `deploy_scope` / `deploy_expected_files` / `deploy_files_checked` / `deploy_mismatches` | The full-tree deployment attestation (F-D13 + F-D17 + F-D18): the aggregate status, the expected file count from the approved tree, the count actually checked, and the mismatches. |
| `deploy_hosts` | Per-host attestation (F-D13a): one entry per configured preview host — `base_url`, its own `deploy_status`, `files_checked`, `mismatches`. The aggregate is `VERIFIED` only when every entry is. |
| `tree_verification` | `PASS` only when all four F-D12 stages matched. |

Runs rejected at the gate (bad SHA, missing/mismatched/revoked
approval, incomplete or unsafe source) commit nothing — by design
(baseline property d2). Their existence is visible in the Actions
run history; their effect on freshness is exactly that the attested
ages keep growing until a good run lands. That is the signal, and
it cannot be forged by a bad run.

## The checker (`check-freshness-v2.2.sh`)

```
check-freshness-v2.2.sh <sync-status.json> [max_age_seconds] [--require-deploy]
```

Three layers, in order:

1. **Format (F-D14).** Parses the file as strict JSON (python3).
   Malformed JSON is an ALARM, never a pass. Validates the schema:
   required fields present, `version`/`schema` exact (`/4` — /3
   and /2 records are REJECTED, not trusted), enums for
   `result`/`deploy_status`, full-SHA formats, `deploy_scope`
   must be `FULL_TREE`, integer file counts, well-formed
   `deploy_hosts` entries, `approval_ref` present.
2. **Semantics (F-D18).** A format-valid record must also be
   *consistent*: `source_sha == approved_sha`;
   `approval_verified` is `true`; `run_utc` is a real timestamp
   and equals `last_attempt_utc`; neither milestone postdates the
   run attesting it; no timestamp in the future. A `VERIFIED`
   deployment claim additionally requires:
   `deployed_source_sha == source_sha` (non-null),
   `deploy_files_checked == deploy_expected_files >= 1`,
   `last_verified_deploy_utc == run_utc` (this run verified it —
   history cannot pose as current), and every `deploy_hosts`
   entry `VERIFIED` with the full count checked. Deployment is
   "in scope" when `--require-deploy` is passed **or** the record
   configures hosts; in scope, `SKIPPED` is an ALARM, and the
   last verified deployment must exist and be within the age
   limit.
3. **Verdict protocol (F-D19).** The Python validator is a
   subprocess whose **exit status is captured and enforced**:
   it exits `0` with exactly one terminal `OK` line, or `3` with
   exactly one terminal `ALARM` line. The shell rejects — as a
   validator failure, ALARM + exit 1 — any other exit status,
   empty output, an unrecognized line, output after the verdict,
   multiple verdicts, or a verdict that contradicts the exit
   status. The checker's own exit is 0 **only** on a validated
   `OK` verdict.

The checker prints the three ages separately (attempt / successful
push / verified deploy) before its verdict, and ALARMs (exit 1)
on: missing file; malformed JSON; any schema or semantic
violation; `result: PARTIAL`; `deploy_status: DEPLOY-UNVERIFIED`;
any timestamp in the future or in an impossible relationship;
last attempt older than the limit (default 21600s = 6h); last
successful push missing or older than the limit; and — when
deployment is in scope — last verified deploy missing or older
than the limit.

## Mandated alarm delivery (what the installer MUST wire)

The checker supports delivery via the `ALARM_CMD` environment
variable: on any ALARM (including a validator failure) it executes
`ALARM_CMD` via `bash -c` with `ALARM_REASON` and
`ALARM_STATUS_FILE` exported, and reports whether delivery itself
succeeded. A failed delivery is reported but **never** converts
the alarm into a pass. **The mandated production wiring is:**

1. A scheduled workflow (in the preview repo or a monitoring repo
   — NOT the sync workflow itself) or an equivalent external
   scheduler fetches `sync-status.json` from the preview repo's
   `main` branch (the attestation production actually carries —
   never a local copy).
2. It runs `check-freshness-v2.2.sh` with `ALARM_CMD` set to a
   real notification, e.g. `gh issue create --title "Preview sync STALE" --body "$ALARM_REASON"` or the team's paging equivalent.
3. The checker run itself must ALSO fail (non-zero) on ALARM, so
   the staleness is visible in the Actions tab even if delivery
   breaks.

**Local proof (in TEST-REPORT-4):** the v2.2 harness runs the
checker with `ALARM_CMD` pointed at a recording sink and
demonstrates delivery firing on malformed and stale records, NOT
firing on a valid fresh record, firing on a *dead validator*
(F-D19), and the alarm standing even when `ALARM_CMD` itself
fails. Delivery to a real notification channel is install-time
wiring and is not claimed by this package.

## Acceptance criteria for whoever wires it

- A backdated `last_successful_push_utc` (> limit) makes the
  check exit 1 (proven locally, fixtures N-D14).
- A malformed, schema-violating, or **semantically void** record
  exits 1 (proven locally, fixtures N-D14 + C-06…C-10, C-17).
- A `PARTIAL` or `DEPLOY-UNVERIFIED` record exits 1 even when
  fresh (proven locally).
- A dead or incoherent validator exits 1 (proven locally,
  fixtures C-11…C-13).
- The alarm demonstrably reaches its sink in the local harness;
  the production channel must be test-fired once at wiring time
  and the test recorded in the install report.

## Known limits

- The 6h default threshold is a policy choice from the audit, not
  a measurement; with manual approval-gated syncs, legitimate
  gaps can exceed it (overnight). The alarm means "look", not
  "the site is down".
- Timestamps are the syncing machine's clock (UTC); the checker
  also alarms on future timestamps and impossible relationships
  (clock-skew/forgery guards).
- Freshness of the attestation is not freshness of content:
  compare `source_sha` against Calvin's fork HEAD to judge
  content drift.
- The semantic rules validate a record's *internal* consistency.
  They cannot prove a record was written by a genuine run — that
  is what the approval gate, the registry, and git history are
  for. A forged record must still be committed to the preview
  repo by a writer, where it is visible in history.
