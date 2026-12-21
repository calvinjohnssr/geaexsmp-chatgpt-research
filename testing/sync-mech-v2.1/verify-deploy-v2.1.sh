#!/usr/bin/env bash
# verify-deploy-v2.1.sh — F-D13: prove what is SERVED — the FULL tree.
#
# Usage: verify-deploy-v2.1.sh <base_url> <manifest_file> [mismatch_file]
#   manifest_file: one line per deployable file, sha256sum format:
#                  "<sha256>  <path-relative-to-tree-root>"
#   mismatch_file: optional; on failure, the paths that did not match
#                  in the final poll round are written there, one per
#                  line (fetch failures included).
#
# v2's verifier checked only the four HTML routes, so it attested
# VERIFIED while assets/shop.js served stale bytes (F-D13, HIGH).
# This verifier byte-compares EVERY file in the manifest — HTML, JS,
# CSS, images, JSON — and succeeds only when ALL of them match in a
# single poll round. Callers must scope the attestation accordingly:
# deploy VERIFIED means the full tree, not four routes.
#
# URL mapping: "index.html" -> the base URL itself; "*/index.html" ->
# its directory URL; every other path is fetched literally.
#
# Exit 0 = every served file byte-matches the manifest.
# Exit 1 = not (yet) matching after all poll attempts.
# Exit 2 = usage / manifest problems.
#
# Tunables: DEPLOY_POLL_ATTEMPTS (default 12), DEPLOY_POLL_INTERVAL
# seconds between rounds (default 10), DEPLOY_HTTP_TIMEOUT (default 20).
set -uo pipefail

BASE="${1:?usage: verify-deploy-v2.1.sh <base_url> <manifest_file> [mismatch_file]}"
MANIFEST="${2:?usage: verify-deploy-v2.1.sh <base_url> <manifest_file> [mismatch_file]}"
MISMATCH_FILE="${3:-}"
[ -f "$MANIFEST" ] || { echo "verify-deploy: manifest not found: $MANIFEST" >&2; exit 2; }

ATTEMPTS="${DEPLOY_POLL_ATTEMPTS:-12}"
INTERVAL="${DEPLOY_POLL_INTERVAL:-10}"
TIMEOUT="${DEPLOY_HTTP_TIMEOUT:-20}"
BASE="${BASE%/}"

TOTAL="$(grep -c '[^[:space:]]' "$MANIFEST" || true)"
[ "$TOTAL" -ge 1 ] || { echo "verify-deploy: manifest is empty" >&2; exit 2; }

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
LAST_MISMATCHES=""
while [ "$attempt" -le "$ATTEMPTS" ]; do
  mismatches=""
  checked=0
  while IFS= read -r line || [ -n "$line" ]; do
    [ -n "$line" ] || continue
    want="${line%% *}"
    rel="${line#* }"
    rel="${rel# }"   # sha256sum format has two spaces; drop the second
    [ -n "$rel" ] || continue
    checked=$((checked + 1))
    got="$(curl -fsS --max-time "$TIMEOUT" "$(url_for "$rel")" 2>/dev/null | sha256sum | cut -d' ' -f1)"
    if [ -z "$got" ] || [ "$got" != "$want" ]; then
      mismatches="$mismatches $rel"
    fi
  done < "$MANIFEST"
  if [ -z "$mismatches" ]; then
    echo "verify-deploy: FULL TREE verified — all $checked files byte-match $BASE (attempt $attempt/$ATTEMPTS)"
    exit 0
  fi
  LAST_MISMATCHES="$mismatches"
  if [ "$attempt" -lt "$ATTEMPTS" ]; then sleep "$INTERVAL"; fi
  attempt=$((attempt + 1))
done

echo "verify-deploy: served bytes at $BASE do NOT fully match the tree after $ATTEMPTS attempts; mismatched/unreachable:$LAST_MISMATCHES" >&2
if [ -n "$MISMATCH_FILE" ]; then
  # shellcheck disable=SC2086
  printf '%s\n' $LAST_MISMATCHES > "$MISMATCH_FILE"
fi
exit 1
