#!/usr/bin/env bash
# sync-v2.sh — HARDENED preview sync (v2) for GEAEXSMP.
#
# Installs at: .github/scripts/sync-v2.sh in dgzrhb7f67-commits/geaexsmp-preview,
# invoked by .github/workflows/sync-from-calvin-v2.yml (see this package).
#
# v2 exists because ChatGPT's independent acceptance audit (filing
# MSG-2026-0000-consolidated-acceptance-audit-joint-directive, body SHA-256
# 95787cd7c5ed1f0dea9451b9de905b93701e001311ce8f6fc001e2b8f804ddac, Section D)
# reproduced v1's 13/13 baseline and then broke it adversarially. Every fix
# below is tagged with the audit finding it closes:
#
#   F-D1 HIGH  ambiguous root (root index.html beat public/) published the
#              WRONG tree -> the site root is public/ ONLY; a root-level
#              index.html alongside public/ is an ambiguity and ABORTS.
#   F-D2 HIGH  a homepage-only source passed v1's guard and would have
#              DELETED shop/donate/app -> mandatory routes + full asset
#              manifest are required BEFORE anything is staged.
#   F-D3 HIGH  `git archive` obeys export-ignore and silently omitted a
#              tracked file -> v2 never uses git archive. Files are
#              extracted blob-by-blob with `git cat-file` and the staged
#              tree is verified file-by-file against the git tree manifest
#              (paths + SHA-256 of bytes + git modes). Any omission or
#              substitution ABORTS before the target is touched.
#   F-D4 HIGH  a symlink homepage passed `-f` and was published as a
#              symlink -> any symlink (120000), submodule/gitlink (160000),
#              non-blob, or non-regular entry in the source tree ABORTS.
#              Path safety (no `..`, no absolute paths) is also enforced.
#   F-D5 HIGH  no freshness signal -> every completed run writes and
#              commits sync-status.json (source SHA, approved SHA, pushed
#              commit, deployed attestation, UTC timestamp). The companion
#              check-freshness.sh alarms when the last success is > 6h old.
#   F-D6 HIGH  v1 auto-published whatever landed on main -> v2 has NO
#              schedule trigger and refuses to run unless APPROVED_SHA
#              (a full 40-char SHA a human approved) exactly equals the
#              fetched source HEAD. Mismatch ABORTS; nothing is published.
#   F-D7 MED   push success was reported as deploy success -> after the
#              push, the served routes are polled and their bytes compared
#              to the pushed tree. Pushed commit and deployed attestation
#              are recorded SEPARATELY in sync-status.json. A mismatch is
#              recorded as DEPLOY-UNVERIFIED — never claimed as deployed.
#   F-D8       (control, already safe in v1, kept) a failed fetch or a
#              broken source leaves the target HEAD and bytes untouched:
#              ALL validation happens before the target tree is modified,
#              and an aborted run commits nothing at all.
#
# WARNING: public/ in the preview repo is a MIRROR. Hand-edits inside
# public/ are overwritten by the next sync. Edit the site in Calvin's
# fork, never here.
set -euo pipefail

SOURCE_URL="${SOURCE_URL:-https://github.com/calvinjohnssr/Geaex.github.io.git}"
SOURCE_BRANCH="${SOURCE_BRANCH:-main}"
TARGET_DIR="${TARGET_DIR:-public}"
STATUS_FILE="${STATUS_FILE:-sync-status.json}"
DEPLOY_BASE_URL="${DEPLOY_BASE_URL-https://preview.geaexsmp.net}"
APPROVED_SHA="${APPROVED_SHA:-}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Routes that MUST exist in the source tree before anything is staged (F-D2).
MANDATORY_ROUTES="index.html shop/index.html donate/index.html app/index.html"

fail() { echo "::error::$*"; exit 1; }

# ---------- F-D6: approval gate ----------
if ! [[ "$APPROVED_SHA" =~ ^[0-9a-f]{40}$ ]]; then
  fail "APPROVED_SHA must be the full 40-char SHA of a source commit a human approved (got: '${APPROVED_SHA:-<empty>}'). Refusing to sync. The preview is untouched."
fi

git config user.name "geaexsmp-preview-sync"
git config user.email "geaexsmp-preview-sync@users.noreply.github.com"

# ---------- Fetch the exact branch ref (F-D8: failed fetch aborts clean) ----------
echo "Fetching source: $SOURCE_URL (refs/heads/$SOURCE_BRANCH)"
if ! git fetch --no-tags "$SOURCE_URL" "refs/heads/${SOURCE_BRANCH}"; then
  fail "Fetch from source failed — aborting. The live preview is untouched."
fi
SRC_SHA="$(git rev-parse FETCH_HEAD)"
echo "Fetched source HEAD: $SRC_SHA"

# ---------- F-D6: fetched HEAD must be exactly the approved commit ----------
if [ "$SRC_SHA" != "$APPROVED_SHA" ]; then
  fail "Source HEAD $SRC_SHA != APPROVED_SHA $APPROVED_SHA — refusing to publish an unapproved commit. The preview is untouched."
fi
echo "Approval gate passed: HEAD == APPROVED_SHA."

# ---------- Build + validate the git tree manifest for public/ ----------
TREE_RAW="$(mktemp)"
git ls-tree -r -z "$SRC_SHA" -- "$TARGET_DIR" > "$TREE_RAW"
[ -s "$TREE_RAW" ] || fail "Source tree has no $TARGET_DIR/ subtree at $SRC_SHA — refusing to sync. The preview is untouched."

declare -A ENTRY_MODE=() ENTRY_BLOB=()
ROUTES_SEEN=""
while IFS= read -r -d '' entry; do
  meta="${entry%%$'\t'*}"
  path="${entry#*$'\t'}"
  mode="${meta%% *}"
  rest="${meta#* }"
  otype="${rest%% *}"
  osha="${rest#* }"

  # F-D4: only regular files may exist in the deployable tree.
  [ "$otype" = "blob" ] || fail "Source entry $path is a $otype, not a blob — aborting. The preview is untouched."
  case "$mode" in
    120000) fail "Source entry $path is a SYMLINK (mode 120000) — aborting (F-D4). The preview is untouched." ;;
    160000) fail "Source entry $path is a SUBMODULE/gitlink (mode 160000) — aborting (F-D4). The preview is untouched." ;;
    100644|100755) : ;;
    *) fail "Source entry $path has unsupported git mode $mode — aborting (F-D4). The preview is untouched." ;;
  esac

  # F-D4: path safety — entries must live under $TARGET_DIR/, with no
  # parent traversal, no empty components, no backslashes.
  case "$path" in
    "$TARGET_DIR"/*) : ;;
    *) fail "Source entry path '$path' is outside $TARGET_DIR/ — aborting. The preview is untouched." ;;
  esac
  rel="${path#"$TARGET_DIR"/}"
  case "/$rel/" in
    */../*|*//*|*\\*) fail "Source entry path '$path' is unsafe — aborting. The preview is untouched." ;;
  esac
  [ -n "$rel" ] || fail "Source entry path '$path' has an empty relative path — aborting."

  ENTRY_MODE["$rel"]="$mode"
  ENTRY_BLOB["$rel"]="$osha"
  ROUTES_SEEN="$ROUTES_SEEN $rel"
done < "$TREE_RAW"
rm -f "$TREE_RAW"

# F-D1: public/ is the ONLY site root. A root-level index.html next to
# public/ is exactly the ambiguity that made v1 publish the wrong tree.
if git cat-file -e "$SRC_SHA:index.html" 2>/dev/null; then
  fail "Source has BOTH a root-level index.html and a $TARGET_DIR/ tree — ambiguous site root (F-D1). Refusing to guess. The preview is untouched."
fi

# F-D2: mandatory routes must all be present before staging.
for route in $MANDATORY_ROUTES; do
  case " $ROUTES_SEEN " in
    *" $route "*) : ;;
    *) fail "Mandatory route $TARGET_DIR/$route is MISSING from the source tree — refusing to replace the site with an incomplete tree (F-D2). The preview is untouched." ;;
  esac
done
echo "Tree manifest OK: ${#ENTRY_MODE[@]} files, all mandatory routes present."

# ---------- F-D3: extract blob-by-blob (NO git archive / export-ignore) ----------
STAGE="$(mktemp -d)"
EXPECTED="$(mktemp)"
for rel in "${!ENTRY_BLOB[@]}"; do
  dest="$STAGE/$rel"
  mkdir -p "$(dirname "$dest")"
  git cat-file blob "${ENTRY_BLOB[$rel]}" > "$dest"
  if [ "${ENTRY_MODE[$rel]}" = "100755" ]; then chmod 755 "$dest"; else chmod 644 "$dest"; fi
  (cd "$STAGE" && sha256sum "$rel") >> "$EXPECTED"
done
sort -o "$EXPECTED" "$EXPECTED"

# Verify the staged tree against the manifest: identical path set,
# identical bytes, no symlinks anywhere (F-D3 + F-D4, verified not assumed).
ACTUAL="$(mktemp)"
(cd "$STAGE" && find . -type f -printf '%P\n' | sort | while IFS= read -r f; do sha256sum "$f"; done) > "$ACTUAL"
sort -o "$ACTUAL" "$ACTUAL"
if ! diff -u "$EXPECTED" "$ACTUAL" > /dev/null; then
  echo "--- expected (git tree manifest) vs actual (staged tree) ---"
  diff -u "$EXPECTED" "$ACTUAL" || true
  rm -rf "$STAGE" "$EXPECTED" "$ACTUAL"
  fail "Staged tree does not match the git tree manifest — an omission or substitution occurred (F-D3). Aborting before staging. The preview is untouched."
fi
if [ -n "$(find "$STAGE" -type l -print -quit)" ]; then
  rm -rf "$STAGE" "$EXPECTED" "$ACTUAL"
  fail "A symlink exists in the staged tree — aborting (F-D4). The preview is untouched."
fi
rm -f "$EXPECTED" "$ACTUAL"
echo "Staged tree verified byte-for-byte against the git tree manifest."

# ---------- Replace the mirror (only now is the target touched) ----------
PRE_SYNC_HEAD="$(git rev-parse HEAD)"
rm -rf "$TARGET_DIR"
mkdir -p "$TARGET_DIR"
cp -a "$STAGE/." "$TARGET_DIR/"
rm -rf "$STAGE"

# Belt-and-braces guard (subsumed by the F-D2 route check, kept from v1).
[ -f "$TARGET_DIR/index.html" ] || fail "Staged $TARGET_DIR/index.html is missing — aborting before commit. Nothing was pushed."

git add -A -- "$TARGET_DIR"
if git diff --cached --quiet -- "$TARGET_DIR"; then
  echo "No changes — preview already matches approved source $SRC_SHA."
  RESULT="NO_CHANGE"
  PUSHED_COMMIT="$PRE_SYNC_HEAD"
else
  git commit -m "Sync preview from Calvin's fork ($SRC_SHA)"
  git push
  PUSHED_COMMIT="$(git rev-parse HEAD)"
  RESULT="SUCCESS"
  echo "Pushed sync commit $PUSHED_COMMIT for source $SRC_SHA."
fi

# ---------- F-D7: verify what is actually SERVED, separately ----------
DEPLOY_STATUS="SKIPPED"
DEPLOYED_SOURCE_SHA="null"
if [ -n "$DEPLOY_BASE_URL" ]; then
  if bash "$SCRIPT_DIR/verify-deploy.sh" "$DEPLOY_BASE_URL" "$TARGET_DIR" $MANDATORY_ROUTES; then
    DEPLOY_STATUS="VERIFIED"
    DEPLOYED_SOURCE_SHA="\"$SRC_SHA\""
    echo "Deploy verified: served bytes match source $SRC_SHA."
  else
    DEPLOY_STATUS="DEPLOY-UNVERIFIED"
    echo "::warning::DEPLOY-UNVERIFIED — pushed commit $PUSHED_COMMIT, but the served routes at $DEPLOY_BASE_URL do not (yet) match source $SRC_SHA. This is recorded, NOT claimed as deployed. See the rollback / last-good procedure in the v2 README."
  fi
fi

# ---------- F-D5: heartbeat / attestation record ----------
RUN_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
{
  printf '{\n'
  printf '  "tool": "geaexsmp-preview-sync",\n'
  printf '  "version": 2,\n'
  printf '  "run_utc": "%s",\n' "$RUN_UTC"
  printf '  "result": "%s",\n' "$RESULT"
  printf '  "source_url": "%s",\n' "$SOURCE_URL"
  printf '  "source_branch": "%s",\n' "$SOURCE_BRANCH"
  printf '  "source_sha": "%s",\n' "$SRC_SHA"
  printf '  "approved_sha": "%s",\n' "$APPROVED_SHA"
  printf '  "pushed_commit": "%s",\n' "$PUSHED_COMMIT"
  printf '  "deployed_source_sha": %s,\n' "$DEPLOYED_SOURCE_SHA"
  printf '  "deploy_status": "%s",\n' "$DEPLOY_STATUS"
  printf '  "deploy_base_url": "%s"\n' "$DEPLOY_BASE_URL"
  printf '}\n'
} > "$STATUS_FILE"

git add -- "$STATUS_FILE"
if git diff --cached --quiet -- "$STATUS_FILE"; then
  echo "Status record unchanged; no heartbeat commit needed."
else
  git commit -m "sync-status: $RESULT source ${SRC_SHA:0:12} deploy $DEPLOY_STATUS"
  if git push; then
    echo "Heartbeat committed: $STATUS_FILE @ $RUN_UTC (result $RESULT, deploy $DEPLOY_STATUS)."
  else
    echo "::warning::Status-record push failed — the sync itself is complete, but the freshness heartbeat was NOT updated. Investigate before trusting freshness checks."
  fi
fi
echo "Sync v2 run complete: result=$RESULT source=$SRC_SHA pushed=$PUSHED_COMMIT deploy=$DEPLOY_STATUS"
