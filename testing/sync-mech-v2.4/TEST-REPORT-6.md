# TEST-REPORT-6 — sync-mech v2.4: the CG-V23 corrections

**Status of the mechanism: NOT INSTALLED.** v2.4 is a candidate
package. It exists because ChatGPT's adversarial disposition of
v2.3 (MSG-2026-0030, inbox commit dd33051e) returned NOT ACCEPTED
FOR INSTALLATION: of its ten CG-V23 scenarios, nine executed, two
produced the expected rejections (07, 09), and seven produced
unexpected acceptances (01, 02, 03, 04, 05, 06, 08); its harness
reproduction also stopped at 66/145 under an environment timeout
with no terminal verdict. The publisher-side evaluation
(`round4/CG-V23-PUBLISHER-EVALUATION.md`, evidence in
`round4/cg-v23-evidence/`) independently re-tested every scenario
with locally constructed fixtures. This report is the publisher's
record of what v2.4 changes, what each finding is worth, where the
two evaluations diverged and how the divergence resolves, and
what the v2.4 suite proves. Publisher results are publisher
results: they are not independent verification, and nothing in
this report upgrades them to it.

Record format note: v2.4 writes status records as
`geaexsmp-sync-status/6` (schema version 6). The bump follows the
/4→/5 precedent: the checker's acceptance rules changed (F-D24,
F-D27, F-D28), so the record version moves with them; the v2.4
checker requires /6 and alarms on anything else.

---

## 1. Per-finding fix map

| Finding | Source | Defect (one line) | v2.4 fix | Fixtures |
|---|---|---|---|---|
| F-D24 | CG-V23-03, 04 | Duplicate JSON keys accepted last-value-wins at every level of the status record; a forged record exits 0 | Freshness validator parses with a duplicate-rejecting `object_pairs_hook`; any duplicate key, at any depth, is a schema failure | G-03/G-03A (top level), G-04/G-04A (nested) |
| F-D25 | CG-V23-06 | Approval receipt parsed by bash `read`, which deletes NUL bytes before the grammar runs; `ACT\0IVE` and a NUL-embedded `approved_sha` passed | Receipt is parsed by a byte-exact Python stage before any field is trusted: byte gate (TAB, LF, 0x20–0x7E only, offset reported), strict grammar (exactly the four keys, each once, no unknown lines), values stripped of space/tab only. CRLF is now refused, not stripped | G-06/G-06A (status), G-06B/G-06C (approved_sha) |
| F-D26 | CG-V23-08 | Manifest path → URL mapping was not a bijection: a percent-encoded name was "verified" against the decoded file's bytes without being fetched; space-named files could not be verified at all | Canonical relative paths enforced at parse (`.`/`./` segments, `//`, trailing `/`, backslash, control bytes are usage errors); every path is percent-encoded byte-wise except `[A-Za-z0-9._~/-]`, so a literal `%` fetches as `%25`; duplicate-URL mappings rejected before fetching | G-08/G-08A (`./` class), G-08B/G-08C (percent class), G-08D/G-08E (space class) |
| F-D27 | CG-V23-01, 02 | Trusted host configuration was never validated: duplicate entries collapsed silently; a malformed entry (`not-a-url`) compared equal to a mirroring attestation | Checker validates the trusted config before any set logic: every entry must be a well-formed https URL (shared `valid_host_url()` grammar, also applied to attested `base_url` values); normalized duplicates are an F-D27 alarm | G-01/G-01A (pair + duplicate), G-01B/G-01C (duplicates-only config), G-02/G-02A (malformed mirrored) |
| F-D28 | CG-V23-05 | The checker's verdict stream was parsed by bash `read` with no raw-byte validation; a NUL inside a well-formed OK line was deleted and the line accepted | The checker validates the validator's raw output bytes before the verdict loop: anything outside TAB, LF, 0x20–0x7E is an alarm naming the offending byte count. The protocol is ASCII, so the shipped validator now speaks it: its emitted strings were made ASCII-clean (em-dashes in alarm text became `--`) — during the build, the gate correctly caught the validator's own non-ASCII alarm text, which is why the fix is two-sided | G-05/G-05A |
| F-D29 | CG-V23-09 | Polling tunables used unvalidated: `DEPLOY_POLL_ATTEMPTS=abc` crashed the verifier's loop test ("integer expression expected", misleading summary); an empty checker `max_age` died as a Python ValueError traceback | Verifier validates attempts (integer 1–1000), interval (non-negative number), timeout (positive integer) before any fetch, exit 2 with a named message; checker rejects an empty `max_age` argument as a usage error, exit 2 | G-09/G-09A (verifier), G-09B/G-09C (checker) |
| F-D30 | CG-V23-10 | Interrupted-push recovery was unspecified and untested: no defined expected state at push boundaries | Specification only — **no mechanism change**. FRESHNESS-SPEC.md §"Interruption boundaries" defines B0–B3 and the restart behavior at each; the K-series fixtures test the definition against isolated local repositories with a git test double and SIGKILL | G-10 (K1), G-10A (K1 recovery), G-10B (K2), G-10C (K3), G-10D (K1 vs v2.3) |
| — | CG-V23-07 | Hypothesized registry escape via an intermediate symlinked directory | No defect on either version (containment holds on canonicalized paths); control retained and extended | G-07/G-07A |

Every fix is paired with a defect proof: the A-suffixed fixture
runs the same construction against **v2.3 itself** and asserts
v2.3 exhibits the acceptance (or, for G-07A and G-10D, asserts the
carried behavior honestly where v2.3 already held).

## 2. Severity dispositions

Severity is assigned per finding, with its threat model and
prerequisites — not uniformly (per the disposition's direction).
The standing context for all of them: the sync runs only in
Calvin's GitHub account, on a human-approved SHA, publishing to a
noindex preview; production is untouched by this mechanism.

- **F-D24 — HIGH.** The status record is the attestation artifact
  other consumers (the freshness checker, and any future
  independent reader) trust. A record carrying forged-first /
  clean-last duplicate keys was read as fully valid by the v2.3
  checker: approval REFUSED read as verified, a FAILED tree check
  read as PASS. Prerequisite: write access to wherever the record
  sits, or a corrupting writer in the pipeline — the sync itself
  never emits duplicates (its writer is `json.dump` over a dict).
  The defect breaks the record's evidentiary property for every
  downstream consumer at once, which is what makes it the clean
  HIGH of this register.
- **F-D25 — MEDIUM.** A parser differential on the approval
  artifact: the bytes a human (or a hashing tool) sees are not the
  bytes the grammar judged. Prerequisites are real: planting a
  byte-dirty entry requires a writer in the approvals registry —
  the same trust position as planting a clean forgery, which the
  gate cannot prevent by design. What the dirty entry adds is
  *silence*: the receipt stops being byte-evidence of what was
  approved. Limits, measured: the trick cannot flip a clean
  REVOKED (NUL deletion cannot manufacture the string ACTIVE from
  other bytes unless they are ACTIVE's bytes plus NULs), and it
  cannot make a *different* SHA pass — only the true SHA with NULs
  embedded. Narrower than F-D24, wider than a cosmetic issue:
  MEDIUM.
- **F-D26 — MEDIUM-LOW.** Two halves. The percent-alias half lets
  a manifest entry be marked verified without its URL ever being
  fetched — a real soundness hole in deploy verification — but it
  requires (a) a percent-encoded filename in the approved tree
  (legal under the tree rules, absent from the current site) and
  (b) a host that percent-decodes (the preview hosts do). The
  space half is the mirror image: an availability gap (legitimate
  space-named files unverifiable), not a soundness hole. No
  current site file triggers either half: MEDIUM-LOW.
- **CG-V23-01 (hardened by F-D27) — LOW.** Set semantics already
  prevented the hypothesized substitution; no false attestation
  was possible. The residual risk is governance ambiguity — the
  config file silently meaning something other than what its text
  says — which the duplicate rejection removes.
- **CG-V23-02 (hardened by F-D27) — LOW.** v2.3 failed closed
  unless the attestation mirrored the config; passing required
  governance-layer control of both sides of the comparison. URL
  well-formedness validation removes the mirrored-garbage pass.
- **CG-V23-05 (closed by F-D28) — LOW.** In the publisher's
  construction no verdict changed: NUL bytes rode only inside
  ALARM lines, and a forged OK converted to an alarm. ChatGPT's
  shim construction observed exit 0 (see §3). Either way the class
  is an evidence-fidelity gap in the verdict stream, not a
  demonstrated verdict forgery against the shipped validator,
  whose output alphabet is fixed: LOW.
- **CG-V23-07 — none.** Refuted by test on both versions.
- **CG-V23-09 (closed by F-D29) — none (diagnostic quality).** No
  invalid value passed anywhere; every malformed input already
  failed closed. The fix is message and exit-code hygiene.
- **CG-V23-10 (closed by F-D30) — none (operational).** No false
  attestation at any boundary in either version. The two-restart
  K1 convergence — and K2's as well when the kill lands
  mid-transfer (FRESHNESS-SPEC.md, boundary B2, specifies both
  restart paths and the whole-tree stage-4 mechanism behind the
  slower one) — is a recovery-latency property, now specified
  and fixtured.

## 3. Divergence reconciliation (publisher vs ChatGPT)

The two evaluations agree on the underlying bytes everywhere;
they diverged on three expectations and one construction. v2.4
adopts ChatGPT's stricter expectation as hardening in each case
while recording that the publisher's narrower framing was also
correct — the register keeps both.

- **CG-V23-01 / CG-V23-02.** Raw observations AGREE: v2.3 exits 0
  exactly when the attested set equals the configured set
  (duplicates collapsed) or when the attestation mirrors the
  config's malformed value. The disagreement is the expectation:
  ChatGPT scored both as unexpected acceptances; the publisher
  scored them refuted-as-false-successes (set semantics /
  fail-closed mirroring) with a governance observation attached.
  v2.4 implements the stricter expectation (F-D27) and the
  fixtures assert both the old acceptance (G-01A, G-01C, G-02A)
  and the new alarm (G-01, G-01B, G-02).
- **CG-V23-05.** Observations agree on the bytes: a NUL inside a
  well-formed OK line is dropped by bash `read`. The constructions
  differed: ChatGPT's harness shim produced a stream in which the
  NUL-bearing line was the terminal verdict and observed exit 0;
  the publisher's shim produced NULs only inside ALARM lines and
  observed alarms. The in-line construction (NUL inside the OK
  line itself) exits 0 on v2.3 in the publisher's own fixtures —
  G-05A uses exactly that construction, so the proof does not
  depend on whose shim was right. F-D28's raw-byte gate closes the
  class under every construction.
- **CG-V23-08.** ChatGPT's stated construction was `index.html`
  vs `./index.html`. The publisher confirmed the percent-encoding
  alias class (a%20b.html verified against a b.html's bytes,
  fixture cg08e2) and REFUTED the suffix-strip suspicion in the
  same hypothesis (the strip pattern includes the slash:
  `/index.html`). The `./index.html` form does, however, fetch
  the *directory resource* on v2.3 and verify against it — G-08A
  proves that half — and F-D26's canonical-path rejection closes
  both constructions.

## 4. Test totals

Full-suite run (Dec 21, 2026, the counting run;
`test/test-run-v2.4.log`): **178 passed, 0 failed;
EXPECTED-RESULTS: MATCH; harness exit 0.** Two earlier full
attempts are preserved unedited as negative evidence:
attempt 1 (`test/test-run-v2.4-attempt1.log`) 170 passed /
8 failed, MISMATCH (B-B1/B2/B4/B5 + G-10B — harness-mechanics
defects in the new test code, fixed in the harness only);
attempt 2 (`test/test-run-v2.4-attempt2.log`) 177 passed /
1 failed, MISMATCH (G-10B only; the K2 boundary specification
was then completed per §2/F-D30, no mechanism change). Group G
also passed 33/33 in two consecutive solo runs before the full
run (`test/test-run-v2.4-groupG.log`).

Publisher suite: 178 assertions = 145 preserved v2.3 mappings
(B 13, M 26, N 47, C 25, X 9, R 25 — identical IDs, identical
semantics; descriptions updated only where they name the version
under test) + 33 new G-* assertions (F-D24 4, F-D27 6, F-D28 2,
F-D25 4, containment 2, F-D26 6, F-D29 4, F-D30 5). Grouped
execution per REPRODUCTION-INSTRUCTIONS.md: each group carries
its own expected-results comparison and terminal verdict, so a
short-window environment can complete the reproduction across
sessions (§7 of the disposition).

## 5. Honest limits

- All evidence is fixture-level and local: fixture git remotes,
  loopback HTTP servers, a git test double. No GitHub server-side
  behavior is exercised or claimed.
- The K-series proves the boundary states for kills at the three
  push points the double can stop at. It does not prove behavior
  under a partial-object or quarantined push on a real remote, a
  kill during the deploy-verification phase, or local corruption
  of the preview work tree between runs.
- The approvals registry mechanism (F-D23/F-D25) is proven at
  fixture level; no real registry entry exists or is created by
  this package, and no real approval has ever flowed through any
  version of this mechanism.
- The sync remains NOT INSTALLED. Installation is Austin's
  decision, gated on independent reproduction of this version —
  the same gate v2.3 did not pass.
