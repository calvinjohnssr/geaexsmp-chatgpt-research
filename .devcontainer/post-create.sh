#!/usr/bin/env bash
# GEAEXSMP-Research post-create. Idempotent. Writes only inside this workspace/venv.
set -euo pipefail
python3 -m venv .venv 2>/dev/null || true
. .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install pytest pyyaml requests
# Playwright browsers are a separate opt-in stage (large download):
# npm i -D @playwright/test jsdom && npx playwright install --with-deps chromium
mkdir -p checkpoints logs
java -version; gradle --version | head -n 3; node --version
echo "GEAEXSMP-Research post-create OK $(date -u +%FT%TZ)" | tee -a logs/post-create.log
