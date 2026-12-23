#!/usr/bin/env bash
# sync-v2.7.sh — HARDENED preview sync (v2.7) for GEAEXSMP.
#
# Installs at: .github/scripts/sync-v2.7.sh in dgzrhb7f67-commits/geaexsmp-preview,
# invoked by .github/workflows/sync-from-calvin-v2.7.yml (see this package).
#
# v2.7: THIS script's own logic is unchanged from v2.6; the
# record it writes moves to schema geaexsmp-sync-status/9 because
# the companion checker's acceptance rules changed (F-D38:
# normalization folds case through the authority only and
# preserves path bytes, in check-freshness-v2.7.sh). See
# TEST-REPORT-9.
#
# v2.6: THIS script's own logic is unchanged from v2.5; the
# record it writes moves to schema geaexsmp-sync-status/8 because
# the companion checker's acceptance rules changed (F-D36 empty
# query delimiter + F-D37 port range, both in
# check-freshness-v2.6.sh; the CG-V25-01 fixture repair is in the
# test harness). See TEST-REPORT-8.
#
# v2.5 exists because ChatGPT's adversarial component testing of
# v2.4 (MSG-2026-0042; publisher reproduction in
# round4/CG-V24-PUBLISHER-EVALUATION.md — all five findings
# CONFIRMED) broke the v2.4 deploy verifier on the manifest's raw
# bytes (F-D31: bash `read` deletes NUL bytes before validation),
# on a bare ".." manifest path (F-D32), and on shell-arithmetic
# range judgments (F-D33 expected-count overflow; F-D34 polling
# overflow + unspecified empty-vs-unset tunable semantics), and
# the companion checker's host-URL grammar on seven malformed
# forms (F-D35). The fixes live in verify-deploy-v2.5.sh
# (F-D31..F-D34) and check-freshness-v2.5.sh (F-D35); THIS
# script's own logic is unchanged except the record it writes:
# the status record moves to schema geaexsmp-sync-status/7 (the
# checker's acceptance rules changed — F-D35 — so the record
# version moves with them, per the /5→/6 precedent).
#
# v2.4 exists because the CG-V23 adversarial register (ChatGPT's
# hypotheses, MSG-2026-0030 §5; publisher-side evaluation in
# round4/CG-V23-PUBLISHER-EVALUATION.md) confirmed one more defect
# in THIS script's gate and hardened two companion files:
#
#   F-D25 (MEDIUM) — the F-D23 strict grammar ran on lines produced
#              by bash `read`, which silently DELETES NUL bytes
#              before the grammar sees them: the gate verified a
#              NUL-normalized RENDERING of the approval receipt,
#              not its bytes. A status of ACT\0IVE passed as
#              ACTIVE; a field key stat\0us passed as status; and
#              an approved_sha with a NUL embedded so that deleting
#              it yields exactly the dispatched SHA passed — the
#              dispatched SHA never appears as contiguous bytes
#              anywhere in that entry (CG-V23-06, confirmed
#              narrow). The stated limits stand: the deletion
#              cannot flip a value whose NUL-deleted form differs
#              (REVOKED stays refused), and planting a byte-dirty
#              entry takes a repo writer — the same trust position
#              as planting a clean forged entry. What broke is the
#              receipt's evidentiary property, and the parser
#              differential against any strict consumer of the
#              same receipt. v2.4 parses the entry BYTE-EXACTLY
#              (a Python parser over the raw bytes): any byte
#              outside {TAB, LF, printable ASCII} refuses the
#              entry before the grammar runs, and the grammar
#              itself (exactly the four fields, each once, values
#              trimmed) runs on the un-normalized text. A CRLF
#              line ending is now refused, not stripped — entries
#              are Unix files in git.
#   The status record moves to schema geaexsmp-sync-status/6
#   (the companion checker's rules changed — F-D24 duplicate-key
#   rejection, F-D27 host validation, F-D28 verdict raw bytes;
#   see check-freshness-v2.4.sh). The sync's own carry-forward
#   parse of the previous record also rejects duplicate keys
#   (F-D24): a byte-dirty previous record yields nulls, never a
#   favorable reading. The deploy verifier gains the F-D26
#   path-to-URL bijection and F-D29 polling validation; the
#   interruption boundaries the freshness spec now defines
#   (F-D30) describe THIS script's push order, unchanged.
#
# v2.3 exists because ChatGPT's independent adversarial execution of
# v2.2 (MSG-2026-0024: 53 scenarios, 42 expected, 11 false-successes)
# broke v2.2's approval-registry gate: its first-match sed parse made
# a DUPLICATE "status:" field invisible (ACTIVE then REVOKED passed
# as ACTIVE), a whitespace-only approver (a lone tab) counted as a
# named approver, and an approval reference containing parent
# segments resolved OUTSIDE the registry root to a matching file
# planted there. v2.3 closes that group as F-D23: the registry entry
# is parsed STRICTLY (exactly the four known fields, each exactly
# once, every line accounted for, values whitespace-trimmed, the
# approver non-blank AFTER trimming), and the entry path is
# canonicalized with realpath and required to lie strictly INSIDE
# the registry root — traversal and symlink escapes fail closed
# before the entry is even read. The status record moves to schema
# geaexsmp-sync-status/5; the companion checker gained the matching
# host-set binding (F-D20), semantic round 2 (F-D21) and complete
# verdict-stream consumption (F-D22) — see check-freshness-v2.3.sh.
# The local registry validation remains exactly that — local
# validation of a receipt. The authoritative approval is, as ever,
# the LEDGER.md entry (or Austin decision record) the entry names.
#
# v2.2 exists because ChatGPT's independent verification of v2.1 ran
# 17 exact helper scenarios and found 8 unexpected FALSE-SUCCESSES in
# v2.1 (v2.1 is NOT ACCEPTED for installation; its 86/86 publisher
# result stands within its own test scope only). Every v2.2 change is
# tagged with the finding it closes:
#
#   F-D17 HIGH  v2.1's deploy verifier hashed whatever curl returned
#              through a pipeline whose exit status was the hasher's,
#              so an HTTP 404 yielded the SHA-256 of the empty string
#              and a MISSING file "matched" a legitimate zero-byte
#              file; and its loose manifest parsing silently skipped
#              malformed lines, so a manifest with no valid path
#              "verified" zero files -> verify-deploy-v2.2.sh
#              validates the manifest STRICTLY before any fetch
#              (exact sha256sum format, no duplicates, non-empty,
#              entry count == the caller's expected count) and
#              captures curl's exit status and the HTTP status
#              independently, hashing a body ONLY after both prove
#              a successful (200) fetch.
#   F-D18 HIGH  v2.1's freshness checker validated FORMAT but not
#              MEANING: null revision identities, mutually
#              disagreeing SHAs, SKIPPED deployments under a deploy
#              requirement, VERIFIED claims with zero files checked,
#              and null run timestamps all passed ->
#              check-freshness-v2.2.sh validates SEMANTIC consistency
#              against the schema-/4 record (see its header).
#   F-D19 HIGH  v2.1's freshness checker never captured its Python
#              validator's exit status and defaulted to exit 0, so a
#              dead validator (proven: exit 7) reported green ->
#              v2.2 enforces a verdict protocol: subprocess status
#              captured, exactly one terminal verdict, verdict/status
#              agreement, fail closed on any deviation.
#   F-D10a HIGH the F-D10 manifest predated the /server/ route: it
#              did not list server/index.html, so a source missing
#              the now-approved server page could still publish ->
#              REQUIRED-ASSETS.txt gains server/index.html, with a
#              regression proving its removal aborts publication.
#   F-D13a MED  v2.1 verified ONE preview host and the attestation
#              did not say which -> v2.2 verifies EVERY configured
#              preview host explicitly (both authorized hosts in the
#              workflow), records a per-host attestation in
#              sync-status.json (deploy_hosts), and claims VERIFIED
#              only when ALL hosts verify. One host's result is
#              never evidence about another.
#   F-D16 (open half) v2.1 format-checked APPROVAL_REF but never
#              bound it to any record -> v2.2 verifies the reference
#              against the approvals registry committed beside this
#              script (approvals/<ref>.approval — created by a repo
#              writer FROM the LEDGER.md entry, which remains the
#              authority): the entry must exist, be ACTIVE, name an
#              approver, and name EXACTLY this APPROVED_SHA.
#              Nonexistent, mismatched and revoked references fail
#              closed before any fetch. See the v2.2 README.
#
# v2.1's own history, for the record:
#
# v2.1 exists because ChatGPT's independent acceptance tests against v2
# (relayed by Calvin, Dec 20, 2026, 19:43 CST) confirmed v2's fixes for
# F-D1/F-D3/F-D4/F-D6/F-D8/F-D9 but broke v2 again on new ground. Every
# v2.1 change below is tagged with the finding it closes:
#
#   F-D10 HIGH  v2's completeness gate mirrored the source tree, so a
#              source missing a REQUIRED ASSET (assets/shop.js) passed
#              and the asset was deleted from the preview -> v2.1 ships
#              an INDEPENDENT mandatory asset manifest
#              (REQUIRED-ASSETS.txt, defined in this package, never
#              derived from the source). Every listed path must exist
#              in the source tree — exact key — before anything is
#              staged. Optional files are unaffected: adding/removing
#              a non-required file still syncs normally.
#   F-D11 HIGH  v2 tested mandatory-route membership against a
#              SPACE-DELIMITED STRING (" $ROUTES_SEEN "), so a crafted
#              path containing " shop/index.html " as a substring (e.g.
#              a file literally named "zz shop/index.html") satisfied
#              the route check while the real route was absent -> v2.1
#              keeps every entry in an associative array keyed by the
#              EXACT relative path (populated from `git ls-tree -z`,
#              NUL-safe end to end) and tests membership by exact key
#              lookup only. Paths containing control characters,
#              newlines, backslashes or double quotes are rejected
#              outright (robust path policy).
#   F-D12 HIGH  v2 verified the staged WORKING TREE against the source,
#              but `git add` could still transform bytes afterwards
#              (target .gitattributes eol/text rules, clean filters),
#              so the COMMITTED blob could differ from the approved
#              blob -> v2.1 verifies exact relative path + git mode +
#              BLOB ID at FOUR stages: (1) the approved source tree,
#              (2) the staged target index (after `git add`, before
#              commit — a mismatch aborts and restores the target),
#              (3) the final target commit (before push — a mismatch
#              resets the unpublished commit and aborts), (4) the
#              remote committed revision (after push — a mismatch is
#              recorded PARTIAL, never success). As defence in depth,
#              staging also pins `$GIT_DIR/info/attributes` to
#              `-text -filter` for the mirror tree (highest-precedence
#              attribute source) and sets core.autocrlf=false, so the
#              add step is byte-preserving by construction; the
#              four-stage blob check is the hard gate regardless.
#   F-D13 HIGH  v2's deploy verifier checked only the four HTML routes,
#              so it attested VERIFIED while assets/shop.js served
#              stale bytes -> v2.1's verifier checks EVERY file in the
#              committed tree (HTML, JS, CSS, images, JSON) against the
#              approved bytes. deploy_status is VERIFIED only when all
#              files byte-match; the attestation is scoped
#              (deploy_scope: FULL_TREE, with the checked-file count
#              and the mismatch list recorded in sync-status.json).
#   F-D14 HIGH  v2's status record conflated attempt/push/deploy into
#              one timestamp and the freshness checker trusted a grep
#              -> v2.1's status record is schema
#              "geaexsmp-sync-status/3" and distinguishes
#              last_attempt_utc, last_successful_push_utc and
#              last_verified_deploy_utc (the latter two carried forward
#              across runs that do not re-achieve them). The companion
#              check-freshness-v2.1.sh validates the record STRICTLY
#              (real JSON parse, required fields, enums, SHA formats)
#              and alarms on malformed, stale, future, PARTIAL or
#              DEPLOY-UNVERIFIED records. See FRESHNESS-SPEC.md.
#   F-D15 MED   v2 printed a warning and exited 0 when the heartbeat
#              push was rejected, and reported deploy failure as
#              result SUCCESS -> v2.1 reports PARTIAL as PARTIAL: a run
#              that publishes but cannot fully verify exits 3 with
#              result "PARTIAL" in the status record; a rejected
#              heartbeat push exits 1 and says exactly what did and
#              did not land. Rollback is non-destructive `git revert`
#              + verified redeployment; force-push is documented as an
#              owner-authorized exception only, never a default, and
#              this script NEVER force-pushes.
#   F-D16 OBS   a typed SHA proves selection, not approval -> the
#              workflow now also requires APPROVAL_REF: the identifier
#              of the approval record (ledger entry in
#              calvinjohnssr/geaexsmp-ai-collaboration LEDGER.md, or an
#              Austin decision record) that approved THIS exact SHA.
#              It is required, format-checked, and recorded in
#              sync-status.json so any run can be audited back to its
#              approval. See "Dispatch and approval model" in the
#              v2.1 README.
#
# Carried from v2 unchanged in substance: F-D1 explicit public/ root,
# F-D2 mandatory routes, F-D3 blob-by-blob extraction (no git archive),
# F-D4 entry-type/mode/path rejection, F-D5 heartbeat, F-D6 approval
# gate with no schedule, F-D7 pushed-vs-deployed recorded separately,
# F-D8 all validation before the target is touched (gate-stage aborts
# commit nothing), F-D9 SHA-pinned actions (in the workflow).
#
# Exit codes: 0 = SUCCESS or NO_CHANGE with deploy VERIFIED or SKIPPED;
# 1 = hard failure (gate, validation, tree-verification or push failure
# — nothing new published by this run, or the heartbeat failed after a
# content push, which the message states plainly); 3 = PARTIAL
# (content published, but deployment or remote-tree verification did
# not fully pass; the status record says PARTIAL).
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
# F-D13a: the hosts to verify. DEPLOY_BASE_URLS (space-separated)
# takes precedence; DEPLOY_BASE_URL remains as the single-host form.
# EVERY configured host is verified explicitly and attested per host;
# VERIFIED requires ALL of them. An empty result (both unset/empty)
# disables deploy verification (deploy_status SKIPPED).
DEPLOY_HOSTS_RAW="${DEPLOY_BASE_URLS:-$DEPLOY_BASE_URL}"
APPROVED_SHA="${APPROVED_SHA:-}"
APPROVAL_REF="${APPROVAL_REF:-}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REQUIRED_ASSETS_FILE="${REQUIRED_ASSETS_FILE:-$SCRIPT_DIR/REQUIRED-ASSETS.txt}"

# Routes that MUST exist (F-D2; also the first entries of the F-D10
# manifest — checked separately for a clearer error and for continuity
# with the v2 gate). server/index.html joins the list in v2.2
# (F-D10a): it is an approved route of the current site architecture,
# and it is ALSO in REQUIRED-ASSETS.txt, so two independent gates
# refuse to publish a tree that lacks it.
MANDATORY_ROUTES="index.html shop/index.html donate/index.html app/index.html server/index.html"

fail() { echo "::error::$*"; exit 1; }

# ---------- F-D6 + F-D16: approval gate (SHA + approval receipt) ----------
if ! [[ "$APPROVED_SHA" =~ ^[0-9a-f]{40}$ ]]; then
  fail "APPROVED_SHA must be the full 40-char SHA of a source commit a human approved (got: '${APPROVED_SHA:-<empty>}'). Refusing to sync. The preview is untouched."
fi
if ! [[ "$APPROVAL_REF" =~ ^[A-Za-z0-9][A-Za-z0-9._/-]{3,}$ ]]; then
  fail "APPROVAL_REF must identify the approval record for this exact SHA (e.g. the LEDGER.md entry MSG-YYYY-NNNN in calvinjohnssr/geaexsmp-ai-collaboration, or an Austin decision record ID). Got: '${APPROVAL_REF:-<empty>}'. A bare SHA proves selection, not approval (F-D16). Refusing to sync. The preview is untouched."
fi

# ---------- F-D16 (binding half): verify the reference against the
# approvals registry. v2.1 stopped at the format check above: any
# well-formed string passed, bound to nothing. v2.2 requires a
# registry entry committed beside this script at
#   $APPROVALS_DIR/<APPROVAL_REF>.approval
# created by a repo writer FROM the authoritative approval record
# (the LEDGER.md entry in calvinjohnssr/geaexsmp-ai-collaboration, or
# an Austin decision record — APPROVAL_REF names that record). The
# entry is a small key: value file:
#   record:       <the APPROVAL_REF itself>
#   approved_sha: <the exact 40-char SHA the record approves>
#   approver:     <the human who approved>
#   status:       ACTIVE
# The sync fails CLOSED — before any fetch — when the entry is
# missing (nonexistent reference), names a different SHA (mismatched
# reference), is not ACTIVE (revoked / unauthorized), or lacks an
# approver. Only a repo writer can create or change an entry, and
# every entry is a commit in the preview repo's history, auditable
# back to the ledger record it names.
APPROVALS_DIR="${APPROVALS_DIR:-$SCRIPT_DIR/approvals}"
APPROVAL_ENTRY="$APPROVALS_DIR/$APPROVAL_REF.approval"
if [ ! -f "$APPROVAL_ENTRY" ]; then
  fail "APPROVAL_REF '$APPROVAL_REF' has NO entry in the approvals registry ($APPROVAL_ENTRY) — a reference that resolves to no authorization record authorizes nothing (F-D16). Refusing to sync. The preview is untouched."
fi

# ---------- F-D23: canonical containment, BEFORE the entry is read.
# v2.2 stopped at the existence check above: the path was never
# canonicalized, so a reference containing parent segments (e.g.
# "MSG-x/../../outside") resolved OUTSIDE the registry root, and a
# matching file planted there passed the gate (proven against v2.2,
# MSG-2026-0024). v2.3 resolves BOTH paths fully (realpath -e,
# symlinks included) and requires the entry to lie strictly inside
# the registry root; a symlink AS the entry is refused outright, so
# no traversal or symlink escape can present an outside file as a
# registry entry.
if [ -L "$APPROVAL_ENTRY" ]; then
  fail "Approvals registry entry $APPROVAL_ENTRY is a SYMLINK — registry entries are plain files committed in the repo, never links (F-D23). Refusing to sync. The preview is untouched."
fi
APPROVALS_DIR_REAL="$(realpath -e "$APPROVALS_DIR")" \
  || fail "Approvals registry directory $APPROVALS_DIR cannot be canonicalized (F-D23). Refusing to sync. The preview is untouched."
APPROVAL_ENTRY_REAL="$(realpath -e "$APPROVAL_ENTRY")" \
  || fail "Approvals registry entry $APPROVAL_ENTRY cannot be canonicalized (F-D23). Refusing to sync. The preview is untouched."
case "$APPROVAL_ENTRY_REAL" in
  "$APPROVALS_DIR_REAL"/*) : ;;
  *) fail "APPROVAL_REF '$APPROVAL_REF' resolves OUTSIDE the approvals registry (entry canonicalizes to $APPROVAL_ENTRY_REAL, registry root is $APPROVALS_DIR_REAL) — a reference may only ever name a file inside the registry (F-D23). Refusing to sync. The preview is untouched." ;;
esac

# ---------- F-D25: byte-exact entry parsing. v2.3's strict
# grammar (F-D23) ran on lines produced by bash `read` — and bash
# `read` silently DELETES NUL bytes, so the grammar judged a
# normalized rendering of the receipt, not the receipt
# (CG-V23-06: ACT\0IVE passed as ACTIVE; an approved_sha whose
# bytes nowhere contain the dispatched SHA contiguously passed
# as naming it). v2.4 reads the entry as RAW BYTES with a Python
# parser: first a byte gate (any byte outside {TAB, LF, printable
# ASCII} refuses the entry — NULs, control bytes, CR, non-ASCII),
# then the F-D23 grammar on the un-normalized text (exactly the
# four known fields, each exactly once, every line accounted for,
# values trimmed of spaces/tabs). The parser emits the four
# values in fixed order; they contain no control bytes by
# construction, so the bash comparisons below read them safely.
ENTRY_PARSED="$(mktemp)"
ENTRY_ERR="$(mktemp)"
if ! python3 - "$APPROVAL_ENTRY" "$ENTRY_PARSED" > /dev/null 2> "$ENTRY_ERR" <<'PYEOF'
import sys
path, out = sys.argv[1], sys.argv[2]

def die(msg):
    print(msg, file=sys.stderr)
    sys.exit(1)

with open(path, "rb") as fh:
    raw = fh.read()
for i, b in enumerate(raw):
    if b in (0x09, 0x0A) or 0x20 <= b <= 0x7E:
        continue
    die(f"byte 0x{b:02x} at offset {i} is not TAB, LF or printable ASCII")
text = raw.decode("ascii")
fields = {}
for line in text.split("\n"):
    if line == "" or line.startswith("#"):
        continue
    if ":" not in line:
        die(f"a line is not a 'key: value' field: {line!r}")
    key, value = line.split(":", 1)
    if key not in ("record", "approved_sha", "approver", "status"):
        die(f"unknown field {key!r} — the entry grammar is exactly record/approved_sha/approver/status")
    if key in fields:
        die(f"duplicate field {key!r} — the first value can never shadow a second one")
    fields[key] = value.strip(" \t")
for k in ("record", "approved_sha", "approver", "status"):
    if k not in fields:
        die(f"missing field {k!r}")
with open(out, "w", encoding="ascii") as fh:
    for k in ("record", "approved_sha", "approver", "status"):
        fh.write(fields[k] + "\n")
PYEOF
then
  ENTRY_PARSE_MSG="$(cat "$ENTRY_ERR")"
  rm -f "$ENTRY_PARSED" "$ENTRY_ERR"
  fail "Approvals registry entry $APPROVAL_ENTRY failed BYTE-EXACT validation: $ENTRY_PARSE_MSG (F-D23/F-D25). Refusing to sync. The preview is untouched."
fi
rm -f "$ENTRY_ERR"
ENTRY_RECORD=""; ENTRY_SHA=""; ENTRY_APPROVER=""; ENTRY_STATUS=""
{
  IFS= read -r ENTRY_RECORD
  IFS= read -r ENTRY_SHA
  IFS= read -r ENTRY_APPROVER
  IFS= read -r ENTRY_STATUS
} < "$ENTRY_PARSED"
rm -f "$ENTRY_PARSED"
if [ "$ENTRY_RECORD" != "$APPROVAL_REF" ]; then
  fail "Approvals registry entry $APPROVAL_ENTRY names record '$ENTRY_RECORD', not the dispatched reference '$APPROVAL_REF' — mismatched approval reference (F-D16). Refusing to sync. The preview is untouched."
fi
if [ "$ENTRY_SHA" != "$APPROVED_SHA" ]; then
  fail "Approvals registry entry for '$APPROVAL_REF' approves SHA '${ENTRY_SHA:-<none>}', not the dispatched APPROVED_SHA $APPROVED_SHA — the approval does not cover this commit (F-D16). Refusing to sync. The preview is untouched."
fi
if [ "$ENTRY_STATUS" != "ACTIVE" ]; then
  fail "Approvals registry entry for '$APPROVAL_REF' has status '${ENTRY_STATUS:-<none>}', not ACTIVE — the approval is revoked or was never authorized (F-D16). Refusing to sync. The preview is untouched."
fi
if [ -z "$ENTRY_APPROVER" ]; then
  fail "Approvals registry entry for '$APPROVAL_REF' names no approver — an anonymous approval is not an authorization (F-D16). Refusing to sync. The preview is untouched."
fi
APPROVAL_VERIFIED=1
echo "Approval gate inputs OK: sha=$APPROVED_SHA approval_ref=$APPROVAL_REF (registry entry verified: record=$ENTRY_RECORD approver=$ENTRY_APPROVER status=ACTIVE — F-D16)"

git config user.name "geaexsmp-preview-sync"
git config user.email "geaexsmp-preview-sync@users.noreply.github.com"
git config core.autocrlf false

# ---------- Carry-forward fields from the previous status record ----------
# last_successful_push_utc / last_verified_deploy_utc describe the last
# time those things were TRUE; a run that does not re-achieve them must
# not silently re-date them (F-D14). Parsed with python3 when present;
# any parse problem leaves them null rather than guessing.
PREV_PUSH_UTC=""
PREV_DEPLOY_UTC=""
if [ -f "$STATUS_FILE" ] && command -v python3 > /dev/null 2>&1; then
  PREV_PUSH_UTC="$(python3 - "$STATUS_FILE" last_successful_push_utc <<'PYEOF' 2>/dev/null || true
import json, sys
def _strict(pairs):
    o = {}
    for k, v in pairs:
        if k in o:
            raise ValueError("duplicate key")
        o[k] = v
    return o
try:
    d = json.loads(open(sys.argv[1], "rb").read().decode("utf-8"),
                   object_pairs_hook=_strict)
    v = d.get(sys.argv[2])
    if isinstance(v, str):
        print(v)
except Exception:
    pass
PYEOF
)"
  PREV_DEPLOY_UTC="$(python3 - "$STATUS_FILE" last_verified_deploy_utc <<'PYEOF' 2>/dev/null || true
import json, sys
def _strict(pairs):
    o = {}
    for k, v in pairs:
        if k in o:
            raise ValueError("duplicate key")
        o[k] = v
    return o
try:
    d = json.loads(open(sys.argv[1], "rb").read().decode("utf-8"),
                   object_pairs_hook=_strict)
    v = d.get(sys.argv[2])
    if isinstance(v, str):
        print(v)
except Exception:
    pass
PYEOF
)"
fi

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
echo "Approval gate passed: HEAD == APPROVED_SHA, approval record: $APPROVAL_REF."

# ---------- Build + validate the source tree manifest (stage 1 of F-D12) ----------
TREE_RAW="$(mktemp)"
git ls-tree -r -z "$SRC_SHA" -- "$TARGET_DIR" > "$TREE_RAW"
[ -s "$TREE_RAW" ] || fail "Source tree has no $TARGET_DIR/ subtree at $SRC_SHA — refusing to sync. The preview is untouched."

declare -A ENTRY_MODE=() ENTRY_BLOB=() ENTRY_SHA256=()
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

  # F-D4 + F-D11: path policy — entries must live under $TARGET_DIR/,
  # with no parent traversal, no empty components, no backslashes, and
  # (F-D11 robust path validation) no control characters, no newline,
  # no double quote (keeps every downstream consumer — manifests, JSON
  # status, shell loops — exact and unambiguous).
  case "$path" in
    "$TARGET_DIR"/*) : ;;
    *) fail "Source entry path '$path' is outside $TARGET_DIR/ — aborting. The preview is untouched." ;;
  esac
  rel="${path#"$TARGET_DIR"/}"
  case "/$rel/" in
    */../*|*//*|*\\*|*\"*) fail "Source entry path '$path' is unsafe — aborting. The preview is untouched." ;;
  esac
  if [[ "$rel" =~ [[:cntrl:]] ]]; then
    fail "Source entry path '$path' contains control characters — aborting (F-D11). The preview is untouched."
  fi
  [ -n "$rel" ] || fail "Source entry path '$path' has an empty relative path — aborting."

  ENTRY_MODE["$rel"]="$mode"
  ENTRY_BLOB["$rel"]="$osha"
done < "$TREE_RAW"
rm -f "$TREE_RAW"

# Stage-1 manifest (F-D12): "mode<TAB>blob<TAB>fullpath", sorted — the
# reference every later stage must equal EXACTLY.
STAGE1_MANIFEST="$(mktemp)"
for rel in "${!ENTRY_BLOB[@]}"; do
  printf '%s\t%s\t%s/%s\n' "${ENTRY_MODE[$rel]}" "${ENTRY_BLOB[$rel]}" "$TARGET_DIR" "$rel"
done | LC_ALL=C sort -t "$(printf '\t')" -k3,3 > "$STAGE1_MANIFEST"
echo "Stage 1 (approved source tree): $(wc -l < "$STAGE1_MANIFEST") entries recorded."

# F-D1: public/ is the ONLY site root. A root-level index.html next to
# public/ is exactly the ambiguity that made v1 publish the wrong tree.
if git cat-file -e "$SRC_SHA:index.html" 2>/dev/null; then
  fail "Source has BOTH a root-level index.html and a $TARGET_DIR/ tree — ambiguous site root (F-D1). Refusing to guess. The preview is untouched."
fi

# F-D2 + F-D11: mandatory routes, tested by EXACT KEY lookup in the
# associative array — no string membership anywhere.
for route in $MANDATORY_ROUTES; do
  if [[ -z "${ENTRY_BLOB[$route]+set}" ]]; then
    fail "Mandatory route $TARGET_DIR/$route is MISSING from the source tree — refusing to replace the site with an incomplete tree (F-D2). The preview is untouched."
  fi
done

# F-D10: the INDEPENDENT mandatory asset manifest. Every path listed
# in REQUIRED-ASSETS.txt (a package file, not source-derived) must be
# present in the source tree by exact key, before anything is staged.
[ -f "$REQUIRED_ASSETS_FILE" ] || fail "Required-assets manifest not found: $REQUIRED_ASSETS_FILE — the package is incomplete (F-D10). Refusing to sync."
MISSING_REQUIRED=""
REQUIRED_COUNT=0
while IFS= read -r req || [ -n "$req" ]; do
  case "$req" in ''|\#*) continue ;; esac
  REQUIRED_COUNT=$((REQUIRED_COUNT + 1))
  if [[ -z "${ENTRY_BLOB[$req]+set}" ]]; then
    MISSING_REQUIRED="$MISSING_REQUIRED $req"
  fi
done < "$REQUIRED_ASSETS_FILE"
if [ -n "$MISSING_REQUIRED" ]; then
  fail "Source tree is missing REQUIRED asset(s):$MISSING_REQUIRED — the independent manifest (REQUIRED-ASSETS.txt) is not satisfied, so this tree is NOT a complete site (F-D10). Refusing to publish. The preview is untouched."
fi
echo "Completeness gate OK: all mandatory routes (F-D2) and all $REQUIRED_COUNT required assets (F-D10) present by exact path key. Tree: ${#ENTRY_MODE[@]} files."

# ---------- F-D3: extract blob-by-blob (NO git archive / export-ignore) ----------
STAGE="$(mktemp -d)"
for rel in "${!ENTRY_BLOB[@]}"; do
  dest="$STAGE/$rel"
  mkdir -p "$(dirname "$dest")"
  git cat-file blob "${ENTRY_BLOB[$rel]}" > "$dest"
  if [ "${ENTRY_MODE[$rel]}" = "100755" ]; then chmod 755 "$dest"; else chmod 644 "$dest"; fi
  ENTRY_SHA256["$rel"]="$(sha256sum "$dest" | cut -d' ' -f1)"
done

# Verify the staged files against the git blobs themselves: re-hash
# each blob's bytes straight from the object store and compare.
for rel in "${!ENTRY_BLOB[@]}"; do
  blob_hash="$(git cat-file blob "${ENTRY_BLOB[$rel]}" | sha256sum | cut -d' ' -f1)"
  if [ "$blob_hash" != "${ENTRY_SHA256[$rel]}" ]; then
    rm -rf "$STAGE"
    fail "Staged file $rel does not match its git blob bytes — extraction fault (F-D3). Aborting before staging. The preview is untouched."
  fi
done
if [ -n "$(find "$STAGE" -type l -print -quit)" ]; then
  rm -rf "$STAGE"
  fail "A symlink exists in the staged tree — aborting (F-D4). The preview is untouched."
fi
echo "Staged tree verified byte-for-byte against the git blobs (F-D3)."

# ---------- F-D12 defence in depth: byte-preserving add ----------
# $GIT_DIR/info/attributes has the highest attribute precedence. Pinning
# -text -filter for the mirror tree makes `git add` byte-preserving by
# construction even if the target repo carries .gitattributes rules
# that would normalize line endings or run clean filters. The stage-2
# blob check below is the hard gate if anything still transforms.
GIT_DIR_PATH="$(git rev-parse --git-dir)"
mkdir -p "$GIT_DIR_PATH/info"
ATTRS_FILE="$GIT_DIR_PATH/info/attributes"
touch "$ATTRS_FILE"
if ! grep -qxF '# geaexsmp-preview-sync v2.7: byte-preserving staging (F-D12)' "$ATTRS_FILE"; then
  {
    echo '# geaexsmp-preview-sync v2.7: byte-preserving staging (F-D12)'
    echo "$TARGET_DIR/** -text -filter"
  } >> "$ATTRS_FILE"
fi

# tree_manifest <rev-or-index> — prints "mode<TAB>blob<TAB>path" lines
# for $TARGET_DIR from a commit (ls-tree) or the index (ls-files -s),
# sorted by path, NUL-safe.
tree_manifest() {
  local src="$1" raw
  raw="$(mktemp)"
  if [ "$src" = "INDEX" ]; then
    git ls-files -s -z -- "$TARGET_DIR" > "$raw"
    while IFS= read -r -d '' entry; do
      local meta="${entry%%$'\t'*}" p="${entry#*$'\t'}"
      # NOTE: dependent expansions must be in SEPARATE local statements —
      # within one `local a=.. b=$a` invocation, bash expands every RHS
      # before assigning any of them (b would see the PREVIOUS value).
      local m="${meta%% *}" rest="${meta#* }"
      local b="${rest%% *}"
      printf '%s\t%s\t%s\n' "$m" "$b" "$p"
    done < "$raw" | LC_ALL=C sort -t "$(printf '\t')" -k3,3
  else
    git ls-tree -r -z "$src" -- "$TARGET_DIR" > "$raw"
    while IFS= read -r -d '' entry; do
      local meta="${entry%%$'\t'*}" p="${entry#*$'\t'}"
      local m="${meta%% *}" rest="${meta#* }"
      local otype="${rest%% *}" b="${rest#* }"
      printf '%s\t%s\t%s\n' "$m" "$b" "$p"
    done < "$raw" | LC_ALL=C sort -t "$(printf '\t')" -k3,3
  fi
  rm -f "$raw"
}

restore_target() {
  # Undo a post-replace abort: restore tracked files from HEAD and drop
  # untracked files under the mirror. Committed state was never changed.
  git restore --staged -- "$TARGET_DIR" 2>/dev/null || true
  git checkout HEAD -- "$TARGET_DIR" 2>/dev/null || true
  git clean -fd -- "$TARGET_DIR" > /dev/null 2>&1 || true
}

# ---------- Replace the mirror (only now is the target touched) ----------
PRE_SYNC_HEAD="$(git rev-parse HEAD)"
rm -rf "$TARGET_DIR"
mkdir -p "$TARGET_DIR"
cp -a "$STAGE/." "$TARGET_DIR/"
rm -rf "$STAGE"

# Belt-and-braces guard (subsumed by the F-D2 route check, kept from v1).
[ -f "$TARGET_DIR/index.html" ] || fail "Staged $TARGET_DIR/index.html is missing — aborting before commit. Nothing was pushed."

git add -A -- "$TARGET_DIR"

# ---------- F-D12 stage 2: staged INDEX must equal the approved tree ----------
STAGE2_MANIFEST="$(mktemp)"
tree_manifest INDEX > "$STAGE2_MANIFEST"
if ! diff -u "$STAGE1_MANIFEST" "$STAGE2_MANIFEST" > /dev/null; then
  echo "--- stage 1 (approved source) vs stage 2 (target index) ---"
  diff -u "$STAGE1_MANIFEST" "$STAGE2_MANIFEST" || true
  rm -f "$STAGE1_MANIFEST" "$STAGE2_MANIFEST"
  restore_target
  fail "Staged index does NOT match the approved source tree (path/mode/blob) — a git attribute or filter transformed the bytes during staging (F-D12). Aborted BEFORE commit; target restored to its last committed state. Nothing was published."
fi
rm -f "$STAGE2_MANIFEST"
echo "Stage 2 (staged target index): identical to the approved tree (path + mode + blob)."

# ---------- Commit (if the tree changed) ----------
PUSHED_TREE=0
if git diff --cached --quiet -- "$TARGET_DIR"; then
  echo "No changes — preview already matches approved source $SRC_SHA."
  RESULT="NO_CHANGE"
  PUSHED_COMMIT="$PRE_SYNC_HEAD"
else
  git commit -m "Sync preview from Calvin's fork ($SRC_SHA)"
  PUSHED_COMMIT="$(git rev-parse HEAD)"
  PUSHED_TREE=1
  RESULT="SUCCESS"
  echo "Committed sync commit $PUSHED_COMMIT for source $SRC_SHA."
fi

# ---------- F-D12 stage 3: final COMMIT tree must equal the approved tree ----------
STAGE3_MANIFEST="$(mktemp)"
tree_manifest HEAD > "$STAGE3_MANIFEST"
if ! diff -u "$STAGE1_MANIFEST" "$STAGE3_MANIFEST" > /dev/null; then
  echo "--- stage 1 (approved source) vs stage 3 (target commit) ---"
  diff -u "$STAGE1_MANIFEST" "$STAGE3_MANIFEST" || true
  rm -f "$STAGE1_MANIFEST" "$STAGE3_MANIFEST"
  if [ "$PUSHED_TREE" -eq 1 ]; then
    # The commit is local and unpublished: reset it away and restore.
    git reset --hard "$PRE_SYNC_HEAD" > /dev/null
    echo "Unpublished sync commit reset; target back at $PRE_SYNC_HEAD."
  else
    restore_target
  fi
  fail "Final commit tree does NOT match the approved source tree (path/mode/blob) — something transformed the content at commit time (F-D12). Aborted BEFORE push. Nothing was published."
fi
rm -f "$STAGE3_MANIFEST"
echo "Stage 3 (final target commit): identical to the approved tree (path + mode + blob)."

# ---------- Push (NEVER force — F-D15) ----------
TARGET_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
PUSH_OK=1
if [ "$PUSHED_TREE" -eq 1 ]; then
  if git push origin "refs/heads/$TARGET_BRANCH"; then
    echo "Pushed sync commit $PUSHED_COMMIT to origin/$TARGET_BRANCH."
  else
    PUSH_OK=0
  fi
fi
if [ "$PUSH_OK" -eq 0 ]; then
  rm -f "$STAGE1_MANIFEST"
  fail "Push of sync commit $PUSHED_COMMIT was REJECTED (non-fast-forward or protected remote). NOTHING new was published by this run and NO force-push was attempted (F-D15). The local commit remains for inspection. Investigate the remote (concurrent push?) before re-dispatching."
fi

# ---------- F-D12 stage 4: REMOTE committed revision must equal the approved tree ----------
STAGE4_OK=1
if ! git fetch --no-tags origin "refs/heads/$TARGET_BRANCH"; then
  STAGE4_OK=0
  echo "::warning::Stage 4: could not re-fetch origin/$TARGET_BRANCH to verify the remote committed revision."
else
  REMOTE_HEAD="$(git rev-parse FETCH_HEAD)"
  STAGE4_MANIFEST="$(mktemp)"
  tree_manifest "$REMOTE_HEAD" > "$STAGE4_MANIFEST"
  if ! diff -u "$STAGE1_MANIFEST" "$STAGE4_MANIFEST" > /dev/null; then
    STAGE4_OK=0
    echo "::warning::Stage 4: the REMOTE committed tree differs from the approved source tree:"
    diff -u "$STAGE1_MANIFEST" "$STAGE4_MANIFEST" || true
  fi
  if [ "$REMOTE_HEAD" != "$PUSHED_COMMIT" ] && [ "$PUSHED_TREE" -eq 1 ]; then
    STAGE4_OK=0
    echo "::warning::Stage 4: remote HEAD $REMOTE_HEAD != pushed commit $PUSHED_COMMIT (a concurrent push landed after ours?)."
  fi
  rm -f "$STAGE4_MANIFEST"
fi
if [ "$STAGE4_OK" -eq 1 ]; then
  echo "Stage 4 (remote committed revision): tree identical to the approved tree (path + mode + blob)."
fi
rm -f "$STAGE1_MANIFEST"

# ---------- F-D13 + F-D13a: verify what is actually SERVED — the FULL
# tree, on EVERY configured preview host. v2.1 verified a single host
# and its attestation did not even say which one; a second authorized
# host could serve anything. v2.2 runs the verifier per host, records
# a per-host attestation (deploy_hosts in the status record), and
# claims aggregate VERIFIED only when EVERY host verifies the full
# tree. The verifier is given the expected file count explicitly
# (F-D17), so the checked count is proven, not assumed.
DEPLOY_STATUS="SKIPPED"
DEPLOYED_SOURCE_SHA="null"
DEPLOY_EXPECTED_FILES="${#ENTRY_SHA256[@]}"
DEPLOY_FILES_CHECKED=0
DEPLOY_MISMATCHES=""
DEPLOY_HOSTS_JSON="[]"
read -r -a DEPLOY_HOSTS <<< "$DEPLOY_HOSTS_RAW"
if [ "${#DEPLOY_HOSTS[@]}" -gt 0 ]; then
  VERIFY_MANIFEST="$(mktemp)"
  for rel in "${!ENTRY_SHA256[@]}"; do
    printf '%s  %s\n' "${ENTRY_SHA256[$rel]}" "$rel"
  done | LC_ALL=C sort -k2 > "$VERIFY_MANIFEST"
  ALL_HOSTS_OK=1
  HOST_ENTRIES=""
  AGG_MISMATCH_FILE="$(mktemp)"
  for host in "${DEPLOY_HOSTS[@]}"; do
    host="${host%/}"
    MISMATCH_FILE="$(mktemp)"
    if bash "$SCRIPT_DIR/verify-deploy-v2.7.sh" "$host" "$VERIFY_MANIFEST" "$MISMATCH_FILE" "$DEPLOY_EXPECTED_FILES"; then
      HOST_STATUS="VERIFIED"
      HOST_CHECKED="$DEPLOY_EXPECTED_FILES"
      HOST_MISMATCH_JSON="[]"
      echo "Deploy verified on $host (FULL TREE): all $HOST_CHECKED served files byte-match source $SRC_SHA."
    else
      HOST_STATUS="DEPLOY-UNVERIFIED"
      HOST_CHECKED="$DEPLOY_EXPECTED_FILES"
      ALL_HOSTS_OK=0
      HOST_MISMATCHES="$(head -n 10 "$MISMATCH_FILE" | paste -sd' ' -)"
      # Mismatch entries are whole lines ("path" or "path (reason)") —
      # iterate lines, never words, so reasons survive intact. Source
      # paths cannot contain quotes or backslashes (F-D11 policy), so
      # direct JSON embedding is safe.
      HOST_MISMATCH_JSON="["
      hfirst=1
      while IFS= read -r mline; do
        [ -n "$mline" ] || continue
        if [ $hfirst -eq 1 ]; then hfirst=0; else HOST_MISMATCH_JSON="$HOST_MISMATCH_JSON, "; fi
        HOST_MISMATCH_JSON="$HOST_MISMATCH_JSON\"$mline\""
      done <<EOF_MISMATCH
$(head -n 10 "$MISMATCH_FILE")
EOF_MISMATCH
      HOST_MISMATCH_JSON="$HOST_MISMATCH_JSON]"
      head -n 10 "$MISMATCH_FILE" >> "$AGG_MISMATCH_FILE"
      DEPLOY_MISMATCHES="$DEPLOY_MISMATCHES $HOST_MISMATCHES"
      echo "::warning::DEPLOY-UNVERIFIED on $host — served bytes do not fully match source $SRC_SHA (mismatches: ${HOST_MISMATCHES:-<fetch failures>})."
    fi
    rm -f "$MISMATCH_FILE"
    if [ -n "$HOST_ENTRIES" ]; then HOST_ENTRIES="$HOST_ENTRIES, "; fi
    HOST_ENTRIES="$HOST_ENTRIES{\"base_url\": \"$host\", \"deploy_status\": \"$HOST_STATUS\", \"files_checked\": $HOST_CHECKED, \"mismatches\": $HOST_MISMATCH_JSON}"
  done
  DEPLOY_HOSTS_JSON="[$HOST_ENTRIES]"
  DEPLOY_FILES_CHECKED="$DEPLOY_EXPECTED_FILES"
  DEPLOY_MISMATCHES="${DEPLOY_MISMATCHES# }"
  if [ "$ALL_HOSTS_OK" -eq 1 ]; then
    DEPLOY_STATUS="VERIFIED"
    DEPLOYED_SOURCE_SHA="\"$SRC_SHA\""
    echo "Deploy verified (FULL TREE, ALL ${#DEPLOY_HOSTS[@]} HOSTS): every served file byte-matches source $SRC_SHA."
  else
    DEPLOY_STATUS="DEPLOY-UNVERIFIED"
    echo "::warning::DEPLOY-UNVERIFIED — pushed commit $PUSHED_COMMIT, but at least one preview host does not fully serve source $SRC_SHA. Recorded as PARTIAL, NOT claimed as deployed (F-D13/F-D13a/F-D15)."
  fi
  rm -f "$VERIFY_MANIFEST"
  # AGG_MISMATCH_FILE survives until the status record is written.
fi

# ---------- Outcome assembly (F-D15: PARTIAL is PARTIAL) ----------
EXIT_CODE=0
if [ "$STAGE4_OK" -eq 0 ] || [ "$DEPLOY_STATUS" = "DEPLOY-UNVERIFIED" ]; then
  RESULT="PARTIAL"
  EXIT_CODE=3
fi

# ---------- F-D14 + F-D18: heartbeat / attestation record (schema /9) ----------
# Schema /9 is schema /8 carried forward unchanged in shape; the
# version bump is the point — the v2.7 checker validates /9 records
# under the F-D24/F-D27/F-D28 rules (duplicate-key rejection,
# host validation, verdict raw bytes) plus the F-D35 host-URL
# grammar as completed by F-D36/F-D37, with the F-D38
# authority-only case folding in the F-D20 binding, and older
# records are rejected, not trusted. /4 added
# the fields the checker validates semantically:
# approval_verified (F-D16), deploy_expected_files (F-D18) and the
# per-host deploy_hosts attestation (F-D13a).
RUN_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
LAST_PUSH_UTC="$PREV_PUSH_UTC"
if [ "$PUSHED_TREE" -eq 1 ] || [ "$RESULT" != "PARTIAL" ]; then
  # A tree push landed this run, or stage 4 confirmed the remote already
  # carries exactly the approved tree (NO_CHANGE): the published state
  # is current as of this run.
  if [ "$STAGE4_OK" -eq 1 ]; then LAST_PUSH_UTC="$RUN_UTC"; fi
fi
LAST_DEPLOY_UTC="$PREV_DEPLOY_UTC"
if [ "$DEPLOY_STATUS" = "VERIFIED" ]; then LAST_DEPLOY_UTC="$RUN_UTC"; fi

json_or_null() { if [ -n "$1" ]; then printf '"%s"' "$1"; else printf 'null'; fi }
MISMATCH_JSON="[]"
if [ -n "${AGG_MISMATCH_FILE:-}" ] && [ -s "$AGG_MISMATCH_FILE" ]; then
  MISMATCH_JSON="["
  first=1
  while IFS= read -r mline; do
    [ -n "$mline" ] || continue
    if [ $first -eq 1 ]; then first=0; else MISMATCH_JSON="$MISMATCH_JSON, "; fi
    MISMATCH_JSON="$MISMATCH_JSON\"$mline\""
  done < "$AGG_MISMATCH_FILE"
  MISMATCH_JSON="$MISMATCH_JSON]"
  rm -f "$AGG_MISMATCH_FILE"
fi
{
  printf '{\n'
  printf '  "tool": "geaexsmp-preview-sync",\n'
  printf '  "version": 9,\n'
  printf '  "schema": "geaexsmp-sync-status/9",\n'
  printf '  "run_utc": "%s",\n' "$RUN_UTC"
  printf '  "last_attempt_utc": "%s",\n' "$RUN_UTC"
  printf '  "last_successful_push_utc": %s,\n' "$(json_or_null "$LAST_PUSH_UTC")"
  printf '  "last_verified_deploy_utc": %s,\n' "$(json_or_null "$LAST_DEPLOY_UTC")"
  printf '  "result": "%s",\n' "$RESULT"
  printf '  "source_url": "%s",\n' "$SOURCE_URL"
  printf '  "source_branch": "%s",\n' "$SOURCE_BRANCH"
  printf '  "source_sha": "%s",\n' "$SRC_SHA"
  printf '  "approved_sha": "%s",\n' "$APPROVED_SHA"
  printf '  "approval_ref": "%s",\n' "$APPROVAL_REF"
  printf '  "approval_verified": %s,\n' "$([ "${APPROVAL_VERIFIED:-0}" -eq 1 ] && echo true || echo false)"
  printf '  "pushed_commit": "%s",\n' "$PUSHED_COMMIT"
  printf '  "deployed_source_sha": %s,\n' "$DEPLOYED_SOURCE_SHA"
  printf '  "deploy_status": "%s",\n' "$DEPLOY_STATUS"
  printf '  "deploy_scope": "FULL_TREE",\n'
  printf '  "deploy_expected_files": %s,\n' "$DEPLOY_EXPECTED_FILES"
  printf '  "deploy_files_checked": %s,\n' "$DEPLOY_FILES_CHECKED"
  printf '  "deploy_mismatches": %s,\n' "$MISMATCH_JSON"
  printf '  "deploy_hosts": %s,\n' "$DEPLOY_HOSTS_JSON"
  printf '  "tree_verification": "%s",\n' "$([ "$STAGE4_OK" -eq 1 ] && echo PASS || echo FAIL)"
  printf '  "deploy_base_url": "%s"\n' "${DEPLOY_HOSTS[0]:-}"
  printf '}\n'
} > "$STATUS_FILE"

git add -- "$STATUS_FILE"
if git diff --cached --quiet -- "$STATUS_FILE"; then
  echo "Status record unchanged; no heartbeat commit needed."
else
  git commit -m "sync-status: $RESULT source ${SRC_SHA:0:12} deploy $DEPLOY_STATUS"
  if git push origin "refs/heads/$TARGET_BRANCH"; then
    echo "Heartbeat committed: $STATUS_FILE @ $RUN_UTC (result $RESULT, deploy $DEPLOY_STATUS)."
  else
    # F-D15: a rejected heartbeat is a FAILED run, never a quiet warning.
    echo "::error::HEARTBEAT PUSH REJECTED — the sync content commit $PUSHED_COMMIT WAS pushed, but the freshness attestation was NOT updated on the remote. Treat this run as FAILED and investigate before trusting freshness checks or re-dispatching."
    exit 1
  fi
fi
echo "Sync v2.7 run complete: result=$RESULT source=$SRC_SHA pushed=$PUSHED_COMMIT deploy=$DEPLOY_STATUS approval_ref=$APPROVAL_REF"
exit "$EXIT_CODE"
