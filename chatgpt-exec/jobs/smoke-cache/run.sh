#!/usr/bin/env bash
set -euo pipefail
echo "SMOKE-A3A4-CACHE-OK"
if [ -f "$LANE_CACHE_DIR/smoke-marker.txt" ]; then
  echo "CACHE-MARKER-FOUND: $(cat "$LANE_CACHE_DIR/smoke-marker.txt")"
else
  echo "CACHE-MARKER-ABSENT"
  printf "SMOKE-MARKER-V1" > "$LANE_CACHE_DIR/smoke-marker.txt"
fi
# S1b re-run after the actions/cache pin fix (harness-only change; smoke behaviour unchanged).
# S1c re-run after the payload-digest self-reference fix (harness-only change; smoke behaviour unchanged).
