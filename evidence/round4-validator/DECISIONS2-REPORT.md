# GEAEXSMP — Decisions Batch 2 Build Report (Dec 20, 2026)
Authority: Austin's decisions batch 2, relayed via Calvin
(AUSTIN-DECISIONS-2.md). Scope: preview forks only. No test
payments. Austin's originals untouched. Production / Round 6
still gated on Austin's explicit authorization.

## What Austin decided (recorded in AUSTIN-DECISIONS-2.md)
- Ask 1 / D5: reconciliation procedure APPROVED.
- Ask 3 / D7: ticket-based recognition thanks (FIX-PACK (c) Option 1).
- Ask 4 / D9: order code in the payment note APPROVED — amends decision 7 (FIX-PACK (d) Variant A).
- Ask 5 / D14: purchase-history approach A APPROVED (private register + Discord-ticket requests).
- Ask 9: GitHub LINKED — private-repo inventory unblocked (owner-side task, in progress; no Muse action).
- Ask 10: price-only ranks + crates Coming Soon STAND (no change).
- Still open, NOT implemented: Ask 2 / D6 (Cash App account type), D12 backup half, Ask 6 (gamertag publication), Ask 7 (production donations URL), Ask 8 (friend-bot items), refund policy (FIX-PACK (h)).

## The new canonical payment-note format (decision 7 as amended by D9)
`GEAEXSMP | <exact in-game name> | <product or Donation> | <amount> | <order code>`
- `<order code>` = `GX-` + 6 characters from the 31-character unambiguous alphabet (ABCDEFGHJKMNPQRSTUVWXYZ23456789 — no 0/O/1/I/L), e.g. `GX-K7Q2XD`.
- Generation per FIX-PACK (d): 3 characters from the current time in base-31 + 3 from `Math.random()`.
- The approved four fields stay first and unchanged; the code is the fifth, trailing segment.
- One code per order: generated at review and frozen with the review; any edit regenerates the review AND the code. The same code appears on every note line of a combined order, is shown in the review panel ("Your order reference: GX-… — quote it in any support ticket"), and is printed again in the pay panel.

## Implemented
### 1. (d) Order code — shop + donate
- `public/assets/shop.js`: `generateOrderCode()` + frozen `orderCode` state. The code is generated at review (before the 200-char note check, so the check covers the full amended note; a failed check discards the code), appended as the fifth segment by `buildNotes()` to EVERY line of a combined order, displayed in the review panel, and re-printed in the pay panel. `invalidateReview()` (cart/name edits, reset) clears the code, so a re-review generates a fresh one.
- `public/assets/donate.js`: same generator. The donate flow shows the note before review (live preview box), so the code is generated when the note first becomes complete, frozen at review, and cleared by any name/amount edit or reset — the same freeze semantics. The code appears in the preview note, the review note, the copy action, and the pay summary, always the same code for the same order.
- Buyer-facing format explanation: the review/pay panels now carry the order-reference line; the note box itself shows the full amended note.

### 2. (c) D7 Option 1 — ticket recognition (shop)
- The Discord section (label + `#discordName` input + helper text) is REMOVED from `public/shop/index.html`; all Discord handling is removed from `shop.js`. The site collects no Discord username — nothing is silently collected.
- The pay panel carries FIX-PACK (c) Option 1's exact line: "Want a thank-you shout-out? Open a ticket in the GEAEXSMP Discord after you pay and tell us your Discord username — we'll thank you there." (Discord name carries the standard invite link, as elsewhere in the panel; the text is the Option 1 copy verbatim.)
- What the buyer is told matches what happens: the site transmits nothing; recognition happens in the ticket the buyer opens.
- Donations unchanged (never collected a Discord username).

### 3. (b) D14 checkout sentence — shop + donate review panels
Deployed directly under the manual-fulfillment disclosure paragraph, in the primary (order-reference) wording approved with D14 + D9:
"Your purchase history is kept in a private register. To see your own history, open a Discord ticket with your exact in-game name and your payment's transaction ID or order reference."

### 4. D5 register documents
- `round4/MANUAL-FULFILLMENT-RECONCILIATION.md`: header now reads **APPROVED BY AUSTIN (Dec 20, 2026, via Calvin)**; note-format references updated to the amended five-field format; the D9 register column is now "Order code (D9)" (live field); an Approval section records the batch-2 approvals. Historical changelog entries are preserved as written.
- `round4/PURCHASE-REGISTER-TEMPLATE.md` (+ `.csv` header row): the operational register template — the procedure's columns (transaction ID primary key, order code column, D5 states, named-transition column), usage rules (log first/grant second, never delete a line, weekly sweep), and the D14 history-request flow. Blank: no real purchase data exists or was entered.
- `round4/D14-DESIGN-NOTE.md` status updated to APPROVED (approach A) with its dependencies marked resolved. `round4/FIX-PACK.md` header updated: (b)/(c)/(d) deployed, (h) still gated.

## Validator — v4.7 (SHA-256 bde6d3e48874455667ab83edb06b521bb3d690f413fcad3271c305b33989a15f, blob 10d78afea4d3, identical in both forks)
- **DSC-01 rewritten** for D7 Option 1: a `discordName` input on the shop page now FAILs; the ticket-recognition line ("Want a thank-you shout-out?") is required in the shop page's visible text; the superseded Round 4 purpose-text ban is retained. The v4.2 recognition-label branch is retired — recorded in the validator header: the expected end state changed because the owner's decision changed (Ask 3 superseded B2d's labelled field), not because the old check was wrong.
- **ORD-01 (new):** both flow pages must carry the order-reference line in visible text (static leg; code generation/freezing/five-segment behaviour is smoke-asserted — the same static/behaviour split DSC-01 has always used).
- **HIS-01 (new):** both flow pages must carry the D14 purchase-history sentence in visible text.
- ORD-01/HIS-01 follow PAY-02's tree logic: required on the unified tree, NA on the link-through tree.
- Results on the real trees: **Geaex 31 PASS / 0 FAIL / 0 NA** (v4.6: 29 PASS — the +2 are ORD-01/HIS-01); **Shop 24 PASS + 7 NA** (v4.6: 24 PASS + 5 NA — ORD-01/HIS-01 are NA there). Log: round4/validator-v47-site-trees.log.

## Fixtures — 95/95 MATCH, zero prior expectation movements
- The five prior runners' compliant baselines were modernized: their shared flow panel now also carries the order-reference line, the purchase-history sentence, and the ticket-recognition line (recorded in each runner; the same baseline-moves-with-policy treatment as the v4 banner wording and the v4.3 CSP meta). Every prior mutation and expected outcome is unchanged: run_fixtures.py 35/35, r41 16/16, r43 15/15, r45 11/11, fixpack 11/11.
- New suite `fixtures/run_fixtures_r47.py` — CG-VT80..CG-VT86, 7/7 MATCH: baseline passes; Discord field reappears → DSC-01 FAIL; thanks line removed → DSC-01 FAIL; order-reference line removed (shop / donate) → ORD-01 FAIL; purchase-history sentence / identity wording removed (donate / shop) → HIS-01 FAIL.
- The note-format fixtures (note WITH code passes; missing/malformed code fails; old-format note fails) are behavioural and live in the smoke test, which pattern-matches every generated note line against the amended five-segment format, asserts a four-segment line is absent, and asserts the same code on every line of a combined order.

## Smoke — functional 120/120, network 22/22
- Functional (round4/smoke-test-v47.log): 120 PASS / 0 FAIL (was 108). 18 assertions carry D7/D9/D14 labels: code generated at review, both combined-order lines exact with the SAME code, every line matches the five-segment regex, old-format line absent, order reference shown in review, code re-printed in pay panel, D14 sentence in both review panels, D7 field-absent + thanks line, donate preview/review/pay all carry the one frozen code, and re-review after an edit regenerates the code. Superseded B2d field assertions (empty-field completion, recognition label, not-required, filled-field echo, Discord-edit invalidation, a11y label resolution) were replaced by their D7/D9 successors — recorded here, as in prior rounds. All other assertions (cart caps, combined payment, disclosures, CG-R4-03 hardening, a11y set) pass unchanged.
- Network (round4/smoke-network-v47.log): 22/22 PASS. One harness change: the shop flow no longer sets a Discord field value (the field no longer exists); the MARKER_DISCORD canary assertion in judge() is retained.

## Deployment + served verification
- Geaex.github.io: 85c3bf0f → **4ac20e51** (changed: public/shop/index.html, public/donate/index.html, public/assets/shop.js, public/assets/donate.js, tools/validate.py). Pages run **50685127666 SUCCESS** (fail-closed validate step green).
- Shop: 80b5b3d4 → **0114c213** (changed: tools/validate.py only; the signpost has no checkout). Pages run **50685145967 SUCCESS**.
- Validator blob 10d78afea4d3 identical in both forks.
- Served-byte verification: all 13 files of the unified tree fetched from https://calvinjohnssr.github.io/Geaex.github.io/ are byte-identical (SHA-256) to the validated local tree, including the 4 changed files; the Shop signpost index is byte-identical to its validated tree.

## Updated open items
- CLOSED this round: D5 (approved; procedure in force; template produced), D7 (Option 1 implemented), D9 (approved + implemented; decision 7 amended), D14 (approach A approved; sentence deployed; register is the history source).
- UNBLOCKED: D1 — Austin's GitHub is linked; the private-repo inventory is an owner-side task now in progress.
- UNCHANGED / STILL OPEN: D2 (Page vanity), D3 (rank benefits — price-only stands), D4 (fulfillment unknowns), D6 / Ask 2 (Cash App account type), D8 (gifting WIP), D10 (crates Coming Soon stands), D11 (capacity/MOTD), D12 (backup option — Austin's pick pending; nothing activated), D13(h) refund policy (unanswered; no wording published), Ask 6 (gamertag publication), Ask 7 (donations URL → canonical still omitted), Ask 8 (friend-bot items), Round 6 / production (Austin's explicit authorization).
