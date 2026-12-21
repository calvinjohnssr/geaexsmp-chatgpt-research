#!/usr/bin/env bash
# check-freshness-v2.1.sh — F-D14: STRICT freshness attestation check.
#
# Usage: check-freshness-v2.1.sh <path-to-sync-status.json> [max_age_seconds] [--require-deploy]
#   max_age_seconds defaults to 21600 (6 hours).
#   --require-deploy: alarm unless a fully verified deployment is also
#                     within the age limit (implied when the record's
#                     deploy_base_url is non-empty).
#
# v2's checker greped one timestamp out of the JSON and trusted it: a
# malformed file containing the right substring, a PARTIAL run, or a
# DEPLOY-UNVERIFIED record all passed as "fresh" (F-D14, HIGH). This
# checker parses the record as real JSON (python3), validates the
# schema strictly (required fields, types, enums, SHA formats), and
# reports THREE distinct ages:
#   - last attempt            (last_attempt_utc)
#   - last successful push    (last_successful_push_utc)
#   - last verified deploy    (last_verified_deploy_utc)
#
# ALARM (exit 1) on ANY of: file missing; JSON malformed; schema
# violation; result PARTIAL (or anything other than SUCCESS/NO_CHANGE);
# deploy_status DEPLOY-UNVERIFIED; any recorded timestamp in the
# future; last attempt older than the limit; last successful push
# missing or older than the limit; (deploy required) last verified
# deploy missing or older than the limit.
#
# Alarm delivery: if the environment variable ALARM_CMD is set, it is
# executed via bash -c on every ALARM, with ALARM_REASON and
# ALARM_STATUS_FILE exported. FRESHNESS-SPEC.md defines the mandated
# production delivery (a scheduled checker run whose ALARM_CMD files a
# GitHub issue / notification AND fails the run). This script alone
# enables no schedule and sends nothing by itself.
#
# Requires: python3 (strict JSON parsing is the point of F-D14).
set -uo pipefail

FILE="${1:?usage: check-freshness-v2.1.sh <path-to-sync-status.json> [max_age_seconds] [--require-deploy]}"
MAX_AGE=21600
REQUIRE_DEPLOY=0
shift
while [ "$#" -gt 0 ]; do
  case "$1" in
    --require-deploy) REQUIRE_DEPLOY=1 ;;
    *[!0-9]*) echo "check-freshness: unrecognized argument: $1" >&2; exit 2 ;;
    *) MAX_AGE="$1" ;;
  esac
  shift
done

alarm() {
  echo "ALARM: $*"
  if [ -n "${ALARM_CMD:-}" ]; then
    export ALARM_REASON="$*"
    export ALARM_STATUS_FILE="$FILE"
    if bash -c "$ALARM_CMD"; then
      echo "alarm delivery: ALARM_CMD executed."
    else
      echo "alarm delivery: ALARM_CMD FAILED (exit $?) — the alarm stands; delivery must be investigated."
    fi
  fi
  exit 1
}

command -v python3 > /dev/null 2>&1 || { echo "ALARM: python3 not available — strict JSON validation (F-D14) cannot run."; exit 1; }
[ -f "$FILE" ] || alarm "sync status file not found: $FILE — no sync has ever attested itself."

VERDICT="$(python3 - "$FILE" "$MAX_AGE" "$REQUIRE_DEPLOY" <<'PYEOF'
import json, sys, re
from datetime import datetime, timezone

path, max_age, require_deploy = sys.argv[1], int(sys.argv[2]), sys.argv[3] == "1"

def parse_ts(v):
    if not isinstance(v, str):
        return None
    try:
        return datetime.strptime(v, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)
    except ValueError:
        return None

def age_s(ts, now):
    return int((now - ts).total_seconds())

try:
    with open(path, "rb") as f:
        raw = f.read()
    d = json.loads(raw.decode("utf-8"))
except Exception as e:
    print(f"ALARM|status file is not valid JSON ({e.__class__.__name__}) — a malformed attestation is an alarm, never a pass (F-D14).")
    sys.exit(0)

if not isinstance(d, dict):
    print("ALARM|status record is not a JSON object — schema violation (F-D14).")
    sys.exit(0)

problems = []
def req(cond, msg):
    if not cond:
        problems.append(msg)

req(d.get("tool") == "geaexsmp-preview-sync", "tool field missing/wrong")
req(d.get("schema") == "geaexsmp-sync-status/3", "schema is not geaexsmp-sync-status/3 (v2-format or unknown records are rejected, not trusted)")
req(d.get("version") == 3, "version is not 3")
for k in ("run_utc", "last_attempt_utc", "result", "source_sha", "approved_sha",
          "approval_ref", "pushed_commit", "deploy_status", "deploy_scope"):
    req(k in d, f"required field missing: {k}")
for k in ("last_successful_push_utc", "last_verified_deploy_utc", "deployed_source_sha"):
    req(k in d, f"required field missing: {k}")

sha_re = re.compile(r"^[0-9a-f]{40}$")
for k in ("source_sha", "approved_sha", "pushed_commit"):
    if k in d and d[k] is not None:
        req(isinstance(d[k], str) and bool(sha_re.match(d[k])), f"{k} is not a full SHA")
if d.get("deployed_source_sha") is not None:
    req(isinstance(d.get("deployed_source_sha"), str) and bool(sha_re.match(d["deployed_source_sha"])), "deployed_source_sha is not a full SHA")
req(isinstance(d.get("approval_ref"), str) and len(d.get("approval_ref", "")) >= 4, "approval_ref missing/too short (F-D16)")
req(d.get("result") in ("SUCCESS", "NO_CHANGE", "PARTIAL"), "result not in enum")
req(d.get("deploy_status") in ("VERIFIED", "DEPLOY-UNVERIFIED", "SKIPPED"), "deploy_status not in enum")
req(d.get("deploy_scope") == "FULL_TREE", "deploy_scope is not FULL_TREE")

now = datetime.now(timezone.utc)
ts = {}
for k in ("run_utc", "last_attempt_utc", "last_successful_push_utc", "last_verified_deploy_utc"):
    v = d.get(k)
    if v is None:
        ts[k] = None
        continue
    p = parse_ts(v)
    if p is None:
        problems.append(f"{k} is not a valid UTC timestamp: {v!r}")
    ts[k] = p

if problems:
    print("ALARM|schema validation failed: " + "; ".join(problems))
    sys.exit(0)

# Semantic alarms.
if d["result"] == "PARTIAL":
    print("ALARM|the last recorded sync run was PARTIAL — content was published but verification did not fully pass (F-D15). Investigate before trusting the preview.")
    sys.exit(0)
if d["deploy_status"] == "DEPLOY-UNVERIFIED":
    print("ALARM|the last recorded deployment is DEPLOY-UNVERIFIED — served bytes were never proven to match the approved tree (F-D13).")
    sys.exit(0)

for k in ("run_utc", "last_attempt_utc", "last_successful_push_utc", "last_verified_deploy_utc"):
    if ts[k] is not None and age_s(ts[k], now) < -60:
        print(f"ALARM|{k} is in the future ({d[k]}) — clock skew or a forged attestation.")
        sys.exit(0)

def fmt_age(k):
    if ts[k] is None:
        return "never"
    return f"{age_s(ts[k], now)}s ago ({d[k]})"

print(f"INFO|last attempt: {fmt_age('last_attempt_utc')}")
print(f"INFO|last successful push: {fmt_age('last_successful_push_utc')}")
print(f"INFO|last verified deploy: {fmt_age('last_verified_deploy_utc')}")

if ts["last_attempt_utc"] is None or age_s(ts["last_attempt_utc"], now) > max_age:
    print(f"ALARM|last sync attempt is stale (limit {max_age}s).")
    sys.exit(0)
if ts["last_successful_push_utc"] is None:
    print("ALARM|no successful push has ever been attested.")
    sys.exit(0)
if age_s(ts["last_successful_push_utc"], now) > max_age:
    print(f"ALARM|last successful push is stale: {age_s(ts['last_successful_push_utc'], now)}s old (limit {max_age}s). The preview may be silently stale.")
    sys.exit(0)

deploy_required = require_deploy or bool(d.get("deploy_base_url"))
if deploy_required:
    if ts["last_verified_deploy_utc"] is None:
        print("ALARM|deploy verification is required but no verified deployment has ever been attested.")
        sys.exit(0)
    if age_s(ts["last_verified_deploy_utc"], now) > max_age:
        print(f"ALARM|last verified deployment is stale: {age_s(ts['last_verified_deploy_utc'], now)}s old (limit {max_age}s).")
        sys.exit(0)

print(f"OK|fresh: last successful push {age_s(ts['last_successful_push_utc'], now)}s ago, within the {max_age}s limit.")
PYEOF
)"

while IFS= read -r line; do
  case "$line" in
    ALARM\|*) alarm "${line#ALARM|}" ;;
    INFO\|*) echo "${line#INFO|}" ;;
    OK\|*) echo "OK: ${line#OK|}" ;;
    *) echo "$line" ;;
  esac
done <<< "$VERDICT"
exit 0
