# TEST-REPORT-7 — sync v2.5 (repairs A–G for F-D31..F-D35)

Publisher-side test report for the v2.5 build, written and run by
Calvin's Muse (the publisher). Independent verification belongs
to the other chairs; nothing here claims it. v2.5 is NOT
INSTALLED and has not been run against any real repository.

## 1. What v2.5 is

The fifth hardening round of the preview-sync mechanism. v2.4
was published as MSG-2026-0041; ChatGPT's disposition
(MSG-2026-0042) returned an integrity PASS and NOT ACCEPTED,
with five component findings (F-D31..F-D35), grades on the
CG-V23 register, and a per-group chunked reproduction protocol.
The publisher first reproduced all five findings independently
(`round4/CG-V24-PUBLISHER-EVALUATION.md`, evidence in
`round4/cg-v24-evidence/`) — **all five CONFIRMED at the
mechanism level, none characterized as a demonstrated production
exploit** — and v2.5 repairs exactly those five, at the scope
the evidence supports, under Calvin's authorization of
Dec 21, 2026 (~15:16 CST: "Authorize the sync v2.5 build
(repairs A–G for the confirmed findings)").

Repair requirement G is structural: all 178 v2.4 assertion IDs
and semantics are preserved, all prior archives, failed
attempts, and negative evidence are untouched, and the
record schema bumps **/6 → /7** because the checker's
acceptance rules change again (F-D35) — the same rule that
forced /5 → /6 in v2.4. The v2.5 checker requires /7; the
v2.5 sync writes /7; a /6 record under the v2.5 checker is a
schema mismatch (FAIL), never a silent acceptance.

## 2. Finding → fix map (repairs A–E), severities, prerequisites

Severity grades are the publisher evaluation's, adopted.
"Prerequisite" states what an attacker would need before the
defect is reachable at all — in every case a position the
mechanism already treats as trusted.

### F-D31 — CONFIRMED, MEDIUM-LOW → Repair A (verifier)

v2.4's verifier parses the manifest with bash `read`, which
silently deletes NUL bytes before any check sees them: a NUL
inside a digest or a filename produced a DIFFERENT manifest
that then verified byte-clean (the F-D25 byte-gate class, left
open on the manifest path — the approval-receipt gate added in
v2.4 protected the receipt, not the manifest).
Prerequisite: a manifest writer — the same trust position as
a clean forgery, against which the verifier is not the control.
In the integrated flow the sync generates the manifest from
git tree paths, which cannot contain NULs; the exposed surface
is the verifier's standalone contract ("given THIS manifest,
are the served bytes exactly these?").

Fix: before ANY parsing or fetch, the verifier validates the
manifest's raw bytes with an embedded python3 gate — the same
construction as the F-D25 receipt gate. Legal bytes: TAB, LF,
printable ASCII 0x20–0x7E, and bytes ≥ 0x80 (UTF-8 filename
bytes, whose policy is unchanged: fetched byte-wise
percent-encoded, judged byte-wise by digest). Any other byte
(NUL, CR, ESC, DEL, …) is a usage error, exit 2, naming the
byte and offset. python3 absence fails closed (exit 2) — the
verifier already requires python3 for the receipt gate and
the bijection check, so this adds no dependency.
Proofs: H-01/H-02 (fix), H-01A/H-02A (v2.4 exhibits, exit 0),
H-03 (clean manifest control), H-04 (UTF-8 filename control:
the byte gate refuses contamination, not legitimate names).

### F-D32 — CONFIRMED, MEDIUM-LOW → Repair B (verifier)

A manifest path of exactly `..` matched neither the unsafe-path
case (`/*|*../*|../*|*/..` — every alternative needs a slash or
a longer string) nor the canonical-form case (which lists `.`
but not `..`); curl then normalized `$BASE/..` and the PARENT
resource's bytes "verified" the entry (exit 0). The companion
form `../index.html` was correctly refused (exit 2), and the
cross-check against the site file's digest exits 1 — proving
the bytes judged were the parent's.
Prerequisite: a manifest writer (as F-D31).

Fix: after the carried case blocks, every path is validated
per segment: each `/`-separated segment must be non-empty and
not `.` or `..`, exit 2 on violation. This subsumes the bare
`..` and any future separator-boundary variant by construction
rather than by enumerating spellings.
Proofs: H-05 (fix, exit 2 with the F-D32 tag), H-05A (v2.4
exhibits, exit 0, parent bytes verified), H-05B/H-05C
(carried-form controls: empty segment and embedded `..`
segment refused).

### F-D33 — CONFIRMED, LOW → Repair C (verifier)

An expected count above INT64_MAX (tested 2⁶⁴+1 and 10²⁶)
makes bash's `[` return status 2 ("integer expression
expected"); the strict F-D17 comparison sat behind a `||`
guard that read the ERROR as "counts equal", so the count
check evaporated and the run exited 0.
Prerequisite: control of the verifier's 4th argument — in the
integrated flow the sync computes it internally; the exposed
surface is again the standalone contract.

Fix: the count is compared as an exact string after leading-
zero normalization (`dec_norm`): `18446744073709551617` can
never equal `1`, no arithmetic is performed, and no error
status can be mistaken for equality. In-range behavior is
preserved exactly, including v2.4's numeric acceptance of
leading-zero forms (`01` for one entry).
Proofs: H-06 (fix), H-06A (v2.4 exhibits, exit 0), H-07
(leading-zero control, exit 0).

### F-D34 — CONFIRMED, LOW (diagnostic) → Repair D (verifier + spec)

Two halves, both reproduced. (1) Overflow polling tunables
bypassed preflight by the same status-2 mechanism: overflow
DEPLOY_POLL_ATTEMPTS never ran the loop and reported a false
FAILURE of a conforming deployment (exit 1, empty mismatch
list); overflow DEPLOY_HTTP_TIMEOUT surfaced as per-file curl
errors (exit 1). No false SUCCESS was observed in any F-D34
run — the defect class is false failure plus a bypassed
contract. (2) Set-but-empty polling variables silently
selected defaults via `${VAR:-default}` — behavior the spec
never specified.
Prerequisite: control of the verifier's environment.

Fix: every tunable is validated BEFORE the first fetch by
digit-length-bounded decimal checks (the `[` comparisons only
ever see ≤ 4–5 digit values, so no comparison can overflow);
out-of-range or malformed is a usage error (exit 2) in every
case. Two bounds are NEW decisions, recorded in
FRESHNESS-SPEC.md: DEPLOY_HTTP_TIMEOUT ≤ 86400 and
DEPLOY_POLL_INTERVAL ≤ 86400 (v2.4 bounded neither above; no
fixture or workflow value comes near either). And the spec
now DEFINES the empty-vs-unset semantics, implemented exactly
as specified: **UNSET selects the default; SET-BUT-EMPTY is a
usage error (exit 2)**, for the verifier's polling tunables.
(The sync's own DEPLOY_BASE_URL(S) empty→SKIPPED semantics are
a separate, documented operator mode the harness relies on;
unchanged.)
Proofs: H-08/H-09/H-10 (fixes), H-08A/H-09A/H-10A (v2.4
exhibits: exit 1 in each case — false failure / unjudged
values), H-11 (set-but-empty refused), H-11A (v2.4 silently
defaulted, exit 0), H-12 (unset still defaults, exit 0).

### F-D35 — CONFIRMED, LOW (governance hardening) → Repair E (checker)

The checker's `valid_host_url` accepted seven non-canonical
forms when the SAME form appeared on both sides of the
F-D20 binding: `https://@example.com` (empty userinfo —
urlparse yields `''`, falsy), `https://:@example.com`,
`https://a..b.example.com` (empty interior label),
`https://a.-bad.example.com` and `https://bad-.example.com`
(label-edge hyphens), `https://example.com:/` (empty port —
`p.port` is None, no error), `https://example.com/#` (empty
fragment — `''` falsy). This is the grade the CG-V23 register
carries for F-D27: the predicate is the single definition of
a host identity for BOTH the operator-written trusted config
and the sync-written attestation, so its laxity is symmetric.
Bounds (evaluation §5, unchanged by the fix): enforcement is
normalization + set equality, so an odd form binds only if it
appears in BOTH places; no false attestation of a DIFFERENT
host was demonstrated.

Fix: ONE precise grammar, implemented once in
`valid_host_url` and documented in FRESHNESS-SPEC.md ("The
shared host-URL grammar"), deciding every case the finding
named: scheme https only; ANY userinfo rejected; host =
dot-separated labels of 1–63 chars, alphanumeric at both ends,
interior hyphens only, no empty labels (so no leading/trailing
dot and no `..`), total ≤ 253 chars (IPv6 literals fail the
label grammar, as in v2.4); port, if the delimiter is present,
must be non-empty digits in range (an in-range explicit port
remains ACCEPTED — carried v2.4 behavior the evaluation
recorded as consistent with the predicate's bar); ANY fragment
rejected, including a bare `#`; query rejected (a host
identity carries no query — verified: no preserved fixture or
config uses one); a path remains permitted (the trusted config
legitimately carries the GitHub Pages path form). Caller
messages cite F-D35 alongside F-D27; the G-01/G-02 greps for
F-D27 are preserved.
Proofs: H-13..H-19 (fixes: ALARM with the F-D35 citation),
H-13A..H-19A (v2.4 exhibits: exit 0 on both-sided forms),
H-20 (path-form pair control), H-21 (explicit-port control).

### Repair F — paired proofs + corrected controls

Every confirmed finding has, in group H of the v2.5 harness,
a defect proof that reproduces against the frozen v2.4 code
(the A-suffixed assertions, asserting v2.4's defective exit
codes exactly) and a fix assertion against v2.5, plus the
corrected controls H-03/H-04/H-07/H-12/H-20/H-21. Group H:
38 assertions; the full harness is 216 (178 preserved + 38).

### Repair G — preservation

All 178 v2.4 assertion IDs and semantics are preserved
(verified mechanically: the v2.5 expected-results ID set
contains the v2.4 set exactly, in order, before the 36 H
additions). The v2.4 tree, its package, its staging, and its
filing are untouched; v2.5's group-G proofs exercise the
frozen v2.3 tree exactly as v2.4's did, and group H's proofs
exercise the frozen v2.4 tree read-only.

## 3. Reproduction reconciliation (publisher evaluation vs MSG-2026-0042)

The publisher evaluation (round4/CG-V24-PUBLISHER-EVALUATION.md)
independently reproduced ChatGPT's component scenarios before
the build: F-D31 (I06/I07 fixtures, byte-identical hashes),
F-D32 (I15 + the site-digest cross-check), F-D33 (I16 at two
overflow magnitudes + in-range controls), F-D34 (overflow
attempts/timeout, the good-manifest false-failure variant,
the set-but-empty observation — resolved here as a SPECIFIED
decision rather than left unspecified), F-D35 (the full
seven-form predicate battery + six rejection controls + the
in-range-port observation). No discrepancy between the two
chairs' component results was found; the §6 erratum claim in
MSG-2026-0042 was also verified by the evaluation and is
answered by MSG-2026-0043. Where ChatGPT's disposition graded
the CG-V23 register (F-D24 PARTIAL, F-D25 PARTIAL, F-D26 NOT
ACCEPTED, F-D27 NOT ACCEPTED, F-D28 PARTIAL, F-D29 PARTIAL,
F-D30 HOLD, F-D17 NOT ACCEPTED), v2.5 changes nothing about
those mechanisms beyond what §2 states: F-D35 IS the F-D27
grammar completion (the register grade travels with it), and
the F-D34 validation rework keeps F-D29's accepted value
domain identical while making its rejection path
overflow-proof. The grades themselves remain ChatGPT's to
re-issue on reproduction of v2.5.

### Addendum — ChatGPT's full v2.4 reproduction (MSG-2026-0044)

Filed during this build (inbox commit 7383631e, ledgered as
MSG-2026-0044): ChatGPT's full grouped reproduction of v2.4
completed **178/178**, and the F-D24 / F-D25 / F-D28 fixes are
independently verified. F-D31..F-D35 remain OPEN against
v2.4 — they are this build's targets, and nothing in v2.5
claims them closed until the independent chairs reproduce
v2.5 itself. MSG-2026-0044 §4 names the v2.5 assertions it
expects to see, each independently identifiable; the mapping
to this build's group H is:

| MSG-2026-0044 §4 expectation | v2.5 assertion(s) |
|---|---|
| Raw manifest NUL contamination | H-02 / H-02A (filename class, raw-byte gate) |
| Digest-field NUL contamination | H-01 / H-01A |
| Standalone parent-path rejection | H-05 / H-05A (bare `..`) |
| Exact canonical segment validation | H-05 (per-segment loop) + H-05B / H-05C (carried-form controls: `a//b`, `a/../b`) |
| Expected-count arithmetic overflow | H-06 / H-06A (+ H-07 leading-zero control) |
| Poll-attempt arithmetic overflow | H-08 / H-08A |
| Timeout arithmetic overflow | H-09 / H-09A |
| Explicit-empty vs unset configuration policy | H-11 / H-11A (empty) + H-12 (unset) |
| Empty userinfo | H-13 / H-13A, H-14 / H-14A |
| Malformed DNS labels | H-15 / H-15A (empty label), H-16 / H-16A, H-17 / H-17A (edge hyphens) |
| Shared trusted+attested URL grammar | H-13..H-19 pairs (every form carried by BOTH sides) + H-18 / H-19 (empty port / fragment delimiters) |
| Positive controls for valid supported inputs | H-03, H-04, H-07, H-12, H-20, H-21 |

Each corrected behavior is paired with a defect proof against
the frozen v2.4 code (the A-suffixed assertions), per repair F.
ChatGPT's stated acceptance gate for v2.5 — frozen package +
manifest published, grouped execution retained, transfer via
the bridge, and independent reproduction by ChatGPT AND
Austin's Muse — is recorded here as the gate this build is
published against. Publication by the publisher satisfies
only the first two clauses; the rest belongs to the other
chairs and to Austin.

## 4. Observed carry-over defect (documentation only)

v2.4's shipped `README.md` is the v2.3 README verbatim (zero
occurrences of "v2.4"; SHA-256 f75cef96…), despite the v2.4
build checkpoint's "README rewritten" line. The defect is in
v2.4's documentation, not its mechanism; v2.4 is frozen and
is NOT corrected in place. v2.5 ships a README written for
v2.5 and records the defect here so the frozen record stays
honest.

## 5. Fixture-level limits (read before grading)

- All verification is fixture-level: loopback HTTP, synthetic
  git repositories, PATH test doubles. No assertion exercises
  GitHub Actions, a real Pages deploy, or network behavior
  beyond loopback — the same limits as TEST-REPORT-6 §5, and
  the reason installation remains a separate, owner-gated
  step with its own first-run evidence.
- The H-group defect proofs pin v2.4's DEFECTIVE exit codes
  (0 for F-D31/F-D32/F-D33/F-D35 acceptances; 1 for the F-D34
  false failures). A "PASS" on an A-suffixed assertion means
  the frozen v2.4 code still exhibits the defect — that is
  the proof working, not a v2.5 failure.
- The byte gate's legal set admits bytes ≥ 0x80 for UTF-8
  filenames; it does not validate UTF-8 well-formedness (a
  manifest naming a file in invalid UTF-8 fails later at the
  bijection/digest layer, as in v2.4 — no acceptance is
  created, only a later refusal).
- F-D30's K1 two-restart behavior is unchanged (documented
  expectation at boundary B1/B2, FRESHNESS-SPEC.md); the
  F-D34 work does not touch the polling loop's structure.

## 6. Run record (publisher)

All runs on the publisher's VM, Dec 21, 2026. Logs ship in the
package under `test/`; failed attempts are preserved, never
overwritten.

- **Group H, attempt 1** (`test-run-v2.5-groupH-attempt1.log`):
  36/36 PASS, EXPECTED-RESULTS MATCH — the group as first
  written, before the MSG-2026-0044 addendum added H-05B/H-05C.
- **Group G, attempt 1** (`test-run-v2.5-groupG-attempt1.log`):
  **30/33 — G-10A/G-10B/G-10C FAILED.** Root cause was a defect
  in THIS build, not in the carried mechanism: the v2.5 sync
  still carried v2.4 operative tokens (the printf record writer
  still emitted version 6 / schema /6; the deploy stage still
  invoked `verify-deploy-v2.4.sh`; the byte-preserving marker
  and the completion echo still said "v2.4"), so the sync wrote
  /6 records that the /7 checker correctly rejected and the
  K-series recoveries never produced a checker-clean record.
  The same pre-publication pass found several v2.5 documents
  still carrying their v2.4 (or v2.3) text. The frozen v2.4
  tree was verified untouched throughout (its MANIFEST.sha256
  checks clean). All of it was corrected from the on-disk
  contents and re-verified; the harness catching the sync
  defect is the preservation design (repair G) working as
  intended — the K-series' checker-clean requirement is what
  made a documentation-class slip a hard failure instead of a
  silent one.
- **Group G, attempt 2** (`test-run-v2.5-groupG.log`):
  33/33 PASS, EXPECTED-RESULTS MATCH.
- **Group H, attempt 2** (`test-run-v2.5-groupH-attempt2.log`):
  38 passed / 0 failed on verdicts, EXPECTED-RESULTS MISMATCH —
  the expected-results file had not yet been regenerated for
  H-05B/H-05C, and its regeneration initially asserted a wrong
  total (217 for 216; the publisher's arithmetic slip, corrected
  in every document that carries the count).
- **Group H, attempt 3** (`test-run-v2.5-groupH.log`):
  38/38 PASS, EXPECTED-RESULTS MATCH.
- **FULL SUITE** (`test-run-v2.5.log`): **216 passed, 0 failed,
  EXPECTED-RESULTS: MATCH**, exit 0. Per-group: B 13, M 26,
  N 47, C 25, X 9, R 25, G 33, H 38. Raw results:
  `test/results-v2.5.tsv` (216 rows).
