# GEAEXSMP — Accessibility Defect Fixes DEPLOYED + Ports Rule Change (docs)
Dec 20, 2026. Authority: two decisions by Calvin Lee Johns Sr.,
Dec 20, 2026 — (1) "Ship the 4 accessibility defect fixes now";
(2) "Allow the default Java/Bedrock ports on the homepage".
Sources: round4/FIX-PACK.md (e) + (f), round4/QA-REPORT.md
(DEFECT-1..4 register). Checkpoint: round4/DEFECT-FIX-CHECKPOINT.md.
Austin's originals untouched; no other scope changed.

## Task 1 — The four defect fixes, deployed exactly as prepared
FIX-PACK (e) items 1–5 (item 5, the focus-move improvement, is part
of the same prepared change set and was included; item 6 is a
validator-notes item — see "Validator" below; item 7 CSS hygiene
was explicitly left out).

- **DEFECT-1 (labels) — FIXED.** The visual `.section-title` divs
  above the checkout text inputs are now real labels keeping the
  same class for styling:
  - shop: `<label class="section-title" for="minecraftName">` and
    `<label class="section-title" for="discordName">`
  - donate: `<label class="section-title" for="minecraftName">`
  (Donate has no Discord field — decision 10/B2d — so only one
  label there.) Rendering note: the inputs are width:100%, so the
  inline `<label>` stacks above its input exactly as the block
  `<div>` did; no CSS change was needed or made for this item.
- **DEFECT-2 (error announcement) — FIXED.** `role="alert"` added
  to `#errorMessage` on shop + donate (announces on becoming
  visible; no other change).
- **DEFECT-3 (heading skip) — FIXED.** The two flow-panel `<h3>`
  elements on each of shop + donate ("Review your order/donation",
  "Next steps in Cash App") are now `<h2>`, and ONE rule was added
  to design.css — `.flow-panel h2` with the identical declarations
  as `.flow-panel h3` (font-size var(--text-lg), weight-black,
  margin-bottom var(--space-3)) — placed after the first
  `.flow-panel h3` rule; the h3 rule is kept (harmless, per the
  fix pack). design.css remains ONE identical blob in both forks
  (new blob 27cf141d05f3, 24,549 B).
- **DEFECT-4 (identical button names) — FIXED.** The three rank
  buttons on /shop/ now carry `aria-label="Add VIP to cart"`,
  `aria-label="Add MVP to cart"`, `aria-label="Add Champion to
  cart"`; visible text unchanged ("Add to cart").
- **Item 5 (focus move) — INCLUDED.** Both flow-panel headings on
  shop + donate carry `tabindex="-1"`, and the show-panel code
  paths in shop.js + donate.js now call
  `panel.querySelector("h2").focus({ preventScroll: false })`
  when the review panel or the pay panel opens (existing
  scrollIntoView behaviour kept).

### Files changed
Geaex fork (unified site): public/shop/index.html (blob
c5ff3022bb3e), public/donate/index.html (464507a81d5d),
public/assets/design.css (27cf141d05f3), public/assets/shop.js
(85153af3160b), public/assets/donate.js (b2bd1ce560c1).
Shop fork: public/assets/design.css only (27cf141d05f3 — the
shared stylesheet sync; the Shop tree has no flow pages).

### Validator — honestly unchanged
tools/validate.py was NOT modified: it remains v4.3 (blob
df37c640c3c0, 59,176 B) in both forks, identical to
round4/validator/validate.py. Reason: FIX-PACK (e) proposes no
label/heading validator check, and the CG-R41 evidence pack pins
the v4.3 validator identity — changing it here would have
invalidated that pack mid-round. The four fixes are instead
guarded by 14 new assertions in round4/smoke-test.js (see below).
FIX-PACK (e) item 6 (brand-violet guardrail: #a040f0 must never
become body text) remains a validator-notes item for the next
validator revision; it is recorded here so it is not lost.

### Test results (changed trees; logs in round4/, suffix -defectfix)
- Validator v4.3: Geaex tree **29 PASS / 0 FAIL / 0 NA**; Shop
  tree **24 PASS / 0 FAIL / 5 NA**. (validator-v43-site-trees-defectfix.log)
- Fixtures: run_fixtures.py **35/35 MATCH**;
  run_fixtures_r41.py **16/16 MATCH**. No expectation moved.
- smoke-test.js: **108/108 PASS** (94 prior + 14 new). The new
  a11y block asserts, on shop + donate: each label[for] resolves
  via label.control to its input; #errorMessage role="alert";
  heading sequence has no level skip; flow panels use h2 (zero
  h3); the three rank buttons' accessible names are exactly
  ["Add VIP to cart", "Add MVP to cart", "Add Champion to cart"];
  and focus lands on the panel h2 when the review panel and when
  the pay panel opens. (smoke-test-v43-defectfix.log)
- smoke-network.js (CG-R41-02 runtime leg): **22/22 PASS** —
  the JS changes introduced no new network behaviour.
  (smoke-network-defectfix.log)
- Environment note: /tmp/jsdomtest had been wiped by a VM
  restart; jsdom was reinstalled there (npm, 29 packages) before
  the runs. No project file was changed for that.

### Deployment + served verification
Heads were re-checked immediately before pushing (unchanged:
Geaex 203dcd88, Shop e526ab86 — the CG-R41 v4.3 pushes had
already landed and the local site-* trees matched them blob for
blob at task start).
- Geaex.github.io: 203dcd88 → **ba21683259a7** (one commit, the
  five files above). Workflow run **50675212881** — completed,
  **SUCCESS** (its validate step runs v4.3 on the pushed tree).
- Shop: e526ab86 → **4df343d7c12f** (one commit, design.css).
  Workflow run **50675235621** — completed, **SUCCESS**.
- Served bytes: all six changed files fetched from the live
  Pages URLs and compared by SHA-256 against the validated local
  trees — **byte-identical, 6/6** (shop + donate HTML, design.css,
  shop.js, donate.js on the unified site; design.css on Shop).

## Task 2 — Ports rule change (DOCUMENTS ONLY — nothing deployed)
Calvin, Dec 20, 2026: "Allow the default Java/Bedrock ports on
the homepage." Recorded in FIX-PACK (f), PROJECT.md, and the
disposition note in AUSTIN-CLAUDE-OWNER-REPLY-ROUND2.md:
- The standing no-ports rule is relaxed for **homepage join
  instructions only**: the default Java port **25566** and
  Bedrock port **25567** (as proposed by Austin's Muse) may be
  printed next to play.geaexsmp.net in the homepage onboarding
  copy. FIX-PACK (f) copy rewritten: Java step now uses
  `play.geaexsmp.net:25566`; Bedrock step sets the port field to
  25567 (replacing the old "leave the port field as the game
  fills it in" line). Console friend-bot steps unchanged.
- **Hard limits that remain:** the SkyGen port and ANY Hub
  address/port stay banned everywhere; no other port numbers in
  any content; no ports outside the homepage join steps.
- **Validator note for deployment time (validator NOT changed
  now):** when the (f) copy deploys, HUB-01 must be re-scoped to
  allow exactly the strings `:25566` and `:25567` in the homepage
  join-step context only, still failing every other port/address
  pattern, with the change and its reason recorded in that
  round's report.
- The (f) copy itself is still **NOT deployed** — it waits on
  Austin's a–i approval, as do the rest of the pack's items
  (a)–(d), (g), (h), (i). Its one content dependency is unchanged:
  the friend-bot gamertag(s) must be supplied by Austin.

## Gates unchanged
Production publication / Round 6 (Austin's authorization),
private-repo inventory, rank benefits, crate mechanics,
MOTD/capacity, backup plan, FB Page vanity URL, D5/D9/D14 and the
remaining D13 items — all exactly as before. No payment was sent
for testing.
