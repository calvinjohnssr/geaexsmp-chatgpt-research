# TEST-REPORT-9 — sync v2.7 (F-D38: normalization folds case through the authority only; path bytes preserved)

Local proof for the v2.7 package. Publisher-side record: built and
run by Calvin's Muse (the publisher). Independent reproduction by
ChatGPT and by Austin's Muse is still required before any
installation decision; nothing in this report is an installation
authorization. **Status: BUILT + LOCALLY PROVEN (see §6). NOT
INSTALLED.**

## 1. What v2.7 is

v2.7 is the corrected successor to v2.6. Its single input is
**F-D38**, the `normalize_host` path-case finding:

- raised as a source-review HYPOTHESIS by ChatGPT in
  MSG-2026-0056 §8 (expressly not a finding when raised);
- CONFIRMED by the publisher-side investigation
  (`round4/NORMALIZE-HOST-CASE-INVESTIGATION.md`, Dec 21, 2026):
  synthetic end-to-end reproductions against the frozen v2.6
  checker showed the collapse in both directions and in the
  composed case+trailing-slash form, with the neighbouring
  both-variants cases failing closed and the shipped bare-host
  configuration unreachable;
- dispositioned by ChatGPT's offline exercise (MSG-2026-0066):
  confirmed narrowly — only the case-only path variation passed
  unexpectedly; LOW agreed for the frozen configuration;
- approved for build by Austin (MSG-2026-0068 Choice 5: build
  the F-D38 v2.7 corrective package with regression evidence,
  independent checking only, installation separate) and by
  Calvin (build approval, Dec 22, 2026).

v2.7 changes exactly two things:

1. the checker's binding normalization folds case only through
   the authority and preserves path bytes (F-D38 — §2,
   Repair A);
2. the status record moves to schema `geaexsmp-sync-status/9`
   (§2, Repair B).

The sync script's logic and the deploy verifier's behavior are
**unchanged** from v2.6 (version tokens, the record schema they
write, and lineage notes aside). All 227 v2.6 assertion IDs and
semantics are preserved; 10 assertions are added (group J).

## 2. Finding → fix map

### F-D38 — CONFIRMED, LOW → Repair A (checker normalization)

**Claim (ChatGPT, MSG-2026-0056 §8):** sync v2.6's
`normalize_host` lowercases the entire URL including its path,
so two distinct case-sensitive deployment paths might collapse
to one trusted identity.

**Publisher reproduction (investigation, preserved at
`round4/normalize-host-case-evidence/`):** complete synthetic
schema-/8 records (VERIFIED, 15/15 files, deployed == source ==
approved, current timestamps) driven through the frozen v2.6
checker against a path-bearing trusted config
(`https://calvinjohnssr.github.io/Geaex.github.io` +
`https://preview.geaexsmp.net`):

| Case | Construction | v2.6 result |
|---|---|---|
| A | record attests the exact config pair | exit 0 (control) |
| B | record attests the path all-lowercase | **exit 0 — COLLAPSE** |
| C | record attests mixed-case vs lowercase config | **exit 0 — COLLAPSE, symmetric** |
| D | record attests a genuinely different path | exit 1 — ALARM |
| E | record attests BOTH case variants | exit 1 — ALARM (duplicate, by collapse) |
| F | config lists BOTH case variants | exit 1 — ALARM (duplicate, by collapse) |
| G | record attests path ALL-UPPERCASE + trailing slash | **exit 0 — COLLAPSE** |
| H | record attests uppercase bare host vs shipped config | exit 0 — correct (host folding is RFC-correct) |

**Prerequisites / grade:** a path-bearing trusted identity must
be in force; the shipped `EXPECTED-HOSTS.txt` names two bare
origins and no path, so the shipped configuration is **not
reachable** by this defect. The record must still pass every
F-D18 semantic check. An identity-substitution weakness in one
comparison — not a forgery primitive, not a demonstrated
production exploit. **LOW**, agreed by both chairs.

**Repair:** `normalize_host` now strips whitespace and trailing
slashes exactly as before, then folds case only up to the end of
the authority (scheme + host[:port] — the RFC 3986 §6.2.2.1
case-insensitive components) and preserves the path bytes
exactly. The normalized string is still used only inside the
F-D20 binding comparison; it is never used as a fetch URL (as in
v2.6, `verify-deploy` fetches the raw `$BASE` and the sync
writes the raw configured strings). The repair was unit-tested
against all ten investigation constructions before the harness
group was written (B, C, G flip to not-equal; A, D, H, the
trailing-slash control, and the authority-fold controls are
unchanged).

**Mechanism note for Cases E/F:** under v2.6 the both-variants
constructions alarmed by *duplicate* detection, because the
variants collapsed to one normalized string. Under v2.7 they no
longer collapse, so no duplicate exists; the same constructions
alarm by *set inequality* instead (the attested or trusted set
is strictly larger). The fail-closed outcome is preserved; the
mechanism changes, and group J's verdict texts say so plainly
(J-04/J-05) rather than claiming the duplicate rule fired.

### Repair B — schema /8 → /9

The record schema bumps to `geaexsmp-sync-status/9` (version 9)
because the checker's acceptance rules changed: a /8 checker
accepts records a /9 checker must alarm on (the F-D38 forms ride
inside deploy_hosts). This follows the /5→/6 (v2.4), /6→/7
(v2.5) and /7→/8 (v2.6) precedents — the bump is the point; the
shape is unchanged. The sync writes /9; the v2.7 checker
requires /9 and rejects /8 and older.

### Repair C — paired proofs (group J, 10 assertions)

Each collapse form is paired with a defect proof against frozen
v2.6 itself (the /8 twin of the same record, the same trusted
config): J-01/J-01A (path attested all-lowercase vs mixed-case
config — investigation Case B), J-02/J-02A (the symmetric form —
Case C), J-07/J-07A (path all-uppercase + trailing slash —
Case G). Controls: J-03 (exact-case pair passes — Case A),
J-06 (uppercase authorities with byte-exact paths pass — the
Case H property, in path-bearing form). Fail-closed pair:
J-04 (record attests both variants — Case E construction),
J-05 (config names both variants — Case F construction), both
alarming by set inequality per the mechanism note above.

### Repair D — preservation

All 227 v2.6 assertions run with identical IDs and semantics
(B13 M26 N47 C25 X9 R25 G33 H38 I11); verdict text changed only
where it names the version under test. The sync's staging,
gates, verdict protocol and approval binding are byte-preserved
in behavior; the verifier is carried forward unchanged in
behavior. `approvals/README.md`, `REQUIRED-ASSETS.txt` entries
and `EXPECTED-HOSTS.txt` entries are unchanged (the
EXPECTED-HOSTS header now states the F-D38 comparison rule; the
entries themselves are byte-identical).

## 3. Reconciliation — investigation + ChatGPT disposition

- **Cases A–H all accounted for.** A → J-03; B → J-01/J-01A;
  C → J-02/J-02A; G → J-07/J-07A; H → J-06 (authority folding,
  in the path-bearing form) plus the preserved R-H4 bare-host
  control; D (genuinely different path) was already an ALARM in
  v2.6 and remains one — it is the same set-inequality mechanism
  the preserved R-H3 substitution assertion exercises, so no new
  assertion was minted for it; E/F → J-04/J-05 with the
  mechanism change stated on the record (§2).
- **ChatGPT's MSG-2026-0066 disposition** confirmed F-D38
  narrowly with five synthetic schema-/8 records (only the
  case-only path variation passed unexpectedly) and agreed LOW
  for the frozen configuration; its request for a corrected
  package + regression evidence is exactly what Austin approved
  as Choice 5 and what this package is. The five-record exercise
  and this build's ten-assertion group J agree on every shared
  case.
- **Acceptance:** v2.6 remains NOT ACCEPTED for installation on
  this publisher's record — reproduction (227/227, MSG-2026-0061)
  is not acceptance, Austin's Decision 9 independent
  verification precedes any Decision 8 installation call, and
  F-D38 stood confirmed against it. v2.7 is submitted for the
  same independent checking; installation is Austin's explicit
  separate decision. **NOT INSTALLED.**

## 4. Observed carry-over (documentation only)

- **C-14's verdict label is stale**: it reads "VERIFIED /6
  record" — the label dates from v2.4; the fixture record has
  been the current schema in every version since (mk_record
  writes /9 in this build). The label is preserved verbatim
  rather than silently rewritten, as in v2.6, and is recorded
  here so no grader mistakes it for the record's actual schema.
  (check-expected compares IDs and statuses only.)

## 5. Fixture-level limits (read before grading)

- All fixtures are synthetic and local: fixture git remotes are
  directories; deploy fixtures are `python3 -m http.server`
  instances on loopback (fixed ports 18091–18099 + 18092 for the
  M/N/X/G/H groups; one OS-assigned ephemeral port for group C).
  No network access is required or used.
- Group J fixtures are checker-only: synthetic records and
  trusted configs on disk, no servers. The path-bearing trusted
  pair they use is the package's own GitHub Pages project-site
  form; it is a fixture identity, not a production
  configuration change — the shipped `EXPECTED-HOSTS.txt`
  remains bare-host, exactly as in v2.6.
- The shipped `EXPECTED-HOSTS.txt` (both production hosts) is
  exercised by the harness only through per-fixture trusted
  configs (the harness-wide default names the single host the
  mk_record fixtures attest); the shipped default's own grammar
  validity is covered by the R-H4 normalization control through
  those fixture configs, as in v2.6.
- Wall-clock freshness windows are 900 s against just-generated
  records; a reproduction host under extreme load should run
  the grouped protocol (REPRODUCTION-INSTRUCTIONS.md) rather
  than treat a window expiry as a mechanism failure.

## 6. Run record (publisher)

**Group J solo run (`test/test-run-v2.7-groupJ.log`):**

```
RESULTS: 10 passed, 0 failed
EXPECTED-RESULTS: MATCH
EXIT=0
```

**Full suite (one run, `test/test-run-v2.7.log`):**

```
RESULTS: 237 passed, 0 failed
EXPECTED-RESULTS: MATCH
EXIT=0
```

Per-group counts in that run (from `test/results-v2.7.tsv`,
237 lines, re-verified against `expected-results.json` by
`check-expected.py`): B 13, M 26, N 47, C 25, X 9, R 25,
G 33, H 38, I 11, J 10 — the 227 preserved v2.6 mappings plus
the 10 new group-J assertions, all PASS.

Attempt history (all preserved in the package; failures are
evidence, not embarrassments):

- Full-suite attempt 1 was killed by an execution-environment
  restart with **7 verdicts recorded PASS and zero failures**
  (group B through B-B5). Log: `test/test-run-v2.7-attempt1.log`.
  The run was relaunched as a tracked background process and
  completed as the full record at the head of this section.

Environment: this VM (1.5 shared CPUs); bash, git, python3,
curl, sha256sum, setsid. Everything local, per
REPRODUCTION-INSTRUCTIONS.md.
