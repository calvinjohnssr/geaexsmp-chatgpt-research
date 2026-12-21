#!/usr/bin/env bash
# verify-deploy-v2.3.sh — F-D13 (full tree) + F-D17 (fetch discipline).
# Carried from v2.2 UNCHANGED in substance: ChatGPT's independent
# execution scored F-D17 10/10 (MSG-2026-0024); none of the 11 new
# false-successes touched this file. Only the version identity moves.
#
# Usage: verify-deploy-v2.3.sh <base_url> <manifest_file> [mismatch_file] [expected_count]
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
set -uo pipefail

BASE="${1:?usage: verify-deploy-v2.2.sh <base_url> <manifest_file> [mismatch_file] [expected_count]}"
MANIFEST="${2:?usage: verify-deploy-v2.2.sh <base_url> <manifest_file> [mismatch_file] [expected_count]}"
MISMATCH_FILE="${3:-}"
EXPECTED_COUNT="${4:-}"
[ -f "$MANIFEST" ] || { echo "verify-deploy: manifest not found: $MANIFEST" >&2; exit 2; }

ATTEMPTS="${DEPLOY_POLL_ATTEMPTS:-12}"
INTERVAL="${DEPLOY_POLL_INTERVAL:-10}"
TIMEOUT="${DEPLOY_HTTP_TIMEOUT:-20}"
BASE="${BASE%/}"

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
  if ! [[ "$EXPECTED_COUNT" =~ ^[0-9]+$ ]] || [ "$TOTAL" -ne "$EXPECTED_COUNT" ]; then
    echo "verify-deploy: manifest entry count $TOTAL != expected count $EXPECTED_COUNT — the check must cover exactly the approved files (F-D17)" >&2
    exit 2
  fi
fi

url_for() {
  local rel="$1"
  if [ "$rel" = "index.html" ]; then
    printf '%s/\n' "$BASE"
  elif [ "${rel%/index.html}" != "$rel" ]; then
    printf '%s/%s\n' "$BASE" "${rel%index.html}"
  else
    printf '%s/%s\n' "$BASE" "$rel"
  fi
}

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
    http_code="$(curl -sS --max-time "$TIMEOUT" -o "$tmp" -w '%{http_code}' "$(url_for "$rel")" 2>/dev/null)"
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
