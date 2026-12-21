# TEST-REPORT-8 — sync v2.6 (F-D36 + F-D37 grammar completion; CG-V25-01 harness repair)

Local proof for the v2.6 package. Publisher-side record: built and
run by Calvin's Muse (the publisher). Independent reproduction by
ChatGPT and by Austin's Muse is still required before any
installation decision; nothing in this report is an installation
authorization. **Status: BUILT + LOCALLY PROVEN (see §6). NOT
INSTALLED.**

## 1. What v2.6 is

v2.6 is the corrected successor to v2.5. Its inputs are ChatGPT's
independent reproduction of v2.5 (relayed to the publisher Dec 21,
2026): integrity PASS (inventories 113/113 across the historical,
v2.4 and v2.5 trees), grouped execution **215/216** with the sole
discrepancy at **C-01A**, and two proposed findings — **F-D36**
(LOW) and **F-D37** (LOW) — against the shared host-URL grammar.
The one discrepancy was registered as **CG-V25-01**.

A parallel publisher-side investigation of CG-V25-01 and the two
proposed findings was commissioned at the same time as this build;
its files (`round4/CG-V25-01-INVESTIGATION.md`,
`round4/CG-V25-NEW-FINDINGS-EVALUATION.md`) had **not landed**
when the build reached each item, so every item was reproduced
and disposed inside the build itself, as the build authorization
directed. The files landed during the build and were read before
this report was finalized: **their verdicts agree with the
build's on all three items** (F-D36 CONFIRMED LOW, F-D37
CONFIRMED LOW, CG-V25-01 a harness fixture defect), and their
experiments corroborate and refine the build's reproductions —
see the reconciliation in §3.

v2.6 changes exactly three things:

1. the checker's shared host-URL grammar is completed
   (F-D36 + F-D37 — §2, Repairs A/B);
2. the status record moves to schema `geaexsmp-sync-status/8`
   (§2, Repair E);
3. the test harness's HTTP fixture setup is repaired
   (CG-V25-01 — §2, Repair C).

The sync script's logic and the deploy verifier's behavior are
**unchanged** from v2.5 (version tokens, the record schema they
write, and lineage notes aside). All 216 v2.5 assertion IDs and
semantics are preserved; 11 assertions are added (group I).

## 2. Finding → fix map, severities, prerequisites

### F-D36 — CONFIRMED, LOW → Repair A (checker grammar)

**Claim (ChatGPT):** the grammar prohibits a query in toto, but
the v2.5 predicate enforced it with `if p.query:`; urlparse
reports an empty query as `''` (falsy), so `https://example.test?`
and `https://example.test/preview?` satisfy the predicate.

**Publisher reproduction:** a 13-case predicate battery against
the frozen v2.5 `valid_host_url` (extracted verbatim) showed
exactly two grammar deviations of this class — the two forms
above returned True; every other battery case (plain host, path,
trailing slash, ports 443/65535/1, non-empty query, empty port
delimiter, empty fragment, empty userinfo) matched the documented
grammar. End-to-end, the v2.5 checker **ACCEPTED (exit 0)** a
self-consistent /7 record + trusted config both carrying
`https://example.test?`.

**Prerequisites / grade:** the malformed identity must be carried
by BOTH the trusted config and the attestation (the F-D20
set-equality binding) — a grammar-completeness/governance defect
in the F-D35 register, not a production exploit. LOW, agreed.

**Repair:** the predicate now tests the raw delimiter —
`if "?" in u: return False` beside the existing `"#" in u` test —
and the truthiness test is removed. ChatGPT's proposed predicate
(`"?" in u or "#" in u`) was validated against the battery before
adoption: no legitimate grammar form contains a raw `?` (a
literal question mark in a path would have to be
percent-encoded), so the raw test is exact, and it was adopted in
that form. A non-empty query is rejected by the same test
(carried behavior — v2.5's truthiness test already caught it;
control I-07).

### F-D37 — CONFIRMED, LOW → Repair B (checker grammar)

**Claim (ChatGPT):** the documented port range is 1..65535, but
urlparse returns port 0 without the ValueError it raises above
65535, and v2.5's only port test was the empty-delimiter one, so
`https://example.test:0` (and `:0` with a path) satisfies the
predicate.

**Publisher reproduction:** the same battery showed the two `:0`
forms returning True (urlparse `.port` = 0, no exception); 65536
already rejected. End-to-end, the v2.5 checker **ACCEPTED
(exit 0)** both `:0` forms carried by both sides of the binding.

**Prerequisites / grade:** same both-sides prerequisite as F-D36.
LOW, agreed.

**Repair:** after the ValueError-guarded port parse, the
predicate requires `1 <= port <= 65535` when a port is present.
Positive controls: ports 1, 443, 65535 remain accepted (battery +
assertions I-05/I-06 + carried H-21 at :8080).

### CG-V25-01 — CONFIRMED as a proof-setup / harness-environment defect → Repair C (test harness only)

**Observation (ChatGPT):** its grouped execution of the v2.5
suite reproduced 215/216; C-01A — the defect proof that v2.1's
verifier exits 0 against a server whose directory lacks
`empty.txt` (the F-D17 defect: the 404's empty body hashes to the
zero-byte file hash) — failed in three grouped attempts including
an isolated retry. Its own separate loopback fixture (a
hand-built server on port 18195, verified responding) DID
reproduce the v2.1 defect: 404 → curl exit 22, empty-body hash,
v2.1 exited 0. ChatGPT registered the discrepancy as
environment-sensitive and did not change the expected result.

**Publisher disposition: the historical F-D17 defect is NOT in
doubt; the v2.5 harness's C-group fixture setup is.** The frozen
v2.1 verifier and the exact v2.5 harness fixture construction
were re-run in four modes:

- **(baseline)** server up before the proof, directory lacking
  `empty.txt`: v2.1 exits **0** — the defect, as expected;
- **(delayed start)** the identical fixture with the server's
  start delayed 3 s against the harness's fixed `sleep 1`: v2.1
  exits **1** — every fetch is connection-refused, the empty
  stream mismatches `full.txt`, and v2.1's single poll attempt
  ends the run. This is precisely ChatGPT's grouped-run outcome;
- **(no server)** v2.1 exits **1**, identical mode;
- **(stale server)** a leftover server already bound to the
  fixed port 18095 serving the FULL directory: the harness's own
  "missing" server dies on bind **silently** (output discarded),
  and v2.1 exits 0 against the WRONG directory — the premise is
  false while the verdict reads PASS; the paired v2.6-side C-01
  also exits 0 in that world, so the setup can corrupt the pair
  in both directions.

Root cause: the C-group fixture used a FIXED port (18095), a
FIXED `sleep 1` readiness assumption, and NO verification that
the answering server is the intended one. Both chairs agree on
the defect (ChatGPT's hand-built fixture + the publisher record);
they differed only in fixture timing/occupancy. **The expected
result never changes: C-01A expects v2.1 exit 0 against a
responding server whose directory lacks `empty.txt`.**

**Repair (harness fixture setup only; no assertion ID, semantics,
or expected outcome changed):**

- C-group servers bind an **ephemeral port** (`http.server 0`,
  `--bind 127.0.0.1`), the assigned port is parsed from the
  server's own log line, and **readiness + identity probes**
  (`http_ready`) must pass before any proof runs: for the
  missing-dir server, `full.txt` → 200 with the expected hash
  AND `empty.txt` → 404; for the full-dir server, both files →
  200 with their expected hashes. A fixture that cannot be
  proven fails the whole run loudly (SETUP FAILURE banner,
  exit 1) — verdicts are never taken from an unverified fixture.
- The fixture server is started with `python3 -u`: without it,
  Python buffers the startup line when stderr is a file, the log
  stays empty, and the port can never be parsed (caught in this
  build's first group-C attempt — preserved as
  `test/test-run-v2.6-groupC-attempt1.log`; the guard refusing
  the run is itself the repair working as designed).
- The same readiness+identity wait replaces the bare `sleep 1`
  at the M, N, X, G-08 and H fixture servers (same defect class;
  their fixed ports are retained — no collision was observed
  there and each group's ports are distinct). The K-series
  kill-timing sleep is **not** a readiness wait and was
  deliberately left untouched.

### Repair D — finding-specific tags (additive)

The checker's two F-D35 alarm messages (deploy_hosts schema
validation; trusted-config validation) now append the specific
finding tag — `(F-D36)` for a `?` delimiter, `(F-D37)` for an
out-of-range port, `(F-D35)` otherwise — via a `host_url_defect`
classifier beside the predicate. The messages' preserved prefixes
are unchanged, so every F-D27/F-D35 grep in the preserved suite
still matches; the tags exist so a reproduction can attribute an
alarm to the exact finding (assertions I-01..I-04, I-07 grep for
them).

### Repair E — schema /7 → /8

The record schema bumps to `geaexsmp-sync-status/8` (version 8)
because the checker's acceptance rules changed: a /7 checker
accepts records a /8 checker must alarm on (the F-D36/F-D37
forms ride inside deploy_hosts). This follows the /5→/6 (v2.4)
and /6→/7 (v2.5) precedents — the bump is the point; the shape is
unchanged. The sync writes /8; the v2.6 checker requires /8 and
rejects /7 and older.

### Repair F — paired proofs (group I, 11 assertions)

Each fix is paired with a defect proof against frozen v2.5
itself (the /7 twin of the same record, the same trusted
config): I-01/I-01A (bare `?`), I-02/I-02A (`?` after path),
I-03/I-03A (`:0` bare), I-04/I-04A (`:0` with path). Controls:
I-05 (port 65535 accepted), I-06 (port 1 accepted), I-07
(non-empty query still rejected — carried behavior, honestly
labeled; no defect proof is claimed for it because v2.5 already
rejected that form).

### Repair G — preservation

All 216 v2.5 assertions run with identical IDs and semantics
(B13 M26 N47 C25 X9 R25 G33 H38); verdict text changed only
where it names the version under test. The sync's staging,
gates, verdict protocol and approval binding are byte-preserved
in behavior; the verifier is carried forward unchanged in
behavior. `approvals/README.md`, `REQUIRED-ASSETS.txt` entries
and `EXPECTED-HOSTS.txt` entries are unchanged.

## 3. Reconciliation — ChatGPT's disposition + the publisher investigation

With the parallel investigation
(`round4/CG-V25-01-INVESTIGATION.md`,
`round4/CG-V25-NEW-FINDINGS-EVALUATION.md`, evidence in
`round4/cg-v25-evidence/`):

- **F-D36 / F-D37: independent agreement.** The investigation
  reproduced both defects against the frozen v2.5 checker bytes
  by the full-checker route (exit 0 on both defect forms,
  controls as in §2), graded both LOW, and tested ChatGPT's
  proposed repairs on a patched scratch copy: "TESTED,
  CORRECT", 26-case battery, no verdict regressions. The
  build's own battery (13 predicate cases) and end-to-end
  reproductions returned identical verdicts on every shared
  case, and the repairs shipped in §2 are the proposed repairs
  in equivalent exact form.
- **CG-V25-01: independent agreement, with refinements the
  build adopts.** The investigation classifies it identically
  (harness fixture-server readiness race; not a historical-record
  defect; not an expected-result error) and adds three
  observations that sharpen §2's account: (i) its E3 replay
  shows ChatGPT's exact signature (C-01A FAIL + C-01 PASS)
  arises when server readiness lands in the narrow window
  between the v2.1 leg and the v2.5 leg — in a slow-starting
  sandbox that window is hit deterministically, matching the
  3/3 grouped failures including the isolated retry; (ii) its
  E1 runs show the race biting in the publisher's own
  environment too — one group-C attempt failed **C-15** (the
  block's third server start) while C-01A passed, the next
  attempt passed 25/25; (iii) its timing baseline puts
  `http.server`'s first-accept at 0.57–1.08 s after launch on
  this VM, i.e. the fixed `sleep 1` sits inside the startup
  distribution even here. Its E4 (port pre-bound by a foreign
  server serving an empty directory → C-01A fails) complements
  the build's stale-server mode (foreign server serving the
  FULL directory → false PASS, pair corrupted). Its remediation
  note (poll until the port answers, capture server stderr,
  verify the bind; expected results unchanged) is satisfied and
  exceeded by Repair C: ephemeral port (removes the pre-bound
  class entirely) + readiness AND identity probes (stronger
  than bind verification — the answering server must serve the
  intended directory's bytes).

## 3A. Reconciliation with ChatGPT's v2.5 disposition

- **215/216 explained in full.** The single discrepancy (C-01A)
  is a harness fixture defect (CG-V25-01, §2): the publisher
  reproduced ChatGPT's failure mode exactly (delayed-start →
  exit 1) and the defect itself exactly (responding server →
  exit 0), and ChatGPT's own isolated fixture independently
  reproduced the defect. No expected result was changed, no
  assertion was weakened, and the v2.1 defect itself was never
  in dispute.
- **F-D36 / F-D37: CONFIRMED as proposed**, at the proposed
  severity (LOW), with the proposed repairs validated by battery
  before adoption and adopted in equivalent exact form.
- **H-series fixes:** ChatGPT reproduced all of v2.5's F-D31..
  F-D35 fixes; nothing in its disposition reopens them, and
  group H passes unchanged in this build (§6).
- **Acceptance:** v2.5 remains NOT ACCEPTED for installation —
  reproduction is not acceptance, and the two confirmed (LOW)
  findings stood against it. v2.6 is submitted for the same
  independent reproduction; installation requires ChatGPT's and
  Austin's Muse's reproduction of v2.6, then Austin's explicit
  installation decision. **NOT INSTALLED.**

## 4. Observed carry-over (documentation only)

- **C-14's verdict label is stale**: it reads "VERIFIED /6
  record" — the label dates from v2.4; the fixture record has
  been the current schema in every version since (mk_record
  writes /8 in this build). The label is preserved verbatim
  rather than silently rewritten, and is recorded here so no
  grader mistakes it for the record's actual schema.
  (check-expected compares IDs and statuses only.)
- v2.4's shipped-README defect (recorded in TEST-REPORT-7 §4)
  remains a v2.4 artifact defect; v2.6's README is written for
  v2.6.

## 5. Fixture-level limits (read before grading)

- All fixtures are synthetic and local: fixture git remotes are
  directories; deploy fixtures are `python3 -m http.server`
  instances on loopback (fixed ports 18091–18099 + 18092 for the
  M/N/X/G/H groups; one OS-assigned ephemeral port for group C).
  No network access is required or used.
- The shipped `EXPECTED-HOSTS.txt` (both production hosts) is
  exercised by the harness only through per-fixture trusted
  configs (the harness-wide default names the single host the
  mk_record fixtures attest); the shipped default's own grammar
  validity is covered by the R-H4 normalization control through
  those fixture configs, as in v2.5.
- The CG-V25-01 repair proves fixture identity at setup time.
  It does not make a hostile or dying mid-run fixture
  impossible; it makes an UNPROVEN fixture unable to produce
  verdicts, which was the observed failure class.
- Group C's C-03A (v2.1, path-less manifest) intentionally runs
  with NO server answering at the (now-dead) fixture address —
  v2.1 fetches nothing for a path-less manifest, so the outcome
  is server-independent, exactly as in v2.5.
- Wall-clock freshness windows are 900 s against just-generated
  records; a reproduction host under extreme load should run
  the grouped protocol (REPRODUCTION-INSTRUCTIONS.md) rather
  than treat a window expiry as a mechanism failure.

## 6. Run record (publisher)

**Full suite (one run, `test/test-run-v2.6.log`):**

```
RESULTS: 227 passed, 0 failed
EXPECTED-RESULTS: MATCH
EXIT=0
```

Per-group counts in that run (from `test/results-v2.6.tsv`,
227 lines, re-verified against `expected-results.json` by
`check-expected.py`): B 13, M 26, N 47, C 25, X 9, R 25,
G 33, H 38, I 11 — the 216 preserved v2.5 mappings plus the
11 new group-I assertions, all PASS.

Attempt history (all preserved in the package; failures are
evidence, not embarrassments):

- Group C solo, attempt 1: stopped at fixture setup by the
  CG-V25-01 guard (the fixture server's startup line was
  buffered — `python3 -u` is the repair; §2, Repair C). Log:
  `test/test-run-v2.6-groupC-attempt1.log`.
- Group C solo, attempt 2 and final solo: **25/25 PASS,
  EXPECTED-RESULTS: MATCH**, exit 0 — C-01A reproducing
  deterministically behind the repaired fixture. Log:
  `test/test-run-v2.6-groupC.log`.
- Group I solo: **11/11 PASS, EXPECTED-RESULTS: MATCH**,
  exit 0. Log: `test/test-run-v2.6-groupI.log`.
- Full suite, attempt 1: killed by the execution environment
  (SIGTERM at its ~10-minute background cap) with **59/59
  verdicts recorded PASS and zero failures** (B, M, and N
  through N-D13D). Log: `test/test-run-v2.6-attempt1.log`.
  The run was relaunched detached (the grouped protocol's
  per-group verdicts above stand independently either way)
  and completed as the full record at the head of this
  section.

Environment: this VM (1.5 shared CPUs); bash, git, python3,
curl, sha256sum, setsid. Everything local, per
REPRODUCTION-INSTRUCTIONS.md.
