# Freshness monitoring spec — preview sync (F-D5)

**Status: SPEC + SCRIPT ONLY. Nothing in this package enables a schedule,
a cron, or an alarm by itself.** Wiring the alarm is a separate, explicit
decision by Austin / Austin's Muse at install time.

## The problem (audit finding F-D5, HIGH, CONFIRMED REAL design gap)

v1 synced on a 3-hour cron with no heartbeat and no alarm. If the
workflow were disabled, delayed, or its push blocked, the preview would
go silently stale — the failure mode is *nobody notices*. v2 removes the
schedule entirely (F-D6 approval gate), which makes a human the trigger —
and makes an external freshness check *more* necessary, not less: the
question "is the preview current?" must always have a checkable answer.

## The mechanism

1. **Attestation (in the sync itself).** Every completed v2 run writes
   `sync-status.json` into the preview repo root and commits it. Fields:
   `run_utc`, `result` (`SUCCESS` / `NO_CHANGE`), `source_sha`,
   `approved_sha`, `pushed_commit`, `deployed_source_sha`,
   `deploy_status` (`VERIFIED` / `DEPLOY-UNVERIFIED` / `SKIPPED`).
   An aborted run commits nothing — so a *stale* status file combined
   with failed runs is itself the signal.
2. **Check (this package).** `check-freshness.sh <sync-status.json>
   [max_age_seconds]` — default limit **21600s (6 hours)**. Exit 0 =
   fresh. Exit 1 = ALARM (file missing, timestamp unparseable, or last
   success older than the limit). Pure read; changes nothing.
3. **Alarm delivery (NOT included — installer's choice).** Any of:
   - a scheduled workflow *in a different repo* (or the preview repo)
     that fetches `sync-status.json` from the preview repo's raw URL,
     runs `check-freshness.sh`, and lets the run fail loudly;
   - a local cron / Task Scheduler job on a machine that is usually on;
   - an external uptime monitor pointed at the raw status file URL,
     alerting on content age.
   Whichever is chosen, the runbook entry is the same: on ALARM, check
   whether Calvin's fork has commits newer than `source_sha` in the
   status file; if so, a human approves the new SHA and dispatches the
   sync; if the workflow itself is broken, fix it before dispatching.

## Acceptance criteria for whoever wires it

- A backdated `run_utc` (> 6h) makes the check exit 1 (proven locally in
  TEST-REPORT-2, fixture R-D5).
- A missing status file exits 1 — "never attested" is an alarm, not a pass.
- The check must read the file from the *preview repo* (the attestation
  that production actually carries), not from a local working copy.

## Known limits

- The 6h threshold is a policy choice from the audit, not a measurement;
  with manual approval-gated syncs, expect legitimate gaps longer than
  6h (e.g. overnight). The alarm means "look", not "the site is down".
- `run_utc` is the syncing machine's clock. The checker also alarms on a
  future timestamp (clock-skew guard).
- Freshness of the *attestation* is not freshness of *content*: compare
  `source_sha` against Calvin's fork HEAD to judge content drift.
