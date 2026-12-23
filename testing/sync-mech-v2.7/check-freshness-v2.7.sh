#!/usr/bin/env bash
# check-freshness-v2.7.sh — F-D14 (strict) + F-D18 (semantic) + F-D19
# (fail-closed) + F-D20 (trusted host set) + F-D21 (semantic round 2)
# + F-D22 (complete verdict stream) + F-D24 (duplicate JSON keys)
# + F-D27 (trusted-config validation) + F-D28 (verdict raw bytes)
# + F-D35 (precise shared host-URL grammar) + F-D36 (empty query
# delimiter) + F-D37 (port range enforced, incl. port 0)
# + F-D38 (normalization folds case through the authority only;
# path bytes preserved).
#
# Usage: check-freshness-v2.7.sh <path-to-sync-status.json> [max_age_seconds] [--require-deploy]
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
# v2.3 exists because ChatGPT's independent adversarial execution
# against v2.2 (MSG-2026-0024: 53 scenarios, 42 expected, 11
# false-successes) broke the v2.2 checker on three new classes:
#
#   F-D20 (HIGH) — the checker validated the hosts a record ATTESTED
#   but never WHICH hosts they had to be: a VERIFIED record omitting
#   the second required host, duplicating the first host in its
#   place, or substituting an unknown host all passed, because the
#   expected set was read out of the very attestation under
#   evaluation. v2.3 binds the attested set to an INDEPENDENT
#   trusted configuration (EXPECTED-HOSTS.txt beside this checker,
#   or $EXPECTED_HOSTS_FILE): whenever deployment is attested
#   (deploy_status VERIFIED, any deploy_hosts entries, or
#   --require-deploy), the record's normalized host set must equal
#   the trusted set EXACTLY — no missing, no duplicates, no
#   substitutions — and a missing/unreadable/empty trusted
#   configuration is itself an ALARM. The trusted set is a package
#   configuration decision; it is never derived from a record.
#
#   F-D21 (HIGH) — three more semantic voids: a host could attest
#   VERIFIED while carrying a NONEMPTY mismatch list (v2.2 never
#   looked at mismatches at all); JSON booleans were accepted as
#   integer file counts (Python's bool subclasses int, so
#   isinstance() waved them through); and an explicit
#   tree_verification: FAIL — or its absence — passed, because the
#   field was never read. v2.3 requires tree_verification, alarms
#   on FAIL, requires empty mismatch lists (aggregate and per-host)
#   behind any VERIFIED claim, and type-checks every count with
#   `type(x) is int`, which booleans fail.
#
#   F-D22 (HIGH) — the verdict protocol's line loop used a bare
#   `while read`, which DISCARDS a final unterminated line: a
#   validator printing "OK" and then an unterminated "ALARM" (or
#   unterminated garbage) had the trailing bytes silently dropped
#   and the checker exited 0. v2.3 consumes the COMPLETE output —
#   `read ... || [ -n "$line" ]` — so every byte the validator
#   emitted is validated; discarded bytes can never produce green.
#
# v2.4 exists because the CG-V23 adversarial register (ChatGPT's
# hypotheses, MSG-2026-0030 §5; publisher-side evaluation in
# round4/CG-V23-PUBLISHER-EVALUATION.md) confirmed three more
# classes against v2.3 and hardened two more:
#
#   F-D24 (HIGH) — the validator parsed the record with Python's
#   json.loads and NO duplicate-key detection, so a byte stream
#   carrying the same field twice — an early FAILING value and a
#   later PASSING one, at the top level (CG-V23-03) or nested
#   inside a deploy_hosts entry (CG-V23-04) — was resolved
#   last-value-wins and the checker exited 0 on a record whose
#   bytes simultaneously attest PARTIAL/SKIPPED/unverified/FAIL
#   and SUCCESS/VERIFIED/verified/PASS. A first-wins consumer
#   reads the opposite attestation out of the identical bytes.
#   v2.4 parses with an object_pairs_hook that REJECTS any
#   duplicate key at any nesting level: a byte stream that
#   attests two values for one field is not one attestation.
#
#   F-D27 (LOW, hardening) — neither side of the F-D20 comparison
#   was validated as a URL: a trusted configuration could carry
#   duplicate entries (CG-V23-01 — harmless under set semantics,
#   which collapse them, but the config's intent stops being
#   auditable) or malformed entries such as "not-a-url"
#   (CG-V23-02 — fail-closed against any correct attestation,
#   but a record mirroring the malformed config passed, because
#   the binding was string-set equality over unvalidated
#   strings). v2.4 validates BOTH sides: every trusted-config
#   entry must be a well-formed https URL and no normalized
#   entry may repeat; every attested base_url must likewise be
#   a well-formed https URL. The governance observation stands:
#   the config DEFINES the set — validation now also guarantees
#   the set is made of host URLs at all.
#
#   F-D28 (LOW, hardening) — the verdict stream was consumed as
#   TEXT: bash `read` silently deletes NUL bytes, so a validator
#   emitting byte-contaminated output (CG-V23-05) had the
#   contamination normalized away before the grammar saw it.
#   (In the publisher's constructions no verdict ever changed —
#   contamination rode inside ALARM text, and a forged OK line
#   converts to an alarm; ChatGPT's shim construction observed
#   the same bytes with the stricter expectation that any
#   contamination is itself a failure. v2.4 adopts the stricter
#   expectation.) The checker now gates the validator's output
#   as RAW BYTES before any parsing: any byte outside {TAB, LF,
#   printable ASCII} makes the stream a validator failure.
#
# v2.5 exists because ChatGPT's adversarial component testing of
# v2.4 (MSG-2026-0042; publisher reproduction in
# round4/CG-V24-PUBLISHER-EVALUATION.md) confirmed one more
# class against THIS checker:
#
#   F-D35 (LOW, governance hardening) — the shared host-URL
#   grammar (valid_host_url, F-D27) was a single hostname regex
#   plus truthiness checks, and seven malformed forms passed
#   it: an EMPTY userinfo ("https://@host" — urlparse reports
#   the username as '', which is falsy), an empty interior DNS
#   label ("a..b"), a label beginning or ending with a hyphen
#   ("a.-b", "a-.b" — the regex's middle class admitted both),
#   an EMPTY port delimiter ("https://host:" — the port parses
#   as None, no error, and the raw authority was never
#   inspected), and an EMPTY fragment ("https://host/#" — the
#   fragment is '', also falsy). v2.5 states the grammar
#   precisely and enforces exactly that statement (see
#   valid_host_url below and FRESHNESS-SPEC.md, "The shared
#   host-URL grammar"): any userinfo at all is rejected (the
#   test is `is not None`); DNS labels are validated one by one
#   (1–63 chars, alphanumeric ends, interior hyphens only, no
#   empty labels, host ≤ 253 chars); an empty port is rejected
#   while an in-range explicit port remains accepted, as in
#   v2.4; any fragment — including a bare '#' — is rejected;
#   and a query is rejected (a query is never part of a host
#   identity). A path remains permitted: a base URL may name a
#   path prefix (the GitHub Pages project-site form).
#
# v2.6 exists because ChatGPT's independent grouped reproduction
# and adversarial follow-up of v2.5 (215/216; sole discrepancy
# CG-V25-01, a harness-fixture matter — see TEST-REPORT-8) found
# two residual forms the v2.5 grammar still accepted, both
# CONFIRMED by publisher reproduction (battery + end-to-end
# against the v2.5 checker, both sides of the binding):
#
#   F-D36 (LOW) — an EMPTY query delimiter passed: the grammar
#   prohibits query components in toto (F-D35 policy decision),
#   but the enforcement tested `if p.query:` and urlparse reports
#   an empty query as '' — falsy, the same truthiness class
#   F-D35 closed for userinfo and fragments. "https://host?" and
#   "https://host/path?" were accepted as host identities. v2.6
#   tests the raw delimiter: any "?" anywhere in the string is a
#   rejection (no legitimate grammar form contains one — a path
#   cannot carry a raw "?" without starting a query).
#
#   F-D37 (LOW) — an explicit port of 0 passed: the documented
#   range is 1..65535, but urlparse's `.port` returns 0 without
#   error (ValueError fires only above 65535 or for non-numeric
#   ports), and v2.5's only port test was the empty-delimiter
#   one. "https://host:0" was accepted. v2.6 enforces the range
#   explicitly: a present port must satisfy 1 <= port <= 65535.
#
#   Threat prerequisites (both): the malformed identity must be
#   carried by BOTH the trusted configuration and the attestation
#   (the F-D20 set-equality binding) — grammar-completeness
#   defects, not demonstrated production exploits.
#
# The status record moves to schema geaexsmp-sync-status/8 —
# /7 records are rejected, not trusted, exactly as /7 rejected /6
# (the checker acceptance rules changed: F-D36/F-D37).
#
# v2.7 exists because ChatGPT's MSG-2026-0056 §8 source-review
# lead — confirmed by the publisher-side investigation in
# round4/NORMALIZE-HOST-CASE-INVESTIGATION.md (synthetic end-to-end
# reproductions against the frozen v2.6 checker) and by ChatGPT's
# own offline disposition (MSG-2026-0066) — found one residual
# identity weakness in THIS checker's F-D20 binding:
#
#   F-D38 (LOW) — normalize_host lowercased the ENTIRE URL,
#   including its path. Per RFC 3986 §6.2.2.1 the scheme and host
#   are case-insensitive and folding them is correct; the path
#   (§3.3) is case-sensitive. v2.6's fold therefore collapsed two
#   distinct path-bearing identities — e.g.
#   "https://calvinjohnssr.github.io/Geaex.github.io" and
#   "https://calvinjohnssr.github.io/geaex.github.io" — into one
#   trusted identity: a record attesting a VERIFIED deployment at
#   one satisfied a trusted configuration naming the other, in
#   either direction. Neighbouring behaviour was already
#   fail-closed (attesting or configuring BOTH case variants
#   alarmed, by within-side collapse), and the defect was NOT
#   reachable under the shipped EXPECTED-HOSTS.txt, whose entries
#   are bare origins with no path. v2.7 folds case only through
#   the end of the authority (scheme + host + port) and preserves
#   the path bytes exactly; the documented whitespace and
#   trailing-slash normalization is retained.
#
#   Threat prerequisites: a path-bearing trusted identity must
#   be in force, the record must attest the case-variant of its
#   path, and the record must still pass every F-D18 semantic
#   check — an identity-substitution weakness in one comparison,
#   not a forgery primitive and not a demonstrated production
#   exploit.
#
# The status record moves to schema geaexsmp-sync-status/9 —
# /8 records are rejected, not trusted, exactly as /8 rejected /7
# (the checker acceptance rules changed: F-D38).
#
# Alarm delivery: if the environment variable ALARM_CMD is set, it is
# executed via bash -c on every ALARM, with ALARM_REASON and
# ALARM_STATUS_FILE exported. FRESHNESS-SPEC.md defines the mandated
# production delivery. A failed ALARM_CMD is reported but never
# converts the alarm into a pass.
#
# Requires: python3 (strict JSON parsing is the point of F-D14).
set -uo pipefail

FILE="${1:?usage: check-freshness-v2.7.sh <path-to-sync-status.json> [max_age_seconds] [--require-deploy]}"
# F-D20: the trusted host configuration lives beside this checker in
# the package (EXPECTED-HOSTS.txt) unless $EXPECTED_HOSTS_FILE points
# elsewhere. It is an independent configuration — never derived from
# the record under evaluation.
CHECKER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXPECTED_HOSTS_PATH="${EXPECTED_HOSTS_FILE:-$CHECKER_DIR/EXPECTED-HOSTS.txt}"
MAX_AGE=21600
REQUIRE_DEPLOY=0
shift
while [ "$#" -gt 0 ]; do
  case "$1" in
    --require-deploy) REQUIRE_DEPLOY=1 ;;
    '') echo "check-freshness: empty max_age_seconds argument — a non-positive or absent age limit is a usage error, never a validator crash (F-D29)" >&2; exit 2 ;;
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
python3 - "$FILE" "$MAX_AGE" "$REQUIRE_DEPLOY" "$EXPECTED_HOSTS_PATH" > "$OUT_FILE" 2> "$ERR_FILE" <<'PYEOF'
import json, sys, re
from datetime import datetime, timezone
from urllib.parse import urlparse

path, max_age, require_deploy = sys.argv[1], int(sys.argv[2]), sys.argv[3] == "1"
hosts_cfg_path = sys.argv[4] if len(sys.argv) > 4 else ""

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

def _reject_dupes(pairs):
    # F-D24: a JSON object may not carry the same key twice, at ANY
    # nesting level. json.loads' default resolves duplicates
    # last-value-wins, so a record whose bytes attest a FAILING
    # value early and a PASSING value late was read as the passing
    # attestation (CG-V23-03/04, confirmed against v2.3). Raising
    # here makes the parse itself fail: two values for one field
    # is not one attestation.
    obj = {}
    for k, v in pairs:
        if k in obj:
            raise ValueError(f"duplicate JSON key: {k!r}")
        obj[k] = v
    return obj

try:
    with open(path, "rb") as f:
        raw = f.read()
    d = json.loads(raw.decode("utf-8"), object_pairs_hook=_reject_dupes)
except ValueError as e:
    if str(e).startswith("duplicate JSON key"):
        alarm(f"status record contains a DUPLICATE JSON key ({e}) -- a byte stream that attests two values for one field is not one attestation and is never resolved in the favorable direction (F-D24).")
    alarm(f"status file is not valid JSON ({e.__class__.__name__}) -- a malformed attestation is an alarm, never a pass (F-D14).")
except Exception as e:
    alarm(f"status file is not valid JSON ({e.__class__.__name__}) -- a malformed attestation is an alarm, never a pass (F-D14).")

_LABEL_RE = re.compile(r"^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?$")
def valid_host_url(u):
    # F-D27 + F-D35: THE shared host-URL grammar, applied to
    # trusted-config entries and attested base_urls alike. A host
    # identity is exactly:  https "://" host [":" port] [path]
    # - scheme https, nothing else;
    # - NO userinfo in any form: urlparse reports an EMPTY
    #   userinfo as '' (not None), which v2.4's truthiness check
    #   waved through ("https://@host" passed) -- v2.5 tests
    #   `is not None`, so empty and non-empty userinfo alike are
    #   rejected (F-D35);
    # - host: strict DNS labels -- each label 1-63 chars,
    #   alphanumeric at both ends, hyphens only in the interior,
    #   NO empty labels (v2.4's single regex admitted "a..b",
    #   "a.-b" and "a-.b"); total host length <= 253 (F-D35);
    # - port: absent, or a decimal integer in 1..65535 -- a port
    #   DELIMITER with no digits ("https://host:") is rejected
    #   (F-D35 canonicalization decision); an in-range explicit
    #   port remains accepted, as in v2.4; port 0 is rejected by
    #   an explicit range test (urlparse returns 0 without the
    #   ValueError it raises above 65535) (F-D37);
    # - NO fragment in any form, including a bare '#'
    #   (urlparse reports it as '', falsy in v2.4) (F-D35);
    # - NO query in any form, including a bare '?': a query is
    #   never part of a host identity (F-D35 policy decision),
    #   and the delimiter itself is rejected because urlparse
    #   reports an empty query as '', falsy in v2.5 (F-D36);
    # - a path IS permitted (a base URL may name a path prefix
    #   -- the GitHub Pages project-site form the trusted-config
    #   fixtures carry);
    # - no whitespace or control characters anywhere.
    if not isinstance(u, str) or not u:
        return False
    if any(ord(c) < 0x21 or ord(c) == 0x7F for c in u):
        return False
    if "#" in u:
        return False
    if "?" in u:
        # F-D36: ANY query delimiter is a rejection — the empty
        # query ("https://host?") parses to '' and slipped the
        # truthiness test in v2.5; a non-empty query contains the
        # same delimiter and is rejected here too (the F-D35
        # policy: a query is never part of a host identity). No
        # legitimate grammar form contains a raw "?".
        return False
    try:
        p = urlparse(u)
        port = p.port
    except ValueError:
        return False
    if port is not None and not (1 <= port <= 65535):
        # F-D37: the documented range is 1..65535. urlparse
        # raises ValueError above 65535 (caught above) but
        # returns 0 verbatim — v2.5 accepted "https://host:0".
        return False
    if p.scheme != "https":
        return False
    if p.username is not None or p.password is not None:
        return False
    host = p.hostname
    if not host or len(host) > 253:
        return False
    for lab in host.split("."):
        if not (1 <= len(lab) <= 63) or not _LABEL_RE.match(lab):
            return False
    if port is None and ":" in p.netloc:
        # A ':' surviving in the authority with no parsed port is
        # an empty port delimiter. (IPv6 literals never reach
        # here: their "labels" fail the DNS grammar above.)
        return False
    return True

def host_url_defect(u):
    # The specific finding tag for a rejected host identity, for
    # diagnostics: F-D36 (a query delimiter is present), F-D37 (a
    # present port outside 1..65535), otherwise F-D35 (the
    # general grammar). Returns None when the identity is valid.
    # The tag names A defect present, not necessarily the only
    # one; validity itself is decided by valid_host_url alone.
    if isinstance(u, str):
        if "?" in u:
            return "F-D36"
        try:
            _port = urlparse(u).port
        except Exception:
            _port = None
        if _port is not None and not (1 <= _port <= 65535):
            return "F-D37"
    if not valid_host_url(u):
        return "F-D35"
    return None

if not isinstance(d, dict):
    alarm("status record is not a JSON object -- schema violation (F-D14).")

# ---------- Schema validation (format) ----------
problems = []
def req(cond, msg):
    if not cond:
        problems.append(msg)

def is_int(x):
    # F-D21: strict JSON typing. Python's bool subclasses int, so
    # isinstance(True, int) is True -- v2.2 accepted JSON booleans as
    # integer counts. `type(x) is int` rejects them.
    return type(x) is int

req(d.get("tool") == "geaexsmp-preview-sync", "tool field missing/wrong")
req(d.get("schema") == "geaexsmp-sync-status/9", "schema is not geaexsmp-sync-status/9 (older or unknown records are rejected, not trusted)")
req(is_int(d.get("version")) and d.get("version") == 9, "version is not the integer 9")
for k in ("run_utc", "last_attempt_utc", "result", "source_sha", "approved_sha",
          "approval_ref", "approval_verified", "pushed_commit", "deploy_status",
          "deploy_scope", "deploy_expected_files", "deploy_files_checked",
          "deploy_hosts", "deploy_mismatches", "tree_verification"):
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
req(is_int(d.get("deploy_files_checked")) and d.get("deploy_files_checked", -1) >= 0, "deploy_files_checked is not a non-negative integer (strict type -- booleans are not counts, F-D21)")
req(is_int(d.get("deploy_expected_files")) and d.get("deploy_expected_files", -1) >= 0, "deploy_expected_files is not a non-negative integer (strict type -- booleans are not counts, F-D21)")
req(d.get("tree_verification") in ("PASS", "FAIL"), "tree_verification is missing or not PASS/FAIL (F-D21)")
req(isinstance(d.get("deploy_mismatches"), list)
    and all(isinstance(m, str) for m in d.get("deploy_mismatches", [])),
    "deploy_mismatches is not a list of strings")
req(isinstance(d.get("deploy_hosts"), list), "deploy_hosts is not a list")
if isinstance(d.get("deploy_hosts"), list):
    for i, h in enumerate(d["deploy_hosts"]):
        _bu = h.get("base_url") if isinstance(h, dict) else None
        _tag = host_url_defect(_bu)
        _tag_txt = f"; this entry: {_tag}" if _tag in ("F-D36", "F-D37") else ""
        req(isinstance(h, dict) and valid_host_url(_bu)
            and h.get("deploy_status") in ("VERIFIED", "DEPLOY-UNVERIFIED", "SKIPPED")
            and is_int(h.get("files_checked"))
            and isinstance(h.get("mismatches"), list)
            and all(isinstance(m, str) for m in h.get("mismatches", [])),
            f"deploy_hosts[{i}] is malformed (base_url must satisfy the shared host-URL grammar -- F-D27/F-D35{_tag_txt})")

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
# publication run. Anything less is not a weaker success -- it is a
# contradiction, and contradictions alarm.
if d["result"] == "PARTIAL":
    alarm("the last recorded sync run was PARTIAL -- content was published but verification did not fully pass (F-D15). Investigate before trusting the preview.")
if d["deploy_status"] == "DEPLOY-UNVERIFIED":
    alarm("the last recorded deployment is DEPLOY-UNVERIFIED -- served bytes were never proven to match the approved tree (F-D13).")
if d["tree_verification"] == "FAIL":
    alarm("the record attests tree_verification FAIL -- the published tree was NOT proven identical to the approved tree at every stage (F-D12/F-D21). A record that says its own verification failed can never be a pass.")

# Revision identities: non-null and mutually consistent (F-D18).
if d["source_sha"] != d["approved_sha"]:
    alarm(f"source_sha {d['source_sha']} != approved_sha {d['approved_sha']} -- the run published something other than the approved commit, or the record is forged (F-D18).")
if d.get("approval_verified") is not True:
    alarm("approval_verified is not true -- this run's approval reference was never bound to an authorization record (F-D16/F-D18).")

# Timestamp relationships (F-D18): run_utc is THIS run; the carried
# milestones can never postdate it (beyond a small clock-skew guard),
# and run_utc and last_attempt_utc are the same event.
if ts["run_utc"] is None:
    alarm("run_utc is null -- a run that cannot date itself attests nothing (F-D18).")
if ts["last_attempt_utc"] is None:
    alarm("last_attempt_utc is null (F-D18).")
if ts["run_utc"] != ts["last_attempt_utc"]:
    alarm("run_utc and last_attempt_utc disagree -- the record is internally contradictory (F-D18).")
for k in ("last_successful_push_utc", "last_verified_deploy_utc"):
    if ts[k] is not None and (ts[k] - ts["run_utc"]).total_seconds() > 60:
        alarm(f"{k} postdates the run that attests it ({d[k]} > {d['run_utc']}) -- impossible attestation (F-D18).")
for k in ("run_utc", "last_attempt_utc", "last_successful_push_utc", "last_verified_deploy_utc"):
    if ts[k] is not None and age_s(ts[k], now) < -60:
        alarm(f"{k} is in the future ({d[k]}) -- clock skew or a forged attestation.")

# Deployment semantics (F-D18 + F-D13a).
hosts = d["deploy_hosts"]
deploy_in_scope = require_deploy or len(hosts) > 0

# F-D20: the attested host set is bound to an INDEPENDENT trusted
# configuration -- never to the record itself. Whenever deployment
# is attested at all (a VERIFIED claim, any per-host entries, or a
# deploy requirement), the record's normalized host set must equal
# the trusted set exactly: a missing required host, a duplicated
# host standing in for another, or a substituted unknown host all
# alarm. A trusted configuration that cannot be read, or that names
# no hosts, is an alarm in itself -- the check must never fall back
# to trusting the attestation.
def normalize_host(u):
    # F-D38: case folding applies ONLY to the case-insensitive
    # components — the scheme and the authority (host[:port]) —
    # per RFC 3986 section 6.2.2.1. The path (section 3.3) is
    # case-sensitive and its bytes are preserved exactly. v2.6
    # lowercased the whole string, so two case-distinct
    # path-bearing identities normalized to the same trusted
    # identity and compared equal in the F-D20 binding.
    # The documented whitespace / trailing-slash normalization
    # is retained, applied before the split exactly as in v2.6.
    s = u.strip().rstrip("/")
    scheme_end = s.find("://")
    if scheme_end < 0:
        # No authority delimiter: not a grammar-valid identity
        # (valid_host_url has already rejected it on both sides);
        # fold whole-string, as v2.6 did — the value can only
        # participate in a set inequality, never a false equality
        # between two grammar-valid identities.
        return s.lower()
    auth_end = s.find("/", scheme_end + 3)
    if auth_end < 0:
        # Bare origin: the whole string is scheme + authority.
        return s.lower()
    return s[:auth_end].lower() + s[auth_end:]

if deploy_in_scope or d["deploy_status"] == "VERIFIED":
    trusted = set()
    cfg_entries = []
    try:
        with open(hosts_cfg_path, "r", encoding="utf-8") as fh:
            for raw_line in fh:
                entry = raw_line.strip()
                if entry and not entry.startswith("#"):
                    cfg_entries.append(entry)
    except Exception:
        cfg_entries = []
    # F-D27: the trusted configuration is validated as strictly as
    # the attestation -- every entry must be a well-formed https
    # URL, and no normalized entry may repeat. A duplicated entry
    # cannot change the enforced set (set semantics collapse it),
    # but it makes the configuration's intent unauditable, and a
    # malformed entry must never be bindable by a record that
    # mirrors it: both are configuration defects, and both ALARM.
    for entry in cfg_entries:
        if not valid_host_url(entry):
            _tag = host_url_defect(entry)
            _why = f"grammar per F-D35; this entry: {_tag}" if _tag in ("F-D36", "F-D37") else "grammar per F-D35"
            alarm(f"the trusted host configuration ({hosts_cfg_path}) contains a MALFORMED host entry: {entry!r} -- entries must satisfy the shared host-URL grammar (F-D27; {_why}). Failing closed.")
        n_entry = normalize_host(entry)
        if n_entry in trusted:
            alarm(f"the trusted host configuration ({hosts_cfg_path}) contains a DUPLICATE host entry: {entry!r} -- the trusted set must name each required host exactly once (F-D27). Failing closed.")
        trusted.add(n_entry)
    if not trusted:
        alarm(f"the trusted host configuration ({hosts_cfg_path or '<unset>'}) is missing, unreadable, or names no hosts -- deployment attestation cannot be bound to an independent host set (F-D20). Failing closed.")
    attested = [normalize_host(h["base_url"]) for h in hosts]
    if len(attested) != len(set(attested)):
        alarm("deploy_hosts contains a DUPLICATE host entry -- a host attested twice cannot stand in for a different required host (F-D20).")
    if set(attested) != trusted:
        missing = sorted(trusted - set(attested))
        extra = sorted(set(attested) - trusted)
        alarm(f"the attested host set does not equal the trusted host set (missing: {', '.join(missing) if missing else 'none'}; not in the trusted set: {', '.join(extra) if extra else 'none'}) -- the required hosts are defined by the trusted configuration, not by the record (F-D20).")

if d["deploy_status"] == "VERIFIED":
    if d["deployed_source_sha"] is None:
        alarm("deploy_status is VERIFIED but deployed_source_sha is null -- a verification claim with no verified revision (F-D18).")
    if d["deployed_source_sha"] != d["source_sha"]:
        alarm("deployed_source_sha != source_sha -- the served tree is not the tree this run published (F-D18).")
    if d["deploy_expected_files"] < 1:
        alarm("deploy_expected_files is 0 -- a full-tree verification over zero files is not a verification (F-D18).")
    if d["deploy_files_checked"] != d["deploy_expected_files"]:
        alarm(f"deploy VERIFIED but only {d['deploy_files_checked']} of {d['deploy_expected_files']} expected files were checked (F-D18).")
    if ts["last_verified_deploy_utc"] != ts["run_utc"]:
        alarm("deploy_status is VERIFIED but last_verified_deploy_utc is not this run's timestamp -- a historical verification is being presented as current (F-D18).")
    if len(hosts) == 0:
        alarm("deploy_status is VERIFIED but deploy_hosts is empty -- a verification claim with no host attestation (F-D13a).")
    if d["deploy_mismatches"]:
        alarm(f"deploy_status is VERIFIED but the record lists {len(d['deploy_mismatches'])} mismatch(es) -- a verification claim with named mismatches is a contradiction (F-D21).")
    for h in hosts:
        if h["deploy_status"] != "VERIFIED":
            alarm(f"aggregate deploy_status is VERIFIED but host {h['base_url']} attests {h['deploy_status']} (F-D13a).")
        if h["files_checked"] != d["deploy_expected_files"]:
            alarm(f"host {h['base_url']} checked {h['files_checked']} files, expected {d['deploy_expected_files']} (F-D13a/F-D18).")
        if h["mismatches"]:
            alarm(f"host {h['base_url']} attests VERIFIED but lists {len(h['mismatches'])} mismatch(es) -- a verified host with named mismatches is a contradiction (F-D21).")
# F-D21 (general form): a host attesting VERIFIED with a nonempty
# mismatch list is contradictory whatever the aggregate claims.
for h in hosts:
    if h["deploy_status"] == "VERIFIED" and h["mismatches"]:
        alarm(f"host {h['base_url']} attests VERIFIED but lists {len(h['mismatches'])} mismatch(es) -- a verified host with named mismatches is a contradiction (F-D21).")
if deploy_in_scope and d["deploy_status"] == "SKIPPED":
    alarm("deployment verification is required but this record attests deploy_status SKIPPED -- a skipped verification satisfies nothing (F-D18).")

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

# F-D28: gate the stream as RAW BYTES before any shell parsing.
# Bash `read` silently deletes NUL bytes, so a byte-contaminated
# validator stream (CG-V23-05) was normalized before the grammar
# ever saw it — the grammar judged a rendering, not the bytes.
# The verdict protocol is an ASCII protocol: TAB, LF and printable
# ASCII are the only legal bytes. Anything else (NUL, other
# control bytes, DEL, non-ASCII) is a validator failure.
BAD_BYTES="$(LC_ALL=C tr -d '\011\012\040-\176' < "$OUT_FILE" | wc -c)"
BAD_BYTES="${BAD_BYTES//[[:space:]]/}"
if [ "$BAD_BYTES" != "0" ]; then
  rm -f "$OUT_FILE" "$ERR_FILE"
  alarm "freshness validator output contains $BAD_BYTES byte(s) outside the verdict protocol's ASCII byte set (NUL / control / non-ASCII) — the raw stream is contaminated and is never normalized into a verdict (F-D19/F-D28)."
fi

VERDICTS=0; TERMINAL=""; SEEN_TERMINAL=0; BADLINE=""
# F-D22: consume the COMPLETE stream. A bare `while read` discards a
# final line that lacks a trailing newline (read returns non-zero at
# EOF even though it populated $line), so a validator printing OK and
# then an unterminated ALARM — or unterminated garbage — had those
# bytes silently dropped and the checker exited 0 (proven against
# v2.2, MSG-2026-0024). `|| [ -n "$line" ]` processes the partial
# final line too: every emitted byte is validated, none discarded.
while IFS= read -r line || [ -n "$line" ]; do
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

while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in
    ALARM\|*) rm -f "$OUT_FILE" "$ERR_FILE"; alarm "${line#ALARM|}" ;;
    INFO\|*)  echo "${line#INFO|}" ;;
    OK\|*)    echo "OK: ${line#OK|}" ;;
  esac
done < "$OUT_FILE"
rm -f "$OUT_FILE" "$ERR_FILE"
exit 0
