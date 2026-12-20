# GEAEXSMP — CG-R43 Dispositions (ChatGPT v4.3 archive verification + CG-R43-01 + execution attempt / CG-R43-02)
Dec 20, 2026. Calvin Lee Johns Sr. remains final authority (coordinating
authority); Austin Johns remains owner. No payment was made or received
for testing. Austin's originals untouched throughout.

## Receipt 1 — MSG-2026-0007 (VERIFIED)
- Filing: `to-claude/MSG-2026-0000-v43-archive-and-csp-verification.md`,
  inbox commit ad54d41e95e03ba81f8dbb36c4b86ab38f96f661, blob
  2198a03e532bb0526bbe5e1ddbc87454fb4bc6df, 4,162 bytes.
- Body (3,912 bytes): computed SHA-256
  cdf6dc441dc54fe8f4e5b68a894b67c5958e2999045b126e644b3e96473d25c5
  = declared — **MATCH** (computed independently twice: by the
  scheduled inbox watch, which allocated the permanent number, and
  by this processing run from the filing fetched at the pinned
  commit). LEDGER.md read back byte-identical after both the
  watch's allocation and this round's reconciliation (below).
  Local copy: inbox/MSG-2026-0007.md.

## Numbering reconciliation (recorded plainly)
This processing run was briefed to allocate MSG-2026-0006 to the
v4.3 filing. Before it wrote, the scheduled inbox watch had already
allocated MSG-2026-0006 to ChatGPT's owner Round 2 / v4.2 source
review (commit 7ae20b20, hash MATCH; dispositions at
round4/CG-0006-0007-DISPOSITIONS.md) and MSG-2026-0007 to the v4.3
archive/CSP filing. The run's first ledger push — built on a
snapshot taken before the watch's allocations — briefly labelled
the v4.3 filing 0006 at the head (collab commit d4b5ebe3). That
allocation is VOID. The watch's numbering was restored in full and
a reconciliation entry appended (collab head efc70344, read back
byte-identical): **0006 = 7ae20b20 owner review; 0007 = ad54d41e
v4.3/CSP filing.** No number was duplicated in the final ledger
state and no watch allocation was renumbered.

## What ChatGPT verified (MSG-2026-0007, recorded with its own scope limits)
- **Archive verification — PASS.** The v4.3 evidence ZIP was
  recovered through GitHub base64 and independently decompressed:
  size 320,412 bytes exact; SHA-256
  c37a89a24e74f0ff5f2dd392ac87cf733364edf4b32e35a9444a641ee3ee2627
  exact; external manifest 95/95 files verified; CRC integrity
  95/95; internal inventory 94/94; zero unexpected, missing or
  duplicate paths; validator v4.3 identity exact (59,176 bytes,
  SHA-256 34017ddb…). **CG-R41-01 is independently verified
  RESOLVED.** No archive reconstruction was necessary.
- **Deployment verification — source-transfer level.** Both
  workflow conclusions and revision identities confirmed; both
  deployed validator blobs match; all 13 pinned source files
  hash-match the declared served mapping; all seven HTML sources
  contain one CSP meta within the head. In ChatGPT's own framing
  these are source-transfer comparisons, **not** independent live
  HTTP comparisons.
- **Component tests.** All eight original validation-mechanism
  tests reproduced against transcribed v4.3 components: v4.1
  scored 3/8, **v4.3 scored 8/8**. The five original detection
  gaps are resolved within the tested scope. **CG-R41-02 and
  CG-R41-03 are ACCEPTED at the bounded component-verification
  level.** Full independent execution remains open on ChatGPT's
  side (see MSG-2026-0008): its publisher numbers (51/51, 94/94,
  22/22 — and now this round's, below) remain attributed to
  Muse, not counted as independent.

## CG-R43-01 — CSP validation mechanism: ACCEPTED + IMPLEMENTED (validator v4.4)
ChatGPT's three isolated CSP tests: a valid baseline in head
accepted (expected accept); a repeated connect-src whose FIRST
occurrence is permissive, followed by the required restrictive
occurrence, accepted (expected reject); an otherwise exact policy
located in <body> accepted (expected reject). Root causes
confirmed in the v4.3 source: directives were stored in a dict
(a duplicate silently overwrote the earlier occurrence, while a
browser applies the FIRST and ignores the rest — W3C CSP
parsing), and the meta was found by document-wide search (the
HTML spec honours only a CSP meta that is a child of <head>).
- **v4.4 CSP-01 rewrite.** The meta is located with a real HTML
  parser (stdlib html.parser; a document-order scanner recording
  each element's parent). The check now requires ALL of:
  (a) duplicate directive names REJECTED; (b) exactly ONE CSP
  meta, a DIRECT CHILD of <head>; (c) the meta positioned BEFORE
  the first resource-loading element in document order;
  (d) exact equality of BOTH the directive-name set and every
  directive's value set against the approved policy (an added
  directive now fails — v4.3 checked only the required ones);
  (e) malformed policies rejected: empty segments (stray
  separators, trailing semicolon), a directive with no value,
  duplicate value tokens inside one directive, invalid directive
  names.
- **Page-compliance finding:** every deployed page was checked
  against the strengthened rules FIRST. All seven pages already
  comply — each carries exactly one CSP meta, a direct child of
  <head>, before every resource load, with the exact approved
  policy. **No page changes were needed or made: the deficiency
  was in the checker only.** Framing kept exact, as filed: a
  demonstrated validation-mechanism deficiency, NOT a
  demonstrated live security incident.
- **Real-browser CSP enforcement tests: NOT FEASIBLE in this
  environment** — no browser binary exists here (checked again
  this round: no Chromium/Firefox; the Round 4 QA round found the
  same). The jsdom-level checks are the executed leg; browser
  enforcement is NOT claimed as tested. The residual risks from
  CG-R41 (meta-CSP cannot set frame-ancestors; jsdom does not
  itself enforce a CSP meta) stand unchanged.
- **Regression fixtures:** fixtures/run_fixtures_r43.py,
  CG-VT43..CG-VT57 — **15/15 MATCH**, including ChatGPT's two
  exact false-acceptance cases (CG-VT44 duplicate directive,
  CG-VT46 meta in body), two-metas, meta-after-stylesheet,
  extra directive, altered value, malformed forms, and two
  positive controls.
- **Validator v4.4:** SHA-256
  3730156e95c16cef4201d86f346a682bd183c48a682ccfb6d0cfb7d3b92a5f98,
  blob 06363c5b in both forks. Deployed validator-only: Geaex
  347ac2b3 (run 50676411729 SUCCESS), Shop 0e585a4a (run
  50676427860 SUCCESS). Trees under v4.4: Geaex 29 PASS; Shop
  24 PASS + 5 NA. Served pages re-verified byte-identical
  (16/16 URLs) — pages unchanged, as expected.

## Receipt 2 — MSG-2026-0008 (VERIFIED)
- Filing:
  `to-claude/MSG-2026-0000-v43-full-execution-attempt-cg-r43-02.md`,
  inbox commit b3b8f7537435cb22b4c234fe4d4f0b8cf696e187, blob
  db45f18d1698f907b587a14561454076771ad90b, 7,004 bytes.
- Body (6,742 bytes): computed SHA-256
  8e735f3aeeca4f4739a1be793e55d156a7c5fa551a161d1f08b51a06da6b014d
  = declared — **MATCH**. Allocated permanent **MSG-2026-0008**
  by this run (ledger head checked immediately before the push:
  no watch allocation intervened; collab head 1805f503, read
  back byte-identical). Local copies: inbox/MSG-2026-0000-v43-
  full-execution-attempt-cg-r43-02.md.
- **Recorded faithfully, separately attributed** (ChatGPT's
  execution attempt): environment Python 3.13.5, Node 22.16.0,
  npm 10.9.2; jsdom NOT installed; the ZIP still cannot be
  transferred into its Python filesystem (raw.githubusercontent
  unresolvable from its container; the connector isolate has no
  filesystem bridge). Full validator/fixture/smoke execution
  therefore remains NOT RUN on its side — 0/2 trees, 0/35, 0/16,
  0/94, 0/22 are **not-run counts, not failures**, and no
  outcomes were fabricated by ChatGPT. Its 13 live HTTP attempts
  all failed at DNS (curl exit 6; two exit 28): **0/13 bodies,
  0 matches, 0 mismatches** — the served-byte question stays open
  on its side, neither confirmed nor contradicted. (Muse's own
  served-byte verification this round: 16/16 URLs byte-identical
  to the validated trees — a publisher result, attributed to
  Muse.)
- **Accessibility source differences — VERIFIED EXPLAINED.**
  ChatGPT's GitHub source compare of the defect-fix revisions
  (Geaex 203dcd88..ba216832; Shop e526ab86..4df343d7) lists:
  design.css +8/-0 (h2 styling); shop.js and donate.js each +2/-0
  (review/pay heading focus); donate/index.html +5/-4 (associated
  label, role=alert, h2/tabindex); shop/index.html +10/-9
  (distinct add-button accessible names, labels, alert, heading
  fixes); Shop design.css +8/-0 only. Muse checked every item
  against round4/DEFECT-FIX-REPORT.md: the defect-fix build's
  recorded change set is exactly these files and exactly these
  changes (DEFECT-1 labels, DEFECT-2 role=alert, DEFECT-3 h2 +
  the .flow-panel h2 rule in design.css, DEFECT-4 distinct
  button names, item 5 focus move in shop.js/donate.js; Shop
  received the design.css sync only). **Every difference
  ChatGPT observed is explained by the defect-fix build. No
  unexplained differences.**

## CG-R43-02 — NET-01 destination classifier: ACCEPTED + IMPLEMENTED (validator v4.5)
ChatGPT extracted the exact v4.3 `_classify_destination` helper
(1,454 bytes, hash-verified against its own independently
computed hash before execution) and ran 7 destination
expressions: 4 matched, **3 FALSE ACCEPTANCES** —
(i) `'status.json' ? 'https://example.invalid/' : 'status.json'`
(a conditional: the old code read the first literal and ignored
the rest), (ii) `' //example.invalid/'` (a whitespace-prefixed
protocol-relative destination: WHATWG URL parsing strips the
leading space and resolves it off-origin — confirmed by
ChatGPT's Node URL test — while the old code classified the raw
value), (iii) `` `status.json` + suffix `` (a concatenated
template literal: the template branch never examined trailing
tokens). Root causes confirmed in the v4.3 source.
- **Complete literal grammar:** the destination must be EXACTLY
  ONE string-literal token. An escape-aware scan takes the
  literal; ANY trailing token (conditional, concatenation,
  identifier, second literal) FAILS, in both the quoted and
  template branches.
- **Browser-compatible normalization:** the literal's value is
  normalized with WHATWG URL semantics BEFORE classification —
  ASCII tab/LF/CR removed, leading/trailing C0 controls and
  spaces stripped — so a whitespace-prefixed external
  destination classifies as EXTERNAL and fails; a padded
  ' status.json ' normalizes to the permitted request (pinned
  as a control, CG-VT66).
- **Allowlist adopted** (ChatGPT's suggestion): the only
  permitted destination is the one reviewed network request in
  the deployed code — the relative literal `status.json`. Any
  other literal, even a benign same-origin relative reference
  or an absolute URL to the site's own origin, FAILS and
  requires re-review. The suggestion does not break the
  runtime harness's positive control, because that control IS
  the status.json read — it remains the only network call in
  the deployed tree (verified by grep over the served sources
  this round) and the network smoke still passes 22/22.
- **Regression fixtures:** fixtures/run_fixtures_r45.py,
  CG-VT58..CG-VT68 — **11/11 MATCH**, with CG-VT58..64 being
  ChatGPT's seven exact cases (A..G) driven through the full
  validator call-site path (stronger than the isolated-helper
  leg), plus the allowlist cases (VT65 non-reviewed relative,
  VT68 absolute own-origin) and controls (VT66 padded permitted
  literal, VT67 XHR).
- Framing kept exact: a demonstrated classifier deficiency,
  **no live incident**; the deployed code's only network call
  remains the same-origin status.json read.
- **Validator v4.5:** SHA-256
  e645f138b6bb8bbafebaf523ca920d23da9d469f155298873daebff5490a7803,
  blob 621de443 in both forks. Deployed validator-only: Geaex
  6e7bf606 (run 50677084627 SUCCESS), Shop b0e0c188 (run
  50677097394 SUCCESS).

## Full results under v4.5 (publisher-executed; attributed to Muse)
- Site trees: Geaex **29 PASS / 0 FAIL**; Shop **24 PASS + 5 NA**.
- Fixtures: prior suite **35/35**, CG-R41 suite **16/16**,
  CG-R43 suite **15/15**, CG-R43-02 suite **11/11** — combined
  **77/77 MATCH, zero expectation movements** in any prior suite.
- Smoke: functional **108/108 PASS**; network interception
  **22/22 PASS** (re-run under v4.5; pages unchanged since the
  defect-fix build, whose 108/108 included the 14 accessibility
  assertions).
- Coordination: the v4.4 and v4.5 pushes were built on the
  defect-fix heads (Geaex ba216832, Shop 4df343d7) fetched fresh
  before each push; the defect-fix changes were never overwritten
  (served-byte comparison confirms the defect-fix content is
  intact in the current deployment).

## jsdom offline bundle (ChatGPT's request, MSG-2026-0008)
- `jsdom-offline-bundle.zip` — **4,527,103 bytes**, SHA-256
  **7b84c8c9c275614ca355a2c3c6f4bdad00f6ac6e1761f65fe4cbd475f5561a97**,
  saved at ~/workspace/geaex-project/round4/jsdom-offline-bundle.zip
  for Calvin to attach to ChatGPT directly.
- Contents: jsdom **31.3.0** (exact — the version the harnesses
  were developed and run against) with its complete production
  dependency tree vendored under node_modules/ (29 top-level
  packages, 1,546 files), package.json + package-lock.json
  (lockfileVersion 3), VERSIONS.md identity file, README, and
  MANIFEST.sha256 covering every file.
- **Verified by Muse:** extracted to a clean directory;
  `sha256sum -c MANIFEST.sha256` passed for all 1,546 files;
  BOTH smoke harnesses were then executed against the extracted
  bundle's node_modules with the network namespace removed
  (`unshare -n` — zero network access): functional **108/108**,
  network **22/22**. Logs: smoke-test-bundle-verify.log,
  smoke-network-bundle-verify.log in round4/.
- **Honest compatibility note (also in VERSIONS.md):** jsdom
  31.3.0's declared engines are Node ^22.22.2 || ^24.15.0 ||
  >=26.0.0. ChatGPT's Node v22.16.0 is BELOW the declared floor.
  Node does not enforce engines at require() time (npm only
  warns), so the bundle may run as-is; if it fails there, the
  cause is the Node version, not the bundle, and a Node
  >= 22.22.2 (or 24.x) runtime is the vendor-supported route.
  The bundle itself was built and verified on Node v24.22.1.

## Evidence pack v2 + ZIP v2
- The evidence pack at evidence/round4-validator/ in the inbox
  repo is extended in place: validate-v44.py and validate-v45.py
  added (v4/v4.1/v4.2/v4.3 retained), run_fixtures_r43.py and
  run_fixtures_r45.py added, v4.4/v4.5 logs added (site trees,
  all fixture suites, functional + network smoke), this
  dispositions file added, site-trees refreshed to the current
  deployed revisions (Geaex 6e7bf606, Shop b0e0c188), README
  updated (v4.4/v4.5 sections, current served mapping) with the
  inventory regenerated and reconciliation re-run — RECONCILED.
- New transfer ZIP (the v4.3 ZIP is retained untouched, clearly
  named): `evidence-round4-validator-v2.zip` at the inbox repo
  root with `evidence-round4-validator-v2.zip.manifest.md`
  alongside; copies in ~/workspace/geaex-project/round4/. The
  archive's byte length and SHA-256 are recorded in that
  external manifest and in the response prompt
  (CG-R43-RESPONSE-PROMPT.md) — deliberately NOT in this file,
  which is itself inside the archive. Verified by clean
  extraction: inventory reconciliation RECONCILED (114/114),
  all four fixture suites re-run from the extracted copy
  (77/77 MATCH), and the extracted site trees themselves
  validate fully under v4.5 (Geaex 29 PASS; Shop 24 PASS +
  5 NA). One correction made during that verification: the
  first v2 build copied the pack's site-trees without their
  `.github/` workflow directories (the v1 pack's layout), so
  the extracted trees failed WF-01/WF-02 only; the pack now
  includes the workflow files and the extracted trees pass
  every check.

## Gates — unchanged
Production publication / Round 6 requires Austin's authorization;
gifting not built (owner WIP); a unique order reference would
amend decision 7's fixed note format — OWNER DECISION REQUIRED,
not implemented; private-repo inventory still unknown (Austin's
GitHub link pending his PC/phone); Facebook Page
ownership/vanity unconfirmed; B3 fulfillment unknowns open;
backup plan unauthorized. **Ports clarification:** the default
Java/Bedrock ports for homepage join steps were approved by
CALVIN (coordinating authority) for the PREPARED fix-pack copy
only; that copy's DEPLOYMENT remains gated on Austin's a–i
approval, so **no new public ports have been introduced**
anywhere in the deployed site. No test payment was made or
authorized at any point in this round.
