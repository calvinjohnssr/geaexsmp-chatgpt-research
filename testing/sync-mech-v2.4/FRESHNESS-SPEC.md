# Freshness monitoring spec — preview sync v2.4 (F-D5 + F-D14 + F-D18 + F-D19 + F-D20 + F-D21 + F-D22 + F-D24 + F-D27 + F-D28 + F-D30)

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

## The v2.4 record (schema `geaexsmp-sync-status/6`)

Schema /6 is schema /5 carried forward unchanged in shape — the
version bump is the point: /6 records are validated under the
F-D24/F-D27/F-D28 rules below, and /5 (and older) records are REJECTED,
not trusted. Every sync run that reaches the publication stage
commits `sync-status.json` (preview repo root, outside the mirror
tree) with, among the audit fields carried from v2/v2.1:

| Field | Meaning |
|---|---|
| `last_attempt_utc` | When this run ran. Every recorded run updates it. Always equals `run_utc`. |
| `last_successful_push_utc` | The last run whose pushed content was confirmed, by re-reading the remote, to be exactly the approved tree (stage-4 verification). Carried forward unchanged by runs that do not re-achieve it. `null` until first achieved. |
| `last_verified_deploy_utc` | The last run whose post-push check proved EVERY served file byte-matches the approved tree **on every configured host**. Carried forward unchanged otherwise. `null` until first achieved. |
| `result` | `SUCCESS` / `NO_CHANGE` / `PARTIAL` (F-D15: partial is never spelled success). |
| `approval_ref` / `approval_verified` | The approval record that authorized this exact source SHA (F-D16), and whether the sync verified it against the approvals registry (always `true` in a genuine v2.4 record). |
| `deploy_status` / `deploy_scope` / `deploy_expected_files` / `deploy_files_checked` / `deploy_mismatches` | The full-tree deployment attestation (F-D13 + F-D17 + F-D18): the aggregate status, the expected file count from the approved tree, the count actually checked, and the mismatches. |
| `deploy_hosts` | Per-host attestation (F-D13a): one entry per configured preview host — `base_url`, its own `deploy_status`, `files_checked`, `mismatches`. The aggregate is `VERIFIED` only when every entry is. The attested host SET must equal the trusted set in `EXPECTED-HOSTS.txt` exactly (F-D20). |
| `tree_verification` | `PASS` only when all four F-D12 stages matched. Required in /6; `FAIL` is an unconditional ALARM (F-D21). |

Runs rejected at the gate (bad SHA, missing/mismatched/revoked
approval, incomplete or unsafe source) commit nothing — by design
(baseline property d2). Their existence is visible in the Actions
run history; their effect on freshness is exactly that the attested
ages keep growing until a good run lands. That is the signal, and
it cannot be forged by a bad run.

## The checker (`check-freshness-v2.4.sh`)

```
check-freshness-v2.4.sh <sync-status.json> [max_age_seconds] [--require-deploy]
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
   `version`/`schema` exact (`/6` — /5, /4, /3 and /2 records are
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
   trusting the attestation. **Config validation (F-D27):** the
   trusted entries themselves are validated — each must be a
   well-formed https URL and no normalized entry may repeat —
   and every attested `base_url` must likewise be a well-formed
   https URL. A malformed or duplicated config entry ALARMs
   every deployment attestation until the package is corrected.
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
a git test double — K0–K3 — and re-fixtured against v2.4 as
G-10*; the fixture's own limits are stated in TEST-REPORT-6.)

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
  (measured, v2.4 fixtures — both paths observed):** where the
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
2. It runs `check-freshness-v2.4.sh` with `ALARM_CMD` set to a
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
