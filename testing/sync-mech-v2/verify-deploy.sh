#!/usr/bin/env bash
# verify-deploy.sh — F-D7: prove what is SERVED, not just what was pushed.
#
# Usage: verify-deploy.sh <base_url> <tree_dir> <route> [route...]
#   route is a path inside <tree_dir>, e.g. index.html shop/index.html
#   (a route ending in index.html is fetched as its directory URL).
#
# Polls each route over HTTP and compares the served bytes' SHA-256 with
# the local file's SHA-256. ALL routes must byte-match in one poll round.
# Exit 0 = deployed bytes match the tree; exit 1 = not (yet) matching.
#
# GitHub push success says nothing about Cloudflare: a build can lag or
# fail after a good push. Callers must record this result separately from
# the pushed commit and must never report DEPLOY-UNVERIFIED as deployed.
#
# Tunables: DEPLOY_POLL_ATTEMPTS (default 12), DEPLOY_POLL_INTERVAL
# seconds between rounds (default 10), DEPLOY_HTTP_TIMEOUT (default 20).
set -uo pipefail

BASE="${1:?usage: verify-deploy.sh <base_url> <tree_dir> <route> [route...]}"
DIR="${2:?usage: verify-deploy.sh <base_url> <tree_dir> <route> [route...]}"
shift 2
[ "$#" -ge 1 ] || { echo "verify-deploy: no routes given" >&2; exit 2; }

ATTEMPTS="${DEPLOY_POLL_ATTEMPTS:-12}"
INTERVAL="${DEPLOY_POLL_INTERVAL:-10}"
TIMEOUT="${DEPLOY_HTTP_TIMEOUT:-20}"
BASE="${BASE%/}"

attempt=1
while [ "$attempt" -le "$ATTEMPTS" ]; do
  ok=1
  for route in "$@"; do
    urlpath="${route%index.html}"
    want="$(sha256sum "$DIR/$route" | cut -d' ' -f1)"
    got="$(curl -fsS --max-time "$TIMEOUT" "$BASE/$urlpath" 2>/dev/null | sha256sum | cut -d' ' -f1)"
    if [ -z "$got" ] || [ "$got" != "$want" ]; then
      ok=0
      break
    fi
  done
  if [ "$ok" -eq 1 ]; then
    echo "verify-deploy: all $# routes byte-match $BASE (attempt $attempt/$ATTEMPTS)"
    exit 0
  fi
  if [ "$attempt" -lt "$ATTEMPTS" ]; then sleep "$INTERVAL"; fi
  attempt=$((attempt + 1))
done
echo "verify-deploy: served bytes at $BASE do NOT match the pushed tree after $ATTEMPTS attempts" >&2
exit 1
