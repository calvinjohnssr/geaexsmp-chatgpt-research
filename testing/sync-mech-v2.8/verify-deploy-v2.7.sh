#!/usr/bin/env bash
# verify-deploy-v2.7.sh — F-D13 (full tree) + F-D17 (fetch
# discipline) + F-D26 (path-to-URL bijection) + F-D29 (polling
# parameter validation) + F-D31 (manifest raw bytes) + F-D32
# (per-segment canonical paths) + F-D33 (exact count comparison)
# + F-D34 (bounded tunables, empty-vs-unset semantics).
#
# v2.7 carries this verifier forward UNCHANGED in behavior (the
# v2.7 repair lives in check-freshness-v2.7.sh — F-D38; see
# TEST-REPORT-9). The v2.6 note follows as lineage: v2.6 carried
# this verifier forward UNCHANGED in behavior (the v2.6 repairs
# live in check-freshness-v2.6.sh — F-D36/F-D37 — and in the test
# harness — CG-V25-01; see TEST-REPORT-8). The
# v2.5 change notes below are retained as lineage.
#
# v2.5 changes (ChatGPT's v2.4 disposition, MSG-2026-0042;
# publisher reproduction in round4/CG-V24-PUBLISHER-EVALUATION.md
# — all five findings CONFIRMED at the mechanism level):
#
#   F-D31 (MEDIUM-LOW) — this verifier parsed the manifest with
#   bash `read`, which silently DELETES NUL bytes: a manifest
#   whose digest or filename carried a NUL was judged on its
#   NUL-stripped rendering and verified (the F-D25 byte-gate
#   class, left open on the manifest path). v2.5 gates the
#   manifest as RAW BYTES (a Python stage, before any shell
#   parsing): the legal byte set is TAB, LF, printable ASCII and
#   bytes >= 0x80 (UTF-8 filename bytes — git tree paths may be
#   UTF-8, and the percent-encoder below works byte-wise); any
#   other byte (NUL, control bytes, CR, DEL) refuses the
#   manifest with a usage error (exit 2) naming the byte and its
#   offset. A CRLF manifest is refused, not stripped. python3
#   is now REQUIRED by this verifier; its absence fails closed
#   (exit 2), never open.
#
#   F-D32 (MEDIUM-LOW) — a manifest path consisting of exactly
#   ".." matched NEITHER the unsafe-path case (which carries
#   ".." only beside a slash) NOR the canonical-form case (which
#   carries "." but not ".."): url_for built "$BASE/..", curl
#   normalized it to the PARENT resource, and the parent's
#   bytes "verified" the entry — a resource outside the
#   deployment tree entirely. v2.5 validates the path SEGMENT
#   BY SEGMENT in addition to the case lists: every segment
#   must be non-empty and neither "." nor "..".
#
#   F-D33 (LOW) — the expected-count comparison ran through
#   bash's `[ -ne ]`: for a count outside the signed 64-bit
#   range, `[` prints "integer expression expected" and returns
#   status 2, which the `||` guard read as FALSE — "counts are
#   equal" — so the strict F-D17 comparison evaporated for
#   exactly the out-of-range inputs. v2.5 compares counts as
#   normalized decimal STRINGS (leading zeros stripped): exact
#   arbitrary-precision equality, and shell arithmetic never
#   judges an out-of-range literal again.
#
#   F-D34 (LOW, diagnostic) — the F-D29 tunable validation had
#   the same overflow hole: an out-of-range DEPLOY_POLL_ATTEMPTS
#   or DEPLOY_HTTP_TIMEOUT passed the `[ -lt ]` / `[ -gt ]`
#   tests (status 2 read as false) and surfaced later as a
#   misleading exit 1 instead of the specified preflight exit
#   2; and a set-but-empty tunable silently selected the
#   default, the empty-vs-unset semantics being unspecified.
#   v2.5 specifies and implements: UNSET selects the default;
#   SET-BUT-EMPTY is a usage error (exit 2). Validation is
#   BOUNDED BEFORE any arithmetic: digit-length caps on the
#   normalized value run first, so an out-of-range literal
#   never reaches a `[` test. Two bounds are new and
#   documented: DEPLOY_HTTP_TIMEOUT <= 86400 (24 h) and
#   DEPLOY_POLL_INTERVAL <= 86400 — a longer single-request
#   wait or poll interval is a configuration error, not a poll.
#
# v2.4 changes (the CG-V23 register, MSG-2026-0030 §5; publisher
# evaluation in round4/CG-V23-PUBLISHER-EVALUATION.md):
#
#   F-D26 (MEDIUM-LOW) — the manifest path -> URL mapping was not
#   a bijection. url_for concatenated the path into the URL with
#   no percent-encoding, so a path containing a valid percent-
#   encoding denoted, AS A URL, the decoded name: a manifest
#   entry "a%20b.html" was reported VERIFIED against the bytes
#   of "a b.html" — a file absent from the deployment "verified"
#   without ever being fetched (CG-V23-08, confirmed narrow; the
#   same hypothesis's suffix-strip suspicion was REFUTED by the
#   same evaluation — the strip pattern is "/index.html", slash
#   included). The mirror image: a path with a literal space
#   could never be fetched at all (curl exit 3), so a legal tree
#   was unverifiable. A "./"-prefixed path ("./index.html")
#   likewise fetched the directory resource, not the named file.
#   v2.4 restores the bijection: manifest paths must be in
#   CANONICAL relative form (no empty, "." or ".." segments, no
#   "//", no leading "./", no trailing slash, no backslash, no
#   control characters), each path's URL is built by percent-
#   encoding every byte outside the unreserved set (the two
#   designed directory mappings — "index.html" and
#   "*/index.html" — are preserved on the raw path first), and
#   two entries mapping to the same URL are rejected outright.
#   A percent-encoded NAME in the tree is now fetched as itself
#   (% -> %25), and a space-bearing name is fetched encoded and
#   verifies against its own bytes.
#
#   F-D29 (diagnostic quality) — the polling tunables were used
#   unvalidated: DEPLOY_POLL_ATTEMPTS=abc made the loop never run
#   and the closing message report "after abc attempts" on a
#   failing exit (CG-V23-09 — no false success anywhere; every
#   malformed value already failed closed). v2.4 validates all
#   three tunables BEFORE any fetch and reports a clean usage
#   error (exit 2): attempts an integer in [1, 1000], interval a
#   non-negative number, timeout a positive integer.
#
# F-D17's disciplines are carried unchanged: ChatGPT's independent
# execution scored F-D17 10/10 (MSG-2026-0024).
#
# Usage: verify-deploy-v2.7.sh <base_url> <manifest_file> [mismatch_file] [expected_count]
#   manifest_file: one line per deployable file, STRICT sha256sum format:
#                  "<64 lowercase hex chars><space><space><path>"
#   mismatch_file: optional; on failure, the paths that did not match
#                  in the final poll round are written there, one per
#                  line, with the reason in parentheses.
#   expected_count: optional; when given, the manifest's valid entry
#                  count must equal it exactly (the caller — the sync —
#                  passes the approved tree's file count, so a short or
#                  padded manifest can never shrink the check).
#
# v2.1's verifier byte-compared the full tree (F-D13) but its fetch
# pipeline was `curl -fsS ... | sha256sum`: the pipeline's exit status
# was the hasher's, so an HTTP 404 produced the SHA-256 of the EMPTY
# string — which is exactly the expected hash of a legitimate
# zero-byte file. ChatGPT's independent scenarios proved the verifier
# accepted a MISSING file as a matching zero-byte file, and accepted
# a malformed manifest containing no valid path at all (its loose
# line parsing silently skipped every bad line and "verified" zero
# files). Both are HIGH (F-D17).
#
# v2.2 disciplines:
#   - The manifest is validated STRICTLY before any fetch: every
#     non-blank line must be exact sha256sum format with a non-empty
#     path; duplicate paths are rejected; an empty or all-malformed
#     manifest is a usage error (exit 2), never a vacuous pass; when
#     expected_count is given, the entry count must equal it.
#   - Each fetch captures curl's EXIT STATUS and the HTTP STATUS
#     independently (body to a temp file, `-w '%{http_code}'`).
#     A file counts as served only when curl exits 0 AND the HTTP
#     status is exactly 200; only then is the downloaded body hashed.
#     A 404 is recorded as a fetch failure — it is NEVER hashed, so
#     it can never alias a zero-byte file. A genuine zero-byte file
#     served with HTTP 200 hashes to the empty-string SHA-256 and
#     matches legitimately: "valid empty 200" and "missing 404" are
#     different outcomes, tested separately (fixtures C-01/C-02).
#   - The run reports the exact number of files compared, and the
#     compared count must equal the manifest count in the passing
#     round — a short count is an internal error, not a pass.
#
# URL mapping: "index.html" -> the base URL itself; "*/index.html" ->
# its directory URL; every other path is fetched literally.
#
# Exit 0 = every served file byte-matches the manifest.
# Exit 1 = not (yet) matching after all poll attempts.
# Exit 2 = usage / manifest problems (nothing was verified).
#
# Tunables: DEPLOY_POLL_ATTEMPTS (default 12), DEPLOY_POLL_INTERVAL
# seconds between rounds (default 10), DEPLOY_HTTP_TIMEOUT (default 20).
# Tunable semantics (F-D34): UNSET selects the default; SET-BUT-EMPTY
# is a usage error (exit 2). Bounds: attempts [1, 1000], interval
# [0, 86400], timeout [1, 86400] — all validated before any fetch.
set -uo pipefail

BASE="${1:?usage: verify-deploy-v2.7.sh <base_url> <manifest_file> [mismatch_file] [expected_count]}"
MANIFEST="${2:?usage: verify-deploy-v2.7.sh <base_url> <manifest_file> [mismatch_file] [expected_count]}"
MISMATCH_FILE="${3:-}"
EXPECTED_COUNT="${4:-}"
[ -f "$MANIFEST" ] || { echo "verify-deploy: manifest not found: $MANIFEST" >&2; exit 2; }

# ---------- F-D31: the manifest is gated as RAW BYTES before
# any shell parsing. Bash `read` silently deletes NUL bytes, so
# v2.4 judged a NUL-stripped RENDERING of the manifest: a digest
# or filename carrying a NUL verified as its stripped form.
# The gate runs on the file's exact bytes: TAB, LF, printable
# ASCII and bytes >= 0x80 (UTF-8 filename bytes) are legal;
# every other byte — NUL, control bytes, CR, DEL — refuses the
# manifest before a single line is parsed. python3 is required;
# without it the gate cannot run and the verifier fails closed.
command -v python3 > /dev/null 2>&1 || { echo "verify-deploy: python3 not available — the manifest raw-byte gate (F-D31) cannot run; failing closed" >&2; exit 2; }
if ! python3 - "$MANIFEST" <<'PYEOF'
import sys
with open(sys.argv[1], "rb") as fh:
    raw = fh.read()
for i, b in enumerate(raw):
    if b in (0x09, 0x0A) or 0x20 <= b <= 0x7E or b >= 0x80:
        continue
    sys.stderr.write(
        "verify-deploy: manifest byte 0x%02x at offset %d is outside the "
        "manifest byte set (TAB, LF, printable ASCII, UTF-8 bytes) — the "
        "manifest is judged as raw bytes, never as a shell-normalized "
        "rendering (F-D31)\n" % (b, i))
    sys.exit(2)
PYEOF
then
  exit 2
fi

# ---------- F-D34: unset and set-but-empty are DIFFERENT
# states, and the difference is specified (FRESHNESS-SPEC.md,
# "Polling-tunable semantics"): an UNSET tunable selects its
# default; a tunable that is SET BUT EMPTY is a usage error
# (exit 2) — the operator expressed a value and the value is
# broken; the default must not silently paper over it. The
# ${VAR-default} form (no colon) is what distinguishes them.
if [ "${DEPLOY_POLL_ATTEMPTS+x}" = "x" ] && [ -z "${DEPLOY_POLL_ATTEMPTS}" ]; then
  echo "verify-deploy: DEPLOY_POLL_ATTEMPTS is set but EMPTY — an explicitly empty tunable is a usage error, never a silent default (F-D34)" >&2
  exit 2
fi
if [ "${DEPLOY_POLL_INTERVAL+x}" = "x" ] && [ -z "${DEPLOY_POLL_INTERVAL}" ]; then
  echo "verify-deploy: DEPLOY_POLL_INTERVAL is set but EMPTY — an explicitly empty tunable is a usage error, never a silent default (F-D34)" >&2
  exit 2
fi
if [ "${DEPLOY_HTTP_TIMEOUT+x}" = "x" ] && [ -z "${DEPLOY_HTTP_TIMEOUT}" ]; then
  echo "verify-deploy: DEPLOY_HTTP_TIMEOUT is set but EMPTY — an explicitly empty tunable is a usage error, never a silent default (F-D34)" >&2
  exit 2
fi
ATTEMPTS="${DEPLOY_POLL_ATTEMPTS-12}"
INTERVAL="${DEPLOY_POLL_INTERVAL-10}"
TIMEOUT="${DEPLOY_HTTP_TIMEOUT-20}"
BASE="${BASE%/}"

# ---------- F-D29 + F-D34: polling parameters are validated
# BEFORE any fetch, and BOUNDED BEFORE any arithmetic. v2.3
# used them raw: a non-numeric attempt count made the poll loop
# silently never run and the closing message report the garbage
# value back ("after abc attempts") on a failing exit. v2.4
# validated the shape but ran the raw literal through
# `[ -lt ]` / `[ -gt ]`: for an out-of-range literal (beyond
# signed 64 bits) `[` returns status 2, the `||` chain read
# that as false, and validation "passed" — the overflow
# surfaced later as a misleading exit 1 (F-D34). v2.5 first
# caps the DIGIT LENGTH of the normalized value (leading zeros
# stripped), so every literal that reaches a `[` test is small
# enough to judge exactly. dec_norm is also the F-D33 count
# comparison's normalizer.
dec_norm() { # dec_norm <digit-string> — strip leading zeros ("000" -> "0")
  local s="$1"
  while [ "${#s}" -gt 1 ] && [ "${s:0:1}" = "0" ]; do s="${s:1}"; done
  printf '%s' "$s"
}
if ! [[ "$ATTEMPTS" =~ ^[0-9]+$ ]]; then
  echo "verify-deploy: DEPLOY_POLL_ATTEMPTS must be an integer in [1, 1000] (got '$ATTEMPTS') (F-D29)" >&2
  exit 2
fi
ATTEMPTS_RAW="$ATTEMPTS"; ATTEMPTS="$(dec_norm "$ATTEMPTS")"
if [ "${#ATTEMPTS}" -gt 4 ] || [ "$ATTEMPTS" -lt 1 ] || [ "$ATTEMPTS" -gt 1000 ]; then
  echo "verify-deploy: DEPLOY_POLL_ATTEMPTS must be an integer in [1, 1000] (got '$ATTEMPTS_RAW') (F-D29/F-D34)" >&2
  exit 2
fi
if ! [[ "$INTERVAL" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
  echo "verify-deploy: DEPLOY_POLL_INTERVAL must be a non-negative number of seconds (got '$INTERVAL') (F-D29)" >&2
  exit 2
fi
INT_PART="$(dec_norm "${INTERVAL%%.*}")"
FRAC_PART=""; case "$INTERVAL" in *.*) FRAC_PART="${INTERVAL#*.}" ;; esac
if [ "${#INT_PART}" -gt 5 ] || [ "$INT_PART" -gt 86400 ] \
   || { [ "$INT_PART" -eq 86400 ] && [[ "$FRAC_PART" =~ [1-9] ]]; }; then
  echo "verify-deploy: DEPLOY_POLL_INTERVAL must be at most 86400 seconds (got '$INTERVAL') (F-D29/F-D34)" >&2
  exit 2
fi
if ! [[ "$TIMEOUT" =~ ^[0-9]+$ ]]; then
  echo "verify-deploy: DEPLOY_HTTP_TIMEOUT must be a positive integer number of seconds (got '$TIMEOUT') (F-D29)" >&2
  exit 2
fi
TIMEOUT_RAW="$TIMEOUT"; TIMEOUT="$(dec_norm "$TIMEOUT")"
if [ "${#TIMEOUT}" -gt 5 ] || [ "$TIMEOUT" -lt 1 ] || [ "$TIMEOUT" -gt 86400 ]; then
  echo "verify-deploy: DEPLOY_HTTP_TIMEOUT must be an integer in [1, 86400] (got '$TIMEOUT_RAW') (F-D29/F-D34)" >&2
  exit 2
fi

# ---------- F-D17: strict manifest validation, BEFORE any fetch ----------
# Parse once into parallel arrays. Any deviation from the exact
# sha256sum format is a hard usage error: v2.1 silently skipped bad
# lines, which is how a manifest with no valid path "verified".
declare -a WANT=() REL=()
declare -A SEEN_PATH=()
lineno=0
while IFS= read -r line || [ -n "$line" ]; do
  lineno=$((lineno + 1))
  [ -n "$line" ] || continue
  if ! [[ "$line" =~ ^[0-9a-f]{64}\ \  ]]; then
    echo "verify-deploy: manifest line $lineno is not in strict sha256sum format ('<sha256>  <path>'): $line" >&2
    exit 2
  fi
  want="${line:0:64}"
  rel="${line:66}"
  if [ -z "$rel" ]; then
    echo "verify-deploy: manifest line $lineno has an empty path" >&2
    exit 2
  fi
  case "$rel" in
    /*|*../*|../*|*/..)
      echo "verify-deploy: manifest line $lineno has an unsafe path: $rel" >&2
      exit 2 ;;
  esac
  # F-D26: the path must be in CANONICAL relative form — the form
  # the sync's manifest generator emits (git tree paths): no
  # leading "./", no "/./" segment, no "." final segment, no "//"
  # empty segment, no trailing slash, no backslash, no control
  # characters. A non-canonical path denotes a resource other
  # than the named file ("./index.html" fetches the directory),
  # which is exactly the ambiguity class F-D26 closes.
  case "$rel" in
    ./*|*/./*|*/.|.|*//*|*/|*\\*)
      echo "verify-deploy: manifest line $lineno has a NON-CANONICAL path (must be a plain relative file path: no '.', empty or trailing segments): $rel" >&2
      exit 2 ;;
  esac
  # F-D32: validate the path SEGMENT BY SEGMENT. The two case
  # lists above name the dangerous shapes they were written
  # for, but a path consisting of exactly ".." matched NEITHER
  # (the unsafe list carries ".." only beside a slash; the
  # canonical list carries "." but not ".."), and curl resolved
  # the resulting "$BASE/.." to the parent resource. The
  # segment check is shape-complete instead of list-complete:
  # every segment of a canonical relative path is a non-empty
  # name that is neither "." nor "..".
  _seg_rest="$rel"
  while [ -n "$_seg_rest" ]; do
    case "$_seg_rest" in
      */*) _seg="${_seg_rest%%/*}"; _seg_rest="${_seg_rest#*/}" ;;
      *) _seg="$_seg_rest"; _seg_rest="" ;;
    esac
    if [ -z "$_seg" ] || [ "$_seg" = "." ] || [ "$_seg" = ".." ]; then
      echo "verify-deploy: manifest line $lineno has a NON-CANONICAL path (segment '$_seg' is empty, '.' or '..'): $rel (F-D32)" >&2
      exit 2
    fi
  done
  if [[ "$rel" =~ [[:cntrl:]] ]]; then
    echo "verify-deploy: manifest line $lineno path contains control characters: $rel" >&2
    exit 2
  fi
  if [ -n "${SEEN_PATH[$rel]+set}" ]; then
    echo "verify-deploy: manifest contains a DUPLICATE path entry: $rel" >&2
    exit 2
  fi
  SEEN_PATH["$rel"]=1
  WANT+=("$want")
  REL+=("$rel")
done < "$MANIFEST"

TOTAL="${#REL[@]}"
if [ "$TOTAL" -lt 1 ]; then
  echo "verify-deploy: manifest contains NO valid entries — refusing to 'verify' zero files (F-D17)" >&2
  exit 2
fi
if [ -n "$EXPECTED_COUNT" ]; then
  # F-D33: the comparison is exact STRING equality over
  # normalized decimal representations — never shell arithmetic.
  # Bash's `[ -ne ]` cannot judge an out-of-range literal: it
  # returns status 2 ("integer expression expected"), which the
  # v2.4 `||` guard read as "counts are equal", and the strict
  # F-D17 comparison evaporated for exactly the inputs it most
  # needed to judge. Normalized-string equality IS
  # arbitrary-precision equality.
  if ! [[ "$EXPECTED_COUNT" =~ ^[0-9]+$ ]] || [ "$(dec_norm "$EXPECTED_COUNT")" != "$TOTAL" ]; then
    echo "verify-deploy: manifest entry count $TOTAL != expected count $EXPECTED_COUNT — the check must cover exactly the approved files (F-D17)" >&2
    exit 2
  fi
fi

# F-D26: percent-encode a path byte-by-byte (LC_ALL=C, so each
# ${s:i:1} is exactly one byte). Every byte outside the RFC 3986
# unreserved set [A-Za-z0-9._~-] and the "/" segment separator is
# encoded — including "%" itself (%25) and " " (%20) — so the URL
# names EXACTLY the manifest path and no other: the mapping from
# tree paths to fetched resources is a bijection again.
pct_encode_path() {
  local s="$1" out="" i c enc
  local LC_ALL=C
  for (( i=0; i<${#s}; i++ )); do
    c="${s:i:1}"
    case "$c" in
      [A-Za-z0-9._~/-]) out+="$c" ;;
      *) printf -v enc '%%%02X' "'$c"; out+="$enc" ;;
    esac
  done
  printf '%s' "$out"
}

url_for() {
  local rel="$1"
  if [ "$rel" = "index.html" ]; then
    printf '%s/\n' "$BASE"
  elif [ "${rel%/index.html}" != "$rel" ]; then
    printf '%s/%s\n' "$BASE" "$(pct_encode_path "${rel%index.html}")"
  else
    printf '%s/%s\n' "$BASE" "$(pct_encode_path "$rel")"
  fi
}

# F-D26: precompute every entry's URL and reject URL collisions —
# two manifest paths mapping to one fetched resource can never
# both be "verified" by it.
declare -a URLS=()
declare -A SEEN_URL=()
for i in "${!REL[@]}"; do
  u="$(url_for "${REL[$i]}")"
  if [ -n "${SEEN_URL[$u]+set}" ]; then
    echo "verify-deploy: manifest paths '${SEEN_URL[$u]}' and '${REL[$i]}' map to the SAME URL ($u) — ambiguous mapping refused (F-D26)" >&2
    exit 2
  fi
  SEEN_URL["$u"]="${REL[$i]}"
  URLS+=("$u")
done

attempt=1
declare -a LAST_MISMATCHES=()
while [ "$attempt" -le "$ATTEMPTS" ]; do
  declare -a mismatches=()
  checked=0
  for i in "${!REL[@]}"; do
    want="${WANT[$i]}"
    rel="${REL[$i]}"
    checked=$((checked + 1))
    tmp="$(mktemp)"
    # F-D17: curl exit status and HTTP status are captured
    # INDEPENDENTLY, and the body is hashed ONLY after both prove a
    # successful fetch. A failed fetch is a mismatch with a reason —
    # its (empty or error-page) body is never hashed.
    http_code="$(curl -sS --max-time "$TIMEOUT" -o "$tmp" -w '%{http_code}' "${URLS[$i]}" 2>/dev/null)"
    curl_rc=$?
    if [ "$curl_rc" -ne 0 ]; then
      mismatches+=("$rel (curl exit $curl_rc)")
      rm -f "$tmp"
      continue
    fi
    if [ "$http_code" != "200" ]; then
      mismatches+=("$rel (HTTP $http_code)")
      rm -f "$tmp"
      continue
    fi
    got="$(sha256sum "$tmp" | cut -d' ' -f1)"
    rm -f "$tmp"
    if [ "$got" != "$want" ]; then
      mismatches+=("$rel")
    fi
  done
  if [ "$checked" -ne "$TOTAL" ]; then
    echo "verify-deploy: internal error — compared $checked of $TOTAL manifest entries" >&2
    exit 2
  fi
  if [ "${#mismatches[@]}" -eq 0 ]; then
    echo "verify-deploy: FULL TREE verified — all $checked files byte-match $BASE (attempt $attempt/$ATTEMPTS)"
    exit 0
  fi
  LAST_MISMATCHES=("${mismatches[@]}")
  if [ "$attempt" -lt "$ATTEMPTS" ]; then sleep "$INTERVAL"; fi
  attempt=$((attempt + 1))
done

echo "verify-deploy: served bytes at $BASE do NOT fully match the tree after $ATTEMPTS attempts; mismatched/unreachable: ${LAST_MISMATCHES[*]}" >&2
if [ -n "$MISMATCH_FILE" ]; then
  printf '%s\n' "${LAST_MISMATCHES[@]}" > "$MISMATCH_FILE"
fi
exit 1
