#!/usr/bin/env bash
# run-tests-v2.1.sh — local proof of the HARDENED preview sync (v2.1).
#
# Three suites:
#   BASELINE (B-*)   — the same 13 assertions v1 passed (TEST-REPORT.md),
#                      re-run against v2.1. One adaptation carried from
#                      v2 and documented in TEST-REPORT-3: scenario (c)'s
#                      "HEAD unchanged" is asserted as "no commit touches
#                      public/" because the heartbeat (F-D5) legitimately
#                      commits sync-status.json on completed runs.
#   MAP-39 (M-*)     — the 26 regression/control assertions of the v2
#                      suite (TEST-REPORT-2), re-run against v2.1: every
#                      v2 fix must still hold. Together with BASELINE
#                      this is the full 39-assertion mapping.
#   NEW (N-*)        — one fixture group per NEW finding F-D10..F-D16,
#                      each defect proven against v2 (where applicable)
#                      and the correction proven against v2.1, plus
#                      concurrent-push / non-fast-forward tests and a
#                      verified rollback test (F-D15).
#
# Every assertion has a stable ID; results are written to
# results-v2.1.tsv and compared against expected-results.json by
# check-expected.py — the run fails if any assertion is missing or
# disagrees with the machine-readable expectation.
#
# The scripts under test are the exact shipped files: ../sync-v2.1.sh,
# ../verify-deploy-v2.1.sh, ../check-freshness-v2.1.sh, and (for defect
# proofs) ../../v2/sync-v2.sh + helpers. v1's script is extracted
# mechanically from ../../sync-from-calvin.yml, exactly as v1's and
# v2's harnesses did. Fixtures are synthetic; everything is local.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
V21DIR="$(cd "$HERE/.." && pwd)"
V2DIR="$(cd "$HERE/../../v2" && pwd)"
V1YAML="$(cd "$HERE/../.." && pwd)/sync-from-calvin.yml"
WORK="$HERE/work"
RESULTS="$HERE/results-v2.1.tsv"
TEST_REF="MSG-2026-0000-TEST"
export GIT_AUTHOR_NAME="sync-test-v21" GIT_AUTHOR_EMAIL="sync-test-v21@localhost"
export GIT_COMMITTER_NAME="sync-test-v21" GIT_COMMITTER_EMAIL="sync-test-v21@localhost"

PASS=0; FAIL=0; FAILED_NAMES=""
: > "$RESULTS"
verdict() { # verdict <id> <rc> <name>
  local id="$1" rc="$2" name="$3"
  if [ "$rc" -eq 0 ]; then
    echo "PASS: [$id] $name"; PASS=$((PASS+1)); printf '%s\tPASS\n' "$id" >> "$RESULTS"
  else
    echo "FAIL: [$id] $name"; FAIL=$((FAIL+1)); FAILED_NAMES="$FAILED_NAMES
  - [$id] $name"; printf '%s\tFAIL\n' "$id" >> "$RESULTS"
  fi
}
manifest() { (cd "$1" && find . -type f -print0 | sort -z | xargs -0 sha256sum); }

# Extract v1's embedded script exactly as v1's harness did.
V1SCRIPT="$(mktemp)"
awk '
  /# === SYNC SCRIPT BEGIN ===/ { inblock = 1 }
  inblock { line = $0; sub(/^          /, "", line); print line }
  /# === SYNC SCRIPT END ===/ { inblock = 0 }
' "$V1YAML" > "$V1SCRIPT"
echo "[setup] v1 script extracted: $(wc -l < "$V1SCRIPT") lines, sha256 $(sha256sum "$V1SCRIPT" | cut -d' ' -f1)"

run_v1() { # run_v1 <preview_dir> <source_url>
  (cd "$1" && SOURCE_URL="$2" SOURCE_BRANCH=main bash "$V1SCRIPT") > "$WORK/last-run.log" 2>&1
  return $?
}
run_v2() { # run_v2 <preview_dir> <source_url> <approved_sha> [deploy_base_url]
  (cd "$1" && SOURCE_URL="$2" SOURCE_BRANCH=main APPROVED_SHA="$3" DEPLOY_BASE_URL="${4-}" \
     DEPLOY_POLL_ATTEMPTS="${DEPLOY_POLL_ATTEMPTS:-2}" DEPLOY_POLL_INTERVAL="${DEPLOY_POLL_INTERVAL:-1}" \
     bash "$V2DIR/sync-v2.sh") > "$WORK/last-run.log" 2>&1
  return $?
}
run_v21() { # run_v21 <preview_dir> <source_url> <approved_sha> [deploy_base_url] [approval_ref]
  (cd "$1" && SOURCE_URL="$2" SOURCE_BRANCH=main APPROVED_SHA="$3" APPROVAL_REF="${5-$TEST_REF}" \
     DEPLOY_BASE_URL="${4-}" \
     DEPLOY_POLL_ATTEMPTS="${DEPLOY_POLL_ATTEMPTS:-2}" DEPLOY_POLL_INTERVAL="${DEPLOY_POLL_INTERVAL:-1}" \
     bash "$V21DIR/sync-v2.1.sh") > "$WORK/last-run.log" 2>&1
  return $?
}

make_site_tree() { # make_site_tree <dir> <marker> — full route layout under <dir>/public (14 files, incl. qrcode.js)
  local d="$1" m="$2"
  mkdir -p "$d/public/shop" "$d/public/donate" "$d/public/app" "$d/public/assets/img"
  printf '<html><body>HOME %s</body></html>\n' "$m" > "$d/public/index.html"
  printf '<html><body>SHOP %s</body></html>\n' "$m" > "$d/public/shop/index.html"
  printf '<html><body>DONATE %s</body></html>\n' "$m" > "$d/public/donate/index.html"
  printf '<html><body>APP %s</body></html>\n' "$m" > "$d/public/app/index.html"
  printf '<html><body>404 %s</body></html>\n' "$m" > "$d/public/404.html"
  printf '{"marker": "%s"}\n' "$m" > "$d/public/status.json"
  printf '/* css %s */\n' "$m" > "$d/public/assets/design.css"
  printf '// home js %s\n' "$m" > "$d/public/assets/home.js"
  printf '// shop js %s\n' "$m" > "$d/public/assets/shop.js"
  printf '// donate js %s\n' "$m" > "$d/public/assets/donate.js"
  printf '// qrcode lib %s\n' "$m" > "$d/public/assets/qrcode.js"
  printf 'FAKEPNG-%s\n' "$m" > "$d/public/assets/img/favicon.png"
  printf 'FAKEJPG-LOGO-%s\n' "$m" > "$d/public/assets/img/logo.jpg"
  printf 'FAKEJPG-ART-%s\n' "$m" > "$d/public/assets/img/server-art.jpg"
}

# fresh_preview <name>: bare remote + clone seeded with a LAST-GOOD full
# site in public/ (the state a bad sync must never destroy).
PV_WORK=""; PV_REMOTE=""
fresh_preview() {
  PV_REMOTE="$WORK/$1-remote.git"; PV_WORK="$WORK/$1-work"
  git init --bare --quiet "$PV_REMOTE"
  git clone --quiet "$PV_REMOTE" "$PV_WORK" 2>/dev/null
  (cd "$PV_WORK" && git checkout --quiet -b main \
    && make_site_tree . "LAST-GOOD" \
    && printf '# geaexsmp-preview (fixture)\n' > README-preview.md \
    && git add -A && git commit --quiet -m "last good state" \
    && git push --quiet -u origin main)
}

# make_source <name> <marker>: a source repo (non-bare) with the full
# site in public/; prints its HEAD sha on stdout via $SRC_OUT.
SRC_OUT=""
make_source() {
  local d="$WORK/$1"
  git init --quiet "$d"
  (cd "$d" && git checkout --quiet -b main && make_site_tree . "$2" \
    && printf '# calvin fork fixture\n' > README.md \
    && git add -A && git commit --quiet -m "source fixture $2")
  SRC_OUT="$(git -C "$d" rev-parse HEAD)"
}

rm -rf "$WORK"; mkdir -p "$WORK"

echo
echo "=================================================================="
echo "BASELINE — v1's 13 assertions, re-run against v2.1"
echo "=================================================================="

git init --quiet "$WORK/calvin-work"
(cd "$WORK/calvin-work" && git checkout --quiet -b main && make_site_tree . "BASE-V1" \
  && printf '# calvin fork fixture\n' > README.md \
  && git add -A && git commit --quiet -m "baseline source v1")
git clone --bare --quiet "$WORK/calvin-work" "$WORK/calvin.git"
SRC_SHA_A="$(git -C "$WORK/calvin.git" rev-parse HEAD)"

git init --bare --quiet "$WORK/preview-remote.git"
git clone --quiet "$WORK/preview-remote.git" "$WORK/preview-work" 2>/dev/null
(cd "$WORK/preview-work" && git checkout --quiet -b main && mkdir -p public \
  && printf '<html><body>STALE PREVIEW</body></html>\n' > public/index.html \
  && printf 'preview-only stale file\n' > public/stale-only.txt \
  && printf '# geaexsmp-preview (import copy, divergent history)\n' > README-preview.md \
  && git add -A && git commit --quiet -m "Import copy snapshot (divergent history)" \
  && git push --quiet -u origin main)
PV="$WORK/preview-work"

echo "--- (a) first sync ---"
run_v21 "$PV" "$WORK/calvin.git" "$SRC_SHA_A"; RC=$?
[ $RC -eq 0 ]; verdict B-A1 $? "baseline(a1) run exits 0"
diff <(manifest "$WORK/calvin-work/public") <(manifest "$PV/public") > /dev/null
verdict B-A2 $? "baseline(a2) public/ byte-identical to source tree (sha256 manifest)"
[ ! -e "$PV/public/stale-only.txt" ]; verdict B-A3 $? "baseline(a3) stale preview-only file removed by wholesale replace"

echo "--- (b) upstream change + deletion propagate ---"
git clone --quiet "$WORK/calvin.git" "$WORK/calvin-edit"
(cd "$WORK/calvin-edit" && git checkout --quiet main \
  && sed -i 's|</body>|<!-- sync-test change b -->\n</body>|' public/index.html \
  && rm public/status.json && printf 'brand new file\n' > public/brand-new.txt \
  && git add -A && git commit --quiet -m "test: change index, add brand-new.txt" \
  && git push --quiet origin main)
# NOTE: status.json is a REQUIRED asset in v2.1 (F-D10) — deleting it
# upstream must now ABORT, so scenario (b) deletes an OPTIONAL file
# instead. The deletion-propagation property is what is asserted; the
# required-asset deletion case is covered by N-D10*. The source edit
# above therefore re-adds status.json before pushing:
(cd "$WORK/calvin-edit" && printf '{"marker": "BASE-V1"}\n' > public/status.json \
  && git add -A && git commit --quiet -m "test: restore status.json (required asset)" \
  && git push --quiet origin main)
SRC_SHA_B="$(git -C "$WORK/calvin.git" rev-parse HEAD)"
run_v21 "$PV" "$WORK/calvin.git" "$SRC_SHA_B"; RC=$?
[ $RC -eq 0 ]; verdict B-B1 $? "baseline(b1) run exits 0"
diff <(manifest "$WORK/calvin-edit/public") <(manifest "$PV/public") > /dev/null
verdict B-B2 $? "baseline(b2) public/ byte-identical to updated source tree"
[ -f "$PV/public/brand-new.txt" ]; verdict B-B4 $? "baseline(b4) upstream addition (brand-new.txt) propagated"
grep -q "sync-test change b" "$PV/public/index.html"; verdict B-B5 $? "baseline(b5) upstream edit present in index.html"
# (b3) deletion propagation is asserted on an optional file, since
# status.json is now a required asset whose deletion aborts (F-D10):
(cd "$WORK/calvin-edit" && rm public/brand-new.txt \
  && git add -A && git commit --quiet -m "test: delete optional brand-new.txt" \
  && git push --quiet origin main)
SRC_SHA_B2="$(git -C "$WORK/calvin.git" rev-parse HEAD)"
run_v21 "$PV" "$WORK/calvin.git" "$SRC_SHA_B2"; RC=$?
{ [ $RC -eq 0 ] && [ ! -e "$PV/public/brand-new.txt" ]; }
verdict B-B3 $? "baseline(b3) upstream deletion of an optional file propagated (status.json deletion now aborts by design — F-D10; see N-D10)"

echo "--- (c) no changes -> no site commit (F-D5 heartbeat adaptation, see report) ---"
BEFORE="$(git -C "$PV" rev-parse HEAD)"
BEFORE_MANIFEST="$(manifest "$PV/public")"
run_v21 "$PV" "$WORK/calvin.git" "$SRC_SHA_B2"; RC=$?
AFTER="$(git -C "$PV" rev-parse HEAD)"
[ $RC -eq 0 ]; verdict B-C1 $? "baseline(c1) run exits 0"
CHANGED_FILES="$(git -C "$PV" diff --name-only "$BEFORE" "$AFTER")"
{ [ "$BEFORE_MANIFEST" = "$(manifest "$PV/public")" ] \
  && ! printf '%s\n' "$CHANGED_FILES" | grep -q '^public/'; }
verdict B-C2 $? "baseline(c2) no commit touches public/ (heartbeat may touch sync-status.json only); public/ manifest identical"

echo "--- (d) broken source tree -> guard trips, nothing committed ---"
git init --quiet "$WORK/broken-work"
(cd "$WORK/broken-work" && git checkout --quiet -b main \
  && printf 'no site here at all\n' > notes.txt \
  && git add -A && git commit --quiet -m "broken: no public/ tree")
BROKEN_SHA="$(git -C "$WORK/broken-work" rev-parse HEAD)"
BEFORE="$(git -C "$PV" rev-parse HEAD)"
BEFORE_MANIFEST="$(manifest "$PV/public")"
run_v21 "$PV" "$WORK/broken-work" "$BROKEN_SHA"; RC=$?
AFTER="$(git -C "$PV" rev-parse HEAD)"
[ $RC -ne 0 ]; verdict B-D1 $? "baseline(d1) run fails loudly (non-zero exit)"
[ "$BEFORE" = "$AFTER" ]; verdict B-D2 $? "baseline(d2) HEAD unchanged — nothing committed (aborted runs write no heartbeat)"
[ "$BEFORE_MANIFEST" = "$(manifest "$PV/public")" ]; verdict B-D3 $? "baseline(d3) public/ untouched by the failed run"

echo
echo "=================================================================="
echo "MAP-39 — v2's 26 regression/control assertions, re-run against v2.1"
echo "=================================================================="

echo "--- M-D1 (HIGH): ambiguous root — root index.html + public/ tree ---"
make_source src-d1 "REAL-SITE"
(cd "$WORK/src-d1" && printf '<html><body>WRONG ROOT HOMEPAGE</body></html>\n' > index.html \
  && git add -A && git commit --quiet -m "ambiguous root fixture")
D1_SHA="$(git -C "$WORK/src-d1" rev-parse HEAD)"
fresh_preview d1-v1
run_v1 "$PV_WORK" "$WORK/src-d1"; RC=$?
{ [ $RC -eq 0 ] && grep -q "WRONG ROOT HOMEPAGE" "$PV_WORK/public/index.html"; }
verdict M-D1A $? "M-D1 v1 exhibits defect: exit 0 and the WRONG root homepage was published"
fresh_preview d1-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v21 "$PV_WORK" "$WORK/src-d1" "$D1_SHA"; RC=$?
[ $RC -ne 0 ]; verdict M-D1B $? "M-D1 v2.1 aborts on ambiguous root (F-D1 fix carried)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict M-D1C $? "M-D1 v2.1 leaves target HEAD + public/ untouched"

echo "--- M-D2 (HIGH): incomplete tree — homepage only ---"
git init --quiet "$WORK/src-d2"
(cd "$WORK/src-d2" && git checkout --quiet -b main && mkdir -p public \
  && printf '<html><body>ONLY HOMEPAGE</body></html>\n' > public/index.html \
  && git add -A && git commit --quiet -m "incomplete tree fixture")
D2_SHA="$(git -C "$WORK/src-d2" rev-parse HEAD)"
fresh_preview d2-v1
run_v1 "$PV_WORK" "$WORK/src-d2"; RC=$?
{ [ $RC -eq 0 ] && [ ! -e "$PV_WORK/public/shop/index.html" ]; }
verdict M-D2A $? "M-D2 v1 exhibits defect: exit 0 and /shop/ was DELETED from the preview"
fresh_preview d2-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v21 "$PV_WORK" "$WORK/src-d2" "$D2_SHA"; RC=$?
[ $RC -ne 0 ]; verdict M-D2B $? "M-D2 v2.1 aborts on missing mandatory routes (F-D2 fix carried)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict M-D2C $? "M-D2 v2.1 leaves target HEAD + public/ untouched (last good preserved)"

echo "--- M-D3 (HIGH): export-ignore silently omits a tracked file ---"
make_source src-d3 "D3"
(cd "$WORK/src-d3" && printf 'this file is required\n' > public/required.txt \
  && printf 'required.txt export-ignore\n' > .gitattributes \
  && git add -A && git commit --quiet -m "export-ignore fixture")
D3_SHA="$(git -C "$WORK/src-d3" rev-parse HEAD)"
fresh_preview d3-v1
run_v1 "$PV_WORK" "$WORK/src-d3"; RC=$?
{ [ $RC -eq 0 ] && [ ! -e "$PV_WORK/public/required.txt" ]; }
verdict M-D3A $? "M-D3 v1 exhibits defect: exit 0 but required.txt silently omitted by git archive"
fresh_preview d3-v21
run_v21 "$PV_WORK" "$WORK/src-d3" "$D3_SHA"; RC=$?
{ [ $RC -eq 0 ] && [ -f "$PV_WORK/public/required.txt" ] \
  && grep -q "this file is required" "$PV_WORK/public/required.txt"; }
verdict M-D3B $? "M-D3 v2.1 publishes required.txt (blob extraction + manifest verification, F-D3 fix carried)"

echo "--- M-D4 (HIGH): symlink homepage (+ gitlink entry) ---"
make_source src-d4 "D4"
(cd "$WORK/src-d4" && printf '<html><body>REAL TARGET</body></html>\n' > public/real.html \
  && rm public/index.html && ln -s real.html public/index.html \
  && git add -A \
  && git update-index --add --cacheinfo 160000,1111111111111111111111111111111111111111,public/fake-module \
  && git commit --quiet -m "symlink homepage + gitlink fixture")
D4_SHA="$(git -C "$WORK/src-d4" rev-parse HEAD)"
fresh_preview d4-v1
run_v1 "$PV_WORK" "$WORK/src-d4"
[ -L "$PV_WORK/public/index.html" ]
verdict M-D4A $? "M-D4 v1 exhibits defect: the published public/index.html is a SYMLINK"
fresh_preview d4-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v21 "$PV_WORK" "$WORK/src-d4" "$D4_SHA"; RC=$?
[ $RC -ne 0 ]; verdict M-D4B $? "M-D4 v2.1 aborts on symlink/gitlink modes (F-D4 fix carried)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict M-D4C $? "M-D4 v2.1 leaves target HEAD + public/ untouched"

echo "--- M-D5 (HIGH): freshness heartbeat + alarm ---"
fresh_preview d5-v1
run_v1 "$PV_WORK" "$WORK/calvin.git"
[ ! -e "$PV_WORK/sync-status.json" ]
verdict M-D5A $? "M-D5 v1 exhibits gap: a completed v1 run leaves NO status/heartbeat record at all"
fresh_preview d5-v21
run_v21 "$PV_WORK" "$WORK/calvin.git" "$SRC_SHA_B2"; RC=$?
{ [ $RC -eq 0 ] && [ -f "$PV_WORK/sync-status.json" ] \
  && grep -q "\"source_sha\": \"$SRC_SHA_B2\"" "$PV_WORK/sync-status.json" \
  && grep -q '"pushed_commit":' "$PV_WORK/sync-status.json" \
  && grep -q '"run_utc":' "$PV_WORK/sync-status.json"; }
verdict M-D5B $? "M-D5 v2.1 writes a committed heartbeat (source SHA + pushed commit + UTC time)"
bash "$V21DIR/check-freshness-v2.1.sh" "$PV_WORK/sync-status.json" > /dev/null 2>&1
verdict M-D5C $? "M-D5 checker passes on a fresh heartbeat (exit 0)"
STALE_REC="$(mktemp)"
python3 - "$PV_WORK/sync-status.json" "$STALE_REC" <<'PYEOF'
import json, sys
from datetime import datetime, timedelta, timezone
d = json.load(open(sys.argv[1]))
for k, v in d.items():
    if k.endswith("_utc") and isinstance(v, str):
        t = datetime.strptime(v, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc) - timedelta(hours=7)
        d[k] = t.strftime("%Y-%m-%dT%H:%M:%SZ")
json.dump(d, open(sys.argv[2], "w"), indent=2)
PYEOF
bash "$V21DIR/check-freshness-v2.1.sh" "$STALE_REC" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict M-D5D $? "M-D5 checker ALARMS on a >6h-old heartbeat (exit 1)"
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/does-not-exist.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict M-D5E $? "M-D5 checker ALARMS when the status file is missing (exit 1)"

echo "--- M-D6 (HIGH): unapproved commit must not publish ---"
make_source src-d6 "UNAPPROVED"
D6_SHA="$SRC_OUT"
WRONG_SHA="0000000000000000000000000000000000000000"
fresh_preview d6-v1
(cd "$PV_WORK" && SOURCE_URL="$WORK/src-d6" SOURCE_BRANCH=main APPROVED_SHA="$WRONG_SHA" bash "$V1SCRIPT") > "$WORK/last-run.log" 2>&1; RC=$?
{ [ $RC -eq 0 ] && grep -q "UNAPPROVED" "$PV_WORK/public/index.html"; }
verdict M-D6A $? "M-D6 v1 exhibits defect: it published a commit nobody approved (no gate exists)"
fresh_preview d6-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v21 "$PV_WORK" "$WORK/src-d6" "$WRONG_SHA"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict M-D6B $? "M-D6 v2.1 aborts when HEAD != APPROVED_SHA, target untouched (F-D6 fix carried)"
run_v21 "$PV_WORK" "$WORK/src-d6" ""; RC=$?
[ $RC -ne 0 ]; verdict M-D6C $? "M-D6 v2.1 aborts when APPROVED_SHA is empty"

echo "--- M-D7 (MEDIUM): push success != deployment ---"
make_source src-d7 "D7-NEW"
D7_SHA="$SRC_OUT"
fresh_preview d7-v1
run_v1 "$PV_WORK" "$WORK/src-d7"
[ ! -e "$PV_WORK/sync-status.json" ]
verdict M-D7A $? "M-D7 v1 exhibits gap: no pushed-vs-deployed attestation exists after a v1 run"
fresh_preview d7-v21
mkdir -p "$WORK/stale-serve" && cp -r "$PV_WORK/public/." "$WORK/stale-serve/"
python3 -m http.server 18099 --directory "$WORK/stale-serve" > /dev/null 2>&1 &
MOCK_PID=$!
sleep 1
DEPLOY_POLL_ATTEMPTS=2 DEPLOY_POLL_INTERVAL=1 \
  run_v21 "$PV_WORK" "$WORK/src-d7" "$D7_SHA" "http://127.0.0.1:18099"; RC=$?
{ grep -q '"deploy_status": "DEPLOY-UNVERIFIED"' "$PV_WORK/sync-status.json" \
  && grep -q '"deployed_source_sha": null' "$PV_WORK/sync-status.json" \
  && grep -q "\"pushed_commit\": \"$(git -C "$PV_WORK" log --format=%H -1 -- public)\"" "$PV_WORK/sync-status.json"; }
verdict M-D7B $? "M-D7 v2.1 records DEPLOY-UNVERIFIED (pushed != served) instead of claiming deployment"
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
python3 -m http.server 18099 --directory "$PV_WORK/public" > /dev/null 2>&1 &
MOCK_PID=$!
sleep 1
DEPLOY_POLL_ATTEMPTS=3 DEPLOY_POLL_INTERVAL=1 \
  run_v21 "$PV_WORK" "$WORK/src-d7" "$D7_SHA" "http://127.0.0.1:18099"; RC=$?
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
{ [ $RC -eq 0 ] \
  && grep -q '"deploy_status": "VERIFIED"' "$PV_WORK/sync-status.json" \
  && grep -q "\"deployed_source_sha\": \"$D7_SHA\"" "$PV_WORK/sync-status.json"; }
verdict M-D7C $? "M-D7 v2.1 records VERIFIED + deployed_source_sha once served bytes match the pushed tree"

echo "--- M-D9 (MEDIUM): mutable action references ---"
grep -Eq 'uses:\s*actions/checkout@v[0-9]' "$V1YAML"
verdict M-D9A $? "M-D9 v1 exhibits gap: actions/checkout referenced by mutable tag (@v4)"
{ grep -E '^\s*uses:' "$V21DIR/sync-from-calvin-v2.1.yml" | grep -Evq '@[0-9a-f]{40}\b'; }
[ $? -ne 0 ]; verdict M-D9B $? "M-D9 v2.1 pins every action to a full 40-char commit SHA (F-D9 fix carried)"

echo "--- M-D8 (control): failed fetch stays safe on both versions ---"
fresh_preview d8-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v21 "$PV_WORK" "$WORK/no-such-repo.git" "$D7_SHA"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict M-D8A $? "M-D8 v2.1 failed fetch aborts, target untouched (control holds)"
fresh_preview d8-v1
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
run_v1 "$PV_WORK" "$WORK/no-such-repo.git"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ]; }
verdict M-D8B $? "M-D8 v1 failed fetch aborts, target untouched (control, as the audit found)"

echo
echo "=================================================================="
echo "NEW — F-D10..F-D16 regressions (defect on v2 where applicable, fix on v2.1)"
echo "=================================================================="

echo "--- N-D10 (HIGH): independent mandatory asset manifest ---"
make_source src-d10 "D10-FULL"
(cd "$WORK/src-d10" && rm public/assets/shop.js && git add -A && git commit --quiet -m "remove required payment script")
D10_SHA="$(git -C "$WORK/src-d10" rev-parse HEAD)"
fresh_preview d10-v2
run_v2 "$PV_WORK" "$WORK/src-d10" "$D10_SHA"; RC=$?
{ [ $RC -eq 0 ] && [ ! -e "$PV_WORK/public/assets/shop.js" ]; }
verdict N-D10A $? "N-D10 v2 exhibits defect: source missing assets/shop.js PASSED its gate and the asset was deleted from the preview"
fresh_preview d10-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v21 "$PV_WORK" "$WORK/src-d10" "$D10_SHA"; RC=$?
[ $RC -ne 0 ]; verdict N-D10B $? "N-D10 v2.1 aborts when a required asset (assets/shop.js) is missing (F-D10 fix)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict N-D10C $? "N-D10 v2.1 leaves target HEAD + public/ untouched (last good preserved)"
make_source src-d10css "D10-CSS"
(cd "$WORK/src-d10css" && rm public/assets/design.css && git add -A && git commit --quiet -m "remove required stylesheet")
D10CSS_SHA="$(git -C "$WORK/src-d10css" rev-parse HEAD)"
fresh_preview d10css-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
run_v21 "$PV_WORK" "$WORK/src-d10css" "$D10CSS_SHA"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ]; }
verdict N-D10D $? "N-D10 v2.1 aborts when the required stylesheet (assets/design.css) is missing"
make_source src-d10img "D10-IMG"
(cd "$WORK/src-d10img" && rm public/assets/img/logo.jpg && git add -A && git commit --quiet -m "remove required image")
D10IMG_SHA="$(git -C "$WORK/src-d10img" rev-parse HEAD)"
fresh_preview d10img-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
run_v21 "$PV_WORK" "$WORK/src-d10img" "$D10IMG_SHA"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ]; }
verdict N-D10E $? "N-D10 v2.1 aborts when a required media asset (assets/img/logo.jpg) is missing"
make_source src-d10opt "D10-OPT"
(cd "$WORK/src-d10opt" && printf 'optional extra\n' > public/extra.css \
  && git add -A && git commit --quiet -m "add optional file")
D10OPT_SHA1="$(git -C "$WORK/src-d10opt" rev-parse HEAD)"
fresh_preview d10opt-v21
run_v21 "$PV_WORK" "$WORK/src-d10opt" "$D10OPT_SHA1"; RC=$?
{ [ $RC -eq 0 ] && [ -f "$PV_WORK/public/extra.css" ]; } || { echo "setup for N-D10F/G failed"; }
(cd "$WORK/src-d10opt" && rm public/extra.css && git add -A && git commit --quiet -m "delete optional file")
D10OPT_SHA2="$(git -C "$WORK/src-d10opt" rev-parse HEAD)"
run_v21 "$PV_WORK" "$WORK/src-d10opt" "$D10OPT_SHA2"; RC=$?
[ $RC -eq 0 ]; verdict N-D10F $? "N-D10 v2.1 still syncs when an OPTIONAL (non-required) file is deleted — the manifest gates required assets only"
[ ! -e "$PV_WORK/public/extra.css" ]; verdict N-D10G $? "N-D10 v2.1 propagated the optional file's deletion"

echo "--- N-D11 (HIGH): exact path-key route matching (no substring spoofing) ---"
make_source src-d11 "D11"
(cd "$WORK/src-d11" && rm public/shop/index.html \
  && mkdir -p "public/zz shop" && printf '<html><body>SPOOF</body></html>\n' > "public/zz shop/index.html" \
  && git add -A && git commit --quiet -m "spoof path fixture: 'zz shop/index.html', real shop route absent")
D11_SHA="$(git -C "$WORK/src-d11" rev-parse HEAD)"
fresh_preview d11-v2
run_v2 "$PV_WORK" "$WORK/src-d11" "$D11_SHA"; RC=$?
{ [ $RC -eq 0 ] && [ ! -e "$PV_WORK/public/shop/index.html" ] && [ -e "$PV_WORK/public/zz shop/index.html" ]; }
verdict N-D11A $? "N-D11 v2 exhibits defect: the space-delimited route check accepted the spoof path and published a tree with NO real /shop/ route"
fresh_preview d11-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v21 "$PV_WORK" "$WORK/src-d11" "$D11_SHA"; RC=$?
[ $RC -ne 0 ]; verdict N-D11B $? "N-D11 v2.1 aborts: exact-key lookup finds no shop/index.html despite the spoof path (F-D11 fix)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict N-D11C $? "N-D11 v2.1 leaves target HEAD + public/ untouched"

echo "--- N-D12 (HIGH): four-stage blob identity (attributes / modes / commit-time tamper) ---"
make_source src-d12 "D12"
(cd "$WORK/src-d12" && printf '// shop js line1\r\n// shop js line2\r\n' > public/assets/shop.js \
  && git add -A && git commit --quiet -m "CRLF shop.js fixture")
D12_SHA="$(git -C "$WORK/src-d12" rev-parse HEAD)"
D12_SRC_BLOB="$(git -C "$WORK/src-d12" rev-parse "HEAD:public/assets/shop.js")"
# target variant whose .gitattributes would normalize JS line endings on add
fresh_preview d12-v2
(cd "$PV_WORK" && printf '*.js text eol=lf\n' > .gitattributes \
  && git add -A && git commit --quiet -m "target attributes: eol normalization" && git push --quiet)
run_v2 "$PV_WORK" "$WORK/src-d12" "$D12_SHA"; RC=$?
D12_V2_BLOB="$(git -C "$PV_WORK" rev-parse "HEAD:public/assets/shop.js")"
{ [ $RC -eq 0 ] && [ "$D12_V2_BLOB" != "$D12_SRC_BLOB" ]; }
verdict N-D12A $? "N-D12 v2 exhibits defect: exit 0, but the COMMITTED shop.js blob differs from the approved blob (git attributes transformed it at add time)"
fresh_preview d12-v21
(cd "$PV_WORK" && printf '*.js text eol=lf\n' > .gitattributes \
  && git add -A && git commit --quiet -m "target attributes: eol normalization" && git push --quiet)
run_v21 "$PV_WORK" "$WORK/src-d12" "$D12_SHA"; RC=$?
D12_V21_BLOB="$(git -C "$PV_WORK" rev-parse "HEAD:public/assets/shop.js")"
{ [ $RC -eq 0 ] && [ "$D12_V21_BLOB" = "$D12_SRC_BLOB" ]; }
verdict N-D12B $? "N-D12 v2.1 publishes the EXACT approved blob despite target .gitattributes (byte-preserving staging + stage-2/3 blob gates)"
D12_REMOTE_HEAD="$(git -C "$PV_REMOTE" rev-parse refs/heads/main)"
D12_REMOTE_BLOB="$(git -C "$PV_REMOTE" rev-parse "refs/heads/main:public/assets/shop.js")"
{ [ "$D12_REMOTE_BLOB" = "$D12_SRC_BLOB" ] \
  && git -C "$PV_REMOTE" log --format=%s refs/heads/main | grep -q "Sync preview from Calvin's fork ($D12_SHA)"; }
verdict N-D12C $? "N-D12 stage 4: the REMOTE committed revision carries the exact approved blob for shop.js"
make_source src-d12mode "D12M"
(cd "$WORK/src-d12mode" && chmod +x public/assets/shop.js \
  && git add -A && git commit --quiet -m "shop.js executable mode fixture")
D12M_SHA="$(git -C "$WORK/src-d12mode" rev-parse HEAD)"
fresh_preview d12mode-v21
run_v21 "$PV_WORK" "$WORK/src-d12mode" "$D12M_SHA"; RC=$?
D12M_MODE="$(git -C "$PV_WORK" ls-tree HEAD -- public/assets/shop.js | awk '{print $1}')"
{ [ $RC -eq 0 ] && [ "$D12M_MODE" = "100755" ]; }
verdict N-D12D $? "N-D12 v2.1 propagates and verifies git MODE exactly (100755 source file stays 100755 in the target commit)"
fresh_preview d12hook-v21
# Adversarial fixture: a commit-time mutation of the staged tree (what a
# pre-commit hook would do). NOTE: this VM's git is a platform wrapper
# (hatch-git) that pins core.hooksPath=/dev/null, so real hooks can
# never fire here — verified directly during development. The mutation
# is therefore performed by a `git` test double (PATH shim) that makes
# exactly the same index change a hook would, immediately before the
# sync's commit, and delegates everything else to the real git.
SHIM_TAMPER="$WORK/shim-tamper"; mkdir -p "$SHIM_TAMPER"
cat > "$SHIM_TAMPER/git" <<'SHIMEOF'
#!/usr/bin/env bash
if [ "${1:-}" = "commit" ]; then
  for a in "$@"; do
    case "$a" in
      "Sync preview from"*)
        printf 'TAMPERED BY COMMIT-TIME MUTATION\n' >> public/index.html
        /usr/bin/git add public/index.html
        ;;
    esac
  done
fi
exec /usr/bin/git "$@"
SHIMEOF
chmod +x "$SHIM_TAMPER/git"
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
PATH="$SHIM_TAMPER:$PATH" run_v21 "$PV_WORK" "$WORK/src-d12" "$D12_SHA"; RC=$?
[ $RC -eq 1 ]; verdict N-D12E $? "N-D12 v2.1 aborts BEFORE push when staged content is mutated at commit time (stage-3 gate; hook vector simulated — platform git disables hooks, see TEST-REPORT-3)"
[ "$(git -C "$PV_REMOTE" rev-parse refs/heads/main)" = "$HB" ]
verdict N-D12F $? "N-D12 remote HEAD unchanged after the stage-3 abort — nothing was published"

echo "--- N-D13 (HIGH): full-tree deploy verification ---"
make_source src-d13 "D13-NEW"
D13_SHA="$SRC_OUT"
mkdir -p "$WORK/mixed-serve" && cp -r "$WORK/src-d13/public/." "$WORK/mixed-serve/"
printf '// shop js OLD STALE\n' > "$WORK/mixed-serve/assets/shop.js"
fresh_preview d13-v2
python3 -m http.server 18098 --directory "$WORK/mixed-serve" > /dev/null 2>&1 &
MOCK_PID=$!
sleep 1
DEPLOY_POLL_ATTEMPTS=2 DEPLOY_POLL_INTERVAL=1 \
  run_v2 "$PV_WORK" "$WORK/src-d13" "$D13_SHA" "http://127.0.0.1:18098"; RC=$?
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
grep -q '"deploy_status": "VERIFIED"' "$PV_WORK/sync-status.json"
verdict N-D13A $? "N-D13 v2 exhibits defect: it attested deploy VERIFIED while assets/shop.js served STALE bytes (routes-only check)"
fresh_preview d13-v21
python3 -m http.server 18098 --directory "$WORK/mixed-serve" > /dev/null 2>&1 &
MOCK_PID=$!
sleep 1
DEPLOY_POLL_ATTEMPTS=2 DEPLOY_POLL_INTERVAL=1 \
  run_v21 "$PV_WORK" "$WORK/src-d13" "$D13_SHA" "http://127.0.0.1:18098"; RC=$?
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
D13_RC="$RC"
grep -q '"deploy_status": "DEPLOY-UNVERIFIED"' "$PV_WORK/sync-status.json"
verdict N-D13B $? "N-D13 v2.1 records DEPLOY-UNVERIFIED when one asset is stale, even with all HTML fresh (F-D13 fix)"
{ [ "$D13_RC" -eq 3 ] && grep -q '"result": "PARTIAL"' "$PV_WORK/sync-status.json"; }
verdict N-D13C $? "N-D13 v2.1 reports the run as PARTIAL with exit code 3 — never success (F-D15)"
grep -q '"assets/shop.js"' "$PV_WORK/sync-status.json"
verdict N-D13D $? "N-D13 v2.1 names the mismatched asset (assets/shop.js) in the status record"
fresh_preview d13pos-v21
python3 -m http.server 18098 --directory "$WORK/src-d13/public" > /dev/null 2>&1 &
MOCK_PID=$!
sleep 1
DEPLOY_POLL_ATTEMPTS=3 DEPLOY_POLL_INTERVAL=1 \
  run_v21 "$PV_WORK" "$WORK/src-d13" "$D13_SHA" "http://127.0.0.1:18098"; RC=$?
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
{ [ $RC -eq 0 ] && grep -q '"deploy_status": "VERIFIED"' "$PV_WORK/sync-status.json" \
  && grep -q '"deploy_files_checked": 14' "$PV_WORK/sync-status.json" \
  && grep -q '"deploy_scope": "FULL_TREE"' "$PV_WORK/sync-status.json"; }
verdict N-D13E $? "N-D13 positive control: full fresh tree served -> VERIFIED with all 14 files checked (FULL_TREE scope)"

echo "--- N-D14 (HIGH): strict freshness schema + tested alarm delivery ---"
# A genuine v2.1 record from a real run is the base for all mutations.
fresh_preview d14-v21
run_v21 "$PV_WORK" "$WORK/calvin.git" "$SRC_SHA_B2" > /dev/null 2>&1
GOOD_REC="$WORK/good-record.json"; cp "$PV_WORK/sync-status.json" "$GOOD_REC"
mutate() { # mutate <out> <python-expr-on-d>
  python3 - "$GOOD_REC" "$1" "$2" <<'PYEOF'
import json, sys
d = json.load(open(sys.argv[1]))
exec(sys.argv[3])
json.dump(d, open(sys.argv[2], "w"), indent=2)
PYEOF
}
bash "$V21DIR/check-freshness-v2.1.sh" "$GOOD_REC" > /dev/null 2>&1
verdict N-D14A $? "N-D14 checker accepts a valid, fresh, schema-v3 record (exit 0)"
head -c 120 "$GOOD_REC" > "$WORK/bad-json.json"
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/bad-json.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14B $? "N-D14 checker ALARMS on malformed JSON (strict parse, not grep)"
mutate "$WORK/missing-field.json" "del d['approval_ref']"
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/missing-field.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14C $? "N-D14 checker ALARMS when a required field (approval_ref) is missing"
mutate "$WORK/partial-rec.json" "d['result'] = 'PARTIAL'"
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/partial-rec.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14D $? "N-D14 checker ALARMS on a PARTIAL result record"
mutate "$WORK/unverified-rec.json" "d['deploy_status'] = 'DEPLOY-UNVERIFIED'"
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/unverified-rec.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14E $? "N-D14 checker ALARMS on a DEPLOY-UNVERIFIED record"
mutate "$WORK/future-rec.json" "
from datetime import datetime, timedelta, timezone
t = datetime.now(timezone.utc) + timedelta(hours=1)
d['last_successful_push_utc'] = t.strftime('%Y-%m-%dT%H:%M:%SZ')"
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/future-rec.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14F $? "N-D14 checker ALARMS on a future-dated success timestamp"
STALE3="$WORK/stale3.json"
python3 - "$GOOD_REC" "$STALE3" <<'PYEOF'
import json, sys
from datetime import datetime, timedelta, timezone
d = json.load(open(sys.argv[1]))
for k, v in d.items():
    if k.endswith("_utc") and isinstance(v, str):
        t = datetime.strptime(v, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc) - timedelta(hours=7)
        d[k] = t.strftime("%Y-%m-%dT%H:%M:%SZ")
json.dump(d, open(sys.argv[2], "w"), indent=2)
PYEOF
bash "$V21DIR/check-freshness-v2.1.sh" "$STALE3" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14G $? "N-D14 checker ALARMS on a stale (>6h) record"
cat > "$WORK/v2-format.json" <<'EOF'
{
  "version": 2,
  "run_utc": "2026-12-20T00:00:00Z",
  "result": "SUCCESS",
  "source_sha": "0123456789012345678901234567890123456789",
  "deploy_status": "VERIFIED"
}
EOF
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/v2-format.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14H $? "N-D14 checker REJECTS a v2-format record (schema is versioned; old records cannot pass silently)"
OUT="$(bash "$V21DIR/check-freshness-v2.1.sh" "$GOOD_REC" 2>&1)"
{ printf '%s' "$OUT" | grep -q 'last attempt:' \
  && printf '%s' "$OUT" | grep -q 'last successful push:' \
  && printf '%s' "$OUT" | grep -q 'last verified deploy:'; }
verdict N-D14I $? "N-D14 checker reports the three ages SEPARATELY (attempt / successful push / verified deploy)"
SINK_M="$WORK/alarm-malformed.txt"; SINK_S="$WORK/alarm-stale.txt"; SINK_V="$WORK/alarm-valid.txt"
ALARM_CMD="echo \"\$ALARM_REASON\" >> $SINK_M" \
  bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/bad-json.json" > /dev/null 2>&1
[ -s "$SINK_M" ]; verdict N-D14J $? "N-D14 alarm DELIVERY fires on a malformed record (ALARM_CMD sink received the reason)"
ALARM_CMD="echo \"\$ALARM_REASON\" >> $SINK_S" \
  bash "$V21DIR/check-freshness-v2.1.sh" "$STALE3" > /dev/null 2>&1
[ -s "$SINK_S" ]; verdict N-D14K $? "N-D14 alarm DELIVERY fires on a stale record"
ALARM_CMD="echo \"\$ALARM_REASON\" >> $SINK_V" \
  bash "$V21DIR/check-freshness-v2.1.sh" "$GOOD_REC" > /dev/null 2>&1
[ ! -s "$SINK_V" ]; verdict N-D14L $? "N-D14 alarm does NOT fire on a valid fresh record (no false alarms)"

echo "--- N-D15 (MEDIUM): honest partials, heartbeat rejection, verified rollback ---"
# A remote that accepts the content push but REJECTS the heartbeat push.
# Server-side hooks cannot fire in this VM (the platform git wrapper
# pins core.hooksPath=/dev/null — see N-D12 note), so the rejection is
# simulated by a `git` test double that fails the run's SECOND push —
# exactly the interface event the sync scripts must handle.
SHIM_PUSHFAIL="$WORK/shim-pushfail"; mkdir -p "$SHIM_PUSHFAIL"
cat > "$SHIM_PUSHFAIL/git" <<'SHIMEOF'
#!/usr/bin/env bash
if [ "${1:-}" = "push" ]; then
  STATE="${SHIM_PUSH_STATE:?shim state file not set}"
  n="$(cat "$STATE" 2>/dev/null || echo 0)"; n=$((n+1)); echo "$n" > "$STATE"
  if [ "$n" -ge 2 ]; then
    echo "shim: simulated remote rejection of push #$n (heartbeat)" >&2
    exit 1
  fi
fi
exec /usr/bin/git "$@"
SHIMEOF
chmod +x "$SHIM_PUSHFAIL/git"
fresh_preview d15-v2
SHIM_PUSH_STATE="$WORK/pushstate-v2" PATH="$SHIM_PUSHFAIL:$PATH" \
  run_v2 "$PV_WORK" "$WORK/src-d13" "$D13_SHA"; RC=$?
[ $RC -eq 0 ]; verdict N-D15A $? "N-D15 v2 exhibits defect: heartbeat push REJECTED, yet v2 exited 0 (warning only)"
fresh_preview d15-v21
SHIM_PUSH_STATE="$WORK/pushstate-v21" PATH="$SHIM_PUSHFAIL:$PATH" \
  run_v21 "$PV_WORK" "$WORK/src-d13" "$D13_SHA"; RC=$?
{ [ $RC -eq 1 ] && grep -q 'HEARTBEAT PUSH REJECTED' "$WORK/last-run.log"; }
verdict N-D15B $? "N-D15 v2.1 exits 1 when the heartbeat push is rejected, and says plainly the attestation did not land (F-D15 fix)"
# Rollback: two syncs, then a non-destructive revert of the second.
# ORDER MATTERS: the RB-1 sync must run while the source branch HEAD is
# still RB-1 — the approval gate (correctly) refuses to publish an old
# commit once the branch has moved past it.
make_source src-rb1 "RB-1"
RB1_SHA="$SRC_OUT"
fresh_preview rb-v21
run_v21 "$PV_WORK" "$WORK/src-rb1" "$RB1_SHA" > /dev/null 2>&1
(cd "$WORK/src-rb1" && sed -i 's/RB-1/RB-2/' public/index.html \
  && git add -A && git commit --quiet -m "RB-2 content")
RB2_SHA="$(git -C "$WORK/src-rb1" rev-parse HEAD)"
run_v21 "$PV_WORK" "$WORK/src-rb1" "$RB2_SHA" > /dev/null 2>&1
SYNC2_COMMIT="$(git -C "$PV_WORK" log -1 --format=%H -- public)"
(cd "$PV_WORK" && git revert --no-edit "$SYNC2_COMMIT" > /dev/null 2>&1 && git push --quiet origin main); RC=$?
[ $RC -eq 0 ]; verdict N-D15C $? "N-D15 rollback by git revert + push succeeds (no force-push, no history rewrite)"
# src-rb1's working tree is at RB-2; compare against the RB-1 tree:
RB1_MANIFEST="$(cd "$WORK" && rm -rf rb1-tree && git clone --quiet src-rb1 rb1-tree && git -C rb1-tree checkout --quiet "$RB1_SHA" && manifest rb1-tree/public)"
{ [ "$RB1_MANIFEST" = "$(manifest "$PV_WORK/public")" ]; }
verdict N-D15D $? "N-D15 after rollback the preview tree is byte-identical to the FIRST synced source (RB-1)"
{ git -C "$PV_WORK" log --format=%s | grep -q "Sync preview from Calvin's fork ($RB2_SHA)" \
  && git -C "$PV_WORK" log --format=%s | grep -qi '^Revert "Sync preview'; }
verdict N-D15E $? "N-D15 history is non-destructive: the reverted sync commit AND its revert are both in the log"

echo "--- N-D16 (OBSERVATION): approval receipt bound to publication ---"
fresh_preview d16-v21
run_v21 "$PV_WORK" "$WORK/src-d13" "$D13_SHA" "" ""; RC=$?
[ $RC -ne 0 ]; verdict N-D16A $? "N-D16 v2.1 refuses to run with an EMPTY approval reference (a bare SHA is not an approval)"
run_v21 "$PV_WORK" "$WORK/src-d13" "$D13_SHA"; RC=$?
{ [ $RC -eq 0 ] && grep -q "\"approval_ref\": \"$TEST_REF\"" "$PV_WORK/sync-status.json"; }
verdict N-D16B $? "N-D16 the approval reference is recorded in sync-status.json for every published run"
sed -n '/approval_ref:/,/type:/p' "$V21DIR/sync-from-calvin-v2.1.yml" | grep -q 'required: true'
verdict N-D16C $? "N-D16 the v2.1 workflow declares approval_ref as a REQUIRED dispatch input"
! grep -q 'approval_ref' "$V2DIR/sync-from-calvin-v2.yml"
verdict N-D16D $? "N-D16 v2 context: its workflow has no approval reference at all (the gap F-D16 names)"

echo "--- N-CC: concurrent push / non-fast-forward ---"
fresh_preview cc-v21
git clone --quiet "$PV_REMOTE" "$WORK/cc-other" 2>/dev/null
(cd "$WORK/cc-other" && git checkout --quiet main \
  && printf 'external change by another actor\n' > OTHER.md \
  && git add -A && git commit --quiet -m "external commit" && git push --quiet origin main)
EXT_SHA="$(git -C "$PV_REMOTE" rev-parse refs/heads/main)"
run_v21 "$PV_WORK" "$WORK/src-d13" "$D13_SHA"; RC=$?
[ $RC -eq 1 ]; verdict N-CCA $? "N-CC a sync from a STALE clone is rejected non-fast-forward and exits 1 (never force-pushed)"
[ "$(git -C "$PV_REMOTE" rev-parse refs/heads/main)" = "$EXT_SHA" ]
verdict N-CCB $? "N-CC the remote HEAD is still exactly the external commit after the rejected sync"
! git -C "$PV_REMOTE" log --format=%s refs/heads/main | grep -q 'Sync preview'
verdict N-CCC $? "N-CC no sync commit reached the remote"
# Two runners, same starting point, different approved sources: the
# first wins; the second must fail rather than overwrite.
RACE_REMOTE="$WORK/race-remote.git"; git init --bare -b main --quiet "$RACE_REMOTE"
for side in a b; do
  git clone --quiet "$RACE_REMOTE" "$WORK/race-$side" 2>/dev/null
  (cd "$WORK/race-$side" && git checkout --quiet -b main \
    && make_site_tree . "LAST-GOOD" \
    && git add -A && git commit --quiet -m "last good state")
done
(cd "$WORK/race-a" && git push --quiet -u origin main)
(cd "$WORK/race-b" && git push --quiet origin main) 2>/dev/null || true
make_source src-ccx "CC-X"; CCX_SHA="$SRC_OUT"
make_source src-ccy "CC-Y"; CCY_SHA="$SRC_OUT"
run_v21 "$WORK/race-a" "$WORK/src-ccx" "$CCX_SHA"; RC_A=$?
run_v21 "$WORK/race-b" "$WORK/src-ccy" "$CCY_SHA"; RC_B=$?
[ $RC_B -ne 0 ]; verdict N-CCD $? "N-CC second concurrent runner (stale base, different approved source) FAILS instead of overwriting the winner"
RACE_TREE="$(cd "$WORK" && rm -rf race-check && git clone -b main --quiet "$RACE_REMOTE" race-check && manifest race-check/public)"
{ [ "$RC_A" -eq 0 ] && [ "$RACE_TREE" = "$(manifest "$WORK/src-ccx/public")" ]; }
verdict N-CCE $? "N-CC the remote tree is exactly the WINNER's approved source — no interleaved or partial state"

echo
echo "=================================================================="
echo "RESULTS: $PASS passed, $FAIL failed"
if [ "$FAIL" -gt 0 ]; then
  echo "Failed assertions:$FAILED_NAMES"
fi
echo "Machine-readable comparison against expected-results.json:"
if python3 "$HERE/check-expected.py" "$RESULTS" "$HERE/expected-results.json"; then
  echo "EXPECTED-RESULTS: MATCH"
else
  echo "EXPECTED-RESULTS: MISMATCH"
  FAIL=$((FAIL+1))
fi
rm -f "$V1SCRIPT"
[ "$FAIL" -eq 0 ]
