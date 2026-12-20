# GEAEXSMP — FIX-PACK Deployment Report (D13 items a/e/f/g/i)
Deployed Dec 20, 2026. Authority: Austin approved the a–i fixes incl.
FIX-PACK (e) — relayed via Austin's Muse ("Austin approved a–i
fixes incl. FIX-PACK (e)", Dec 20, 2026). Copy deployed exactly as
prepared in round4/FIX-PACK.md, with the two task-level adaptations
recorded below. Checkpoint: round4/FIXPACK-DEPLOY-CHECKPOINT.md.

## Items deployed

**(a) Mojang disclaimer + seller/owner + purchase contact block.**
The full FIX-PACK block ("About GEAEXSMP and purchases on this
site" — owner Austin Johns named, not affiliated with Mojang
Studios or Microsoft, no endorsement, "Minecraft" trademark line,
pay-Austin-directly via Cash App $iiGeaex, manual fulfillment,
purchase help via Discord tickets) is live on /shop/ (immediately
before the Checkout details section) and /donate/ (immediately
before the Minecraft Username section), as FIX-PACK specifies. The
compact footer variant ("© 2026 GEAEXSMP, run by Austin Johns •
Not affiliated with Mojang Studios or Microsoft • Purchase help:
Discord tickets") replaces the one-line footer on ALL pages of
both forks (home, /shop/, /donate/, /app/, Shop signpost) — the
FIX-PACK's recommended consistency option. The 404 pages carry no
footer element and were not given one.

**(f) Homepage onboarding ("How to join").** New section on the
home page under the copy-address row, wrapped in
`<!-- JOIN-STEPS:BEGIN/END -->` markers (the HUB-01 allowance is
scoped to exactly that span). Java step uses
`play.geaexsmp.net:25566`; Bedrock step sets the port to `25567`
(Calvin's scoped relaxation, Dec 20, 2026 — homepage join steps
only). Console steps are written GENERICALLY without gamertags,
per the deployment instruction: "add our friend bots as Xbox
friends — the bot names are pinned in our Discord", then accept →
Join Game → Hub portals to Survival and SkyGen. No bot name was
taken from any repo content. No Hub address/port anywhere; no
SkyGen port anywhere. The FIX-PACK's closing line ("No other
address is needed, and GEAEXSMP staff will never ask you to join
through a different one.") is included. When Austin confirms the
bot gamertags for publication, the Discord-pinned line is the one
line to swap.

**(g) Hero artwork caption.** "Server artwork — GEAEXSMP key art
from the official Discord. (Not an in-game screenshot.)" now sits
directly under the home hero image (centred `.small-print`, as
FIX-PACK specifies; one inline `text-align: center` — no CSS file
change). No artist credit: the source names none.

**(i) Preview noindex + canonicals.** `<meta name="robots"
content="noindex, nofollow">` added to all four unified-site
pages (home, /donate/, /shop/, /app/), the Shop signpost, and
both forks' 404 pages. Canonicals added where FIX-PACK confirmed
the production URL: home → https://geaexsmp.net/ ; shop →
https://shop.geaexsmp.net/ . **Donate canonical OMITTED** — the
exact production donations URL is not confirmed in the record
(FIX-PACK (i) flagged it; nothing was guessed). /app/ canonical:
none, per FIX-PACK (discontinued; noindex only). Both tags come
off the production build at cutover, per FIX-PACK.

**(e) Remaining items.** Nothing remained to deploy: items 1–5
(the four QA defects + focus move) shipped in the defect-fix
build (DEFECT-FIX-REPORT.md); item 6 is a validator-notes
guardrail (brand-bright violet never for body text — already
recorded in the validator's notes; no code); item 7 (CSS hygiene)
was explicitly out of scope in the defect-fix round and stays
out — FIX-PACK lists it as optional with no behaviour change.

## Validator — v4.6 (built on v4.5; HUB-01 re-scope + EXT-01 scoping)
SHA-256 5c8b5d6ee20a010d0b4b4fe37fe06777ab4cb7f2f44d91e12bd0739f64bbcd7b,
blob 4c64406fe8d1, identical in both forks.

**Sequencing (coordination record).** The concurrent CG-R43
round moved twice during this task: its v4.4 CSP deploy landed
first (Geaex 347ac2b3 / Shop 0e585a4a), then its v4.5 for
CG-R43-02 (MSG-2026-0008, NET-01 classifier) deployed validator-
only (Geaex 6e7bf606 / Shop b0e0c188, blob 621de443, runs
50677084627 / 50677097394 SUCCESS). This round waited for that
final head, verified the local validator file was byte-identical
to the deployed v4.5 blob, and built the fix-pack re-scopes on
top as **v4.6** — no divergent validator exists. Fixture
numbering likewise continues after that round's CG-VT58..68:
this round's suite is CG-VT69..79.

**HUB-01 re-scope (exactly as recorded for this moment in
FIX-PACK (f)):** the Hub address and any raw IPv4:port remain
banned everywhere in public/, including the join-steps section.
The address-with-port pattern is allowed ONLY when the match
lies inside the JOIN-STEPS marker span of public/index.html AND
the port is exactly 25566. Inside the section, every 5-digit
number token and every port-context number must be 25566 or
25567 — any other (e.g. a SkyGen-style third port) FAILs. The
server address with any port on any other page, or on the
homepage outside the markers, FAILs.

**EXT-01 scoping (required by (i), recorded honestly):** the
pre-v4.6 EXT-01 treated every `<link href>` as a loaded resource,
so a canonical to geaexsmp.net FAILed it ("remote stylesheet host
not allowed") — verified against the edited trees under v4.4
(the ONLY failures were EXT-01-canonical and HUB-01-ports).
v4.6 scopes EXT-01 by link type: `<link rel="canonical">` is
metadata, not a loaded resource, and is skipped by EXT-01; its
href remains an href attribute governed by PAY-01's
external-navigation allowlist (geaexsmp.net and
shop.geaexsmp.net are allowlisted; a canonical to a
non-allowlisted host FAILs PAY-01 — fixture CG-VT79). Every
other link type keeps the exact prior behaviour.

## Test results (validator v4.6; logs round4/*-v46*.log)
- Validator, site trees: Geaex **29 PASS / 0 FAIL**; Shop
  **24 PASS + 5 NA / 0 FAIL** (same check counts as v4.5 — v4.6
  changed check internals only, added none).
- Fixtures: prior suites **35/35** (run_fixtures.py) + **16/16**
  (r41) + **15/15** (r43) + **11/11** (r45) — zero expectation
  movements — plus the new fix-pack suite **11/11**
  (CG-VT69..79: approved ports in-section PASS; wrong Java port,
  extra in-section port, wrong Bedrock port, ports on another
  page, ports outside the markers, Hub address in-section, raw
  IPv4:port in-section all FAIL HUB-01; allowlisted canonical
  PASS; non-allowlisted canonical FAILs PAY-01). Combined 88/88.
- Functional smoke: **108/108 PASS** (unchanged count — no flow
  behaviour changed). Network smoke: **22/22 PASS**.

## Deployment
Via the SHA-pinned Pages workflow (fail-closed validator step
green in both runs):
- Geaex.github.io: 6e7bf606 → **85c3bf0f**, run **50677486552
  SUCCESS** (6 files: 5 pages + tools/validate.py).
- Shop: b0e0c188 → **80b5b3d4**, run **50677513846 SUCCESS**
  (3 files: signpost, 404, tools/validate.py).
Served verification: **13/13** fetched URLs byte-identical
(SHA-256) to the validated trees — all five Geaex pages,
design.css, home/shop/donate.js, status.json, Shop signpost,
Shop 404, Shop design.css.

## Still gated — NOT deployed (Austin's separate decisions)
- (b) D14 purchase-history checkout sentence — waits D14/D9.
- (c) D7 Discord-field change — waits Austin's pick (ticket
  thanks / public thanks post / remove field). The field remains
  as-is (optional, recognition-labelled) meanwhile.
- (d) D9 order reference — Austin's decision (would amend
  decision 7's note format).
- (h) Refund/cancellation copy — Austin's four answers needed;
  no policy exists to publish, none was invented.
Also unchanged: production / Round 6 (Austin's authorization),
gifting (owner WIP), the friend-bot gamertags line (generic until
Austin confirms names for publication), the donate canonical
(omitted until Austin confirms the production donations URL).

No test payment was made or authorized. Austin's originals
untouched. Status remains NOT_YET_CHECKED.
