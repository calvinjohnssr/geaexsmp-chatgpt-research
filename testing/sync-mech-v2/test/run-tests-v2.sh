#!/usr/bin/env bash
# run-tests-v2.sh — local proof of the HARDENED preview sync (v2).
#
# Two suites:
#   BASELINE  — the same 13 assertions v1 passed, re-run against v2
#               (scenarios a-d). One adaptation, documented in
#               TEST-REPORT-2: scenario (c)'s "HEAD unchanged" becomes
#               "no commit touching public/" because F-D5 requires a
#               heartbeat commit (sync-status.json only) on completed
#               runs. The site tree still gains no commit.
#   REGRESSION — one fixture per audit finding F-D1..F-D7 + F-D9, each
#               run against BOTH v1 (must exhibit the defect) and v2
#               (must block / correct it), plus the F-D8 controls.
#
# The v2 script under test is ../sync-v2.sh — the exact file that ships.
# The v1 script is extracted mechanically from ../../sync-from-calvin.yml
# (the same awk extraction v1's own harness used).
#
# Fixtures are synthetic repos built by this script (same route layout as
# the real site: /, /shop/, /donate/, /app/, 404, status.json, assets/).
# Everything is local; no network, no real repos are touched.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
V2DIR="$(cd "$HERE/.." && pwd)"
V1YAML="$(cd "$HERE/../.." && pwd)/sync-from-calvin.yml"
WORK="$HERE/work"
export GIT_AUTHOR_NAME="sync-test-v2" GIT_AUTHOR_EMAIL="sync-test-v2@localhost"
export GIT_COMMITTER_NAME="sync-test-v2" GIT_COMMITTER_EMAIL="sync-test-v2@localhost"

PASS=0; FAIL=0; FAILED_NAMES=""
verdict() { # verdict <rc> <name>
  if [ "$1" -eq 0 ]; then echo "PASS: $2"; PASS=$((PASS+1));
  else echo "FAIL: $2"; FAIL=$((FAIL+1)); FAILED_NAMES="$FAILED_NAMES
  - $2"; fi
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

make_site_tree() { # make_site_tree <dir> <marker>  — full route layout under <dir>/public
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

rm -rf "$WORK"; mkdir -p "$WORK"

echo
echo "=================================================================="
echo "BASELINE — v1's 13 assertions, re-run against v2"
echo "=================================================================="

# --- baseline source: synthetic "calvin" repo (bare) with the site in public/
git init --quiet "$WORK/calvin-work"
(cd "$WORK/calvin-work" && git checkout --quiet -b main && make_site_tree . "BASE-V1" \
  && printf '# calvin fork fixture\n' > README.md \
  && git add -A && git commit --quiet -m "baseline source v1")
git clone --bare --quiet "$WORK/calvin-work" "$WORK/calvin.git"
SRC_SHA_A="$(git -C "$WORK/calvin.git" rev-parse HEAD)"

# --- baseline preview: stale snapshot, divergent history (as v1's harness)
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
run_v2 "$PV" "$WORK/calvin.git" "$SRC_SHA_A"; RC=$?
[ $RC -eq 0 ]; verdict $? "baseline(a1) run exits 0"
diff <(manifest "$WORK/calvin-work/public") <(manifest "$PV/public") > /dev/null
verdict $? "baseline(a2) public/ byte-identical to source tree (sha256 manifest)"
[ ! -e "$PV/public/stale-only.txt" ]; verdict $? "baseline(a3) stale preview-only file removed by wholesale replace"

echo "--- (b) upstream change + deletion propagate ---"
git clone --quiet "$WORK/calvin.git" "$WORK/calvin-edit"
(cd "$WORK/calvin-edit" && git checkout --quiet main \
  && sed -i 's|</body>|<!-- sync-test change b -->\n</body>|' public/index.html \
  && rm public/status.json && printf 'brand new file\n' > public/brand-new.txt \
  && git add -A && git commit --quiet -m "test: change index, delete status.json, add brand-new.txt" \
  && git push --quiet origin main)
SRC_SHA_B="$(git -C "$WORK/calvin.git" rev-parse HEAD)"
run_v2 "$PV" "$WORK/calvin.git" "$SRC_SHA_B"; RC=$?
[ $RC -eq 0 ]; verdict $? "baseline(b1) run exits 0"
diff <(manifest "$WORK/calvin-edit/public") <(manifest "$PV/public") > /dev/null
verdict $? "baseline(b2) public/ byte-identical to updated source tree"
[ ! -e "$PV/public/status.json" ]; verdict $? "baseline(b3) upstream deletion (status.json) propagated"
[ -f "$PV/public/brand-new.txt" ]; verdict $? "baseline(b4) upstream addition (brand-new.txt) propagated"
grep -q "sync-test change b" "$PV/public/index.html"; verdict $? "baseline(b5) upstream edit present in index.html"

echo "--- (c) no changes -> no site commit (F-D5 heartbeat adaptation, see report) ---"
BEFORE="$(git -C "$PV" rev-parse HEAD)"
BEFORE_MANIFEST="$(manifest "$PV/public")"
run_v2 "$PV" "$WORK/calvin.git" "$SRC_SHA_B"; RC=$?
AFTER="$(git -C "$PV" rev-parse HEAD)"
[ $RC -eq 0 ]; verdict $? "baseline(c1) run exits 0"
CHANGED_FILES="$(git -C "$PV" diff --name-only "$BEFORE" "$AFTER")"
{ [ "$BEFORE_MANIFEST" = "$(manifest "$PV/public")" ] \
  && ! printf '%s\n' "$CHANGED_FILES" | grep -q '^public/'; }
verdict $? "baseline(c2) no commit touches public/ (heartbeat may touch sync-status.json only); public/ manifest identical"

echo "--- (d) broken source tree -> guard trips, nothing committed ---"
git init --quiet "$WORK/broken-work"
(cd "$WORK/broken-work" && git checkout --quiet -b main \
  && printf 'no site here at all\n' > notes.txt \
  && git add -A && git commit --quiet -m "broken: no public/ tree")
BROKEN_SHA="$(git -C "$WORK/broken-work" rev-parse HEAD)"
BEFORE="$(git -C "$PV" rev-parse HEAD)"
BEFORE_MANIFEST="$(manifest "$PV/public")"
run_v2 "$PV" "$WORK/broken-work" "$BROKEN_SHA"; RC=$?
AFTER="$(git -C "$PV" rev-parse HEAD)"
[ $RC -ne 0 ]; verdict $? "baseline(d1) run fails loudly (non-zero exit)"
[ "$BEFORE" = "$AFTER" ]; verdict $? "baseline(d2) HEAD unchanged — nothing committed (aborted runs write no heartbeat)"
[ "$BEFORE_MANIFEST" = "$(manifest "$PV/public")" ]; verdict $? "baseline(d3) public/ untouched by the failed run"

echo
echo "=================================================================="
echo "REGRESSION — one fixture per audit finding (v1 must fail, v2 must pass)"
echo "=================================================================="

echo "--- R-D1 (HIGH): ambiguous root — root index.html + public/ tree ---"
git init --quiet "$WORK/src-d1"
(cd "$WORK/src-d1" && git checkout --quiet -b main && make_site_tree . "REAL-SITE" \
  && printf '<html><body>WRONG ROOT HOMEPAGE</body></html>\n' > index.html \
  && printf '# repo readme\n' > README.md \
  && git add -A && git commit --quiet -m "ambiguous root fixture")
D1_SHA="$(git -C "$WORK/src-d1" rev-parse HEAD)"
fresh_preview d1-v1
run_v1 "$PV_WORK" "$WORK/src-d1"; RC=$?
{ [ $RC -eq 0 ] && grep -q "WRONG ROOT HOMEPAGE" "$PV_WORK/public/index.html"; }
verdict $? "R-D1 v1 exhibits defect: exit 0 and the WRONG root homepage was published"
fresh_preview d1-v2
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v2 "$PV_WORK" "$WORK/src-d1" "$D1_SHA"; RC=$?
[ $RC -ne 0 ]; verdict $? "R-D1 v2 aborts on ambiguous root (F-D1 fix)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict $? "R-D1 v2 leaves target HEAD + public/ untouched"

echo "--- R-D2 (HIGH): incomplete tree — homepage only ---"
git init --quiet "$WORK/src-d2"
(cd "$WORK/src-d2" && git checkout --quiet -b main && mkdir -p public \
  && printf '<html><body>ONLY HOMEPAGE</body></html>\n' > public/index.html \
  && git add -A && git commit --quiet -m "incomplete tree fixture")
D2_SHA="$(git -C "$WORK/src-d2" rev-parse HEAD)"
fresh_preview d2-v1
run_v1 "$PV_WORK" "$WORK/src-d2"; RC=$?
{ [ $RC -eq 0 ] && [ ! -e "$PV_WORK/public/shop/index.html" ]; }
verdict $? "R-D2 v1 exhibits defect: exit 0 and /shop/ was DELETED from the preview"
fresh_preview d2-v2
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v2 "$PV_WORK" "$WORK/src-d2" "$D2_SHA"; RC=$?
[ $RC -ne 0 ]; verdict $? "R-D2 v2 aborts on missing mandatory routes (F-D2 fix)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict $? "R-D2 v2 leaves target HEAD + public/ untouched (last good preserved)"

echo "--- R-D3 (HIGH): export-ignore silently omits a tracked file ---"
git init --quiet "$WORK/src-d3"
(cd "$WORK/src-d3" && git checkout --quiet -b main && make_site_tree . "D3" \
  && printf 'this file is required\n' > public/required.txt \
  && printf 'required.txt export-ignore\n' > .gitattributes \
  && git add -A && git commit --quiet -m "export-ignore fixture")
D3_SHA="$(git -C "$WORK/src-d3" rev-parse HEAD)"
fresh_preview d3-v1
run_v1 "$PV_WORK" "$WORK/src-d3"; RC=$?
{ [ $RC -eq 0 ] && [ ! -e "$PV_WORK/public/required.txt" ]; }
verdict $? "R-D3 v1 exhibits defect: exit 0 but required.txt silently omitted by git archive"
fresh_preview d3-v2
run_v2 "$PV_WORK" "$WORK/src-d3" "$D3_SHA"; RC=$?
{ [ $RC -eq 0 ] && [ -f "$PV_WORK/public/required.txt" ] \
  && grep -q "this file is required" "$PV_WORK/public/required.txt"; }
verdict $? "R-D3 v2 publishes required.txt (blob extraction + manifest verification, F-D3 fix)"

echo "--- R-D4 (HIGH): symlink homepage (+ gitlink entry) ---"
git init --quiet "$WORK/src-d4"
(cd "$WORK/src-d4" && git checkout --quiet -b main && make_site_tree . "D4" \
  && printf '<html><body>REAL TARGET</body></html>\n' > public/real.html \
  && rm public/index.html && ln -s real.html public/index.html \
  && git add -A \
  && git update-index --add --cacheinfo 160000,1111111111111111111111111111111111111111,public/fake-module \
  && git commit --quiet -m "symlink homepage + gitlink fixture")
D4_SHA="$(git -C "$WORK/src-d4" rev-parse HEAD)"
fresh_preview d4-v1
run_v1 "$PV_WORK" "$WORK/src-d4"
[ -L "$PV_WORK/public/index.html" ]
verdict $? "R-D4 v1 exhibits defect: the published public/index.html is a SYMLINK"
fresh_preview d4-v2
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v2 "$PV_WORK" "$WORK/src-d4" "$D4_SHA"; RC=$?
[ $RC -ne 0 ]; verdict $? "R-D4 v2 aborts on symlink/gitlink modes (F-D4 fix)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict $? "R-D4 v2 leaves target HEAD + public/ untouched"

echo "--- R-D5 (HIGH): freshness heartbeat + alarm ---"
fresh_preview d5-v1
run_v1 "$PV_WORK" "$WORK/calvin.git"
[ ! -e "$PV_WORK/sync-status.json" ]
verdict $? "R-D5 v1 exhibits gap: a completed v1 run leaves NO status/heartbeat record at all"
fresh_preview d5-v2
run_v2 "$PV_WORK" "$WORK/calvin.git" "$SRC_SHA_B"; RC=$?
{ [ $RC -eq 0 ] && [ -f "$PV_WORK/sync-status.json" ] \
  && grep -q "\"source_sha\": \"$SRC_SHA_B\"" "$PV_WORK/sync-status.json" \
  && grep -q '"pushed_commit":' "$PV_WORK/sync-status.json" \
  && grep -q '"run_utc":' "$PV_WORK/sync-status.json"; }
verdict $? "R-D5 v2 writes a committed heartbeat (source SHA + pushed commit + UTC time)"
bash "$V2DIR/check-freshness.sh" "$PV_WORK/sync-status.json" > /dev/null 2>&1
verdict $? "R-D5 checker passes on a fresh heartbeat (exit 0)"
STALE="$(mktemp)"
sed -E "s/\"run_utc\": \"[^\"]+\"/\"run_utc\": \"$(date -u -d '7 hours ago' +%Y-%m-%dT%H:%M:%SZ)\"/" \
  "$PV_WORK/sync-status.json" > "$STALE"
bash "$V2DIR/check-freshness.sh" "$STALE" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict $? "R-D5 checker ALARMS on a >6h-old heartbeat (exit 1)"
bash "$V2DIR/check-freshness.sh" "$WORK/does-not-exist.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict $? "R-D5 checker ALARMS when the status file is missing (exit 1)"

echo "--- R-D6 (HIGH): unapproved commit must not publish ---"
git init --quiet "$WORK/src-d6"
(cd "$WORK/src-d6" && git checkout --quiet -b main && make_site_tree . "UNAPPROVED" \
  && git add -A && git commit --quiet -m "unapproved commit fixture")
D6_SHA="$(git -C "$WORK/src-d6" rev-parse HEAD)"
WRONG_SHA="0000000000000000000000000000000000000000"
fresh_preview d6-v1
(cd "$PV_WORK" && SOURCE_URL="$WORK/src-d6" SOURCE_BRANCH=main APPROVED_SHA="$WRONG_SHA" bash "$V1SCRIPT") > "$WORK/last-run.log" 2>&1; RC=$?
{ [ $RC -eq 0 ] && grep -q "UNAPPROVED" "$PV_WORK/public/index.html"; }
verdict $? "R-D6 v1 exhibits defect: it published a commit nobody approved (no gate exists)"
fresh_preview d6-v2
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v2 "$PV_WORK" "$WORK/src-d6" "$WRONG_SHA"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict $? "R-D6 v2 aborts when HEAD != APPROVED_SHA, target untouched (F-D6 fix)"
run_v2 "$PV_WORK" "$WORK/src-d6" ""; RC=$?
[ $RC -ne 0 ]; verdict $? "R-D6 v2 aborts when APPROVED_SHA is empty"

echo "--- R-D7 (MEDIUM): push success != deployment ---"
git init --quiet "$WORK/src-d7"
(cd "$WORK/src-d7" && git checkout --quiet -b main && make_site_tree . "D7-NEW" \
  && git add -A && git commit --quiet -m "deploy attestation fixture")
D7_SHA="$(git -C "$WORK/src-d7" rev-parse HEAD)"
fresh_preview d7-v1
run_v1 "$PV_WORK" "$WORK/src-d7"
[ ! -e "$PV_WORK/sync-status.json" ]
verdict $? "R-D7 v1 exhibits gap: no pushed-vs-deployed attestation exists after a v1 run"
fresh_preview d7-v2
mkdir -p "$WORK/stale-serve" && cp -r "$PV_WORK/public/." "$WORK/stale-serve/"
python3 -m http.server 18099 --directory "$WORK/stale-serve" > /dev/null 2>&1 &
MOCK_PID=$!
sleep 1
DEPLOY_POLL_ATTEMPTS=2 DEPLOY_POLL_INTERVAL=1 \
  run_v2 "$PV_WORK" "$WORK/src-d7" "$D7_SHA" "http://127.0.0.1:18099"; RC=$?
{ [ $RC -eq 0 ] \
  && grep -q '"deploy_status": "DEPLOY-UNVERIFIED"' "$PV_WORK/sync-status.json" \
  && grep -q '"deployed_source_sha": null' "$PV_WORK/sync-status.json" \
  && grep -q "\"pushed_commit\": \"$(git -C "$PV_WORK" log --format=%H -1 -- public)\"" "$PV_WORK/sync-status.json"; }
verdict $? "R-D7 v2 records DEPLOY-UNVERIFIED (pushed != served) instead of claiming deployment"
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
python3 -m http.server 18099 --directory "$PV_WORK/public" > /dev/null 2>&1 &
MOCK_PID=$!
sleep 1
DEPLOY_POLL_ATTEMPTS=3 DEPLOY_POLL_INTERVAL=1 \
  run_v2 "$PV_WORK" "$WORK/src-d7" "$D7_SHA" "http://127.0.0.1:18099"; RC=$?
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
{ [ $RC -eq 0 ] \
  && grep -q '"deploy_status": "VERIFIED"' "$PV_WORK/sync-status.json" \
  && grep -q "\"deployed_source_sha\": \"$D7_SHA\"" "$PV_WORK/sync-status.json"; }
verdict $? "R-D7 v2 records VERIFIED + deployed_source_sha once served bytes match the pushed tree"

echo "--- R-D9 (MEDIUM): mutable action references ---"
grep -Eq 'uses:\s*actions/checkout@v[0-9]' "$V1YAML"
verdict $? "R-D9 v1 exhibits gap: actions/checkout referenced by mutable tag (@v4)"
{ grep -E '^\s*uses:' "$V2DIR/sync-from-calvin-v2.yml" | grep -Evq '@[0-9a-f]{40}\b'; }
[ $? -ne 0 ]; verdict $? "R-D9 v2 pins every action to a full 40-char commit SHA (F-D9 fix)"

echo "--- C-D8 (control): failed fetch stays safe on both versions ---"
fresh_preview d8-v2
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v2 "$PV_WORK" "$WORK/no-such-repo.git" "$D7_SHA"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict $? "C-D8 v2 failed fetch aborts, target untouched (control holds)"
fresh_preview d8-v1
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
run_v1 "$PV_WORK" "$WORK/no-such-repo.git"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ]; }
verdict $? "C-D8 v1 failed fetch aborts, target untouched (control, as the audit found)"

echo
echo "=== SUMMARY: $PASS passed, $FAIL failed ==="
if [ $FAIL -gt 0 ]; then printf 'Failed assertions:%s\n' "$FAILED_NAMES"; fi
rm -f "$V1SCRIPT"
[ $FAIL -eq 0 ]
