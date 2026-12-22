#!/usr/bin/env bash
set -euo pipefail
echo "SMOKE-A3A4-B-OK"
date -u +%Y-%m-%dT%H:%M:%SZ
# S1b re-run after the actions/cache pin fix (harness-only change; smoke behaviour unchanged).
# S1c re-run after the payload-digest self-reference fix (harness-only change; smoke behaviour unchanged).
