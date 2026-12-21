#!/usr/bin/env bash
# check-freshness-v2.2.sh — F-D14 (strict) + F-D18 (semantic) + F-D19 (fail-closed).
#
# Usage: check-freshness-v2.2.sh <path-to-sync-status.json> [max_age_seconds] [--require-deploy]
#   max_age_seconds defaults to 21600 (6 hours).
#   --require-deploy: alarm unless THIS record attests a fully verified
#                     deployment (deploy_status VERIFIED) and the last
#                     verified deployment is within the age limit.
#                     Deployment is also in scope when the record
#                     itself configures deploy hosts.
#
# v2.1's checker validated the record's FORMAT strictly, but two
# classes of false green survived, both proven by ChatGPT's
# independent scenarios against v2.1:
#
#   F-D18 (HIGH) — format-valid but SEMANTICALLY void attestations
#   passed: null source/approved/deployed revision identities;
#   source, approved and deployed SHAs that disagree with each other;
#   deploy_status SKIPPED although deployment verification was
#   required; deploy VERIFIED with zero files checked; a null
#   run_utc. v2.2 validates CONSISTENCY, not just presence: revision
#   identities are non-null in every successful state; a VERIFIED
#   deployment claim requires deployed == source == approved, the
#   full expected file count actually checked, a per-host VERIFIED
#   entry for every configured host, and last_verified_deploy_utc
#   equal to this run's timestamp (a carried-forward historical
#   verification can never masquerade as this run's); timestamps
#   must stand in valid relationships (nothing verified after the
#   run that attests it; run_utc == last_attempt_utc); SKIPPED can
#   never satisfy a deploy requirement.
#
#   F-D19 (HIGH) — the checker captured its Python validator's
#   OUTPUT but never its EXIT STATUS, and defaulted to exit 0: when
#   the validator subprocess died (proven case: exit 7), its partial
#   or empty output flowed through the line loop and the checker
#   exited 0 — a dead monitor reporting green. v2.2 captures the
#   subprocess exit status explicitly and enforces a verdict
#   protocol: the validator exits 0 with exactly one terminal OK
#   line, or 3 with exactly one terminal ALARM line. ANY other exit
#   status, empty output, an unknown line, more than one terminal
#   verdict, or a verdict/status disagreement is a VALIDATOR
#   FAILURE: the checker ALARMs (with delivery) and exits 1. The
#   monitor fails closed, always.
#
# Alarm delivery: if the environment variable ALARM_CMD is set, it is
# executed via bash -c on every ALARM, with ALARM_REASON and
# ALARM_STATUS_FILE exported. FRESHNESS-SPEC.md defines the mandated
# production delivery. A failed ALARM_CMD is reported but never
# converts the alarm into a pass.
#
# Requires: python3 (strict JSON parsing is the point of F-D14).
set -uo pipefail

FILE="${1:?usage: check-freshness-v2.2.sh <path-to-sync-status.json> [max_age_seconds] [--require-deploy]}"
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

command -v python3 > /dev/null 2>&1 || alarm "python3 not available — strict JSON validation (F-D14) cannot run; failing closed (F-D19)."
[ -f "$FILE" ] || alarm "sync status file not found: $FILE — no sync has ever attested itself."

# ---------- F-D19: run the validator, capture STATUS + output ----------
OUT_FILE="$(mktemp)"; ERR_FILE="$(mktemp)"
python3 - "$FILE" "$MAX_AGE" "$REQUIRE_DEPLOY" > "$OUT_FILE" 2> "$ERR_FILE" <<'PYEOF'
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

def alarm(msg):
    print(f"ALARM|{msg}")
    sys.exit(3)

try:
    with open(path, "rb") as f:
        raw = f.read()
    d = json.loads(raw.decode("utf-8"))
except Exception as e:
    alarm(f"status file is not valid JSON ({e.__class__.__name__}) — a malformed attestation is an alarm, never a pass (F-D14).")

if not isinstance(d, dict):
    alarm("status record is not a JSON object — schema violation (F-D14).")

# ---------- Schema validation (format) ----------
problems = []
def req(cond, msg):
    if not cond:
        problems.append(msg)

req(d.get("tool") == "geaexsmp-preview-sync", "tool field missing/wrong")
req(d.get("schema") == "geaexsmp-sync-status/4", "schema is not geaexsmp-sync-status/4 (older or unknown records are rejected, not trusted)")
req(d.get("version") == 4, "version is not 4")
for k in ("run_utc", "last_attempt_utc", "result", "source_sha", "approved_sha",
          "approval_ref", "approval_verified", "pushed_commit", "deploy_status",
          "deploy_scope", "deploy_expected_files", "deploy_files_checked",
          "deploy_hosts"):
    req(k in d, f"required field missing: {k}")
for k in ("last_successful_push_utc", "last_verified_deploy_utc", "deployed_source_sha"):
    req(k in d, f"required field missing: {k}")

sha_re = re.compile(r"^[0-9a-f]{40}$")
for k in ("source_sha", "approved_sha", "pushed_commit"):
    if k in d:
        req(isinstance(d[k], str) and bool(sha_re.match(d[k])), f"{k} is not a full SHA")
if d.get("deployed_source_sha") is not None:
    req(isinstance(d.get("deployed_source_sha"), str) and bool(sha_re.match(d["deployed_source_sha"])), "deployed_source_sha is not a full SHA")
_arv = d.get("approval_ref")
req(isinstance(_arv, str) and len(_arv) >= 4, "approval_ref missing/too short (F-D16)")
req(d.get("result") in ("SUCCESS", "NO_CHANGE", "PARTIAL"), "result not in enum")
req(d.get("deploy_status") in ("VERIFIED", "DEPLOY-UNVERIFIED", "SKIPPED"), "deploy_status not in enum")
req(d.get("deploy_scope") == "FULL_TREE", "deploy_scope is not FULL_TREE")
req(isinstance(d.get("deploy_files_checked"), int) and d.get("deploy_files_checked", -1) >= 0, "deploy_files_checked is not a non-negative integer")
req(isinstance(d.get("deploy_expected_files"), int) and d.get("deploy_expected_files", -1) >= 0, "deploy_expected_files is not a non-negative integer")
req(isinstance(d.get("deploy_hosts"), list), "deploy_hosts is not a list")
if isinstance(d.get("deploy_hosts"), list):
    for i, h in enumerate(d["deploy_hosts"]):
        req(isinstance(h, dict) and isinstance(h.get("base_url"), str) and h.get("base_url") != ""
            and h.get("deploy_status") in ("VERIFIED", "DEPLOY-UNVERIFIED", "SKIPPED")
            and isinstance(h.get("files_checked"), int),
            f"deploy_hosts[{i}] is malformed")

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
    alarm("schema validation failed: " + "; ".join(problems))

# ---------- F-D18: SEMANTIC consistency ----------
# A record the sync actually wrote attests a completed, approval-bound
# publication run. Anything less is not a weaker success — it is a
# contradiction, and contradictions alarm.
if d["result"] == "PARTIAL":
    alarm("the last recorded sync run was PARTIAL — content was published but verification did not fully pass (F-D15). Investigate before trusting the preview.")
if d["deploy_status"] == "DEPLOY-UNVERIFIED":
    alarm("the last recorded deployment is DEPLOY-UNVERIFIED — served bytes were never proven to match the approved tree (F-D13).")

# Revision identities: non-null and mutually consistent (F-D18).
if d["source_sha"] != d["approved_sha"]:
    alarm(f"source_sha {d['source_sha']} != approved_sha {d['approved_sha']} — the run published something other than the approved commit, or the record is forged (F-D18).")
if d.get("approval_verified") is not True:
    alarm("approval_verified is not true — this run's approval reference was never bound to an authorization record (F-D16/F-D18).")

# Timestamp relationships (F-D18): run_utc is THIS run; the carried
# milestones can never postdate it (beyond a small clock-skew guard),
# and run_utc and last_attempt_utc are the same event.
if ts["run_utc"] is None:
    alarm("run_utc is null — a run that cannot date itself attests nothing (F-D18).")
if ts["last_attempt_utc"] is None:
    alarm("last_attempt_utc is null (F-D18).")
if ts["run_utc"] != ts["last_attempt_utc"]:
    alarm("run_utc and last_attempt_utc disagree — the record is internally contradictory (F-D18).")
for k in ("last_successful_push_utc", "last_verified_deploy_utc"):
    if ts[k] is not None and (ts[k] - ts["run_utc"]).total_seconds() > 60:
        alarm(f"{k} postdates the run that attests it ({d[k]} > {d['run_utc']}) — impossible attestation (F-D18).")
for k in ("run_utc", "last_attempt_utc", "last_successful_push_utc", "last_verified_deploy_utc"):
    if ts[k] is not None and age_s(ts[k], now) < -60:
        alarm(f"{k} is in the future ({d[k]}) — clock skew or a forged attestation.")

# Deployment semantics (F-D18 + F-D13a).
hosts = d["deploy_hosts"]
deploy_in_scope = require_deploy or len(hosts) > 0
if d["deploy_status"] == "VERIFIED":
    if d["deployed_source_sha"] is None:
        alarm("deploy_status is VERIFIED but deployed_source_sha is null — a verification claim with no verified revision (F-D18).")
    if d["deployed_source_sha"] != d["source_sha"]:
        alarm("deployed_source_sha != source_sha — the served tree is not the tree this run published (F-D18).")
    if d["deploy_expected_files"] < 1:
        alarm("deploy_expected_files is 0 — a full-tree verification over zero files is not a verification (F-D18).")
    if d["deploy_files_checked"] != d["deploy_expected_files"]:
        alarm(f"deploy VERIFIED but only {d['deploy_files_checked']} of {d['deploy_expected_files']} expected files were checked (F-D18).")
    if ts["last_verified_deploy_utc"] != ts["run_utc"]:
        alarm("deploy_status is VERIFIED but last_verified_deploy_utc is not this run's timestamp — a historical verification is being presented as current (F-D18).")
    if len(hosts) == 0:
        alarm("deploy_status is VERIFIED but deploy_hosts is empty — a verification claim with no host attestation (F-D13a).")
    for h in hosts:
        if h["deploy_status"] != "VERIFIED":
            alarm(f"aggregate deploy_status is VERIFIED but host {h['base_url']} attests {h['deploy_status']} (F-D13a).")
        if h["files_checked"] != d["deploy_expected_files"]:
            alarm(f"host {h['base_url']} checked {h['files_checked']} files, expected {d['deploy_expected_files']} (F-D13a/F-D18).")
if deploy_in_scope and d["deploy_status"] == "SKIPPED":
    alarm("deployment verification is required but this record attests deploy_status SKIPPED — a skipped verification satisfies nothing (F-D18).")

def fmt_age(k):
    if ts[k] is None:
        return "never"
    return f"{age_s(ts[k], now)}s ago ({d[k]})"

print(f"INFO|last attempt: {fmt_age('last_attempt_utc')}")
print(f"INFO|last successful push: {fmt_age('last_successful_push_utc')}")
print(f"INFO|last verified deploy: {fmt_age('last_verified_deploy_utc')}")

if age_s(ts["last_attempt_utc"], now) > max_age:
    alarm(f"last sync attempt is stale (limit {max_age}s).")
if ts["last_successful_push_utc"] is None:
    alarm("no successful push has ever been attested.")
if age_s(ts["last_successful_push_utc"], now) > max_age:
    alarm(f"last successful push is stale: {age_s(ts['last_successful_push_utc'], now)}s old (limit {max_age}s). The preview may be silently stale.")

if deploy_in_scope:
    if ts["last_verified_deploy_utc"] is None:
        alarm("deploy verification is required but no verified deployment has ever been attested.")
    if age_s(ts["last_verified_deploy_utc"], now) > max_age:
        alarm(f"last verified deployment is stale: {age_s(ts['last_verified_deploy_utc'], now)}s old (limit {max_age}s).")

print(f"OK|fresh: last successful push {age_s(ts['last_successful_push_utc'], now)}s ago, within the {max_age}s limit.")
sys.exit(0)
PYEOF
PYRC=$?

# ---------- F-D19: verdict protocol enforcement ----------
# Exactly ONE terminal verdict line (OK| or ALARM|), consistent with
# the subprocess exit status (0 = OK, 3 = ALARM). Everything else —
# any other exit status, empty output, unknown lines, INFO lines
# after the verdict, multiple verdicts, verdict/status disagreement
# — is a validator failure and ALARMs. The checker NEVER defaults
# to green.
if [ "$PYRC" -ne 0 ] && [ "$PYRC" -ne 3 ]; then
  sed 's/^/validator stderr: /' "$ERR_FILE" >&2 || true
  rm -f "$OUT_FILE" "$ERR_FILE"
  alarm "freshness validator subprocess FAILED (exit $PYRC) — a dead or broken validator is an alarm, never a pass (F-D19)."
fi
if [ ! -s "$OUT_FILE" ]; then
  rm -f "$OUT_FILE" "$ERR_FILE"
  alarm "freshness validator produced NO output (exit $PYRC) — failing closed (F-D19)."
fi

VERDICTS=0; TERMINAL=""; SEEN_TERMINAL=0; BADLINE=""
while IFS= read -r line; do
  if [ "$SEEN_TERMINAL" -eq 1 ]; then
    BADLINE="output continues after the terminal verdict: $line"
    break
  fi
  case "$line" in
    ALARM\|*) VERDICTS=$((VERDICTS + 1)); TERMINAL="ALARM"; SEEN_TERMINAL=1 ;;
    OK\|*)    VERDICTS=$((VERDICTS + 1)); TERMINAL="OK"; SEEN_TERMINAL=1 ;;
    INFO\|*)  : ;;
    *)        BADLINE="unrecognized validator output line: $line"; break ;;
  esac
done < "$OUT_FILE"

if [ -n "$BADLINE" ]; then
  rm -f "$OUT_FILE" "$ERR_FILE"
  alarm "freshness validator output is not a valid verdict stream ($BADLINE) — failing closed (F-D19)."
fi
if [ "$VERDICTS" -ne 1 ]; then
  rm -f "$OUT_FILE" "$ERR_FILE"
  alarm "freshness validator produced $VERDICTS terminal verdicts, expected exactly 1 — failing closed (F-D19)."
fi
if { [ "$TERMINAL" = "OK" ] && [ "$PYRC" -ne 0 ]; } || { [ "$TERMINAL" = "ALARM" ] && [ "$PYRC" -ne 3 ]; }; then
  rm -f "$OUT_FILE" "$ERR_FILE"
  alarm "freshness validator verdict ($TERMINAL) contradicts its exit status ($PYRC) — failing closed (F-D19)."
fi

while IFS= read -r line; do
  case "$line" in
    ALARM\|*) rm -f "$OUT_FILE" "$ERR_FILE"; alarm "${line#ALARM|}" ;;
    INFO\|*)  echo "${line#INFO|}" ;;
    OK\|*)    echo "OK: ${line#OK|}" ;;
  esac
done < "$OUT_FILE"
rm -f "$OUT_FILE" "$ERR_FILE"
exit 0
