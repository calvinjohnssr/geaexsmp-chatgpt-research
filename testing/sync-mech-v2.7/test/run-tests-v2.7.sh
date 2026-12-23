#!/usr/bin/env bash
# run-tests-v2.7.sh — local proof of the HARDENED preview sync (v2.7).
#
# Suites (assertion counts in parentheses; total 237):
#   BASELINE (B-*, 13) — the same 13 assertions v1 passed, re-run
#                      against v2.7. (Scenario (c)'s heartbeat
#                      adaptation is documented in TEST-REPORT-8.)
#   MAP-39 (M-*, 26)   — the 26 regression/control assertions of the
#                      v2 suite, re-run against v2.7.
#                      With BASELINE: the 39 mapping.
#   NEW (N-*, 47)      — the 47 assertions of the v2.1 suite
#                      (F-D10..F-D16 regressions, concurrent-push,
#                      rollback), re-run against v2.7 with the same
#                      IDs and semantics. Together B+M+N are the 86
#                      v2.1 assertion mappings, preserved.
#   CHATGPT-17 (C-*, 25) — the 17 exact helper scenarios from
#                      ChatGPT's independent verification of v2.1,
#                      as fixtures (17 fix assertions + 8 defect
#                      proofs against v2.1). v2.6 NOTE (CG-V25-01,
#                      carried unchanged in v2.7):
#                      the group's HTTP fixtures run on an
#                      OS-assigned ephemeral port behind readiness
#                      + identity probes — the v2.5 harness's fixed
#                      port 18095 + fixed `sleep 1` + unverified
#                      server made C-01A's outcome depend on the
#                      host's process-start latency and on port
#                      occupancy. No assertion ID, semantics, or
#                      expected outcome changed; the repair is in
#                      fixture SETUP only. See TEST-REPORT-8.
#   V22 (X-*, 9)       — package regressions for the v2.2 changes,
#                      preserved (F-D10a, F-D13a, F-D16 binding,
#                      monitoring containment).
#   V23 (R-*, 25)      — the 25 regressions for ChatGPT's 11 v2.2
#                      false-successes (MSG-2026-0024): F-D20..F-D23,
#                      each fix paired with a defect proof against
#                      v2.2 itself.
#   V24 (G-*, 33)      — the regressions for the CG-V23 register
#                      (MSG-2026-0030 §5; publisher evaluation in
#                      round4/CG-V23-PUBLISHER-EVALUATION.md):
#                      F-D24 duplicate JSON keys (G-03/G-04),
#                      F-D25 byte-exact approval receipt (G-06),
#                      F-D26 path-to-URL bijection (G-08),
#                      F-D27 trusted-config validation (G-01/G-02),
#                      F-D28 verdict raw bytes (G-05),
#                      F-D29 polling validation (G-09),
#                      F-D30 interruption boundaries (G-10 K-series),
#                      CG-V23-07 containment control (G-07).
#                      Every fix is paired with a defect proof
#                      against v2.3 itself (or, where v2.3 already
#                      held, an honestly labeled carried-behavior
#                      control).
#   V25 (H-*, 38)      — the regressions for ChatGPT's v2.4
#                      findings F-D31..F-D35 (MSG-2026-0042;
#                      publisher evaluation in
#                      round4/CG-V24-PUBLISHER-EVALUATION.md):
#                      F-D31 manifest raw-byte gate (H-01/H-02,
#                      controls H-03/H-04), F-D32 per-segment
#                      canonical paths (H-05, carried-form
#                      controls H-05B/H-05C), F-D33 exact count
#                      comparison (H-06, control H-07), F-D34
#                      bounded tunables + empty-vs-unset semantics
#                      (H-08..H-12), F-D35 shared host-URL grammar
#                      (H-13..H-19, controls H-20/H-21). Every fix
#                      is paired with a defect proof against
#                      v2.4 itself.
#   V26 (I-*, 11)      — the regressions for ChatGPT's v2.5
#                      findings F-D36 + F-D37 (its independent
#                      reproduction of v2.5, 215/216): F-D36 empty
#                      query delimiter (I-01/I-02, defect proofs
#                      I-01A/I-02A against v2.5), F-D37 port zero
#                      (I-03/I-04, defect proofs I-03A/I-04A
#                      against v2.5), positive controls I-05
#                      (port 65535) and I-06 (port 1), and the
#                      carried control I-07 (non-empty query was
#                      already rejected by v2.5 — no defect proof,
#                      labeled carried). CG-V25-01 itself is a
#                      harness repair (see the C-* note above),
#                      not an assertion.
#
#   V27 (J-*, 10)      — the regressions for F-D38, the
#                      normalize_host path-case finding (ChatGPT's
#                      MSG-2026-0056 section 8 lead; publisher
#                      investigation in round4/NORMALIZE-HOST-CASE-
#                      INVESTIGATION.md; ChatGPT disposition
#                      MSG-2026-0066): the path-case collapse forms
#                      (J-01/J-02, defect proofs J-01A/J-02A
#                      against v2.6), the composed case+slash form
#                      (J-07, defect proof J-07A against v2.6), the
#                      exact-case positive control (J-03), the
#                      both-variants fail-closed pair (J-04 record
#                      side, J-05 config side), and the authority-
#                      folding control (J-06: uppercase host, exact
#                      path, still passes). See TEST-REPORT-9.
#
# B+M+N+C+X+R+G+H+I are the 227 v2.6 assertion mappings, preserved
# with identical IDs and semantics; J adds 10. Every assertion has a
# stable ID; results are written to results-v2.7.tsv and compared
# against expected-results.json by check-expected.py — the run
# fails if any assertion is missing or disagrees.
#
# GROUPED EXECUTION (for environments with short execution
# windows): pass group letters to run only those suites, e.g.
#   bash run-tests-v2.7.sh R G
# Groups: B M N C X R G H I J. Fixture SETUP (the shared source repos)
# always runs. Dependencies: M and N use the SETUP source repos
# (created by SETUP, not by B); X uses SETUP's src-d13. Any subset
# therefore runs standalone, in canonical order. A partial run
# compares only its groups' expectations (check-expected.py is
# given the same group list). See REPRODUCTION-INSTRUCTIONS.md
# for per-group expected counts and the chunked protocol.
#
# The scripts under test are the exact shipped files:
# ../sync-v2.7.sh, ../verify-deploy-v2.7.sh,
# ../check-freshness-v2.7.sh; defect proofs additionally exercise
# ../../v2.6/ (the J-* proofs), ../../v2.5/ (the I-* proofs),
# ../../v2.4/ (the H-* proofs),
# ../../v2.3/ (the G-* proofs),
# ../../v2.2/ (the R-* proofs), ../../v2.1/ (ChatGPT scenarios),
# ../../v2/ and v1 (extracted from ../../sync-from-calvin.yml),
# exactly as the earlier harnesses did.
# Fixtures are synthetic; everything is local.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
V27DIR="$(cd "$HERE/.." && pwd)"
V26DIR="$(cd "$HERE/../../v2.6" && pwd)"
V25DIR="$(cd "$HERE/../../v2.5" && pwd)"
V24DIR="$(cd "$HERE/../../v2.4" && pwd)"
V23DIR="$(cd "$HERE/../../v2.3" && pwd)"
V22DIR="$(cd "$HERE/../../v2.2" && pwd)"
V21DIR="$(cd "$HERE/../../v2.1" && pwd)"
V2DIR="$(cd "$HERE/../../v2" && pwd)"
V1YAML="$(cd "$HERE/../.." && pwd)/sync-from-calvin.yml"
WORK="$HERE/work"
RESULTS="$HERE/results-v2.7.tsv"
TEST_REF="MSG-2026-0000-TEST"
export GIT_AUTHOR_NAME="sync-test-v22" GIT_AUTHOR_EMAIL="sync-test-v22@localhost"
export GIT_COMMITTER_NAME="sync-test-v22" GIT_COMMITTER_EMAIL="sync-test-v22@localhost"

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

# ---------- fixture readiness + identity (CG-V25-01) ----------
# http_ready <base_url> <rel_path> <expect>: <expect> is either an
# HTTP status ("404") or the sha256 hex digest the served body
# must hash to. Polls up to ~30 s. A fixture that cannot be PROVEN
# to be the intended server fails the whole run loudly: verdicts
# are never taken from an unverified fixture. (In v2.5 and earlier
# a bare `sleep 1` stood here in spirit — the C-group instance of
# that pattern is CG-V25-01; see TEST-REPORT-8.)
http_ready() {
  local base="$1" rel="$2" expect="$3" i code got
  for i in $(seq 1 150); do
    code="$(curl -s --max-time 2 -o "$WORK/.http-ready-body" -w '%{http_code}' "$base/$rel" 2>/dev/null || true)"
    if [ "$expect" = "404" ]; then
      [ "$code" = "404" ] && return 0
    elif [ "$code" = "200" ]; then
      got="$(sha256sum "$WORK/.http-ready-body" 2>/dev/null | cut -d' ' -f1)"
      [ "$got" = "$expect" ] && return 0
    fi
    sleep 0.2
  done
  echo "SETUP FAILURE (CG-V25-01 guard): fixture server at $base did not provably serve $rel as expected within 30s — no verdicts taken from an unverified fixture" >&2
  exit 1
}

# ---------- grouped execution ----------
# Usage: run-tests-v2.7.sh [B] [M] [N] [C] [X] [R] [G] [H] [I] [J]  (default: all)
GROUPS_CSV="B,M,N,C,X,R,G,H,I,J"
if [ "$#" -gt 0 ]; then
  GROUPS_CSV=""
  for g in "$@"; do
    case "$g" in
      B|M|N|C|X|R|G|H|I|J) GROUPS_CSV="${GROUPS_CSV:+$GROUPS_CSV,}$g" ;;
      *) echo "run-tests: unknown group '$g' (want any of B M N C X R G H I J)" >&2; exit 2 ;;
    esac
  done
fi
want() { case ",$GROUPS_CSV," in *",$1,"*) return 0 ;; *) return 1 ;; esac; }
echo "[setup] groups selected: $GROUPS_CSV"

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

# v2.7's sync verifies APPROVAL_REF against an approvals registry
# (F-D16 binding). The harness plays the approver: before each run it
# records an entry for the run's ref + approved SHA, exactly as a repo
# writer would create it from the ledger record. The X-D16 fixtures
# override the entry (or skip it) to prove the failure modes.
APPROVALS_DIR_TEST="$WORK/approvals"
write_approval_entry() { # write_approval_entry <ref> <sha> <status> <approver>
  mkdir -p "$APPROVALS_DIR_TEST"
  {
    printf 'record: %s\n' "$1"
    printf 'approved_sha: %s\n' "$2"
    printf 'approver: %s\n' "$4"
    printf 'status: %s\n' "$3"
  } > "$APPROVALS_DIR_TEST/$1.approval"
}
run_v26() { # run_v26 <preview_dir> <source_url> <approved_sha> [deploy_base_url] [approval_ref] [deploy_base_urls]
  local ref="${5-$TEST_REF}"
  if [ -n "$ref" ] && [ "${V26_SKIP_APPROVAL_ENTRY:-0}" != "1" ]; then
    write_approval_entry "$ref" "${V26_ENTRY_SHA:-$3}" "${V26_ENTRY_STATUS:-ACTIVE}" "${V26_ENTRY_APPROVER:-sync-test-approver}"
  fi
  (cd "$1" && SOURCE_URL="$2" SOURCE_BRANCH=main APPROVED_SHA="$3" APPROVAL_REF="$ref" \
     APPROVALS_DIR="$APPROVALS_DIR_TEST" \
     DEPLOY_BASE_URL="${4-}" DEPLOY_BASE_URLS="${6-}" \
     DEPLOY_POLL_ATTEMPTS="${DEPLOY_POLL_ATTEMPTS:-2}" DEPLOY_POLL_INTERVAL="${DEPLOY_POLL_INTERVAL:-1}" \
     bash "$V27DIR/sync-v2.7.sh") > "$WORK/last-run.log" 2>&1
  return $?
}

# Record builders: a fully self-consistent status record — /9
# (v2.7) for the current checker; older versions (/8 v2.6, /7
# v2.5, /6 v2.4, /5 v2.3, /4 v2.2, /3 v2.1) for defect proofs,
# fresh timestamps throughout. Mutations break exactly one
# property at a time. (Defined here, outside every suite block,
# because groups C, R, G, H, I and J all consume it and any
# subset may run alone.)
mk_record() { # mk_record <version:3|4|5|6|7|8|9> <out> [python-mutation]
  python3 - "$1" "$2" "${3:-}" <<'PYEOF'
import json, sys
from datetime import datetime, timezone
ver, out, mut = int(sys.argv[1]), sys.argv[2], sys.argv[3]
now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
SHA = "a" * 40
d = {
    "tool": "geaexsmp-preview-sync",
    "version": ver,
    "schema": f"geaexsmp-sync-status/{ver}",
    "run_utc": now,
    "last_attempt_utc": now,
    "last_successful_push_utc": now,
    "last_verified_deploy_utc": now,
    "result": "SUCCESS",
    "source_url": "https://github.com/calvinjohnssr/Geaex.github.io.git",
    "source_branch": "main",
    "source_sha": SHA,
    "approved_sha": SHA,
    "approval_ref": "MSG-2026-0000-TEST",
    "pushed_commit": SHA,
    "deployed_source_sha": SHA,
    "deploy_status": "VERIFIED",
    "deploy_scope": "FULL_TREE",
    "deploy_files_checked": 15,
    "deploy_mismatches": [],
    "tree_verification": "PASS",
    "deploy_base_url": "https://preview.geaexsmp.net",
}
if ver >= 4:
    d["approval_verified"] = True
    d["deploy_expected_files"] = 15
    d["deploy_hosts"] = [{
        "base_url": "https://preview.geaexsmp.net",
        "deploy_status": "VERIFIED",
        "files_checked": 15,
        "mismatches": [],
    }]
if mut:
    exec(mut)
json.dump(d, open(out, "w"), indent=2)
PYEOF
}

make_site_tree() { # make_site_tree <dir> <marker> — full route layout under <dir>/public (15 files, incl. qrcode.js + the /server/ route)
  local d="$1" m="$2"
  mkdir -p "$d/public/shop" "$d/public/donate" "$d/public/app" "$d/public/server" "$d/public/assets/img"
  printf '<html><body>HOME %s</body></html>\n' "$m" > "$d/public/index.html"
  printf '<html><body>SHOP %s</body></html>\n' "$m" > "$d/public/shop/index.html"
  printf '<html><body>DONATE %s</body></html>\n' "$m" > "$d/public/donate/index.html"
  printf '<html><body>APP %s</body></html>\n' "$m" > "$d/public/app/index.html"
  printf '<html><body>SERVER %s</body></html>\n' "$m" > "$d/public/server/index.html"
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

# F-D20: the v2.7 checker binds deployment attestations to a trusted
# host configuration. The harness-wide default names the single host
# the mk_record fixtures attest (preview.geaexsmp.net); the R-H
# fixtures override it per call with their own trusted sets. (The
# shipped default — the package EXPECTED-HOSTS.txt naming BOTH
# production hosts — is exercised by R-H4's normalization control
# only through these fixture configs; see TEST-REPORT-8 §5.)
TRUSTED_HOSTS_MAIN="$WORK/trusted-hosts-main.txt"
printf 'https://preview.geaexsmp.net\n' > "$TRUSTED_HOSTS_MAIN"
export EXPECTED_HOSTS_FILE="$TRUSTED_HOSTS_MAIN"

echo
echo "=================================================================="
echo "SETUP — shared source fixtures (always runs; not a suite)"
echo "=================================================================="
# The shared Calvin-fork source history: commit A (BASE-V1), then
# the scenario-(b) edit sequence as commits B and B2. SETUP makes
# the commits; the BASELINE suite runs the syncs against them and
# asserts. M and N also consume calvin.git + SRC_SHA_B2, which is
# why this lives outside group B.
git init --quiet "$WORK/calvin-work"
(cd "$WORK/calvin-work" && git checkout --quiet -b main && make_site_tree . "BASE-V1" \
  && printf '# calvin fork fixture\n' > README.md \
  && git add -A && git commit --quiet -m "baseline source v1")
git clone --bare --quiet "$WORK/calvin-work" "$WORK/calvin.git"
SRC_SHA_A="$(git -C "$WORK/calvin.git" rev-parse HEAD)"
git clone --quiet "$WORK/calvin.git" "$WORK/calvin-edit"
(cd "$WORK/calvin-edit" && git checkout --quiet main \
  && sed -i 's|</body>|<!-- sync-test change b -->\n</body>|' public/index.html \
  && rm public/status.json && printf 'brand new file\n' > public/brand-new.txt \
  && git add -A && git commit --quiet -m "test: change index, add brand-new.txt" \
  && git push --quiet origin main)
# status.json is a REQUIRED asset since v2.1 (F-D10) — the (b)
# sequence restores it before the B head is taken (the deletion
# itself is asserted in group B against the restored history and
# in N-D10* directly).
(cd "$WORK/calvin-edit" && printf '{"marker": "BASE-V1"}\n' > public/status.json \
  && git add -A && git commit --quiet -m "test: restore status.json (required asset)" \
  && git push --quiet origin main)
SRC_SHA_B="$(git -C "$WORK/calvin.git" rev-parse HEAD)"
(cd "$WORK/calvin-edit" && rm public/brand-new.txt \
  && git add -A && git commit --quiet -m "test: delete optional brand-new.txt" \
  && git push --quiet origin main)
SRC_SHA_B2="$(git -C "$WORK/calvin.git" rev-parse HEAD)"
# Per-scenario source repos for group B: the sync approves only
# the source branch's TIP (it fetches refs/heads/main and requires
# HEAD == APPROVED_SHA), so each baseline scenario gets a source
# repo whose tip is exactly the commit it approves. calvin.git
# itself stays at the B2 tip for M/N (they approve B2 only).
git clone --bare --quiet "$WORK/calvin.git" "$WORK/src-a.git"
git -C "$WORK/src-a.git" update-ref refs/heads/main "$SRC_SHA_A"
git clone --bare --quiet "$WORK/calvin.git" "$WORK/src-b.git"
git -C "$WORK/src-b.git" update-ref refs/heads/main "$SRC_SHA_B"
# X-D16 consumes the D13 source (created here so group X runs
# without group N; N-D13 uses the same repo).
make_source src-d13 "D13-NEW"
D13_SHA="$SRC_OUT"
echo "[setup] calvin.git ready: A=$SRC_SHA_A B=$SRC_SHA_B B2=$SRC_SHA_B2; src-d13=$D13_SHA"

if want B; then
echo
echo "=================================================================="
echo "BASELINE — v1's 13 assertions, re-run against v2.7"
echo "=================================================================="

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
run_v26 "$PV" "$WORK/src-a.git" "$SRC_SHA_A"; RC=$?
[ $RC -eq 0 ]; verdict B-A1 $? "baseline(a1) run exits 0"
diff <(manifest "$WORK/calvin-work/public") <(manifest "$PV/public") > /dev/null
verdict B-A2 $? "baseline(a2) public/ byte-identical to source tree (sha256 manifest)"
[ ! -e "$PV/public/stale-only.txt" ]; verdict B-A3 $? "baseline(a3) stale preview-only file removed by wholesale replace"

echo "--- (b) upstream change + deletion propagate ---"
(cd "$WORK/calvin-edit" && git checkout --quiet "$SRC_SHA_B")
run_v26 "$PV" "$WORK/src-b.git" "$SRC_SHA_B"; RC=$?
[ $RC -eq 0 ]; verdict B-B1 $? "baseline(b1) run exits 0"
diff <(manifest "$WORK/calvin-edit/public") <(manifest "$PV/public") > /dev/null
verdict B-B2 $? "baseline(b2) public/ byte-identical to updated source tree"
[ -f "$PV/public/brand-new.txt" ]; verdict B-B4 $? "baseline(b4) upstream addition (brand-new.txt) propagated"
grep -q "sync-test change b" "$PV/public/index.html"; verdict B-B5 $? "baseline(b5) upstream edit present in index.html"
# (b3) deletion propagation is asserted on an optional file, since
# status.json is now a required asset whose deletion aborts (F-D10):
(cd "$WORK/calvin-edit" && git checkout --quiet "$SRC_SHA_B2")
run_v26 "$PV" "$WORK/calvin.git" "$SRC_SHA_B2"; RC=$?
{ [ $RC -eq 0 ] && [ ! -e "$PV/public/brand-new.txt" ]; }
verdict B-B3 $? "baseline(b3) upstream deletion of an optional file propagated (status.json deletion now aborts by design — F-D10; see N-D10)"

echo "--- (c) no changes -> no site commit (F-D5 heartbeat adaptation, see report) ---"
BEFORE="$(git -C "$PV" rev-parse HEAD)"
BEFORE_MANIFEST="$(manifest "$PV/public")"
run_v26 "$PV" "$WORK/calvin.git" "$SRC_SHA_B2"; RC=$?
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
run_v26 "$PV" "$WORK/broken-work" "$BROKEN_SHA"; RC=$?
AFTER="$(git -C "$PV" rev-parse HEAD)"
[ $RC -ne 0 ]; verdict B-D1 $? "baseline(d1) run fails loudly (non-zero exit)"
[ "$BEFORE" = "$AFTER" ]; verdict B-D2 $? "baseline(d2) HEAD unchanged — nothing committed (aborted runs write no heartbeat)"
[ "$BEFORE_MANIFEST" = "$(manifest "$PV/public")" ]; verdict B-D3 $? "baseline(d3) public/ untouched by the failed run"
fi

if want M; then
echo
echo "=================================================================="
echo "MAP-39 — v2's 26 regression/control assertions, re-run against v2.7"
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
run_v26 "$PV_WORK" "$WORK/src-d1" "$D1_SHA"; RC=$?
[ $RC -ne 0 ]; verdict M-D1B $? "M-D1 v2.7 aborts on ambiguous root (F-D1 fix carried)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict M-D1C $? "M-D1 v2.7 leaves target HEAD + public/ untouched"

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
run_v26 "$PV_WORK" "$WORK/src-d2" "$D2_SHA"; RC=$?
[ $RC -ne 0 ]; verdict M-D2B $? "M-D2 v2.7 aborts on missing mandatory routes (F-D2 fix carried)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict M-D2C $? "M-D2 v2.7 leaves target HEAD + public/ untouched (last good preserved)"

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
run_v26 "$PV_WORK" "$WORK/src-d3" "$D3_SHA"; RC=$?
{ [ $RC -eq 0 ] && [ -f "$PV_WORK/public/required.txt" ] \
  && grep -q "this file is required" "$PV_WORK/public/required.txt"; }
verdict M-D3B $? "M-D3 v2.7 publishes required.txt (blob extraction + manifest verification, F-D3 fix carried)"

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
run_v26 "$PV_WORK" "$WORK/src-d4" "$D4_SHA"; RC=$?
[ $RC -ne 0 ]; verdict M-D4B $? "M-D4 v2.7 aborts on symlink/gitlink modes (F-D4 fix carried)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict M-D4C $? "M-D4 v2.7 leaves target HEAD + public/ untouched"

echo "--- M-D5 (HIGH): freshness heartbeat + alarm ---"
fresh_preview d5-v1
run_v1 "$PV_WORK" "$WORK/calvin.git"
[ ! -e "$PV_WORK/sync-status.json" ]
verdict M-D5A $? "M-D5 v1 exhibits gap: a completed v1 run leaves NO status/heartbeat record at all"
fresh_preview d5-v21
run_v26 "$PV_WORK" "$WORK/calvin.git" "$SRC_SHA_B2"; RC=$?
{ [ $RC -eq 0 ] && [ -f "$PV_WORK/sync-status.json" ] \
  && grep -q "\"source_sha\": \"$SRC_SHA_B2\"" "$PV_WORK/sync-status.json" \
  && grep -q '"pushed_commit":' "$PV_WORK/sync-status.json" \
  && grep -q '"run_utc":' "$PV_WORK/sync-status.json"; }
verdict M-D5B $? "M-D5 v2.7 writes a committed heartbeat (source SHA + pushed commit + UTC time)"
bash "$V27DIR/check-freshness-v2.7.sh" "$PV_WORK/sync-status.json" > /dev/null 2>&1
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
bash "$V27DIR/check-freshness-v2.7.sh" "$STALE_REC" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict M-D5D $? "M-D5 checker ALARMS on a >6h-old heartbeat (exit 1)"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/does-not-exist.json" > /dev/null 2>&1; RC=$?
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
run_v26 "$PV_WORK" "$WORK/src-d6" "$WRONG_SHA"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict M-D6B $? "M-D6 v2.7 aborts when HEAD != APPROVED_SHA, target untouched (F-D6 fix carried)"
run_v26 "$PV_WORK" "$WORK/src-d6" ""; RC=$?
[ $RC -ne 0 ]; verdict M-D6C $? "M-D6 v2.7 aborts when APPROVED_SHA is empty"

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
http_ready "http://127.0.0.1:18099" "index.html" "$(sha256sum "$WORK/stale-serve/index.html" | cut -d' ' -f1)"
DEPLOY_POLL_ATTEMPTS=2 DEPLOY_POLL_INTERVAL=1 \
  run_v26 "$PV_WORK" "$WORK/src-d7" "$D7_SHA" "http://127.0.0.1:18099"; RC=$?
{ grep -q '"deploy_status": "DEPLOY-UNVERIFIED"' "$PV_WORK/sync-status.json" \
  && grep -q '"deployed_source_sha": null' "$PV_WORK/sync-status.json" \
  && grep -q "\"pushed_commit\": \"$(git -C "$PV_WORK" log --format=%H -1 -- public)\"" "$PV_WORK/sync-status.json"; }
verdict M-D7B $? "M-D7 v2.7 records DEPLOY-UNVERIFIED (pushed != served) instead of claiming deployment"
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
python3 -m http.server 18099 --directory "$PV_WORK/public" > /dev/null 2>&1 &
MOCK_PID=$!
http_ready "http://127.0.0.1:18099" "index.html" "$(sha256sum "$PV_WORK/public/index.html" | cut -d' ' -f1)"
DEPLOY_POLL_ATTEMPTS=3 DEPLOY_POLL_INTERVAL=1 \
  run_v26 "$PV_WORK" "$WORK/src-d7" "$D7_SHA" "http://127.0.0.1:18099"; RC=$?
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
{ [ $RC -eq 0 ] \
  && grep -q '"deploy_status": "VERIFIED"' "$PV_WORK/sync-status.json" \
  && grep -q "\"deployed_source_sha\": \"$D7_SHA\"" "$PV_WORK/sync-status.json"; }
verdict M-D7C $? "M-D7 v2.7 records VERIFIED + deployed_source_sha once served bytes match the pushed tree"

echo "--- M-D9 (MEDIUM): mutable action references ---"
grep -Eq 'uses:\s*actions/checkout@v[0-9]' "$V1YAML"
verdict M-D9A $? "M-D9 v1 exhibits gap: actions/checkout referenced by mutable tag (@v4)"
{ grep -E '^\s*uses:' "$V27DIR/sync-from-calvin-v2.7.yml" | grep -Evq '@[0-9a-f]{40}\b'; }
[ $? -ne 0 ]; verdict M-D9B $? "M-D9 v2.7 pins every action to a full 40-char commit SHA (F-D9 fix carried)"

echo "--- M-D8 (control): failed fetch stays safe on both versions ---"
fresh_preview d8-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v26 "$PV_WORK" "$WORK/no-such-repo.git" "$D7_SHA"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict M-D8A $? "M-D8 v2.7 failed fetch aborts, target untouched (control holds)"
fresh_preview d8-v1
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
run_v1 "$PV_WORK" "$WORK/no-such-repo.git"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ]; }
verdict M-D8B $? "M-D8 v1 failed fetch aborts, target untouched (control, as the audit found)"

fi

if want N; then
echo
echo "=================================================================="
echo "NEW — F-D10..F-D16 regressions (defect on v2 where applicable, fix on v2.7), the v2.1 suite's 47 assertions preserved"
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
run_v26 "$PV_WORK" "$WORK/src-d10" "$D10_SHA"; RC=$?
[ $RC -ne 0 ]; verdict N-D10B $? "N-D10 v2.7 aborts when a required asset (assets/shop.js) is missing (F-D10 fix)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict N-D10C $? "N-D10 v2.7 leaves target HEAD + public/ untouched (last good preserved)"
make_source src-d10css "D10-CSS"
(cd "$WORK/src-d10css" && rm public/assets/design.css && git add -A && git commit --quiet -m "remove required stylesheet")
D10CSS_SHA="$(git -C "$WORK/src-d10css" rev-parse HEAD)"
fresh_preview d10css-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
run_v26 "$PV_WORK" "$WORK/src-d10css" "$D10CSS_SHA"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ]; }
verdict N-D10D $? "N-D10 v2.7 aborts when the required stylesheet (assets/design.css) is missing"
make_source src-d10img "D10-IMG"
(cd "$WORK/src-d10img" && rm public/assets/img/logo.jpg && git add -A && git commit --quiet -m "remove required image")
D10IMG_SHA="$(git -C "$WORK/src-d10img" rev-parse HEAD)"
fresh_preview d10img-v21
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
run_v26 "$PV_WORK" "$WORK/src-d10img" "$D10IMG_SHA"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ]; }
verdict N-D10E $? "N-D10 v2.7 aborts when a required media asset (assets/img/logo.jpg) is missing"
make_source src-d10opt "D10-OPT"
(cd "$WORK/src-d10opt" && printf 'optional extra\n' > public/extra.css \
  && git add -A && git commit --quiet -m "add optional file")
D10OPT_SHA1="$(git -C "$WORK/src-d10opt" rev-parse HEAD)"
fresh_preview d10opt-v21
run_v26 "$PV_WORK" "$WORK/src-d10opt" "$D10OPT_SHA1"; RC=$?
{ [ $RC -eq 0 ] && [ -f "$PV_WORK/public/extra.css" ]; } || { echo "setup for N-D10F/G failed"; }
(cd "$WORK/src-d10opt" && rm public/extra.css && git add -A && git commit --quiet -m "delete optional file")
D10OPT_SHA2="$(git -C "$WORK/src-d10opt" rev-parse HEAD)"
run_v26 "$PV_WORK" "$WORK/src-d10opt" "$D10OPT_SHA2"; RC=$?
[ $RC -eq 0 ]; verdict N-D10F $? "N-D10 v2.7 still syncs when an OPTIONAL (non-required) file is deleted — the manifest gates required assets only"
[ ! -e "$PV_WORK/public/extra.css" ]; verdict N-D10G $? "N-D10 v2.7 propagated the optional file's deletion"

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
run_v26 "$PV_WORK" "$WORK/src-d11" "$D11_SHA"; RC=$?
[ $RC -ne 0 ]; verdict N-D11B $? "N-D11 v2.7 aborts: exact-key lookup finds no shop/index.html despite the spoof path (F-D11 fix)"
{ [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict N-D11C $? "N-D11 v2.7 leaves target HEAD + public/ untouched"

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
run_v26 "$PV_WORK" "$WORK/src-d12" "$D12_SHA"; RC=$?
D12_V21_BLOB="$(git -C "$PV_WORK" rev-parse "HEAD:public/assets/shop.js")"
{ [ $RC -eq 0 ] && [ "$D12_V21_BLOB" = "$D12_SRC_BLOB" ]; }
verdict N-D12B $? "N-D12 v2.7 publishes the EXACT approved blob despite target .gitattributes (byte-preserving staging + stage-2/3 blob gates)"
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
run_v26 "$PV_WORK" "$WORK/src-d12mode" "$D12M_SHA"; RC=$?
D12M_MODE="$(git -C "$PV_WORK" ls-tree HEAD -- public/assets/shop.js | awk '{print $1}')"
{ [ $RC -eq 0 ] && [ "$D12M_MODE" = "100755" ]; }
verdict N-D12D $? "N-D12 v2.7 propagates and verifies git MODE exactly (100755 source file stays 100755 in the target commit)"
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
PATH="$SHIM_TAMPER:$PATH" run_v26 "$PV_WORK" "$WORK/src-d12" "$D12_SHA"; RC=$?
[ $RC -eq 1 ]; verdict N-D12E $? "N-D12 v2.7 aborts BEFORE push when staged content is mutated at commit time (stage-3 gate; hook vector simulated — platform git disables hooks, see TEST-REPORT-8)"
[ "$(git -C "$PV_REMOTE" rev-parse refs/heads/main)" = "$HB" ]
verdict N-D12F $? "N-D12 remote HEAD unchanged after the stage-3 abort — nothing was published"

echo "--- N-D13 (HIGH): full-tree deploy verification ---"
# src-d13 + D13_SHA are created by SETUP (group X consumes them too).
mkdir -p "$WORK/mixed-serve" && cp -r "$WORK/src-d13/public/." "$WORK/mixed-serve/"
printf '// shop js OLD STALE\n' > "$WORK/mixed-serve/assets/shop.js"
fresh_preview d13-v2
python3 -m http.server 18098 --directory "$WORK/mixed-serve" > /dev/null 2>&1 &
MOCK_PID=$!
http_ready "http://127.0.0.1:18098" "index.html" "$(sha256sum "$WORK/mixed-serve/index.html" | cut -d' ' -f1)"
DEPLOY_POLL_ATTEMPTS=2 DEPLOY_POLL_INTERVAL=1 \
  run_v2 "$PV_WORK" "$WORK/src-d13" "$D13_SHA" "http://127.0.0.1:18098"; RC=$?
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
grep -q '"deploy_status": "VERIFIED"' "$PV_WORK/sync-status.json"
verdict N-D13A $? "N-D13 v2 exhibits defect: it attested deploy VERIFIED while assets/shop.js served STALE bytes (routes-only check)"
fresh_preview d13-v21
python3 -m http.server 18098 --directory "$WORK/mixed-serve" > /dev/null 2>&1 &
MOCK_PID=$!
http_ready "http://127.0.0.1:18098" "index.html" "$(sha256sum "$WORK/mixed-serve/index.html" | cut -d' ' -f1)"
DEPLOY_POLL_ATTEMPTS=2 DEPLOY_POLL_INTERVAL=1 \
  run_v26 "$PV_WORK" "$WORK/src-d13" "$D13_SHA" "http://127.0.0.1:18098"; RC=$?
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
D13_RC="$RC"
grep -q '"deploy_status": "DEPLOY-UNVERIFIED"' "$PV_WORK/sync-status.json"
verdict N-D13B $? "N-D13 v2.7 records DEPLOY-UNVERIFIED when one asset is stale, even with all HTML fresh (F-D13 fix)"
{ [ "$D13_RC" -eq 3 ] && grep -q '"result": "PARTIAL"' "$PV_WORK/sync-status.json"; }
verdict N-D13C $? "N-D13 v2.7 reports the run as PARTIAL with exit code 3 — never success (F-D15)"
grep -q '"assets/shop.js"' "$PV_WORK/sync-status.json"
verdict N-D13D $? "N-D13 v2.7 names the mismatched asset (assets/shop.js) in the status record"
fresh_preview d13pos-v21
python3 -m http.server 18098 --directory "$WORK/src-d13/public" > /dev/null 2>&1 &
MOCK_PID=$!
http_ready "http://127.0.0.1:18098" "index.html" "$(sha256sum "$WORK/src-d13/public/index.html" | cut -d' ' -f1)"
DEPLOY_POLL_ATTEMPTS=3 DEPLOY_POLL_INTERVAL=1 \
  run_v26 "$PV_WORK" "$WORK/src-d13" "$D13_SHA" "http://127.0.0.1:18098"; RC=$?
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
{ [ $RC -eq 0 ] && grep -q '"deploy_status": "VERIFIED"' "$PV_WORK/sync-status.json" \
  && grep -q '"deploy_files_checked": 15' "$PV_WORK/sync-status.json" \
  && grep -q '"deploy_scope": "FULL_TREE"' "$PV_WORK/sync-status.json"; }
verdict N-D13E $? "N-D13 positive control: full fresh tree served -> VERIFIED with all 15 files checked (FULL_TREE scope)"

echo "--- N-D14 (HIGH): strict freshness schema + tested alarm delivery ---"
# A genuine v2.7 record from a real run is the base for all mutations.
fresh_preview d14-v21
run_v26 "$PV_WORK" "$WORK/calvin.git" "$SRC_SHA_B2" > /dev/null 2>&1
GOOD_REC="$WORK/good-record.json"; cp "$PV_WORK/sync-status.json" "$GOOD_REC"
mutate() { # mutate <out> <python-expr-on-d>
  python3 - "$GOOD_REC" "$1" "$2" <<'PYEOF'
import json, sys
d = json.load(open(sys.argv[1]))
exec(sys.argv[3])
json.dump(d, open(sys.argv[2], "w"), indent=2)
PYEOF
}
bash "$V27DIR/check-freshness-v2.7.sh" "$GOOD_REC" > /dev/null 2>&1
verdict N-D14A $? "N-D14 checker accepts a valid, fresh, schema-/6 record (exit 0)"
head -c 120 "$GOOD_REC" > "$WORK/bad-json.json"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/bad-json.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14B $? "N-D14 checker ALARMS on malformed JSON (strict parse, not grep)"
mutate "$WORK/missing-field.json" "del d['approval_ref']"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/missing-field.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14C $? "N-D14 checker ALARMS when a required field (approval_ref) is missing"
mutate "$WORK/partial-rec.json" "d['result'] = 'PARTIAL'"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/partial-rec.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14D $? "N-D14 checker ALARMS on a PARTIAL result record"
mutate "$WORK/unverified-rec.json" "d['deploy_status'] = 'DEPLOY-UNVERIFIED'"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/unverified-rec.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14E $? "N-D14 checker ALARMS on a DEPLOY-UNVERIFIED record"
mutate "$WORK/future-rec.json" "
from datetime import datetime, timedelta, timezone
t = datetime.now(timezone.utc) + timedelta(hours=1)
d['last_successful_push_utc'] = t.strftime('%Y-%m-%dT%H:%M:%SZ')"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/future-rec.json" > /dev/null 2>&1; RC=$?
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
bash "$V27DIR/check-freshness-v2.7.sh" "$STALE3" > /dev/null 2>&1; RC=$?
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
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/v2-format.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict N-D14H $? "N-D14 checker REJECTS a v2-format record (schema is versioned; old records cannot pass silently)"
OUT="$(bash "$V27DIR/check-freshness-v2.7.sh" "$GOOD_REC" 2>&1)"
{ printf '%s' "$OUT" | grep -q 'last attempt:' \
  && printf '%s' "$OUT" | grep -q 'last successful push:' \
  && printf '%s' "$OUT" | grep -q 'last verified deploy:'; }
verdict N-D14I $? "N-D14 checker reports the three ages SEPARATELY (attempt / successful push / verified deploy)"
SINK_M="$WORK/alarm-malformed.txt"; SINK_S="$WORK/alarm-stale.txt"; SINK_V="$WORK/alarm-valid.txt"
ALARM_CMD="echo \"\$ALARM_REASON\" >> $SINK_M" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/bad-json.json" > /dev/null 2>&1
[ -s "$SINK_M" ]; verdict N-D14J $? "N-D14 alarm DELIVERY fires on a malformed record (ALARM_CMD sink received the reason)"
ALARM_CMD="echo \"\$ALARM_REASON\" >> $SINK_S" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$STALE3" > /dev/null 2>&1
[ -s "$SINK_S" ]; verdict N-D14K $? "N-D14 alarm DELIVERY fires on a stale record"
ALARM_CMD="echo \"\$ALARM_REASON\" >> $SINK_V" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$GOOD_REC" > /dev/null 2>&1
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
  run_v26 "$PV_WORK" "$WORK/src-d13" "$D13_SHA"; RC=$?
{ [ $RC -eq 1 ] && grep -q 'HEARTBEAT PUSH REJECTED' "$WORK/last-run.log"; }
verdict N-D15B $? "N-D15 v2.7 exits 1 when the heartbeat push is rejected, and says plainly the attestation did not land (F-D15 fix)"
# Rollback: two syncs, then a non-destructive revert of the second.
# ORDER MATTERS: the RB-1 sync must run while the source branch HEAD is
# still RB-1 — the approval gate (correctly) refuses to publish an old
# commit once the branch has moved past it.
make_source src-rb1 "RB-1"
RB1_SHA="$SRC_OUT"
fresh_preview rb-v21
run_v26 "$PV_WORK" "$WORK/src-rb1" "$RB1_SHA" > /dev/null 2>&1
(cd "$WORK/src-rb1" && sed -i 's/RB-1/RB-2/' public/index.html \
  && git add -A && git commit --quiet -m "RB-2 content")
RB2_SHA="$(git -C "$WORK/src-rb1" rev-parse HEAD)"
run_v26 "$PV_WORK" "$WORK/src-rb1" "$RB2_SHA" > /dev/null 2>&1
SYNC2_COMMIT="$(git -C "$PV_WORK" log -1 --format=%H -- public)"
(cd "$PV_WORK" && git revert --no-edit "$SYNC2_COMMIT" > /dev/null 2>&1 && git push --quiet origin main); RC=$?
[ $RC -eq 0 ]; verdict N-D15C $? "N-D15 rollback by git revert + push succeeds (no force-push, no history rewrite)"
# src-rb1's working tree is at RB-2; compare against the RB-1 tree:
RB1_MANIFEST="$(cd "$WORK" && rm -rf rb1-tree && git clone --quiet src-rb1 rb1-tree && git -C rb1-tree checkout --quiet "$RB1_SHA" && manifest rb1-tree/public)"
{ [ "$RB1_MANIFEST" = "$(manifest "$PV_WORK/public")" ]; }
verdict N-D15D $? "N-D15 after rollback the preview tree is byte-identical to the FIRST synced source (RB-1)"
# Measurement note (v2.5 harness, attempt 2; carried unchanged): the log is written to a
# file and the file is grepped, instead of piping git log into
# grep -q. Attempt 1 of this harness failed THIS assertion while the
# saved state satisfied both greps: under `set -o pipefail`, a
# grep -q that matches mid-stream closes the pipe while the platform
# git wrapper is still producing output, and the wrapper's resulting
# SIGPIPE exit (141) fails the pipeline despite the match. The
# assertion's claim is unchanged — same log, same two subjects.
git -C "$PV_WORK" log --format=%s > "$WORK/rb-log.txt"
{ grep -q "Sync preview from Calvin's fork ($RB2_SHA)" "$WORK/rb-log.txt" \
  && grep -qi '^Revert "Sync preview' "$WORK/rb-log.txt"; }
verdict N-D15E $? "N-D15 history is non-destructive: the reverted sync commit AND its revert are both in the log"

echo "--- N-D16 (OBSERVATION): approval receipt bound to publication ---"
fresh_preview d16-v21
run_v26 "$PV_WORK" "$WORK/src-d13" "$D13_SHA" "" ""; RC=$?
[ $RC -ne 0 ]; verdict N-D16A $? "N-D16 v2.7 refuses to run with an EMPTY approval reference (a bare SHA is not an approval)"
run_v26 "$PV_WORK" "$WORK/src-d13" "$D13_SHA"; RC=$?
{ [ $RC -eq 0 ] && grep -q "\"approval_ref\": \"$TEST_REF\"" "$PV_WORK/sync-status.json"; }
verdict N-D16B $? "N-D16 the approval reference is recorded in sync-status.json for every published run"
sed -n '/approval_ref:/,/type:/p' "$V27DIR/sync-from-calvin-v2.7.yml" | grep -q 'required: true'
verdict N-D16C $? "N-D16 the v2.7 workflow declares approval_ref as a REQUIRED dispatch input"
! grep -q 'approval_ref' "$V2DIR/sync-from-calvin-v2.yml"
verdict N-D16D $? "N-D16 v2 context: its workflow has no approval reference at all (the gap F-D16 names)"

echo "--- N-CC: concurrent push / non-fast-forward ---"
fresh_preview cc-v21
git clone --quiet "$PV_REMOTE" "$WORK/cc-other" 2>/dev/null
(cd "$WORK/cc-other" && git checkout --quiet main \
  && printf 'external change by another actor\n' > OTHER.md \
  && git add -A && git commit --quiet -m "external commit" && git push --quiet origin main)
EXT_SHA="$(git -C "$PV_REMOTE" rev-parse refs/heads/main)"
run_v26 "$PV_WORK" "$WORK/src-d13" "$D13_SHA"; RC=$?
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
run_v26 "$WORK/race-a" "$WORK/src-ccx" "$CCX_SHA"; RC_A=$?
run_v26 "$WORK/race-b" "$WORK/src-ccy" "$CCY_SHA"; RC_B=$?
[ $RC_B -ne 0 ]; verdict N-CCD $? "N-CC second concurrent runner (stale base, different approved source) FAILS instead of overwriting the winner"
RACE_TREE="$(cd "$WORK" && rm -rf race-check && git clone -b main --quiet "$RACE_REMOTE" race-check && manifest race-check/public)"
{ [ "$RC_A" -eq 0 ] && [ "$RACE_TREE" = "$(manifest "$WORK/src-ccx/public")" ]; }
verdict N-CCE $? "N-CC the remote tree is exactly the WINNER's approved source — no interleaved or partial state"

fi

if want C; then
echo
echo "=================================================================="
echo "CHATGPT-17 — the 17 independent scenarios against v2.1, as fixtures"
echo "=================================================================="

echo "--- C-01..C-05, C-15 (F-D17): deploy-verifier fetch discipline ---"
mkdir -p "$WORK/c-serve"
printf 'hello world\n' > "$WORK/c-serve/full.txt"
: > "$WORK/c-serve/empty.txt"
FULL_HASH="$(sha256sum "$WORK/c-serve/full.txt" | cut -d' ' -f1)"
EMPTY_HASH="e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
printf '%s  %s\n%s  %s\n' "$FULL_HASH" "full.txt" "$EMPTY_HASH" "empty.txt" > "$WORK/c-manifest.txt"
# A serve dir WITHOUT empty.txt: the file 404s.
mkdir -p "$WORK/c-serve-missing" && cp "$WORK/c-serve/full.txt" "$WORK/c-serve-missing/"
# CG-V25-01 fixture repair (introduced in v2.6, carried unchanged
# in v2.7): the C fixture servers run on an
# OS-assigned EPHEMERAL port (no fixed port to collide with, and
# no stale server can silently answer in the fixture's place),
# the port is read from the server's own log line, and readiness
# + IDENTITY probes must pass before any proof runs: full.txt
# must serve with its expected hash, and empty.txt must answer
# as the fixture intends (404 for the missing dir, its zero-byte
# hash for the full dir). A fixture that cannot be proven fails
# the whole run loudly via http_ready — the v2.5 setup (fixed
# port 18095 + fixed sleep 1 + no verification) is what made
# C-01A environment-sensitive. See TEST-REPORT-8.
C_LOG="$WORK/c-server.log"
c_serve_start() { # c_serve_start <dir> <empty.txt expectation: sha256|404>
  : > "$C_LOG"
  python3 -u -m http.server 0 --bind 127.0.0.1 --directory "$1" > "$C_LOG" 2>&1 &
  MOCK_PID=$!
  C_PORT=""
  local i
  for i in $(seq 1 100); do
    C_PORT="$(sed -n 's/.*port \([0-9][0-9]*\).*/\1/p' "$C_LOG" 2>/dev/null | head -1)"
    [ -n "$C_PORT" ] && break
    sleep 0.2
  done
  [ -n "$C_PORT" ] || { echo "SETUP FAILURE (CG-V25-01 guard): C fixture server printed no port line" >&2; exit 1; }
  C_BASE="http://127.0.0.1:$C_PORT"
  http_ready "$C_BASE" "full.txt" "$FULL_HASH"
  http_ready "$C_BASE" "empty.txt" "$2"
}
c_serve_start "$WORK/c-serve-missing" "404"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 \
  bash "$V21DIR/verify-deploy-v2.1.sh" "$C_BASE" "$WORK/c-manifest.txt" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict C-01A $? "C-01 v2.1 exhibits F-D17 defect: a MISSING file (HTTP 404) 'matched' the zero-byte hash and the verifier exited 0"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 \
  bash "$V27DIR/verify-deploy-v2.7.sh" "$C_BASE" "$WORK/c-manifest.txt" "$WORK/c01-mismatch.txt" > /dev/null 2>&1; RC=$?
{ [ $RC -eq 1 ] && grep -q 'empty.txt (HTTP 404)' "$WORK/c01-mismatch.txt"; }
verdict C-01 $? "C-01 v2.7 verifier REJECTS the missing file: exit 1, named as HTTP 404 — a failed fetch is never hashed (F-D17 fix)"
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
c_serve_start "$WORK/c-serve" "$EMPTY_HASH"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 \
  bash "$V27DIR/verify-deploy-v2.7.sh" "$C_BASE" "$WORK/c-manifest.txt" > /dev/null 2>&1; RC=$?
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
[ $RC -eq 0 ]; verdict C-02 $? "C-02 v2.7 verifier ACCEPTS a genuine zero-byte file served with HTTP 200 — valid-empty-200 is not missing-404 (F-D17)"
# Lines that LOOK like manifest lines (hash + separator) but carry
# NO path: v2.1's loose parse silently skipped every one and then
# "verified" the resulting zero files.
printf '%s  \n%s  \n' "$EMPTY_HASH" "$FULL_HASH" > "$WORK/c-bad-manifest.txt"
bash "$V21DIR/verify-deploy-v2.1.sh" "$C_BASE" "$WORK/c-bad-manifest.txt" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict C-03A $? "C-03 v2.1 exhibits F-D17 defect: a manifest whose lines carry NO valid path 'verified' zero files and exited 0"
bash "$V27DIR/verify-deploy-v2.7.sh" "$C_BASE" "$WORK/c-bad-manifest.txt" > /dev/null 2>&1; RC=$?
[ $RC -eq 2 ]; verdict C-03 $? "C-03 v2.7 verifier refuses a manifest with no valid path entries (exit 2, nothing verified) (F-D17 fix)"
printf '%s  %s\n%s  %s\n' "$FULL_HASH" "full.txt" "$FULL_HASH" "full.txt" > "$WORK/c-dup-manifest.txt"
bash "$V27DIR/verify-deploy-v2.7.sh" "$C_BASE" "$WORK/c-dup-manifest.txt" > /dev/null 2>&1; RC=$?
[ $RC -eq 2 ]; verdict C-04 $? "C-04 v2.7 verifier refuses a manifest with DUPLICATE path entries (exit 2) (F-D17)"
bash "$V27DIR/verify-deploy-v2.7.sh" "$C_BASE" "$WORK/c-manifest.txt" "" 3 > /dev/null 2>&1; RC=$?
[ $RC -eq 2 ]; verdict C-05 $? "C-05 v2.7 verifier refuses when the manifest count (2) != the expected count (3) — the check cannot silently shrink (F-D17)"
c_serve_start "$WORK/c-serve" "$EMPTY_HASH"
OUT="$(DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 \
  bash "$V27DIR/verify-deploy-v2.7.sh" "$C_BASE" "$WORK/c-manifest.txt" "" 2 2>&1)"; RC=$?
kill $MOCK_PID 2>/dev/null; wait $MOCK_PID 2>/dev/null
{ [ $RC -eq 0 ] && printf '%s' "$OUT" | grep -q 'all 2 files byte-match'; }
verdict C-15 $? "C-15 v2.7 verifier passes a complete manifest at the expected count and REPORTS the checked count (2 files) (F-D17)"

echo "--- C-06..C-10, C-14, C-17 (F-D18): freshness semantic consistency ---"
mk_record 9 "$WORK/c14.json"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/c14.json" > /dev/null 2>&1
verdict C-14 $? "C-14 v2.7 checker accepts a fully self-consistent VERIFIED /6 record (positive control for the F-D18 rules)"
mk_record 9 "$WORK/c06.json" "d['deployed_source_sha'] = None"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/c06.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict C-06 $? "C-06 v2.7 checker ALARMS: deploy VERIFIED with a NULL deployed revision identity (F-D18 fix)"
mk_record 3 "$WORK/c06-v3.json" "d['deployed_source_sha'] = None"
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/c06-v3.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict C-06A $? "C-06 v2.1 exhibits F-D18 defect: the same null-identity VERIFIED record passed its checker (exit 0)"
mk_record 9 "$WORK/c07.json" "d['deployed_source_sha'] = 'b' * 40"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/c07.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict C-07 $? "C-07 v2.7 checker ALARMS: deployed SHA disagrees with source/approved SHA (F-D18 fix)"
mk_record 3 "$WORK/c07-v3.json" "d['deployed_source_sha'] = 'b' * 40"
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/c07-v3.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict C-07A $? "C-07 v2.1 exhibits F-D18 defect: disagreeing SHAs passed (it never compared them)"
mk_record 9 "$WORK/c08.json" "d['deploy_status'] = 'SKIPPED'; d['deployed_source_sha'] = None; d['deploy_hosts'] = []; d['deploy_files_checked'] = 0"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/c08.json" 21600 --require-deploy > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict C-08 $? "C-08 v2.7 checker ALARMS: deploy SKIPPED under --require-deploy, despite a fresh carried-forward verified-deploy timestamp (F-D18 fix)"
mk_record 3 "$WORK/c08-v3.json" "d['deploy_status'] = 'SKIPPED'; d['deployed_source_sha'] = None; d['deploy_files_checked'] = 0"
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/c08-v3.json" 21600 --require-deploy > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict C-08A $? "C-08 v2.1 exhibits F-D18 defect: the SKIPPED record passed even with --require-deploy (the historical timestamp satisfied it)"
mk_record 9 "$WORK/c09.json" "d['deploy_files_checked'] = 0; d['deploy_hosts'][0]['files_checked'] = 0"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/c09.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict C-09 $? "C-09 v2.7 checker ALARMS: deploy VERIFIED with ZERO files checked (F-D18 fix)"
mk_record 3 "$WORK/c09-v3.json" "d['deploy_files_checked'] = 0"
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/c09-v3.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict C-09A $? "C-09 v2.1 exhibits F-D18 defect: a zero-file VERIFIED claim passed"
mk_record 9 "$WORK/c10.json" "d['run_utc'] = None"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/c10.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict C-10 $? "C-10 v2.7 checker ALARMS: null run_utc (F-D18 fix)"
mk_record 3 "$WORK/c10-v3.json" "d['run_utc'] = None"
bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/c10-v3.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict C-10A $? "C-10 v2.1 exhibits F-D18 defect: a null run timestamp passed"
mk_record 9 "$WORK/c17.json" "
from datetime import datetime, timedelta, timezone
t = datetime.now(timezone.utc) + timedelta(hours=1)
d['last_verified_deploy_utc'] = t.strftime('%Y-%m-%dT%H:%M:%SZ')"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/c17.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict C-17 $? "C-17 v2.7 checker ALARMS: last_verified_deploy_utc POSTDATES the run attesting it — invalid timestamp relationship (F-D18)"

echo "--- C-11..C-13, C-16 (F-D19): the monitor fails closed ---"
SHIM_PY7="$WORK/shim-py7"; mkdir -p "$SHIM_PY7"
printf '#!/usr/bin/env bash\nexit 7\n' > "$SHIM_PY7/python3"; chmod +x "$SHIM_PY7/python3"
SINK19="$WORK/alarm-fd19.txt"
mk_record 3 "$WORK/c11-v3.json"
PATH="$SHIM_PY7:$PATH" \
  bash "$V21DIR/check-freshness-v2.1.sh" "$WORK/c11-v3.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict C-11A $? "C-11 v2.1 exhibits F-D19 defect: validator subprocess exits 7, checker still exits 0 (dead monitor, green light)"
PATH="$SHIM_PY7:$PATH" ALARM_CMD="echo \"\$ALARM_REASON\" >> $SINK19" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/c14.json" > /dev/null 2>&1; RC=$?
{ [ $RC -eq 1 ] && [ -s "$SINK19" ] && grep -q 'F-D19' "$SINK19"; }
verdict C-11 $? "C-11 v2.7 checker ALARMS + delivers when its validator subprocess dies (exit 7) — fail closed (F-D19 fix)"
SHIM_PYG="$WORK/shim-pygarbage"; mkdir -p "$SHIM_PYG"
printf '#!/usr/bin/env bash\necho "total garbage, no verdict"\nexit 0\n' > "$SHIM_PYG/python3"; chmod +x "$SHIM_PYG/python3"
PATH="$SHIM_PYG:$PATH" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/c14.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict C-12 $? "C-12 v2.7 checker ALARMS on validator output that is not a verdict stream (garbage) (F-D19)"
SHIM_PY2V="$WORK/shim-py2verdicts"; mkdir -p "$SHIM_PY2V"
printf '#!/usr/bin/env bash\nprintf "OK|fine\\nALARM|also\\n"\nexit 3\n' > "$SHIM_PY2V/python3"; chmod +x "$SHIM_PY2V/python3"
PATH="$SHIM_PY2V:$PATH" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/c14.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict C-13 $? "C-13 v2.7 checker ALARMS on contradictory validator output (two terminal verdicts) (F-D19)"
SINK16="$WORK/alarm-fd19-valid.txt"
ALARM_CMD="echo \"\$ALARM_REASON\" >> $SINK16" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/c14.json" > /dev/null 2>&1; RC=$?
{ [ $RC -eq 0 ] && [ ! -s "$SINK16" ]; }
verdict C-16 $? "C-16 v2.7 checker + genuine validator: valid record passes, alarm does NOT fire (no false alarms) (F-D19)"

fi

if want X; then
echo
echo "=================================================================="
echo "V22 — package regressions for the v2.7 changes"
echo "=================================================================="

echo "--- X-D10a (HIGH): the /server/ route is a required asset ---"
grep -qx 'server/index.html' "$V27DIR/REQUIRED-ASSETS.txt"
verdict X-D10aB $? "X-D10a REQUIRED-ASSETS.txt lists server/index.html (F-D10a)"
make_source src-d10a "D10A-FULL"
(cd "$WORK/src-d10a" && rm public/server/index.html && git add -A && git commit --quiet -m "remove the server route")
D10A_SHA="$(git -C "$WORK/src-d10a" rev-parse HEAD)"
fresh_preview d10a-v22
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
run_v26 "$PV_WORK" "$WORK/src-d10a" "$D10A_SHA"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ]; }
verdict X-D10aA $? "X-D10a v2.7 ABORTS when the source lacks server/index.html — its removal prevents publication, last good preserved (F-D10a regression)"

echo "--- X-D13a (MEDIUM): per-host verification, both hosts explicit ---"
make_source src-d13a "D13A-NEW"
D13A_SHA="$SRC_OUT"
fresh_preview d13a-v22
python3 -m http.server 18096 --directory "$WORK/src-d13a/public" > /dev/null 2>&1 &
MOCK_PID_A=$!
python3 -m http.server 18097 --directory "$WORK/src-d13a/public" > /dev/null 2>&1 &
MOCK_PID_B=$!
http_ready "http://127.0.0.1:18096" "index.html" "$(sha256sum "$WORK/src-d13a/public/index.html" | cut -d' ' -f1)"
http_ready "http://127.0.0.1:18097" "index.html" "$(sha256sum "$WORK/src-d13a/public/index.html" | cut -d' ' -f1)"
DEPLOY_POLL_ATTEMPTS=3 DEPLOY_POLL_INTERVAL=1 \
  run_v26 "$PV_WORK" "$WORK/src-d13a" "$D13A_SHA" "" "$TEST_REF" "http://127.0.0.1:18096 http://127.0.0.1:18097"; RC=$?
kill $MOCK_PID_A $MOCK_PID_B 2>/dev/null; wait $MOCK_PID_A $MOCK_PID_B 2>/dev/null
python3 - "$PV_WORK/sync-status.json" <<'PYEOF' > /dev/null 2>&1
import json, sys
d = json.load(open(sys.argv[1]))
hosts = d.get("deploy_hosts", [])
assert d["deploy_status"] == "VERIFIED", d["deploy_status"]
assert len(hosts) == 2, hosts
assert all(h["deploy_status"] == "VERIFIED" for h in hosts), hosts
assert all(h["files_checked"] == 15 for h in hosts), hosts
PYEOF
{ [ $RC -eq 0 ] && [ $? -eq 0 ]; }
verdict X-D13aA $? "X-D13a v2.7 verifies BOTH hosts and attests each separately (deploy_hosts: 2 x VERIFIED, 15 files each) (F-D13a)"
mkdir -p "$WORK/d13a-stale-b" && cp -r "$WORK/src-d13a/public/." "$WORK/d13a-stale-b/"
printf '// shop js OLD STALE\n' > "$WORK/d13a-stale-b/assets/shop.js"
fresh_preview d13a2-v22
python3 -m http.server 18096 --directory "$WORK/src-d13a/public" > /dev/null 2>&1 &
MOCK_PID_A=$!
python3 -m http.server 18097 --directory "$WORK/d13a-stale-b" > /dev/null 2>&1 &
MOCK_PID_B=$!
http_ready "http://127.0.0.1:18096" "index.html" "$(sha256sum "$WORK/src-d13a/public/index.html" | cut -d' ' -f1)"
http_ready "http://127.0.0.1:18097" "assets/shop.js" "$(sha256sum "$WORK/d13a-stale-b/assets/shop.js" | cut -d' ' -f1)"
DEPLOY_POLL_ATTEMPTS=2 DEPLOY_POLL_INTERVAL=1 \
  run_v26 "$PV_WORK" "$WORK/src-d13a" "$D13A_SHA" "" "$TEST_REF" "http://127.0.0.1:18096 http://127.0.0.1:18097"; RC=$?
kill $MOCK_PID_A $MOCK_PID_B 2>/dev/null; wait $MOCK_PID_A $MOCK_PID_B 2>/dev/null
python3 - "$PV_WORK/sync-status.json" <<'PYEOF' > /dev/null 2>&1
import json, sys
d = json.load(open(sys.argv[1]))
hosts = {h["base_url"]: h["deploy_status"] for h in d.get("deploy_hosts", [])}
assert d["result"] == "PARTIAL", d["result"]
assert d["deploy_status"] == "DEPLOY-UNVERIFIED", d["deploy_status"]
assert hosts.get("http://127.0.0.1:18096") == "VERIFIED", hosts
assert hosts.get("http://127.0.0.1:18097") == "DEPLOY-UNVERIFIED", hosts
PYEOF
{ [ $RC -eq 3 ] && [ $? -eq 0 ]; }
verdict X-D13aB $? "X-D13a one stale host -> aggregate DEPLOY-UNVERIFIED + PARTIAL (exit 3); the FRESH host's VERIFIED is attested as its own fact, never as evidence about the stale one (F-D13a)"

echo "--- X-D16: approval references bound to authorization records ---"
make_source src-d16x "D16X"
D16X_SHA="$SRC_OUT"
fresh_preview d16a-v22
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
V26_SKIP_APPROVAL_ENTRY=1 \
  run_v26 "$PV_WORK" "$WORK/src-d16x" "$D16X_SHA" "" "MSG-2026-9999-NOPE"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ] \
  && grep -q 'F-D16' "$WORK/last-run.log"; }
verdict X-D16A $? "X-D16 v2.7 refuses a NONEXISTENT approval reference (no registry entry) — target untouched (F-D16 binding)"
fresh_preview d16b-v22
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
V26_ENTRY_SHA="$SRC_SHA_A" \
  run_v26 "$PV_WORK" "$WORK/src-d16x" "$D16X_SHA" "" "MSG-2026-9998-MISMATCH"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ]; }
verdict X-D16B $? "X-D16 v2.7 refuses a MISMATCHED approval reference (registry entry approves a different SHA) (F-D16 binding)"
fresh_preview d16c-v22
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
V26_ENTRY_STATUS="REVOKED" \
  run_v26 "$PV_WORK" "$WORK/src-d16x" "$D16X_SHA" "" "MSG-2026-9997-REVOKED"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ]; }
verdict X-D16C $? "X-D16 v2.7 refuses a REVOKED approval entry — a withdrawn authorization authorizes nothing (F-D16 binding)"
fresh_preview d16d-v22
run_v26 "$PV_WORK" "$WORK/src-d16x" "$D16X_SHA"; RC=$?
{ [ $RC -eq 0 ] && grep -q '"approval_verified": true' "$PV_WORK/sync-status.json"; }
verdict X-D16D $? "X-D16 a verified approval is recorded as approval_verified: true in the /6 status record"

echo "--- X-MON: monitoring-failure containment ---"
mk_record 9 "$WORK/xmon-stale.json" "
from datetime import datetime, timedelta, timezone
t = datetime.now(timezone.utc) - timedelta(hours=7)
s = t.strftime('%Y-%m-%dT%H:%M:%SZ')
d['run_utc'] = s; d['last_attempt_utc'] = s
d['last_successful_push_utc'] = s; d['last_verified_deploy_utc'] = s"
OUT="$(ALARM_CMD="false" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/xmon-stale.json" 2>&1)"; RC=$?
{ [ $RC -eq 1 ] && printf '%s' "$OUT" | grep -q 'ALARM_CMD FAILED'; }
verdict X-MON1 $? "X-MON a FAILING alarm delivery is reported and the alarm still stands (exit 1) — monitoring failure never converts to a pass"

fi

if want R; then
echo
echo "=================================================================="
echo "V23 — regressions for ChatGPT's 11 v2.2 false-successes (MSG-2026-0024)"
echo "=================================================================="

echo "--- R-H (F-D20): the attested host set is bound to a trusted configuration ---"
TRUSTED_PAIR="$WORK/trusted-hosts-pair.txt"
printf 'https://geaexsmp-preview.pages.dev\nhttps://preview.geaexsmp.net\n' > "$TRUSTED_PAIR"
# Finding 1: the second required host is simply absent.
mk_record 9 "$WORK/rh1.json" "d['deploy_hosts'] = [d['deploy_hosts'][0]]"
EXPECTED_HOSTS_FILE="$TRUSTED_PAIR" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/rh1.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict R-H1 $? "R-H1 v2.7 checker ALARMS: the record omits the second REQUIRED host — the expected set comes from the trusted configuration, not the attestation (F-D20 fix)"
mk_record 4 "$WORK/rh1-v4.json" "d['deploy_hosts'] = [d['deploy_hosts'][0]]"
bash "$V22DIR/check-freshness-v2.2.sh" "$WORK/rh1-v4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict R-H1A $? "R-H1 v2.2 exhibits F-D20 defect: the same one-host VERIFIED record passed (the expected set was read out of the attestation itself)"
# Finding 2: the first host duplicated in place of the second.
mk_record 9 "$WORK/rh2.json" "d['deploy_hosts'] = [d['deploy_hosts'][0], dict(d['deploy_hosts'][0])]"
EXPECTED_HOSTS_FILE="$TRUSTED_PAIR" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/rh2.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict R-H2 $? "R-H2 v2.7 checker ALARMS: the first host is attested TWICE in place of the second required host — a duplicate cannot substitute (F-D20 fix)"
mk_record 4 "$WORK/rh2-v4.json" "d['deploy_hosts'] = [d['deploy_hosts'][0], dict(d['deploy_hosts'][0])]"
bash "$V22DIR/check-freshness-v2.2.sh" "$WORK/rh2-v4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict R-H2A $? "R-H2 v2.2 exhibits F-D20 defect: the duplicated-host record passed"
# Finding 3: an unknown host substituted for a required one.
mk_record 9 "$WORK/rh3.json" "d['deploy_hosts'] = [d['deploy_hosts'][0], {'base_url': 'https://evil.example', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
EXPECTED_HOSTS_FILE="$TRUSTED_PAIR" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/rh3.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict R-H3 $? "R-H3 v2.7 checker ALARMS: an UNAUTHORIZED host is substituted for a required one (F-D20 fix)"
mk_record 4 "$WORK/rh3-v4.json" "d['deploy_hosts'] = [d['deploy_hosts'][0], {'base_url': 'https://evil.example', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
bash "$V22DIR/check-freshness-v2.2.sh" "$WORK/rh3-v4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict R-H3A $? "R-H3 v2.2 exhibits F-D20 defect: the substituted-host record passed"
# Positive control: exactly the trusted pair, attested against the
# SHIPPED package configuration itself (EXPECTED_HOSTS_FILE unset ->
# the checker resolves EXPECTED-HOSTS.txt beside itself), with a
# trailing-slash variant on the record side to prove normalization.
mk_record 9 "$WORK/rh4.json" "d['deploy_hosts'] = [{'base_url': 'https://geaexsmp-preview.pages.dev', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}, {'base_url': 'https://preview.geaexsmp.net/', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
env -u EXPECTED_HOSTS_FILE \
  bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/rh4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict R-H4 $? "R-H4 positive control: a record attesting EXACTLY the trusted pair passes against the SHIPPED EXPECTED-HOSTS.txt (record-side trailing slash normalized) (F-D20)"

echo "--- R-S (F-D21): semantic consistency, round 2 ---"
# Finding 4: VERIFIED while mismatches are named (aggregate + host,
# exactly as a real record of a mismatched host would carry them).
mk_record 9 "$WORK/rs1.json" "d['deploy_mismatches'] = ['assets/shop.js']; d['deploy_hosts'][0]['mismatches'] = ['assets/shop.js']"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/rs1.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict R-S1 $? "R-S1 v2.7 checker ALARMS: VERIFIED attested while mismatches are named — a verification claim with named mismatches is a contradiction (F-D21 fix)"
mk_record 4 "$WORK/rs1-v4.json" "d['deploy_mismatches'] = ['assets/shop.js']; d['deploy_hosts'][0]['mismatches'] = ['assets/shop.js']"
bash "$V22DIR/check-freshness-v2.2.sh" "$WORK/rs1-v4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict R-S1A $? "R-S1 v2.2 exhibits F-D21 defect: the VERIFIED-with-mismatches record passed (the mismatch lists were never read)"
# Finding 5: JSON booleans in place of the integer counts.
mk_record 9 "$WORK/rs2.json" "d['deploy_files_checked'] = True; d['deploy_expected_files'] = True; d['deploy_hosts'][0]['files_checked'] = True"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/rs2.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict R-S2 $? "R-S2 v2.7 checker ALARMS: JSON booleans used for all three integer counts — strict typing rejects them (F-D21 fix)"
mk_record 4 "$WORK/rs2-v4.json" "d['deploy_files_checked'] = True; d['deploy_expected_files'] = True; d['deploy_hosts'][0]['files_checked'] = True"
bash "$V22DIR/check-freshness-v2.2.sh" "$WORK/rs2-v4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict R-S2A $? "R-S2 v2.2 exhibits F-D21 defect: the boolean-count record passed (bool subclasses int and isinstance waved it through)"
# Finding 6: explicit tree_verification FAIL.
mk_record 9 "$WORK/rs3.json" "d['tree_verification'] = 'FAIL'"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/rs3.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict R-S3 $? "R-S3 v2.7 checker ALARMS: the record attests tree_verification FAIL (F-D21 fix)"
mk_record 4 "$WORK/rs3-v4.json" "d['tree_verification'] = 'FAIL'"
bash "$V22DIR/check-freshness-v2.2.sh" "$WORK/rs3-v4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict R-S3A $? "R-S3 v2.2 exhibits F-D21 defect: the tree_verification FAIL record passed (the field was never read)"
# Companion control: tree_verification missing entirely (ChatGPT's
# exploratory case in MSG-2026-0024, promoted to a required-field
# regression — the field is mandatory in schema /6).
mk_record 9 "$WORK/rs4.json" "del d['tree_verification']"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/rs4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict R-S4 $? "R-S4 v2.7 checker ALARMS: tree_verification is MISSING — the field is required in schema /6 (F-D21)"
mk_record 4 "$WORK/rs4-v4.json" "del d['tree_verification']"
bash "$V22DIR/check-freshness-v2.2.sh" "$WORK/rs4-v4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict R-S4A $? "R-S4 v2.2 exhibits F-D21 defect: the record without tree_verification passed"

echo "--- R-V (F-D22): the verdict stream is consumed completely ---"
SHIM_PYOKALARM="$WORK/shim-pyok-unterminated-alarm"; mkdir -p "$SHIM_PYOKALARM"
printf '#!/usr/bin/env bash\nprintf "OK|fine\\n"\nprintf "ALARM|late verdict, unterminated"\nexit 0\n' > "$SHIM_PYOKALARM/python3"; chmod +x "$SHIM_PYOKALARM/python3"
PATH="$SHIM_PYOKALARM:$PATH" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/rh4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict R-V1 $? "R-V1 v2.7 checker ALARMS: validator printed OK then an UNTERMINATED ALARM — the partial final line is consumed and validated, never discarded (F-D22 fix)"
mk_record 4 "$WORK/rv-v4.json"
PATH="$SHIM_PYOKALARM:$PATH" \
  bash "$V22DIR/check-freshness-v2.2.sh" "$WORK/rv-v4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict R-V1A $? "R-V1 v2.2 exhibits F-D22 defect: the unterminated ALARM was discarded by the read loop and the checker exited 0"
SHIM_PYOKGARB="$WORK/shim-pyok-unterminated-garbage"; mkdir -p "$SHIM_PYOKGARB"
printf '#!/usr/bin/env bash\nprintf "OK|fine\\n"\nprintf "unterminated garbage"\nexit 0\n' > "$SHIM_PYOKGARB/python3"; chmod +x "$SHIM_PYOKGARB/python3"
PATH="$SHIM_PYOKGARB:$PATH" \
  bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/rh4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict R-V2 $? "R-V2 v2.7 checker ALARMS: validator printed OK then UNTERMINATED GARBAGE (F-D22 fix)"
PATH="$SHIM_PYOKGARB:$PATH" \
  bash "$V22DIR/check-freshness-v2.2.sh" "$WORK/rv-v4.json" > /dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict R-V2A $? "R-V2 v2.2 exhibits F-D22 defect: the unterminated garbage was discarded and the checker exited 0"

echo "--- R-A (F-D23): the approvals registry — strict grammar, real containment ---"
# A v2.2 runner for the defect proofs. It never writes registry
# entries: the fixtures below place their own crafted entries.
run_v22_proof() { # run_v22_proof <preview_dir> <source_url> <approved_sha> <approval_ref>
  (cd "$1" && SOURCE_URL="$2" SOURCE_BRANCH=main APPROVED_SHA="$3" APPROVAL_REF="$4" \
     APPROVALS_DIR="$APPROVALS_DIR_TEST" \
     DEPLOY_BASE_URL="" \
     DEPLOY_POLL_ATTEMPTS=2 DEPLOY_POLL_INTERVAL=1 \
     bash "$V22DIR/sync-v2.2.sh") > "$WORK/last-run.log" 2>&1
  return $?
}
write_raw_entry() { # write_raw_entry <ref> <content (\n / \t escapes via %b)>
  mkdir -p "$APPROVALS_DIR_TEST"
  printf '%b' "$2" > "$APPROVALS_DIR_TEST/$1.approval"
}
# Finding 9: duplicate status fields — ACTIVE first, REVOKED second.
make_source src-ra1 "RA1"
RA1_SHA="$SRC_OUT"
RA1_REF="MSG-2026-9020-DUPSTATUS"
write_raw_entry "$RA1_REF" "record: $RA1_REF\napproved_sha: $RA1_SHA\napprover: sync-test-approver\nstatus: ACTIVE\nstatus: REVOKED\n"
fresh_preview ra1-v23
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
V26_SKIP_APPROVAL_ENTRY=1 \
  run_v26 "$PV_WORK" "$WORK/src-ra1" "$RA1_SHA" "" "$RA1_REF"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ] \
  && grep -q 'F-D23' "$WORK/last-run.log"; }
verdict R-A1 $? "R-A1 v2.7 refuses an entry with a DUPLICATE status field (ACTIVE then REVOKED) — target untouched (F-D23 fix)"
fresh_preview ra1-v22
run_v22_proof "$PV_WORK" "$WORK/src-ra1" "$RA1_SHA" "$RA1_REF"; RC=$?
[ $RC -eq 0 ]; verdict R-A1A $? "R-A1 v2.2 exhibits F-D23 defect: the duplicate-status entry passed as ACTIVE (first-match parse) and the sync published"
# Finding 10: whitespace-only approver (a lone tab).
make_source src-ra2 "RA2"
RA2_SHA="$SRC_OUT"
RA2_REF="MSG-2026-9021-TABAPPROVER"
write_raw_entry "$RA2_REF" "record: $RA2_REF\napproved_sha: $RA2_SHA\napprover: \t\nstatus: ACTIVE\n"
fresh_preview ra2-v23
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
V26_SKIP_APPROVAL_ENTRY=1 \
  run_v26 "$PV_WORK" "$WORK/src-ra2" "$RA2_SHA" "" "$RA2_REF"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ] \
  && grep -q 'names no approver' "$WORK/last-run.log"; }
verdict R-A2 $? "R-A2 v2.7 refuses a WHITESPACE-ONLY approver (a lone tab trims to empty — an anonymous approval) — target untouched (F-D23 fix)"
fresh_preview ra2-v22
run_v22_proof "$PV_WORK" "$WORK/src-ra2" "$RA2_SHA" "$RA2_REF"; RC=$?
[ $RC -eq 0 ]; verdict R-A2A $? "R-A2 v2.2 exhibits F-D23 defect: the tab-only approver counted as a named approver and the sync published"
# Finding 11: the reference escapes the registry root to a planted file.
make_source src-ra3 "RA3"
RA3_SHA="$SRC_OUT"
RA3_REF="MSG-ESC/../../outside"
mkdir -p "$APPROVALS_DIR_TEST/MSG-ESC"
printf 'record: %s\napproved_sha: %s\napprover: sync-test-approver\nstatus: ACTIVE\n' "$RA3_REF" "$RA3_SHA" > "$WORK/outside.approval"
fresh_preview ra3-v23
HB="$(git -C "$PV_WORK" rev-parse HEAD)"; HM="$(manifest "$PV_WORK/public")"
V26_SKIP_APPROVAL_ENTRY=1 \
  run_v26 "$PV_WORK" "$WORK/src-ra3" "$RA3_SHA" "" "$RA3_REF"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && [ "$HM" = "$(manifest "$PV_WORK/public")" ] \
  && grep -q 'F-D23' "$WORK/last-run.log"; }
verdict R-A3 $? "R-A3 v2.7 refuses an approval reference that resolves OUTSIDE the registry root (canonical containment) — target untouched (F-D23 fix)"
fresh_preview ra3-v22
run_v22_proof "$PV_WORK" "$WORK/src-ra3" "$RA3_SHA" "$RA3_REF"; RC=$?
[ $RC -eq 0 ]; verdict R-A3A $? "R-A3 v2.2 exhibits F-D23 defect: the escaping reference resolved to the planted outside file and the sync published"

fi

if want G; then
echo
echo "=================================================================="
echo "V24 — regressions for the CG-V23 register (MSG-2026-0030 §5;"
echo "publisher evaluation round4/CG-V23-PUBLISHER-EVALUATION.md)"
echo "=================================================================="

# Helpers local to this suite.
run_v23_proof() { # run_v23_proof <preview_dir> <source_url> <approved_sha> <approval_ref>
  (cd "$1" && SOURCE_URL="$2" APPROVED_SHA="$3" \
    APPROVAL_REF="$4" APPROVALS_DIR="$APPROVALS_DIR_TEST" \
    DEPLOY_BASE_URL="" DEPLOY_BASE_URLS="" \
    bash "$V23DIR/sync-v2.3.sh") > "$WORK/last-run.log" 2>&1
}
mk_raw_record() { # mk_raw_record <out> <ver 5|7> <base|duptop|dupnest>
  python3 - "$1" "$2" "$3" <<'PYEOF'
import json, sys
from datetime import datetime, timezone
out, ver, variant = sys.argv[1], int(sys.argv[2]), sys.argv[3]
now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
SHA = "a" * 40
pairs = [
    ("tool", "geaexsmp-preview-sync"),
    ("version", ver),
    ("schema", "geaexsmp-sync-status/%d" % ver),
    ("run_utc", now),
    ("last_attempt_utc", now),
    ("last_successful_push_utc", now),
    ("last_verified_deploy_utc", now),
    ("result", "SUCCESS"),
    ("source_url", "https://github.com/calvinjohnssr/Geaex.github.io.git"),
    ("source_branch", "main"),
    ("source_sha", SHA),
    ("approved_sha", SHA),
    ("approval_ref", "MSG-2026-0000-TEST"),
    ("pushed_commit", SHA),
    ("deployed_source_sha", SHA),
    ("deploy_status", "VERIFIED"),
    ("deploy_scope", "FULL_TREE"),
    ("deploy_files_checked", 15),
    ("deploy_mismatches", []),
    ("tree_verification", "PASS"),
    ("deploy_base_url", "https://preview.geaexsmp.net"),
    ("approval_verified", True),
    ("deploy_expected_files", 15),
]
if variant == "duptop":
    # Forged duplicates FIRST: a compliant consumer sees approval
    # REFUSED and a FAILED tree check; a last-wins parser reads the
    # later clean values and accepts. (Publisher fixture cg03.)
    pairs = [("approval_verified", False),
             ("tree_verification", "FAIL")] + pairs
host_pairs = [("base_url", "https://preview.geaexsmp.net"),
              ("deploy_status", "VERIFIED"),
              ("files_checked", 15),
              ("mismatches", [])]
if variant == "dupnest":
    # Same construction one level down. (Publisher fixture cg04.)
    host_pairs = [("deploy_status", "FAILED")] + host_pairs
def dump_pairs(pl):
    return "{" + ", ".join(json.dumps(k) + ": " + json.dumps(v)
                           for k, v in pl) + "}"
body = dump_pairs(pairs)
body = body[:-1] + ', "deploy_hosts": [' + dump_pairs(host_pairs) + "]}"
open(out, "w", encoding="utf-8").write(body + "\n")
PYEOF
}

# A genuine v2.7 record (deploy SKIPPED) for the checker fixtures.
make_source src-g "G-V24"
G_SHA="$SRC_OUT"
fresh_preview g-base
run_v26 "$PV_WORK" "$WORK/src-g" "$G_SHA"; RC=$?
[ $RC -eq 0 ] && cp "$PV_WORK/sync-status.json" "$WORK/g-good.json"
echo "[G] genuine v2.7 record: $WORK/g-good.json"

echo "--- G-01/G-02 (F-D27): trusted-config validation (CG-V23-01, 02) ---"
CFG_DUP="$WORK/cfg-dup.txt"
printf 'https://calvinjohnssr.github.io/Geaex.github.io/\nhttps://calvinjohnssr.github.io/Geaex.github.io/\nhttps://preview.geaexsmp.net\n' > "$CFG_DUP"
PAIR_MUT="d['deploy_hosts'] = [{'base_url': 'https://calvinjohnssr.github.io/Geaex.github.io/', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}, {'base_url': 'https://preview.geaexsmp.net', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
mk_record 9 "$WORK/g01.json" "$PAIR_MUT"
EXPECTED_HOSTS_FILE="$CFG_DUP" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/g01.json" 900 > "$WORK/g01.out" 2>&1; RC=$?
{ [ $RC -ne 0 ] && grep -q 'F-D27' "$WORK/g01.out"; }
verdict G-01 $? "G-01 v2.7 alarms on a DUPLICATED trusted-config entry (F-D27 fix; CG-V23-01 hardening — set semantics already prevented substitution)"
mk_record 5 "$WORK/g01a.json" "$PAIR_MUT"
EXPECTED_HOSTS_FILE="$CFG_DUP" bash "$V23DIR/check-freshness-v2.3.sh" "$WORK/g01a.json" 900 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict G-01A $? "G-01A v2.3 accepts the duplicated trusted config silently (the CG-V23-01 observation; no substitution occurred — publisher-refuted as a false success, hardened anyway)"
CFG_DUPONLY="$WORK/cfg-duponly.txt"
printf 'https://preview.geaexsmp.net\nhttps://preview.geaexsmp.net\n' > "$CFG_DUPONLY"
mk_record 9 "$WORK/g01b.json"
EXPECTED_HOSTS_FILE="$CFG_DUPONLY" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/g01b.json" 900 > "$WORK/g01b.out" 2>&1; RC=$?
{ [ $RC -ne 0 ] && grep -q 'F-D27' "$WORK/g01b.out"; }
verdict G-01B $? "G-01B v2.7 alarms when the config's ONLY host is listed twice (the governance case: config = duplicates of one host)"
mk_record 5 "$WORK/g01c.json"
EXPECTED_HOSTS_FILE="$CFG_DUPONLY" bash "$V23DIR/check-freshness-v2.3.sh" "$WORK/g01c.json" 900 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict G-01C $? "G-01C v2.3 exits 0 on the duplicates-only config (set collapse hid the duplication)"
CFG_BAD="$WORK/cfg-bad.txt"
printf 'https://calvinjohnssr.github.io/Geaex.github.io/\nhttps://preview.geaexsmp.net\nnot-a-url\n' > "$CFG_BAD"
TRIPLE_MUT="d['deploy_hosts'] = [{'base_url': 'https://calvinjohnssr.github.io/Geaex.github.io/', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}, {'base_url': 'https://preview.geaexsmp.net', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}, {'base_url': 'not-a-url', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
mk_record 9 "$WORK/g02.json" "$TRIPLE_MUT"
EXPECTED_HOSTS_FILE="$CFG_BAD" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/g02.json" 900 > "$WORK/g02.out" 2>&1; RC=$?
{ [ $RC -ne 0 ] && grep -q 'F-D27' "$WORK/g02.out"; }
verdict G-02 $? "G-02 v2.7 alarms on a malformed trusted-config entry ('not-a-url') even when the attestation mirrors it (F-D27 fix; CG-V23-02)"
mk_record 5 "$WORK/g02a.json" "$TRIPLE_MUT"
EXPECTED_HOSTS_FILE="$CFG_BAD" bash "$V23DIR/check-freshness-v2.3.sh" "$WORK/g02a.json" 900 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict G-02A $? "G-02A v2.3 exits 0 when config and attestation mirror the same malformed value (no well-formedness validation existed; CG-V23-02)"

echo "--- G-03/G-04 (F-D24): duplicate JSON keys rejected recursively (CG-V23-03, 04) ---"
mk_raw_record "$WORK/g03.json" 7 duptop
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/g03.json" 900 > "$WORK/g03.out" 2>&1; RC=$?
{ [ $RC -ne 0 ] && grep -q 'F-D24' "$WORK/g03.out"; }
verdict G-03 $? "G-03 v2.7 alarms on duplicate top-level keys (forged approval_verified/tree_verification first, clean values later) (F-D24 fix)"
mk_raw_record "$WORK/g03a.json" 5 duptop
bash "$V23DIR/check-freshness-v2.3.sh" "$WORK/g03a.json" 900 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict G-03A $? "G-03A v2.3 exhibits F-D24: last-value-wins parsing reads the forged record as fully valid and exits 0 (publisher fixture cg03)"
mk_raw_record "$WORK/g04.json" 7 dupnest
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/g04.json" 900 > "$WORK/g04.out" 2>&1; RC=$?
{ [ $RC -ne 0 ] && grep -q 'F-D24' "$WORK/g04.out"; }
verdict G-04 $? "G-04 v2.7 alarms on duplicate keys NESTED in deploy_hosts[0] (rejection is recursive) (F-D24 fix)"
mk_raw_record "$WORK/g04a.json" 5 dupnest
bash "$V23DIR/check-freshness-v2.3.sh" "$WORK/g04a.json" 900 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict G-04A $? "G-04A v2.3 exhibits F-D24 nested: the FAILED-first host reads VERIFIED under last-wins and exits 0 (publisher fixture cg04)"

echo "--- G-05 (F-D28): verdict-stream raw bytes validated (CG-V23-05) ---"
SHIM_NUL_DIR="$WORK/shim-pynul"; mkdir -p "$SHIM_NUL_DIR"
printf '#!/usr/bin/env bash\nprintf "OK|fi\\000ne\\n"\nexit 0\n' > "$SHIM_NUL_DIR/python3"
chmod +x "$SHIM_NUL_DIR/python3"
PATH="$SHIM_NUL_DIR:$PATH" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/g-good.json" > "$WORK/g05.out" 2>&1; RC=$?
{ [ $RC -ne 0 ] && grep -q 'F-D28' "$WORK/g05.out"; }
verdict G-05 $? "G-05 v2.7 alarms on a NUL byte inside the validator's verdict line (raw-byte gate runs before verdict parsing) (F-D28 fix)"
mk_record 5 "$WORK/g05a.json"
PATH="$SHIM_NUL_DIR:$PATH" bash "$V23DIR/check-freshness-v2.3.sh" "$WORK/g05a.json" >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict G-05A $? "G-05A v2.3 exhibits the CG-V23-05 acceptance: bash read deletes the NUL and the checker reports the record OK (in-line construction; the publisher's shim construction differed — see TEST-REPORT-8)"

echo "--- G-06 (F-D25): approval receipt parsed byte-exactly (CG-V23-06) ---"
printf 'record: g06-nul-status\napproved_sha: %s\napprover: sync-test-approver\nstatus: ACT\000IVE\n' "$G_SHA" > "$APPROVALS_DIR_TEST/g06-nul-status.approval"
fresh_preview g06a
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
V26_SKIP_APPROVAL_ENTRY=1 run_v26 "$PV_WORK" "$WORK/src-g" "$G_SHA" "" "g06-nul-status"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && grep -q 'F-D25' "$WORK/last-run.log"; }
verdict G-06 $? "G-06 v2.7 refuses a receipt whose status carries a NUL byte (ACT\\0IVE) at the byte gate — target untouched (F-D25 fix)"
fresh_preview g06a-proof
run_v23_proof "$PV_WORK" "file://$WORK/no-such-repo" "$G_SHA" "g06-nul-status"; RC=$?
grep -q 'Approval gate inputs OK' "$WORK/last-run.log"
verdict G-06A $? "G-06A v2.3 exhibits F-D25: bash read deleted the NUL, ACT\\0IVE passed the grammar, and the approval gate PASSED (the run then failed only at the deliberately nonexistent source fetch)"
{ printf 'record: g06-nul-sha\napproved_sha: %s' "${G_SHA:0:20}"; printf '\000'; printf '%s\napprover: sync-test-approver\nstatus: ACTIVE\n' "${G_SHA:20}"; } > "$APPROVALS_DIR_TEST/g06-nul-sha.approval"
fresh_preview g06b
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
V26_SKIP_APPROVAL_ENTRY=1 run_v26 "$PV_WORK" "$WORK/src-g" "$G_SHA" "" "g06-nul-sha"; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && grep -q 'F-D25' "$WORK/last-run.log"; }
verdict G-06B $? "G-06B v2.7 refuses a receipt whose approved_sha carries an embedded NUL at the byte gate — target untouched (F-D25 fix)"
fresh_preview g06b-proof
run_v23_proof "$PV_WORK" "file://$WORK/no-such-repo" "$G_SHA" "g06-nul-sha"; RC=$?
grep -q 'Approval gate inputs OK' "$WORK/last-run.log"
verdict G-06C $? "G-06C v2.3 exhibits F-D25 in approved_sha: NUL deletion made the planted value byte-equal to the dispatched SHA and the gate PASSED"

echo "--- G-07: registry containment via intermediate symlink (CG-V23-07 control) ---"
G07_REG="$WORK/g07-registry"; mkdir -p "$G07_REG" "$WORK/g07-outside"
printf 'record: sub/evil\napproved_sha: %s\napprover: sync-test-approver\nstatus: ACTIVE\n' "$G_SHA" > "$WORK/g07-outside/evil.approval"
ln -s "$WORK/g07-outside" "$G07_REG/sub"
fresh_preview g07
HB="$(git -C "$PV_WORK" rev-parse HEAD)"
(cd "$PV_WORK" && SOURCE_URL="$WORK/src-g" APPROVED_SHA="$G_SHA" \
  APPROVAL_REF="sub/evil" APPROVALS_DIR="$G07_REG" \
  DEPLOY_BASE_URL="" DEPLOY_BASE_URLS="" \
  bash "$V27DIR/sync-v2.7.sh") > "$WORK/g07.log" 2>&1; RC=$?
{ [ $RC -ne 0 ] && [ "$HB" = "$(git -C "$PV_WORK" rev-parse HEAD)" ] && grep -q 'F-D23' "$WORK/g07.log"; }
verdict G-07 $? "G-07 v2.7 refuses a reference escaping the registry through an INTERMEDIATE symlinked directory (canonical containment, extends R-A3)"
fresh_preview g07-proof
(cd "$PV_WORK" && SOURCE_URL="$WORK/src-g" APPROVED_SHA="$G_SHA" \
  APPROVAL_REF="sub/evil" APPROVALS_DIR="$G07_REG" \
  DEPLOY_BASE_URL="" DEPLOY_BASE_URLS="" \
  bash "$V23DIR/sync-v2.3.sh") > "$WORK/g07a.log" 2>&1; RC=$?
{ [ $RC -ne 0 ] && grep -q 'F-D23' "$WORK/g07a.log"; }
verdict G-07A $? "G-07A v2.3 also refuses the intermediate-symlink escape (carried behavior — CG-V23-07 refuted by test on both versions; no delta claimed)"

echo "--- G-08 (F-D26): manifest path-to-URL bijection (CG-V23-08) ---"
G08_DIR="$WORK/g08-serve"; mkdir -p "$G08_DIR"
printf '<html><body>space page</body></html>\n' > "$G08_DIR/a b.html"
printf '<html><body>index page</body></html>\n' > "$G08_DIR/index.html"
AB_HASH="$(sha256sum "$G08_DIR/a b.html" | cut -d' ' -f1)"
IDX_HASH="$(sha256sum "$G08_DIR/index.html" | cut -d' ' -f1)"
printf '%s  ./index.html\n' "$IDX_HASH" > "$WORK/g08-dotidx.manifest"
printf '%s  a%%20b.html\n' "$AB_HASH" > "$WORK/g08-pct.manifest"
printf '%s  a b.html\n' "$AB_HASH" > "$WORK/g08-space.manifest"
python3 -m http.server 18093 --bind 127.0.0.1 --directory "$G08_DIR" >/dev/null 2>&1 &
G08_PID=$!
http_ready "http://127.0.0.1:18093" "index.html" "$IDX_HASH"
DEPLOY_POLL_ATTEMPTS=3 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "http://127.0.0.1:18093" "$WORK/g08-dotidx.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 2 ]; verdict G-08 $? "G-08 v2.7 rejects the non-canonical manifest path ./index.html as a usage error (exit 2) before any fetch (F-D26 fix)"
DEPLOY_POLL_ATTEMPTS=3 DEPLOY_POLL_INTERVAL=0 bash "$V23DIR/verify-deploy-v2.3.sh" "http://127.0.0.1:18093" "$WORK/g08-dotidx.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict G-08A $? "G-08A v2.3 exhibits F-D26 (suffix class): ./index.html was verified against the directory resource and exited 0"
DEPLOY_POLL_ATTEMPTS=3 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "http://127.0.0.1:18093" "$WORK/g08-pct.manifest" "$WORK/g08b.out" 1 >/dev/null 2>&1; RC=$?
{ [ $RC -eq 1 ] && grep -q '404' "$WORK/g08b.out"; }
verdict G-08B $? "G-08B v2.7 fetches the percent-encoded name literally (a%2520b.html) and reports an honest HTTP 404 mismatch — the alias no longer verifies (F-D26 fix)"
DEPLOY_POLL_ATTEMPTS=3 DEPLOY_POLL_INTERVAL=0 bash "$V23DIR/verify-deploy-v2.3.sh" "http://127.0.0.1:18093" "$WORK/g08-pct.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict G-08C $? "G-08C v2.3 exhibits F-D26 (percent class, publisher fixture cg08e2): a%20b.html was 'verified' against a b.html's bytes without ever being fetched"
DEPLOY_POLL_ATTEMPTS=3 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "http://127.0.0.1:18093" "$WORK/g08-space.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict G-08D $? "G-08D v2.7 verifies a space-named file correctly (fetched as a%20b.html) — the mirror-image availability gap is closed (F-D26 fix)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V23DIR/verify-deploy-v2.3.sh" "http://127.0.0.1:18093" "$WORK/g08-space.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict G-08E $? "G-08E v2.3 could not verify space-named files at all (curl URL error, exit 1) — the availability half of F-D26"
kill "$G08_PID" 2>/dev/null

echo "--- G-09 (F-D29): polling parameters validated (CG-V23-09) ---"
DEPLOY_POLL_ATTEMPTS=abc bash "$V27DIR/verify-deploy-v2.7.sh" "http://127.0.0.1:18093" "$WORK/g08-space.manifest" "" 1 > "$WORK/g09.out" 2>&1; RC=$?
{ [ $RC -eq 2 ] && grep -q 'F-D29' "$WORK/g09.out"; }
verdict G-09 $? "G-09 v2.7 rejects DEPLOY_POLL_ATTEMPTS=abc as a clean usage error (exit 2, F-D29) — no integer-expression crash (F-D29 fix)"
DEPLOY_POLL_ATTEMPTS=abc bash "$V23DIR/verify-deploy-v2.3.sh" "http://127.0.0.1:18093" "$WORK/g08-space.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict G-09A $? "G-09A v2.3 exhibits the CG-V23-09 crash shape: 'integer expression expected', zero requests, verifier exit 1"
bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/g-good.json" "" > "$WORK/g09b.out" 2>&1; RC=$?
{ [ $RC -eq 2 ] && grep -q 'F-D29' "$WORK/g09b.out"; }
verdict G-09B $? "G-09B v2.7 rejects an empty max_age argument as a clean usage error (exit 2, F-D29)"
bash "$V23DIR/check-freshness-v2.3.sh" "$WORK/g-good.json" "" >/dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict G-09C $? "G-09C v2.3 takes the empty max_age into the validator and alarms via a Python ValueError traceback (exit 1, no usage message)"

echo "--- G-10 (F-D30): interrupted-push recovery, K-series (CG-V23-10) ---"
KSHIM_DIR="$WORK/kshim"; mkdir -p "$KSHIM_DIR"
cat > "$KSHIM_DIR/git" <<'SHIM'
#!/usr/bin/env bash
if [ "${1:-}" = "push" ]; then
  n="$(cat "$KILL_STATE" 2>/dev/null || echo 0)"; n=$((n+1)); echo "$n" > "$KILL_STATE"
  case "${KILL_MODE:-}:$n" in
    hang-first:1) sleep 60 ;;
    land-hang:1) /usr/bin/git "$@"; sleep 60 ;;
    hang-second:2) sleep 60 ;;
  esac
fi
exec /usr/bin/git "$@"
SHIM
chmod +x "$KSHIM_DIR/git"
run_killed() { # run_killed <mode> <script> — sync against $PV_WORK/src-g, SIGKILLed at the mode's push boundary
  local mode="$1" script="$2" want_n=1 i=0 pid
  local before_head="$(git -C "$PV_REMOTE" rev-parse refs/heads/main)"
  [ "$mode" = "hang-second" ] && want_n=2
  echo 0 > "$WORK/kstate"
  write_approval_entry "k-run" "$G_SHA" "ACTIVE" "sync-test-approver"
  ( cd "$PV_WORK" && exec setsid env PATH="$KSHIM_DIR:$PATH" \
      KILL_MODE="$mode" KILL_STATE="$WORK/kstate" \
      SOURCE_URL="$WORK/src-g" APPROVED_SHA="$G_SHA" \
      APPROVAL_REF="k-run" APPROVALS_DIR="$APPROVALS_DIR_TEST" \
      DEPLOY_BASE_URL="" DEPLOY_BASE_URLS="" \
      DEPLOY_POLL_ATTEMPTS=2 DEPLOY_POLL_INTERVAL=0 \
      bash "$script" ) > "$WORK/k-run.log" 2>&1 &
  pid=$!
  while [ $i -lt 80 ]; do
    [ "$(cat "$WORK/kstate" 2>/dev/null || echo 0)" -ge "$want_n" ] && break
    sleep 0.25; i=$((i+1))
  done
  if [ "$mode" = "land-hang" ]; then
    # The shim delegates the push and THEN hangs; the delegated
    # push itself can take seconds (the git wrapper is slow), so
    # wait until the remote ref actually moves before killing —
    # killing mid-push would test hang-first, not land-hang.
    i=0
    while [ $i -lt 80 ]; do
      [ "$(git -C "$PV_REMOTE" rev-parse refs/heads/main)" != "$before_head" ] && break
      sleep 0.25; i=$((i+1))
    done
  fi
  sleep 1
  kill -KILL "-$pid" 2>/dev/null || kill -KILL "$pid" 2>/dev/null
  wait "$pid" 2>/dev/null
  return 0
}
run_restart() { # run_restart <script> [label] — plain re-run against $PV_WORK
  write_approval_entry "k-run" "$G_SHA" "ACTIVE" "sync-test-approver"
  (cd "$PV_WORK" && SOURCE_URL="$WORK/src-g" APPROVED_SHA="$G_SHA" \
    APPROVAL_REF="k-run" APPROVALS_DIR="$APPROVALS_DIR_TEST" \
    DEPLOY_BASE_URL="" DEPLOY_BASE_URLS="" \
    DEPLOY_POLL_ATTEMPTS=2 DEPLOY_POLL_INTERVAL=0 \
    bash "$1") > "$WORK/k-restart.log" 2>&1
  local rc=$?
  [ -n "${2:-}" ] && cp "$WORK/k-restart.log" "$WORK/k-restart-$2.log"
  return $rc
}
remote_record() { git -C "$PV_REMOTE" show refs/heads/main:sync-status.json 2>/dev/null; }
remote_has_record() { git -C "$PV_REMOTE" cat-file -e refs/heads/main:sync-status.json 2>/dev/null; }
remote_tree_matches() { # remote public/ == src-g public/
  local dest="$WORK/remote-tree-$1"
  rm -rf "$dest"; mkdir -p "$dest"
  git -C "$PV_REMOTE" archive refs/heads/main public | tar -x -C "$dest"
  diff <(manifest "$WORK/src-g/public") <(manifest "$dest/public") > /dev/null
}
# K1 against v2.7: killed during the content push (nothing landed).
fresh_preview gk1
GK_BEFORE="$(git -C "$PV_REMOTE" rev-parse refs/heads/main)"
run_killed hang-first "$V27DIR/sync-v2.7.sh"
{ [ "$(git -C "$PV_REMOTE" rev-parse refs/heads/main)" = "$GK_BEFORE" ] && ! remote_has_record; }
verdict G-10 $? "G-10 K1 (v2.7): SIGKILL during the content push — remote HEAD unchanged and no status record exists (boundary B1-not-landed: no false attestation)"
run_restart "$V27DIR/sync-v2.7.sh" gk1-r1; GK_RC1=$?
remote_record > "$WORK/gk1-rec1.json"
{ [ $GK_RC1 -eq 3 ] && grep -q '"result": "PARTIAL"' "$WORK/gk1-rec1.json" && grep -q '"tree_verification": "FAIL"' "$WORK/gk1-rec1.json"; }
GK_P1=$?
run_restart "$V27DIR/sync-v2.7.sh" gk1-r2; GK_RC2=$?
remote_record > "$WORK/gk1-rec2.json"
{ [ $GK_P1 -eq 0 ] && [ $GK_RC2 -eq 0 ] && remote_tree_matches k1 \
  && bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/gk1-rec2.json" >/dev/null 2>&1; }
verdict G-10A $? "G-10A K1 recovery (v2.7): restart 1 lands an honest PARTIAL/FAIL heartbeat (exit 3, carries the stranded commit); restart 2 converges green with a checker-clean record (F-D30 expected state)"
# K2 against v2.7: content push landed, client killed before learning.
fresh_preview gk2
run_killed land-hang "$V27DIR/sync-v2.7.sh"
{ remote_tree_matches k2 && ! remote_has_record; }
GK_P2=$?
run_restart "$V27DIR/sync-v2.7.sh" gk2-r1; GK_RC3=$?
remote_record > "$WORK/gk2-rec1.json"
# Two honest restart paths exist at B2 (FRESHNESS-SPEC, boundary
# B2): if the kill landed after the push completed, restart 1
# takes the NO_CHANGE path and is green at once; if it landed
# mid-transfer, restart 1 re-runs the full path and its whole-tree
# stage 4 honestly PARTIAL/FAILs on the preview repo's own root
# files (public/ identical), and restart 2 converges. Either is
# a pass; a false attestation in either is not.
if [ $GK_RC3 -eq 0 ]; then
  { grep -q '"tree_verification": "PASS"' "$WORK/gk2-rec1.json" \
    && bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/gk2-rec1.json" >/dev/null 2>&1; }
  GK_P5=$?
elif [ $GK_RC3 -eq 3 ]; then
  { grep -q '"result": "PARTIAL"' "$WORK/gk2-rec1.json" && grep -q '"tree_verification": "FAIL"' "$WORK/gk2-rec1.json"; }
  GK_P5=$?
  run_restart "$V27DIR/sync-v2.7.sh" gk2-r2; GK_RC6=$?
  remote_record > "$WORK/gk2-rec.json"
  { [ $GK_P5 -eq 0 ] && [ $GK_RC6 -eq 0 ] \
    && bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/gk2-rec.json" >/dev/null 2>&1; }
  GK_P5=$?
else
  GK_P5=1
fi
{ [ $GK_P2 -eq 0 ] && [ $GK_P5 -eq 0 ]; }
verdict G-10B $? "G-10B K2 (v2.7): push landed but unacknowledged (boundary B2) — remote tree is the approved tree with NO record; the restart converges green in one restart (kill after completion, NO_CHANGE path) or two (kill mid-transfer: an honest PARTIAL/FAIL on the whole-tree stage-4 comparison first) — never a false attestation (F-D30)"
# K3 against v2.7: killed during the heartbeat push.
fresh_preview gk3
run_killed hang-second "$V27DIR/sync-v2.7.sh"
{ remote_tree_matches k3 && ! remote_has_record; }
GK_P3=$?
run_restart "$V27DIR/sync-v2.7.sh" gk3-r1; GK_RC4=$?
remote_record > "$WORK/gk3-rec.json"
{ [ $GK_P3 -eq 0 ] && [ $GK_RC4 -eq 0 ] \
  && bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/gk3-rec.json" >/dev/null 2>&1; }
verdict G-10C $? "G-10C K3 (v2.7): SIGKILL during the heartbeat push (boundary B3) — remote state identical in shape to B2; one restart converges green (F-D30)"
# K1 against v2.3: the carried behavior (defect-era control).
fresh_preview gk1v23
GK_BEFORE="$(git -C "$PV_REMOTE" rev-parse refs/heads/main)"
run_killed hang-first "$V23DIR/sync-v2.3.sh"
{ [ "$(git -C "$PV_REMOTE" rev-parse refs/heads/main)" = "$GK_BEFORE" ] && ! remote_has_record; }
GK_P4=$?
run_restart "$V23DIR/sync-v2.3.sh" gk1v23-r1; GK_RC5=$?
remote_record > "$WORK/gk1v23-rec.json"
{ [ $GK_P4 -eq 0 ] && [ $GK_RC5 -eq 3 ] && grep -q '"result": "PARTIAL"' "$WORK/gk1v23-rec.json"; }
verdict G-10D $? "G-10D K1 against v2.3 shows the same boundary behavior (no false attestation; honest PARTIAL on restart 1) — F-D30 is a specification + fixture closure, not a mechanism change"
fi

if want H; then
echo
echo "=================================================================="
echo "V25 — regressions for ChatGPT's v2.4 findings F-D31..F-D35"
echo "(MSG-2026-0042; publisher evaluation round4/CG-V24-PUBLISHER-EVALUATION.md)"
echo "=================================================================="

# Verifier fixtures: a two-level served tree — the base URL names
# $WORK/h-serve/site and its PARENT resource is a real file, so a
# ".." manifest entry has something outside the tree to resolve
# to (the CG-V24 I15 construction).
H_DIR="$WORK/h-serve"; mkdir -p "$H_DIR/site"
printf '<html><body>parent resource</body></html>\n' > "$H_DIR/index.html"
printf '<html><body>site index</body></html>\n' > "$H_DIR/site/index.html"
H_UTF8_NAME="$(printf 'caf\303\251.html')"
printf '<html><body>utf8 page</body></html>\n' > "$H_DIR/site/$H_UTF8_NAME"
H_SITE_HASH="$(sha256sum "$H_DIR/site/index.html" | cut -d' ' -f1)"
H_PARENT_HASH="$(sha256sum "$H_DIR/index.html" | cut -d' ' -f1)"
H_UTF8_HASH="$(sha256sum "$H_DIR/site/$H_UTF8_NAME" | cut -d' ' -f1)"
printf '%s  index.html\n' "$H_SITE_HASH" > "$WORK/h-good.manifest"
printf '0000000000000000000000000000000000000000000000000000000000000000  index.html\n' > "$WORK/h-mismatch.manifest"
{ printf '%.10s' "$H_SITE_HASH"; printf '\000'; printf '%s  index.html\n' "${H_SITE_HASH:10}"; } > "$WORK/h-nul-digest.manifest"
{ printf '%s  ind' "$H_SITE_HASH"; printf '\000'; printf 'ex.html\n'; } > "$WORK/h-nul-name.manifest"
printf '%s  ..\n' "$H_PARENT_HASH" > "$WORK/h-dotdot.manifest"
printf '%s  assets//style.css\n' "$H_SITE_HASH" > "$WORK/h-emptyseg.manifest"
printf '%s  assets/../index.html\n' "$H_SITE_HASH" > "$WORK/h-dotdotseg.manifest"
printf '%s  %s\n' "$H_UTF8_HASH" "$H_UTF8_NAME" > "$WORK/h-utf8.manifest"
python3 -m http.server 18092 --bind 127.0.0.1 --directory "$H_DIR" >/dev/null 2>&1 &
H_PID=$!
http_ready "http://127.0.0.1:18092" "index.html" "$(sha256sum "$H_DIR/index.html" | cut -d' ' -f1)"
H_BASE="http://127.0.0.1:18092/site"

echo "--- H-01/H-02 (F-D31): manifest raw-byte gate (CG-V24 I06/I07) ---"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-nul-digest.manifest" "" 1 > "$WORK/h01.out" 2>&1; RC=$?
{ [ $RC -eq 2 ] && grep -q 'F-D31' "$WORK/h01.out"; }
verdict H-01 $? "H-01 v2.7 refuses a manifest whose DIGEST carries a NUL byte at the raw-byte gate (exit 2, before any parsing or fetch) (F-D31 fix)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V24DIR/verify-deploy-v2.4.sh" "$H_BASE" "$WORK/h-nul-digest.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict H-01A $? "H-01A v2.4 exhibits F-D31 (digest class): bash read deleted the NUL and the contaminated digest 'verified' (exit 0)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-nul-name.manifest" "" 1 > "$WORK/h02.out" 2>&1; RC=$?
{ [ $RC -eq 2 ] && grep -q 'F-D31' "$WORK/h02.out"; }
verdict H-02 $? "H-02 v2.7 refuses a manifest whose FILENAME carries a NUL byte at the raw-byte gate (exit 2) (F-D31 fix)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V24DIR/verify-deploy-v2.4.sh" "$H_BASE" "$WORK/h-nul-name.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict H-02A $? "H-02A v2.4 exhibits F-D31 (filename class): the NUL-stripped name 'ind-ex.html' was judged as 'index.html' and verified (exit 0)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-good.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict H-03 $? "H-03 v2.7 verifies a clean manifest (control: the byte gate refuses contamination, not manifests)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-utf8.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict H-04 $? "H-04 v2.7 verifies a UTF-8-named file (control: bytes >= 0x80 pass the gate and the byte-wise percent-encoding fetches the name as itself — the documented filename policy is preserved)"

echo "--- H-05 (F-D32): bare '..' manifest path (CG-V24 I15) ---"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-dotdot.manifest" "" 1 > "$WORK/h05.out" 2>&1; RC=$?
{ [ $RC -eq 2 ] && grep -q 'F-D32' "$WORK/h05.out"; }
verdict H-05 $? "H-05 v2.7 refuses the bare '..' manifest path at per-segment validation (exit 2, before any fetch) (F-D32 fix)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V24DIR/verify-deploy-v2.4.sh" "$H_BASE" "$WORK/h-dotdot.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict H-05A $? "H-05A v2.4 exhibits F-D32: '..' matched neither case list, curl resolved \$BASE/.. to the PARENT resource, and the parent's bytes 'verified' the entry (exit 0)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-emptyseg.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 2 ]; verdict H-05B $? "H-05B v2.7 refuses an EMPTY path segment ('assets//style.css') at canonical-path validation (exit 2) (F-D32 carried-form control: the per-segment rule subsumes the carried case lists)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-dotdotseg.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 2 ]; verdict H-05C $? "H-05C v2.7 refuses an EMBEDDED '..' segment ('assets/../index.html') at canonical-path validation (exit 2) (F-D32 carried-form control)"

echo "--- H-06 (F-D33): expected-count overflow (CG-V24 I16) ---"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-good.manifest" "" 18446744073709551617 > "$WORK/h06.out" 2>&1; RC=$?
{ [ $RC -eq 2 ] && grep -q '!= expected count' "$WORK/h06.out"; }
verdict H-06 $? "H-06 v2.7 rejects an out-of-range expected count (2^64+1) by exact string comparison (exit 2) (F-D33 fix)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V24DIR/verify-deploy-v2.4.sh" "$H_BASE" "$WORK/h-good.manifest" "" 18446744073709551617 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict H-06A $? "H-06A v2.4 exhibits F-D33: '[ -ne ]' errored on the overflow literal, the || guard read the error as 'counts equal', and the run verified (exit 0)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-good.manifest" "" 01 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict H-07 $? "H-07 v2.7 accepts a leading-zero expected count ('01' for a 1-entry manifest) (control: normalized-string equality preserves v2.4's numeric acceptance of in-range forms)"

echo "--- H-08..H-12 (F-D34): bounded tunables + empty-vs-unset (CG-V24 I13/I14/I17) ---"
DEPLOY_POLL_ATTEMPTS=18446744073709551617 DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-good.manifest" "" 1 > "$WORK/h08.out" 2>&1; RC=$?
{ [ $RC -eq 2 ] && grep -q 'F-D34' "$WORK/h08.out"; }
verdict H-08 $? "H-08 v2.7 rejects an out-of-range DEPLOY_POLL_ATTEMPTS at preflight (exit 2) (F-D34 fix)"
DEPLOY_POLL_ATTEMPTS=18446744073709551617 DEPLOY_POLL_INTERVAL=0 bash "$V24DIR/verify-deploy-v2.4.sh" "$H_BASE" "$WORK/h-good.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict H-08A $? "H-08A v2.4 exhibits F-D34 (attempts class): the overflow bypassed preflight, the poll loop never ran, and a CONFORMING deployment was reported failed (exit 1, empty mismatch list)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 DEPLOY_HTTP_TIMEOUT=18446744073709551617 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-good.manifest" "" 1 > "$WORK/h09.out" 2>&1; RC=$?
{ [ $RC -eq 2 ] && grep -q 'F-D34' "$WORK/h09.out"; }
verdict H-09 $? "H-09 v2.7 rejects an out-of-range DEPLOY_HTTP_TIMEOUT at preflight (exit 2) (F-D34 fix)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=0 DEPLOY_HTTP_TIMEOUT=18446744073709551617 bash "$V24DIR/verify-deploy-v2.4.sh" "$H_BASE" "$WORK/h-good.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict H-09A $? "H-09A v2.4 exhibits F-D34 (timeout class): the overflow bypassed preflight and surfaced as per-file curl errors (exit 1, not the specified usage error)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=99999999999999999999999 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-mismatch.manifest" "" 1 > "$WORK/h10.out" 2>&1; RC=$?
{ [ $RC -eq 2 ] && grep -q 'F-D34' "$WORK/h10.out"; }
verdict H-10 $? "H-10 v2.7 rejects an out-of-range DEPLOY_POLL_INTERVAL at preflight (exit 2) (F-D34 fix)"
DEPLOY_POLL_ATTEMPTS=1 DEPLOY_POLL_INTERVAL=99999999999999999999999 bash "$V24DIR/verify-deploy-v2.4.sh" "$H_BASE" "$WORK/h-mismatch.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict H-10A $? "H-10A v2.4 exhibits F-D34 (interval class): the unbounded interval passed validation unjudged (the run exits 1 on the mismatch — no usage error ever named the absurd value)"
DEPLOY_POLL_ATTEMPTS= DEPLOY_POLL_INTERVAL=0 bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-good.manifest" "" 1 > "$WORK/h11.out" 2>&1; RC=$?
{ [ $RC -eq 2 ] && grep -q 'F-D34' "$WORK/h11.out"; }
verdict H-11 $? "H-11 v2.7 refuses a SET-BUT-EMPTY DEPLOY_POLL_ATTEMPTS as a usage error (exit 2) — the specified empty-vs-unset semantics (F-D34 fix)"
DEPLOY_POLL_ATTEMPTS= DEPLOY_POLL_INTERVAL=0 bash "$V24DIR/verify-deploy-v2.4.sh" "$H_BASE" "$WORK/h-good.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict H-11A $? "H-11A v2.4 exhibits the unspecified half of F-D34: a set-but-empty DEPLOY_POLL_ATTEMPTS silently selected the default 12 and verified (exit 0)"
env -u DEPLOY_POLL_ATTEMPTS -u DEPLOY_POLL_INTERVAL -u DEPLOY_HTTP_TIMEOUT bash "$V27DIR/verify-deploy-v2.7.sh" "$H_BASE" "$WORK/h-good.manifest" "" 1 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict H-12 $? "H-12 v2.7 verifies with all tunables UNSET (control: unset still selects the defaults — the specified other half of the F-D34 semantics)"
kill "$H_PID" 2>/dev/null

echo "--- H-13..H-19 (F-D35): the shared host-URL grammar (CG-V24 predicate battery) ---"
h35_case() { # h35_case <num> <url> <label>
  local num="$1" url="$2" label="$3"
  local cfg="$WORK/h35-$num.cfg"
  printf '%s\n' "$url" > "$cfg"
  local mut="d['deploy_hosts'] = [{'base_url': '$url', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
  mk_record 9 "$WORK/h35-$num.json" "$mut"
  EXPECTED_HOSTS_FILE="$cfg" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/h35-$num.json" 900 > "$WORK/h35-$num.out" 2>&1; local rc=$?
  { [ $rc -eq 1 ] && grep -q 'F-D35' "$WORK/h35-$num.out"; }
  verdict "H-$num" $? "H-$num v2.7 ALARMs on $label carried by BOTH the trusted config and the attestation (shared grammar) (F-D35 fix)"
  mk_record 6 "$WORK/h35-$num-v24.json" "$mut"
  EXPECTED_HOSTS_FILE="$cfg" bash "$V24DIR/check-freshness-v2.4.sh" "$WORK/h35-$num-v24.json" 900 >/dev/null 2>&1; rc=$?
  [ $rc -eq 0 ]; verdict "H-${num}A" $? "H-${num}A v2.4 exhibits F-D35: $label passed the v2.4 predicate on both sides of the binding and the record was accepted (exit 0)"
}
h35_case 13 'https://@example.test' "an EMPTY USERINFO ('https://@example.test')"
h35_case 14 'https://:@example.test' "an EMPTY USERINFO WITH PASSWORD DELIMITER ('https://:@example.test')"
h35_case 15 'https://a..b.test' "an EMPTY INTERIOR DNS LABEL ('https://a..b.test')"
h35_case 16 'https://a.-b.test' "a LABEL-LEADING HYPHEN ('https://a.-b.test')"
h35_case 17 'https://a-.b.test' "a LABEL-TRAILING HYPHEN ('https://a-.b.test')"
h35_case 18 'https://example.test:' "an EMPTY PORT DELIMITER ('https://example.test:')"
h35_case 19 'https://example.test/#' "an EMPTY FRAGMENT DELIMITER ('https://example.test/#')"

echo "--- H-20/H-21 (F-D35 controls): legitimate forms still accepted ---"
CFG_PAIR="$WORK/h20-cfg.txt"
printf 'https://calvinjohnssr.github.io/Geaex.github.io/\nhttps://preview.geaexsmp.net\n' > "$CFG_PAIR"
H20_MUT="d['deploy_hosts'] = [{'base_url': 'https://calvinjohnssr.github.io/Geaex.github.io/', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}, {'base_url': 'https://preview.geaexsmp.net', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
mk_record 9 "$WORK/h20.json" "$H20_MUT"
EXPECTED_HOSTS_FILE="$CFG_PAIR" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/h20.json" 900 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict H-20 $? "H-20 v2.7 accepts the legitimate pair incl. the PATH-carrying GitHub Pages base URL (control: the F-D35 grammar did not over-tighten a form the trusted config legitimately uses)"
CFG_PORT="$WORK/h21-cfg.txt"
printf 'https://example.test:8080\n' > "$CFG_PORT"
H21_MUT="d['deploy_hosts'] = [{'base_url': 'https://example.test:8080', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
mk_record 9 "$WORK/h21.json" "$H21_MUT"
EXPECTED_HOSTS_FILE="$CFG_PORT" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/h21.json" 900 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict H-21 $? "H-21 v2.7 accepts an explicit IN-RANGE port on both sides of the binding (control: carried v2.4 acceptance — only the EMPTY port delimiter is rejected)"
fi

if want I; then
echo
echo "=================================================================="
echo "V26 — regressions for ChatGPT's v2.5 findings F-D36 + F-D37"
echo "(its independent reproduction of v2.5: 215/216; publisher"
echo "evaluation and reproduction record: TEST-REPORT-8)"
echo "=================================================================="

# Each malformed host identity is carried by BOTH sides of the
# F-D20 binding — a self-consistent trusted config and a matching
# attestation — exactly the F-D27/F-D35 register: the v2.7
# checker must ALARM (exit 1) naming the specific finding; the
# v2.5 checker, given the /7 twin of the same record and the same
# config, must ACCEPT (exit 0) — the defect proof. Controls prove
# the documented range edges still accept.
i_case() { # i_case <num> <url> <tag> <label>
  local num="$1" url="$2" tag="$3" label="$4" mut cfg
  cfg="$WORK/i$num-cfg.txt"
  printf '%s\n' "$url" > "$cfg"
  mut="d['deploy_hosts'] = [{'base_url': '$url', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
  mk_record 9 "$WORK/i$num.json" "$mut"
  OUT="$(EXPECTED_HOSTS_FILE="$cfg" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/i$num.json" 900 2>&1)"; RC=$?
  { [ $RC -eq 1 ] && printf '%s' "$OUT" | grep -q "$tag"; }
  verdict "I-$num" $? "I-$num v2.7 checker ALARMS (exit 1) on $label carried by both sides of the binding, naming $tag (fix)"
  mk_record 7 "$WORK/i$num-v25.json" "$mut"
  EXPECTED_HOSTS_FILE="$cfg" bash "$V25DIR/check-freshness-v2.5.sh" "$WORK/i$num-v25.json" 900 >/dev/null 2>&1; RC=$?
  [ $RC -eq 0 ]; verdict "I-${num}A" $? "I-${num}A v2.5 exhibits the defect: $label ACCEPTED (exit 0) when both sides of the binding carry it (defect proof)"
}
echo "--- I-01/I-02 (F-D36): the empty query delimiter ---"
i_case 01 'https://example.test?' 'F-D36' 'an EMPTY query delimiter on a bare host (https://example.test?)'
i_case 02 'https://example.test/preview?' 'F-D36' 'an EMPTY query delimiter after a path (https://example.test/preview?)'
echo "--- I-03/I-04 (F-D37): port zero ---"
i_case 03 'https://example.test:0' 'F-D37' 'an explicit PORT 0 on a bare host (https://example.test:0)'
i_case 04 'https://example.test:0/preview' 'F-D37' 'an explicit PORT 0 with a path (https://example.test:0/preview)'
echo "--- I-05/I-06 (controls): the documented port range edges still accept ---"
i_port_control() { # i_port_control <num> <url>
  local num="$1" url="$2" mut cfg
  cfg="$WORK/i$num-cfg.txt"
  printf '%s\n' "$url" > "$cfg"
  mut="d['deploy_hosts'] = [{'base_url': '$url', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
  mk_record 9 "$WORK/i$num.json" "$mut"
  EXPECTED_HOSTS_FILE="$cfg" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/i$num.json" 900 >/dev/null 2>&1; RC=$?
  [ $RC -eq 0 ]; verdict "I-$num" $? "I-$num v2.7 accepts $url on both sides of the binding (control: the F-D37 range test did not over-tighten — the documented range edges stay valid)"
}
i_port_control 05 'https://example.test:65535'
i_port_control 06 'https://example.test:1'
echo "--- I-07 (carried control): the non-empty query was already rejected ---"
I07_CFG="$WORK/i07-cfg.txt"
printf 'https://example.test/?a=b\n' > "$I07_CFG"
I07_MUT="d['deploy_hosts'] = [{'base_url': 'https://example.test/?a=b', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
mk_record 9 "$WORK/i07.json" "$I07_MUT"
OUT="$(EXPECTED_HOSTS_FILE="$I07_CFG" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/i07.json" 900 2>&1)"; RC=$?
{ [ $RC -eq 1 ] && printf '%s' "$OUT" | grep -q 'F-D36'; }
verdict I-07 $? "I-07 v2.7 checker ALARMS (exit 1, F-D36) on a NON-EMPTY query (carried control: v2.5 already rejected this form — its truthiness test caught non-empty queries; only the EMPTY delimiter escaped, so no defect proof is claimed)"
fi

if want J; then
echo
echo "=================================================================="
echo "V27 — regressions for F-D38 (normalize_host path case)"
echo "(ChatGPT's MSG-2026-0056 section 8 lead; publisher investigation:"
echo "round4/NORMALIZE-HOST-CASE-INVESTIGATION.md; ChatGPT disposition"
echo "MSG-2026-0066; publisher fix record: TEST-REPORT-9)"
echo "=================================================================="

# The trusted identities use the package's own path-bearing form:
# the GitHub Pages project-site base URL (mixed-case path) plus
# the bare preview host. Under v2.6's whole-string fold, a record
# attesting the path in a different case satisfied the trusted
# entry (the F-D38 collapse). Under v2.7 the path bytes are
# preserved, so the same attestation ALARMs; the frozen v2.6
# checker, given the /8 twin of the same record and the same
# config, still ACCEPTS — the defect proof. (The investigation's
# Cases B, C and G, in harness form.)
J_PAIR_CFG="$WORK/j-pair-cfg.txt"
printf 'https://calvinjohnssr.github.io/Geaex.github.io\nhttps://preview.geaexsmp.net\n' > "$J_PAIR_CFG"
J_PAIR_MUT="d['deploy_hosts'] = [{'base_url': 'https://calvinjohnssr.github.io/Geaex.github.io', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}, {'base_url': 'https://preview.geaexsmp.net', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
j_case() { # j_case <num> <cfg> <record-path-url> <label>
  local num="$1" cfg="$2" rec_url="$3" label="$4" mut
  mut="d['deploy_hosts'] = [{'base_url': '$rec_url', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}, {'base_url': 'https://preview.geaexsmp.net', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
  mk_record 9 "$WORK/j$num.json" "$mut"
  EXPECTED_HOSTS_FILE="$cfg" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/j$num.json" 900 >/dev/null 2>&1; RC=$?
  [ $RC -eq 1 ]; verdict "J-$num" $? "J-$num v2.7 checker ALARMS (exit 1) on $label (fix: path bytes are preserved in the F-D20 binding, F-D38)"
  mk_record 8 "$WORK/j$num-v26.json" "$mut"
  EXPECTED_HOSTS_FILE="$cfg" bash "$V26DIR/check-freshness-v2.6.sh" "$WORK/j$num-v26.json" 900 >/dev/null 2>&1; RC=$?
  [ $RC -eq 0 ]; verdict "J-${num}A" $? "J-${num}A v2.6 exhibits the defect: $label ACCEPTED (exit 0) — the whole-string fold collapsed the case-distinct path into the trusted identity (defect proof)"
}
echo "--- J-01/J-02 (F-D38): the path-case collapse, both directions ---"
j_case 01 "$J_PAIR_CFG" 'https://calvinjohnssr.github.io/geaex.github.io' 'a record attesting the trusted path ALL-LOWERCASE (/geaex.github.io) against the mixed-case trusted entry (/Geaex.github.io)'
J_LOWER_CFG="$WORK/j-lower-cfg.txt"
printf 'https://calvinjohnssr.github.io/geaex.github.io\nhttps://preview.geaexsmp.net\n' > "$J_LOWER_CFG"
j_case 02 "$J_LOWER_CFG" 'https://calvinjohnssr.github.io/Geaex.github.io' 'a record attesting the trusted path MIXED-CASE (/Geaex.github.io) against an all-lowercase trusted entry (/geaex.github.io) — the symmetric collapse'
echo "--- J-07 (F-D38): the case and trailing-slash folds compose ---"
j_case 07 "$J_PAIR_CFG" 'https://calvinjohnssr.github.io/GEAEX.GITHUB.IO/' 'a record attesting the trusted path ALL-UPPERCASE with a trailing slash (/GEAEX.GITHUB.IO/) against the mixed-case trusted entry'
echo "--- J-03 (control): the exact-case pair still passes ---"
mk_record 9 "$WORK/j03.json" "$J_PAIR_MUT"
EXPECTED_HOSTS_FILE="$J_PAIR_CFG" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/j03.json" 900 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict J-03 $? "J-03 v2.7 accepts a record attesting EXACTLY the trusted pair (mixed-case path byte-identical) (control: the F-D38 repair did not over-tighten — legitimate path-bearing identities still bind)"
echo "--- J-04/J-05 (fail-closed pair): both case variants named ---"
J04_MUT="d['deploy_hosts'] = [{'base_url': 'https://calvinjohnssr.github.io/Geaex.github.io', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}, {'base_url': 'https://calvinjohnssr.github.io/geaex.github.io', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}, {'base_url': 'https://preview.geaexsmp.net', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
mk_record 9 "$WORK/j04.json" "$J04_MUT"
EXPECTED_HOSTS_FILE="$J_PAIR_CFG" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/j04.json" 900 >/dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict J-04 $? "J-04 v2.7 checker ALARMS (exit 1): the record attests BOTH case variants of the path against a config naming one — under v2.7 the variants no longer collapse into a duplicate, so the binding fails closed by SET INEQUALITY instead (F-D38/F-D20)"
J05_CFG="$WORK/j05-cfg.txt"
printf 'https://calvinjohnssr.github.io/Geaex.github.io\nhttps://calvinjohnssr.github.io/geaex.github.io\nhttps://preview.geaexsmp.net\n' > "$J05_CFG"
mk_record 9 "$WORK/j05.json" "$J_PAIR_MUT"
EXPECTED_HOSTS_FILE="$J05_CFG" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/j05.json" 900 >/dev/null 2>&1; RC=$?
[ $RC -eq 1 ]; verdict J-05 $? "J-05 v2.7 checker ALARMS (exit 1): the trusted config names BOTH case variants of the path and the record attests one — the trusted set is larger than the attested set, so the binding fails closed by SET INEQUALITY (F-D38/F-D20/F-D27)"
echo "--- J-06 (control): authority case still folds ---"
J06_MUT="d['deploy_hosts'] = [{'base_url': 'https://CALVINJOHNSSR.GITHUB.IO/Geaex.github.io', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}, {'base_url': 'https://PREVIEW.GEAEXSMP.NET', 'deploy_status': 'VERIFIED', 'files_checked': 15, 'mismatches': []}]"
mk_record 9 "$WORK/j06.json" "$J06_MUT"
EXPECTED_HOSTS_FILE="$J_PAIR_CFG" bash "$V27DIR/check-freshness-v2.7.sh" "$WORK/j06.json" 900 >/dev/null 2>&1; RC=$?
[ $RC -eq 0 ]; verdict J-06 $? "J-06 v2.7 accepts a record attesting the trusted pair with UPPERCASE AUTHORITIES and byte-exact paths (control: scheme/host case folding — the RFC 3986 case-insensitive components — still works under F-D38)"
fi

echo
echo "=================================================================="
echo "RESULTS: $PASS passed, $FAIL failed"
if [ "$FAIL" -gt 0 ]; then
  echo "Failed assertions:$FAILED_NAMES"
fi
echo "Machine-readable comparison against expected-results.json (groups: $GROUPS_CSV):"
if python3 "$HERE/check-expected.py" "$RESULTS" "$HERE/expected-results.json" "$GROUPS_CSV"; then
  echo "EXPECTED-RESULTS: MATCH"
else
  echo "EXPECTED-RESULTS: MISMATCH"
  FAIL=$((FAIL+1))
fi
rm -f "$V1SCRIPT"
[ "$FAIL" -eq 0 ]
