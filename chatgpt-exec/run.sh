#!/usr/bin/env bash
# PUBLISHER SMOKE TEST - mechanics only, NOT a ChatGPT job.
# Proves trigger -> manifest gate -> execution -> artifact end to end.
# This file is removed again in the quarantine commit that follows the run;
# see SMOKE-TEST-RECORD.md. It is publisher mechanics evidence only.
echo "GEAEXSMP chatgpt-exec lane smoke test"
echo "fixed-string: LANE-MECHANICS-OK-2026-12-21"
echo "commit: ${GITHUB_SHA:-unknown}"
echo "utc: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "--- chatgpt-exec/MANIFEST.sha256 ---"
cat chatgpt-exec/MANIFEST.sha256
