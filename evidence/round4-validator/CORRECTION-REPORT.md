# GEAEXSMP — Owner Correction Build Report
Dec 20, 2026. Source of authority: Austin's owner answers relayed by
Austin's Muse, filed as AUSTIN-CLAUDE-GITHUB-ROUND.md (items B2a,
B2b, B2d). Calvin Lee Johns Sr. remains final authority; Austin
Johns remains owner. Scope: the consolidated preview
(calvinjohnssr/Geaex.github.io fork) and the validator. Austin's
originals, domains and live services were not touched. No payment
was made or received for testing.

## What was wrong
Round 4 shipped the Shop Discord field with the label "Collected
for one purpose only: so the owner can contact you about fulfilling
your order. Support is handled through Discord tickets." and made
the field mandatory at review. CG-R4-04 verified that label on the
served page as the field's stated purpose. The owner has since
corrected the purpose itself (B2d): the field is for RECOGNITION —
so the team can thank the buyer — is NOT a fulfillment-contact or
support requirement, and must be OPTIONAL. The served label was
wrong per the owner and has been corrected. In the same round the
owner decided the two CG-R4-03 open items (B2a repeat ranks, B2b
combined payments); both are applied here.

## Fix 1 — Shop Discord field (B2d, owner correction)
public/shop/index.html (Geaex fork):
- Section retitled "Discord Username (optional)"; placeholder
  "Optional — your Discord username"; the small-print under the
  field now reads exactly: "Discord username (optional — so we can
  thank you). Leave it blank if you prefer; checkout works either
  way."
- The superseded purpose text is removed. A tree-wide search
  confirms neither "Collected for one purpose only" nor "contact
  you about fulfilling your order" appears anywhere in either
  site tree (validator DSC-01 also enforces this; smoke test
  asserts it file-by-file).
- The field is no longer required: the review handler validates
  the Discord value ONLY when one is given (delimiter/control-
  character check retained, CG-R4-03), and checkout completes
  with the field empty (smoke-asserted). The review summary echoes
  the handle only when one was provided.
- Support copy elsewhere is unchanged: buyers are still directed
  to Discord tickets for support (that IS the support route) —
  the field is simply never described as the support/fulfillment
  contact. The Donations page collects no Discord username at
  all (decision 10) and was not changed.

## Fix 2 — Repeat rank rule (B2a, owner decision)
Owner: buying the same rank twice for yourself is blocked (already
owned); gifting another player will be allowed later but is
work-in-progress, NOT live. Applied:
- Copy, ranks section: "One of each rank per order. If you already
  own a rank, don't buy it again for yourself — repeat
  self-purchases can't be fulfilled. Buying for a friend? Use their
  exact in-game name at checkout — gifting support is coming; for
  now, the name on the order is who receives it."
- Copy, checkout review: "One of each rank per order: if you
  already own a rank in this order, don't buy it again for
  yourself — repeat self-purchases can't be fulfilled. The in-game
  name on this order is who receives the rank."
- Cart guard: every rank is capped at one per order
  (MAX_PER_RANK = 1). A repeat add keeps the quantity at one and
  shows a notice ("…already in your cart — one of each rank per
  order, and repeat self-purchases can't be fulfilled. Buying for
  a friend? Check out with their exact in-game name instead."),
  and the "+" stepper on a capped row is disabled with an
  explanatory aria-label. No gift flow was built (owner: WIP).
- HONEST ENFORCEMENT BOUNDARY: a static page cannot verify in-game
  rank ownership, so the site-side measures are disclosure plus
  the quantity cap only. The binding enforcement is the duplicate
  check at manual fulfillment in the reconciliation procedure
  (round4/MANUAL-FULFILLMENT-RECONCILIATION.md): a repeat
  self-purchase that somehow arrives as a payment is caught
  against the fulfilled-orders log before granting.

## Fix 3 — Combined payment presentation (B2b, owner decision)
Owner: one Cash App payment with ONE note listing everything is
allowed; one payment per item is not required. The served flow was
verified to already present exactly that, and the review summary
now states it explicitly ("One payment, one note: send the total
once, with the note below."):
- One note block per order: one line per item in the approved
  format (decision 7), presented as a single note to paste.
- One total per order, shown at cart, review and pay steps.
- Exactly one Cash App action (one enabled anchor to
  https://cash.app/$iiGeaex) for the whole order — smoke-asserted
  by counting matching anchors on the shop page (== 1).
- The Donations flow is single-amount by construction (one note,
  one total, one Cash App action) and needed no change.

## Validator — v4.2 (honest update, nothing silently moved)
SHA-256 56b31b9137f5d9f259d510893dae40de6044b199a012bd8ee7351810f8269684;
blob dc34acdfed31 in both forks' tools/validate.py.
- NEW DSC-01 (reason: owner correction B2d, cited in the v4.2
  header): the superseded purpose text is banned in every public/
  file; and where the shop page collects a Discord username (a
  discordName input), the input must not be marked `required` and
  the recognition label ("Discord username (optional — so we can
  thank you)") must appear in the shop page's visible text. On a
  tree with no shop page the check is NA, not PASS (the text ban
  still applies and reports through this check). Behaviour the
  static validator cannot see — checkout completing with the
  field empty — is asserted by the smoke test instead.
- Recorded honestly: PAY-02 never asserted the old purpose text.
  PAY-02 checks the manual-fulfillment disclosures adjacent to
  the payment anchor ("not a payment", "manual", "No timeframe is
  promised", Discord support reference) — all unchanged and still
  required; no PAY-02 expectation moved. The old purpose sentence
  had been verified as a served-page fact in CG-R4-DISPOSITIONS.md
  §7; the owner's correction supersedes the fact, and DSC-01 is
  the new explicit expectation that replaces it.
- Results: unified (Geaex) tree 28 PASS / 0 FAIL / 0 NA;
  link-through (Shop) tree 23 PASS + 5 NA (DSC-01 NA there).
  Log: validator-v42-site-trees.log.
- Fixtures: 35/35 MATCH under v4.2 — NO fixture expectation moved
  (DSC-01 is scoped so the synthetic baselines, which collect no
  Discord field, are unaffected; the superseded-text ban finds
  nothing in any fixture). Log: validator-v42-fixtures.log.

## Smoke test — 94/94 PASS (log: smoke-test-v42.log)
New assertions: repeat-add capped at one with the explanatory
notice; "+" disabled at the cap; checkout completes with the
Discord field EMPTY; recognition label present in visible text;
input not `required`; repeat-rank rule present in the ranks
section AND in the checkout review; gift guidance present; a
filled Discord field still reviews and is echoed in the summary;
combined presentation (note lists the whole order, summary states
"One payment, one note" and the single total, exactly one Cash App
anchor); superseded purpose text absent from every public file.
- ONE expectation movement, recorded: the Round 4 / v4.1 shop case
  built a VIP x2 + MVP cart totalling $34.98 with note line
  "VIP x2 | $19.98". That behaviour is exactly what B2a now
  forbids, so the case is superseded by the capped cart
  (VIP + MVP = $24.99; note line "GEAEXSMP | Bedrock Player One |
  VIP | $9.99"). The old expectations were correct under the old
  policy; the change and its reason are noted in the smoke test
  header as well. All other prior assertions (77) are preserved;
  the suite grew to 94.

## Deployment and served verification
- Geaex fork: 5f37a61b → d24afdefa7475100ccc6e2fb2be06c0ce188dc87
  (public/shop/index.html blob 36c1fa7c; tools/validate.py blob
  dc34acdf). Actions run 50672577402 SUCCESS (fail-closed validate
  step green under v4.2).
- Shop fork: b9cdd79a → 3dd16d6819aab98e3db68f50ec8b466be6977311
  (tools/validate.py only — validator-only push; no served page
  changed). Actions run 50672591796 SUCCESS.
- Served bytes fetched and compared: all five public pages are
  byte-identical to the validated local trees. Only /shop/
  changed versus the CG-R4 mapping:
  https://calvinjohnssr.github.io/Geaex.github.io/shop/ →
  bc03dffb6d978f9fee76d99555f0128992224d060a8543a3ab288ff7658d9a84
  (home 49efe429…, donate 7165141c…, app a881b8a5…, Shop
  signpost 70d5becc… — all unchanged). The served shop page was
  additionally spot-checked: recognition label present, superseded
  purpose text absent, repeat-rank and gift copy present.

## Disposition updates
- CG-R4-04 Discord item: RESOLVED-BY-OWNER (recognition/thanks,
  optional). CG-R4-04's remaining half — Facebook Page ownership
  confirmation + optional vanity URL — stays OWNER DECISION
  REQUIRED; B2c added records (profile_id 61597021176187,
  managed-via-Calvin's-account per Austin-side records, vanity
  URL UNKNOWN) without independently verifying Page management;
  the name/ID link stands.
- CG-R4-03 owner items (repeat purchases, combined payments):
  DECIDED by the owner (B2a/B2b) and implemented/verified here.
  The unique-order-reference question remains OWNER DECISION
  REQUIRED (it would amend decision 7's fixed format).
- PROJECT.md updated accordingly; a correction section is
  appended to round4/RESPONSE-PROMPT-FOR-CHATGPT.md so the
  relayed response carries these corrections.

## Gates unchanged
Production publication / Round 6 (Austin's authorization),
private-repo inventory, rank benefits, crate mechanics,
MOTD/capacity, backup plan, Facebook Page vanity URL — all as
before. No actual payment was made or received for testing.
