#!/usr/bin/env bash
# check-freshness.sh — F-D5: alarm when the preview sync goes stale.
#
# Usage: check-freshness.sh <path-to-sync-status.json> [max_age_seconds]
#   max_age_seconds defaults to 21600 (6 hours).
#
# Exit 0 = last attested sync success is within the limit.
# Exit 1 = ALARM: status file missing, run_utc missing/unparseable, or
#          the last success is older than the limit.
#
# This script only READS the status record the sync commits after every
# completed run (sync-status.json in the preview repo root). It changes
# nothing. See FRESHNESS-SPEC.md for how to wire it to a real alarm.
set -uo pipefail

FILE="${1:?usage: check-freshness.sh <path-to-sync-status.json> [max_age_seconds]}"
MAX_AGE="${2:-21600}"

if [ ! -f "$FILE" ]; then
  echo "ALARM: sync status file not found: $FILE — no successful sync has ever attested itself."
  exit 1
fi

RUN_UTC="$(grep -o '"run_utc": *"[^"]*"' "$FILE" | head -n 1 | sed 's/.*: *"//; s/"$//')"
if [ -z "$RUN_UTC" ]; then
  echo "ALARM: run_utc missing or unparseable in $FILE."
  exit 1
fi

EPOCH="$(date -u -d "$RUN_UTC" +%s 2>/dev/null || true)"
if [ -z "$EPOCH" ]; then
  echo "ALARM: run_utc value '$RUN_UTC' could not be parsed as a UTC timestamp."
  exit 1
fi

NOW="$(date -u +%s)"
AGE=$((NOW - EPOCH))
if [ "$AGE" -lt 0 ]; then
  echo "ALARM: run_utc $RUN_UTC is in the future (clock skew?) — age ${AGE}s."
  exit 1
fi
if [ "$AGE" -gt "$MAX_AGE" ]; then
  echo "ALARM: last attested sync success was ${AGE}s ago (limit ${MAX_AGE}s), run_utc $RUN_UTC. The preview may be silently stale — check the workflow and run a manual approved sync."
  exit 1
fi
echo "OK: last attested sync success ${AGE}s ago (run_utc $RUN_UTC, limit ${MAX_AGE}s)."
exit 0
