# Freshness monitoring spec — preview sync v2.7 (F-D5 + F-D14 + F-D18 + F-D19 + F-D20 + F-D21 + F-D22 + F-D24 + F-D27 + F-D28 + F-D30 + F-D31 + F-D32 + F-D33 + F-D34 + F-D35 + F-D36 + F-D37 + F-D38)

**Status: SPEC + CHECKER + LOCAL ALARM-DELIVERY PROOF. Nothing in
this package enables a schedule, a cron, or an alarm delivery by
itself.** Wiring the alarm is a separate, explicit decision by
Austin / Austin's Muse at install time — and v2.2 defines exactly
what "wired" must mean, because v2 left it vague and v2.1's
checker, for all its strictness, still manufactured two classes of
false green.

## What was wrong (audit findings F-D5 HIGH, F-D14 HIGH, F-D18 HIGH, F-D19 HIGH)

- v1 had no heartbeat at all: a stalled sync was invisible.
- v2 added a heartbeat but conflated three different facts into
  one timestamp, and its checker extracted the timestamp with
  `grep` — a malformed file containing the right substring passed
  as "fresh".
- v2.1 fixed the format problem (strict JSON, versioned schema,
  three separate ages) — but ChatGPT's independent scenarios then
  proved **semantic** false greens (F-D18): records that were
  format-valid yet attested nothing (null revision identities,
  disagreeing SHAs, skipped deployments, zero-file verifications,
  null run timestamps). And the checker **never looked at its own
  validator's exit status** (F-D19): when the Python subprocess
  died with exit 7, its empty output flowed through and the
  checker exited 0. A monitor that cannot detect its own death is
  worse than no monitor.
- v2.2 fixed those — and ChatGPT's next adversarial round
  (MSG-2026-0024, 53 scenarios) proved three more classes
  (F-D20/F-D21/F-D22): the checker took the expected host set from
  the attestation itself, so missing/duplicated/substituted hosts
  passed; it never read the mismatch lists or `tree_verification`,
  and Python's `bool`-is-`int` subclassing let JSON booleans pose
  as file counts; and its verdict loop silently discarded a final
  unterminated output line, so trailing ALARM bytes after an OK
  never reached the verdict. v2.3 closes all three.
- The CG-V23 register (MSG-2026-0030 §5; publisher evaluation in
  `round4/CG-V23-PUBLISHER-EVALUATION.md`) then confirmed, against
  v2.3, that its JSON parser resolved **duplicate keys**
  last-value-wins at every nesting level (F-D24, HIGH): a record
  whose bytes attest a failing value early and a passing value
  late was read as the passing attestation. It also showed that
  neither side of the host comparison was validated as a URL
  (F-D27 hardening) and that the verdict stream was consumed as
  text — bash `read` deletes NUL bytes, so byte contamination
  was normalized before the grammar saw it (F-D28 hardening).
  v2.4 closes all three, and this spec additionally defines the
  interruption boundaries (F-D30) the CG-V23-10 evaluation
  fixtured: the states a kill can actually leave behind, and
  what restart recovery must do from each.
- ChatGPT's v2.4 disposition (MSG-2026-0042) and the publisher's
  independent reproduction (`round4/CG-V24-PUBLISHER-EVALUATION.md`)
  then confirmed five component findings against v2.4, all in
  the deploy verifier's and the checker's input handling:
  the verifier parsed the manifest as shell text, so NUL bytes
  were silently deleted before judging (F-D31); a manifest path
  of exactly `..` escaped both path case lists and verified the
  PARENT resource (F-D32); an expected count beyond bash's
  integer range errored the comparison into "equal" (F-D33);
  the polling tunables shared that overflow class and had
  unspecified empty-vs-unset semantics (F-D34); and the
  checker's host-URL predicate accepted non-canonical forms —
  empty userinfo, empty DNS labels, edge hyphens, empty
  port/fragment delimiters — whenever the same form appeared
  on both sides of the F-D20 binding (F-D35). ChatGPT's full
  grouped reproduction of v2.4 (MSG-2026-0044, 178/178)
  verified the F-D24/F-D25/F-D28 fixes and left F-D31..F-D35
  OPEN. **v2.5 closes all five**; the manifest contract, the
  polling-tunable semantics, and the shared host-URL grammar
  are defined in their own sections below.

  ChatGPT's independent grouped reproduction of v2.5 (215/216;
  the sole discrepancy, CG-V25-01, was a defect in the test
  harness's fixture setup, not in the mechanism — see
  TEST-REPORT-8) proposed two residual grammar acceptances,
  both CONFIRMED by publisher reproduction: an EMPTY query
  delimiter passed because the grammar's no-query rule was
  enforced by a truthiness test and urlparse reports an empty
  query as '' (F-D36); and an explicit port 0 passed the
  documented 1..65535 range because urlparse returns 0 without
  error (F-D37). **v2.6 closes both** in the shared grammar
  below.
- ChatGPT's MSG-2026-0056 §8 lead, the publisher-side
  investigation (`round4/NORMALIZE-HOST-CASE-INVESTIGATION.md`),
  and ChatGPT's offline disposition (MSG-2026-0066) then
  confirmed one residual identity weakness in the F-D20
  binding's normalization: `normalize_host` lowercased the
  ENTIRE URL including its path, so two distinct case-sensitive
  deployment paths collapsed to one trusted identity (F-D38,
  LOW; not reachable under the shipped bare-host configuration,
  whose entries carry no path). **v2.7 closes it**: case folds
  only through the authority; path bytes are preserved exactly.
  The normalization contract is defined with the grammar below.

## The v2.7 record (schema `geaexsmp-sync-status/9`)

Schema /9 is schema /8 carried forward unchanged in shape — the
version bump is the point: /9 records are validated under the
F-D24/F-D27/F-D28 rules below plus the F-D35 host-URL grammar
as completed by F-D36/F-D37, with the F-D38 authority-only case
folding in the binding normalization, and /8 (and older)
records are REJECTED, not trusted. Every sync run that reaches the publication stage
commits `sync-status.json` (preview repo root, outside the mirror
tree) with, among the audit fields carried from v2/v2.1:

| Field | Meaning |
|---|---|
| `last_attempt_utc` | When this run ran. Every recorded run updates it. Always equals `run_utc`. |
| `last_successful_push_utc` | The last run whose pushed content was confirmed, by re-reading the remote, to be exactly the approved tree (stage-4 verification). Carried forward unchanged by runs that do not re-achieve it. `null` until first achieved. |
| `last_verified_deploy_utc` | The last run whose post-push check proved EVERY served file byte-matches the approved tree **on every configured host**. Carried forward unchanged otherwise. `null` until first achieved. |
| `result` | `SUCCESS` / `NO_CHANGE` / `PARTIAL` (F-D15: partial is never spelled success). |
| `approval_ref` / `approval_verified` | The approval record that authorized this exact source SHA (F-D16), and whether the sync verified it against the approvals registry (always `true` in a genuine v2.7 record). |
| `deploy_status` / `deploy_scope` / `deploy_expected_files` / `deploy_files_checked` / `deploy_mismatches` | The full-tree deployment attestation (F-D13 + F-D17 + F-D18): the aggregate status, the expected file count from the approved tree, the count actually checked, and the mismatches. |
| `deploy_hosts` | Per-host attestation (F-D13a): one entry per configured preview host — `base_url`, its own `deploy_status`, `files_checked`, `mismatches`. The aggregate is `VERIFIED` only when every entry is. The attested host SET must equal the trusted set in `EXPECTED-HOSTS.txt` exactly (F-D20). |
| `tree_verification` | `PASS` only when all four F-D12 stages matched. Required in /9; `FAIL` is an unconditional ALARM (F-D21). |

Runs rejected at the gate (bad SHA, missing/mismatched/revoked
approval, incomplete or unsafe source) commit nothing — by design
(baseline property d2). Their existence is visible in the Actions
run history; their effect on freshness is exactly that the attested
ages keep growing until a good run lands. That is the signal, and
it cannot be forged by a bad run.

## The checker (`check-freshness-v2.7.sh`)

```
check-freshness-v2.7.sh <sync-status.json> [max_age_seconds] [--require-deploy]
```

Three layers, in order:

1. **Format (F-D14 + F-D21 typing + F-D24 key uniqueness).**
   Parses the file as strict JSON (python3) with an
   `object_pairs_hook` that **rejects any duplicate key at any
   nesting level** (F-D24): a byte stream attesting two values
   for one field — the CG-V23-03/04 construction, failing values
   first and passing values last — is not one attestation and is
   never resolved in the favorable direction. Malformed JSON is an ALARM, never a pass.
   Validates the schema: required fields present (now including
   `deploy_mismatches` and `tree_verification`),
   `version`/`schema` exact (`/9` — /8, /7, /6, /5, /4, /3 and /2 records are
   REJECTED, not trusted), enums for `result`/`deploy_status`,
   full-SHA formats, `deploy_scope` must be `FULL_TREE`,
   `tree_verification` must be `PASS` or `FAIL`, well-formed
   `deploy_hosts` entries (each with a `mismatches` list),
   `approval_ref` present. Every integer field is type-checked
   with `type(x) is int`: **JSON booleans are not integers**
   (F-D21 — Python's `isinstance(True, int)` is `True`, which is
   how v2.2 accepted `true` as a file count).
2. **Semantics (F-D18 + F-D20 + F-D21).** A format-valid record
   must also be *consistent*: `source_sha == approved_sha`;
   `approval_verified` is `true`; `run_utc` is a real timestamp
   and equals `last_attempt_utc`; neither milestone postdates the
   run attesting it; no timestamp in the future;
   `tree_verification: FAIL` ALARMs unconditionally. A `VERIFIED`
   deployment claim additionally requires:
   `deployed_source_sha == source_sha` (non-null),
   `deploy_files_checked == deploy_expected_files >= 1`,
   `last_verified_deploy_utc == run_utc` (this run verified it —
   history cannot pose as current), every `deploy_hosts` entry
   `VERIFIED` with the full count checked, and **empty mismatch
   lists at both levels** — aggregate and per-host (F-D21: a
   VERIFIED host carrying named mismatches is a contradiction,
   and ALARMs whatever the aggregate claims). Deployment is
   "in scope" when `--require-deploy` is passed **or** the record
   configures hosts; in scope, `SKIPPED` is an ALARM, and the
   last verified deployment must exist and be within the age
   limit. **Host-set binding (F-D20):** whenever deployment is
   attested at all — a `VERIFIED` aggregate, any `deploy_hosts`
   entries, or `--require-deploy` — the record's normalized host
   set must equal the trusted set in `EXPECTED-HOSTS.txt`
   (beside the checker, or `$EXPECTED_HOSTS_FILE`) **exactly**:
   no missing host, no duplicates, no substitutions. The trusted
   configuration is independent of any record; a missing,
   unreadable, or empty one is an ALARM, never a fallback to
   trusting the attestation. **Config validation (F-D27 +
   F-D35):** the trusted entries themselves are validated —
   each must satisfy the shared host-URL grammar defined below
   and no normalized entry may repeat — and every attested
   `base_url` must satisfy the same grammar. A malformed or
   duplicated config entry ALARMs every deployment attestation
   until the package is corrected.
3. **Verdict protocol (F-D19 + F-D22 + F-D28).** Before any
   parsing, the validator's output is gated as **raw bytes**
   (F-D28): TAB, LF and printable ASCII are the only legal
   bytes; a NUL, another control byte, DEL, or a non-ASCII byte
   makes the stream a validator failure — contamination is
   never normalized away by the shell's text handling. The Python validator is
   a subprocess whose **exit status is captured and enforced**:
   it exits `0` with exactly one terminal `OK` line, or `3` with
   exactly one terminal `ALARM` line. The shell rejects — as a
   validator failure, ALARM + exit 1 — any other exit status,
   empty output, an unrecognized line, output after the verdict,
   multiple verdicts, or a verdict that contradicts the exit
   status. The stream is consumed **completely** (F-D22): both
   read loops use `read ... || [ -n "$line" ]`, so a final line
   without a trailing newline is validated like any other — an
   unterminated `ALARM` or garbage tail after an `OK` can no
   longer be silently discarded into a green exit. The checker's
   own exit is 0 **only** on a validated `OK` verdict.

The checker prints the three ages separately (attempt / successful
push / verified deploy) before its verdict, and ALARMs (exit 1)
on: missing file; malformed JSON; any schema or semantic
violation; `result: PARTIAL`; `deploy_status: DEPLOY-UNVERIFIED`;
any timestamp in the future or in an impossible relationship;
last attempt older than the limit (default 21600s = 6h); last
successful push missing or older than the limit; and — when
deployment is in scope — last verified deploy missing or older
than the limit.

## The shared host-URL grammar (F-D35 + F-D36 + F-D37) and the binding normalization (F-D38)

One grammar defines a host identity for BOTH the operator-written
trusted configuration (`EXPECTED-HOSTS.txt`) and the sync-written
attestation (`deploy_hosts[].base_url`). It is implemented once —
`valid_host_url` in the checker — and applied to both sides, so
the F-D20 set-equality binding can never be satisfied by a form
neither side should have carried. A string is a valid host URL
iff ALL of the following hold:

- the scheme is exactly `https`;
- there is **no userinfo** — any `@` form, including an empty
  userinfo (`https://@host`) or an empty password
  (`https://:@host`), is rejected;
- the host is a dot-separated sequence of labels, each 1–63
  characters, each starting and ending with an ASCII letter or
  digit, interior characters letters/digits/hyphens; **no empty
  labels** (so no leading dot, no trailing dot, no `..`); the
  whole host is at most 253 characters. (IPv6 literals fail the
  label grammar, as they did in v2.4 — no deployment host is one.);
- a port, **if the `:` delimiter is present at all**, is a
  non-empty run of digits whose value is in 1..65535; an
  explicit in-range port (e.g. `:8080`) is ACCEPTED (carried
  v2.4 behavior), an empty port (`https://host:`) is rejected,
  and port 0 is rejected by an explicit range test — urlparse
  returns 0 without the ValueError it raises above 65535, so
  v2.5's delimiter-only test let it through (F-D37);
- **no fragment** — any `#`, including a bare trailing `#`, is
  rejected;
- **no query** — a host identity carries no `?` **in any
  form**: a non-empty query and a bare trailing `?` alike are
  rejected, by testing the raw delimiter — urlparse reports an
  empty query as '', so v2.5's truthiness test let a bare `?`
  through (F-D36). (No preserved fixture or configuration uses
  a query in either form.);
- a path is permitted (the trusted configuration legitimately
  carries the GitHub Pages path form,
  `https://calvinjohnssr.github.io/Geaex.github.io/`).

**The binding normalization (F-D38).** The F-D20 comparison is
performed on normalized forms, and the normalization is part of
this contract: surrounding whitespace is stripped and trailing
slashes are stripped; then case is folded ONLY through the end
of the authority — the scheme and the host[:port], the
components RFC 3986 §6.2.2.1 defines as case-insensitive — and
the path's bytes are preserved EXACTLY, because a path is
case-sensitive (§3.3). Two identities that differ only in path
case are DIFFERENT identities and must not compare equal
(v2.6 folded the whole string, so they did — F-D38). Scheme or
host case differences still normalize away; a record attesting
`https://CALVINJOHNSSR.GITHUB.IO/Geaex.github.io` satisfies a
trusted entry `https://calvinjohnssr.github.io/Geaex.github.io`,
and a record attesting `.../geaex.github.io` does not.

v2.4's predicate accepted the first, second, fourth and fifth
violations above whenever the identical string appeared on both
sides of the binding (F-D35, CONFIRMED by the publisher
evaluation's predicate battery). Enforcement remains
normalization + set equality, so the grammar's role is
governance: it decides which strings may name a deployment host
at all. v2.5's restated grammar still let the two delimiter
forms marked F-D36/F-D37 above through its own enforcement;
v2.6's enforcement tests the raw delimiters and the numeric
range directly, so the stated grammar and the enforced grammar
are the same grammar. v2.7's normalization, stated above, is
enforced by the same single `normalize_host` on both sides of
the binding, so the stated normalization and the enforced
normalization are likewise the same normalization.

## The deploy verifier's manifest contract (F-D31 + F-D32 + F-D33)

The verifier (`verify-deploy-v2.7.sh`) answers one question:
given THIS manifest, are the served bytes exactly these? Its
input contract, as of v2.5 (carried unchanged by v2.7):

- **Raw bytes first (F-D31).** Before any parsing or fetch, the
  manifest's raw bytes are validated: legal bytes are TAB, LF,
  printable ASCII (0x20–0x7E), and bytes ≥ 0x80 (UTF-8 filename
  bytes). Any other byte — NUL, CR, ESC, DEL, any C0/C1 control —
  is a usage error (exit 2) naming the byte and offset. The
  shell never judges a normalized rendering of the manifest.
  Filename policy is unchanged: names are fetched byte-wise
  percent-encoded and judged byte-wise by digest.
- **Canonical paths, per segment (F-D32).** Every manifest path
  is relative, `/`-separated, and validated segment by segment:
  each segment must be non-empty and not `.` or `..`. The bare
  `..` — which in v2.4 matched neither case list and resolved
  to the parent resource — is refused (exit 2) before any fetch,
  as is every other non-canonical form.
- **Exact counts (F-D33).** The expected file count is compared
  as a decimal string (leading zeros normalized), never as a
  shell integer: a value beyond the integer range cannot error
  the comparison into "equal". In-range behavior, including the
  acceptance of leading-zero forms, is unchanged.

## The deploy verifier's polling tunables (F-D34)

`DEPLOY_POLL_ATTEMPTS` (default 12, range 1–1000),
`DEPLOY_HTTP_TIMEOUT` (default 10, range 1–86400), and
`DEPLOY_POLL_INTERVAL` (default 10, range 0–86400; fractional
values permitted) are validated BEFORE the first fetch, by
digit-length-bounded decimal checks that cannot themselves
overflow. A malformed or out-of-range value is a usage error
(exit 2) in every case — never a silent pass, never a false
failure of a conforming deployment. (The timeout and interval
upper bounds are new in v2.5; v2.4 bounded neither.)

**Empty-vs-unset semantics (specified here; the verifier
implements exactly this):** for these three variables, UNSET
selects the default. SET-BUT-EMPTY is a usage error (exit 2) —
an operator who names a variable has expressed an intent the
default would silently override. This rule is scoped to the
verifier's polling tunables; the sync's own `DEPLOY_BASE_URL(S)`
empty→SKIPPED behavior is a separate, documented operator mode
(an unconfigured deployment check), and is unchanged.

## Interruption boundaries (F-D30)

The sync pushes twice: the content commit, then the heartbeat
commit carrying `sync-status.json`. A kill (runner death,
network cut, SIGKILL) can land at four boundaries. Git ref
updates are atomic — a push's outcome on the remote is always
binary, *landed* or *not landed*, never a third state — so these
four boundaries enumerate every remote state an interruption
can produce. **At no boundary does any remote record claim a
state that is not true of the remote at the time it was
written.** (Fixtured against v2.3 by the CG-V23 evaluation with
a git test double — K0–K3 — and re-fixtured unchanged against
v2.4 and v2.5 as G-10*; the fixture's own limits are stated in
TEST-REPORT-7.)

- **B0 — before the content push.** The remote carries the
  previous run's state and the previous run's record. Nothing
  about the interrupted run is attested anywhere.
- **B1 — content push in flight.** The ref names the old commit
  (not landed) or the new one (landed). No status record for
  the interrupted run exists on the remote in either case.
  *Not landed:* the content commit is stranded in the dead
  run's local clone. **Restart behavior (measured):** the first
  restart finds the commit already in its local HEAD, takes the
  `NO_CHANGE` path (which never re-pushes a content commit),
  and stage 4 honestly reports the remote mismatch — exit 3,
  `result: PARTIAL`, `tree_verification: FAIL`,
  `last_successful_push_utc: null` — a record this checker
  ALARMs on. That run's heartbeat push incidentally carries the
  stranded commit to the remote as its parent, so the **second
  restart verifies clean** (exit 0). The cost of a
  kill-before-landing is one extra restart cycle to full green
  — a delayed green, never a false one.
- **B2 — content landed, heartbeat not pushed.** The remote
  tree is the new approved tree; the remote record is still
  the *previous* run's — truthful about its own run, silent
  about the new tree. Consumers read the record, so the new
  content is unattested until a restart. **Restart behavior
  (measured — both paths observed in the fixtures):** where the
  kill lands decides the path. If the push had completed (the
  run died waiting on the client side), the first restart
  finds local and remote HEAD already equal and takes the
  `NO_CHANGE` path — **one restart converges** (exit 0; the
  publisher evaluation's fixture measured this case). If the
  kill landed mid-transfer, the first restart re-runs the
  full path; its stage 4 compares the remote's WHOLE repo
  tree against the approved source tree and honestly reports
  the difference — exit 3, `result: PARTIAL`,
  `tree_verification: FAIL` — whenever the preview repo's
  root carries files the source repo does not (the fixture
  preview carries `README-preview.md`; `public/` itself is
  byte-identical). That is a false FAIL, never a false pass:
  the run declines to attest a tree it cannot prove identical
  under its own comparison. The **second restart** then takes
  the `NO_CHANGE` path (whose comparison is `public/`-scoped)
  and **verifies clean** (exit 0). Either way: no false
  attestation at any point, and full green costs at most one
  extra restart cycle.
- **B3 — heartbeat push in flight.** The record outcome is
  binary: the previous record, or the interrupted run's record
  — which, if it landed, is fully truthful, because the sync
  writes it only after stage-4 and deploy verification of the
  very state it describes. A `SUCCESS` record that existed only
  in the killed run's *local* tree was never published and is
  overwritten by the next run before anything consumes it.
  **One restart converges.**

## Mandated alarm delivery (what the installer MUST wire)

The checker supports delivery via the `ALARM_CMD` environment
variable: on any ALARM (including a validator failure) it executes
`ALARM_CMD` via `bash -c` with `ALARM_REASON` and
`ALARM_STATUS_FILE` exported, and reports whether delivery itself
succeeded. A failed delivery is reported but **never** converts
the alarm into a pass. **The mandated production wiring is:**

1. A scheduled workflow (in the preview repo or a monitoring repo
   — NOT the sync workflow itself) or an equivalent external
   scheduler fetches `sync-status.json` from the preview repo's
   `main` branch (the attestation production actually carries —
   never a local copy).
2. It runs `check-freshness-v2.7.sh` with `ALARM_CMD` set to a
   real notification, e.g. `gh issue create --title "Preview sync STALE" --body "$ALARM_REASON"` or the team's paging equivalent. `EXPECTED-HOSTS.txt` must sit beside the checker (or `$EXPECTED_HOSTS_FILE` must point at the trusted copy) — without it, any deployment attestation ALARMs by design (F-D20).
3. The checker run itself must ALSO fail (non-zero) on ALARM, so
   the staleness is visible in the Actions tab even if delivery
   breaks.

**Local proof (in TEST-REPORT-4):** the v2.2 harness runs the
checker with `ALARM_CMD` pointed at a recording sink and
demonstrates delivery firing on malformed and stale records, NOT
firing on a valid fresh record, firing on a *dead validator*
(F-D19), and the alarm standing even when `ALARM_CMD` itself
fails. Delivery to a real notification channel is install-time
wiring and is not claimed by this package.

## Acceptance criteria for whoever wires it

- A backdated `last_successful_push_utc` (> limit) makes the
  check exit 1 (proven locally, fixtures N-D14).
- A malformed, schema-violating, or **semantically void** record
  exits 1 (proven locally, fixtures N-D14 + C-06…C-10, C-17).
- A record whose attested host set differs from the trusted set
  in `EXPECTED-HOSTS.txt` — missing, duplicated, or substituted
  hosts — exits 1 (proven locally, fixtures R-H1…R-H3, with
  defect proofs against v2.2).
- A `VERIFIED` claim with nonempty mismatches, boolean counts, or
  `tree_verification: FAIL`/missing exits 1 (fixtures R-S1…R-S4).
- A `PARTIAL` or `DEPLOY-UNVERIFIED` record exits 1 even when
  fresh (proven locally).
- A dead or incoherent validator exits 1 (proven locally,
  fixtures C-11…C-13), including one whose output ends in an
  unterminated line (fixtures R-V1/R-V2, F-D22) or carries
  byte contamination (fixture G-05, F-D28).
- A record containing a duplicate JSON key — at the top level
  or nested inside a `deploy_hosts` entry — exits 1 (fixtures
  G-03/G-04, F-D24), as does a trusted configuration carrying a
  duplicate or malformed entry, or a record attesting a
  malformed `base_url` (fixtures G-01/G-02, F-D27).
- A manifest carrying a NUL byte — in a digest or a filename —
  makes the deploy verifier exit 2 before any fetch (fixtures
  H-01/H-02, F-D31), as does a manifest path of exactly `..`
  (fixture H-05, F-D32) and an expected count beyond the shell
  integer range (fixture H-06, F-D33); each is paired with a
  defect proof that the v2.4 verifier accepted or misjudged it.
- A polling tunable that is out of range, malformed, or
  set-but-empty makes the deploy verifier exit 2 before any
  fetch (fixtures H-08..H-11, F-D34); unset tunables select the
  documented defaults (fixture H-12).
- A host URL in any F-D35 form — empty userinfo, empty DNS
  label, label-edge hyphen, empty port or fragment delimiter —
  ALARMs the checker when carried by both the trusted
  configuration and the attestation (fixtures H-13..H-19),
  while legitimate forms (path-carrying base URLs, explicit
  in-range ports) still pass (fixtures H-20/H-21).
- The alarm demonstrably reaches its sink in the local harness;
  the production channel must be test-fired once at wiring time
  and the test recorded in the install report.

## Known limits

- The 6h default threshold is a policy choice from the audit, not
  a measurement; with manual approval-gated syncs, legitimate
  gaps can exceed it (overnight). The alarm means "look", not
  "the site is down".
- Timestamps are the syncing machine's clock (UTC); the checker
  also alarms on future timestamps and impossible relationships
  (clock-skew/forgery guards).
- Freshness of the attestation is not freshness of content:
  compare `source_sha` against Calvin's fork HEAD to judge
  content drift.
- The semantic rules validate a record's *internal* consistency.
  They cannot prove a record was written by a genuine run — that
  is what the approval gate, the registry, and git history are
  for. A forged record must still be committed to the preview
  repo by a writer, where it is visible in history.
- The trusted host set (F-D20) is a configuration, not a
  measurement: it names the two hosts the project has authorized
  today. A legitimate future single-host or third-host deployment
  model requires editing `EXPECTED-HOSTS.txt` as a package change
  (with re-acceptance) *before* the first record attesting it is
  expected to pass — until then such a record ALARMs, by design.
