# Freshness monitoring spec — preview sync v2.1 (F-D5 + F-D14)

**Status: SPEC + CHECKER + LOCAL ALARM-DELIVERY PROOF. Nothing in this
package enables a schedule, a cron, or an alarm delivery by itself.**
Wiring the alarm is a separate, explicit decision by Austin / Austin's
Muse at install time — and v2.1 defines exactly what "wired" must
mean, because v2 left it vague.

## What was wrong (audit findings F-D5 HIGH, F-D14 HIGH)

- v1 had no heartbeat at all: a stalled sync was invisible.
- v2 added a heartbeat but conflated three different facts into one
  timestamp (when a run happened vs. when content was actually pushed
  vs. when the served site was proven to match), and its checker
  extracted the timestamp with `grep` — a malformed file containing
  the right substring, or a record of a failed/unverified run, passed
  as "fresh". A freshness check that cannot distinguish "attempted"
  from "succeeded" from "verified served" manufactures false green.

## The v2.1 record (schema `geaexsmp-sync-status/3`)

Every sync run that reaches the publication stage commits
`sync-status.json` (preview repo root, outside the mirror tree) with,
among the audit fields carried from v2:

| Field | Meaning |
|---|---|
| `last_attempt_utc` | When this run ran. Every recorded run updates it. |
| `last_successful_push_utc` | The last run whose pushed content was confirmed, by re-reading the remote, to be exactly the approved tree (stage-4 verification). Carried forward unchanged by runs that do not re-achieve it. `null` until first achieved. |
| `last_verified_deploy_utc` | The last run whose post-push check proved EVERY served file byte-matches the approved tree. Carried forward unchanged otherwise. `null` until first achieved. |
| `result` | `SUCCESS` / `NO_CHANGE` / `PARTIAL` (F-D15: partial is never spelled success). |
| `approval_ref` | The approval record that authorized this exact source SHA (F-D16). |
| `deploy_status` / `deploy_scope` / `deploy_files_checked` / `deploy_mismatches` | The full-tree deployment attestation (F-D13). |
| `tree_verification` | `PASS` only when all four F-D12 stages matched. |

Runs rejected at the gate (bad SHA, missing approval ref, incomplete
or unsafe source) commit nothing — by design (baseline property d2).
Their existence is visible in the Actions run history; their effect on
freshness is exactly that the attested ages keep growing until a good
run lands. That is the signal, and it cannot be forged by a bad run.

## The checker (`check-freshness-v2.1.sh`)

```
check-freshness-v2.1.sh <sync-status.json> [max_age_seconds] [--require-deploy]
```

- Parses the file as strict JSON (python3). Malformed JSON is an
  ALARM, never a pass.
- Validates the schema: required fields present, `version`/`schema`
  exact, enums for `result`/`deploy_status`, full-SHA formats,
  `deploy_scope` must be `FULL_TREE`, `approval_ref` present.
  A v2-format record is REJECTED by this checker, not trusted.
- Prints the three ages separately (attempt / successful push /
  verified deploy) before any verdict.
- ALARM (exit 1) on: missing file; malformed JSON; any schema
  violation; `result: PARTIAL`; `deploy_status: DEPLOY-UNVERIFIED`;
  any timestamp in the future; last attempt older than the limit
  (default 21600s = 6h); last successful push missing or older than
  the limit; and — when deployment verification is in scope (the
  record carries a `deploy_base_url`, or `--require-deploy` is
  passed) — last verified deploy missing or older than the limit.
- Exit 0 only when none of the above holds.

## Mandated alarm delivery (what the installer MUST wire)

The checker supports delivery via the `ALARM_CMD` environment
variable: on any ALARM it executes `ALARM_CMD` via `bash -c` with
`ALARM_REASON` and `ALARM_STATUS_FILE` exported, and reports whether
delivery itself succeeded. **The mandated production wiring is:**

1. A scheduled workflow (in the preview repo or a monitoring repo —
   NOT the sync workflow itself) or an equivalent external scheduler
   fetches `sync-status.json` from the preview repo's `main` branch
   (the attestation production actually carries — never a local copy).
2. It runs `check-freshness-v2.1.sh` with `ALARM_CMD` set to a real
   notification, e.g. `gh issue create --title "Preview sync STALE" --body "$ALARM_REASON"` or the team's paging equivalent.
3. The checker run itself must ALSO fail (non-zero) on ALARM, so the
   staleness is visible in the Actions tab even if delivery breaks.

**Local proof (in TEST-REPORT-3):** the v2.1 harness runs the checker
with `ALARM_CMD` pointed at a recording sink and demonstrates delivery
firing on a malformed record and on a stale record, and NOT firing on
a valid fresh record. Delivery to a real notification channel is
install-time wiring and is not claimed by this package.

## Acceptance criteria for whoever wires it

- A backdated `last_successful_push_utc` (> limit) makes the check
  exit 1 (proven locally, fixtures N-D14).
- A malformed or schema-violating record exits 1 (proven locally).
- A `PARTIAL` or `DEPLOY-UNVERIFIED` record exits 1 even when fresh
  (proven locally).
- The alarm demonstrably reaches its sink in the local harness; the
  production channel must be test-fired once at wiring time and the
  test recorded in the install report.

## Known limits

- The 6h default threshold is a policy choice from the audit, not a
  measurement; with manual approval-gated syncs, legitimate gaps can
  exceed it (overnight). The alarm means "look", not "the site is down".
- Timestamps are the syncing machine's clock (UTC); the checker also
  alarms on future timestamps (clock-skew/forgery guard).
- Freshness of the attestation is not freshness of content: compare
  `source_sha` against Calvin's fork HEAD to judge content drift.
