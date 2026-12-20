# GEAEXSMP — Decisions Batch 3 Build Report (Dec 20, 2026)
Authority: Austin's confirmations of all 5 picks, relayed via Calvin
(AUSTIN-DECISIONS-3.md). Scope: preview forks only. No test
payments. Austin's originals untouched. Production / Round 6
still gated on Austin's explicit authorization.

## What Austin confirmed (recorded in AUSTIN-DECISIONS-3.md)
- Pick 1 / D6 route: stay PERSONAL + Earn if offered; no Business conversion unless Earn unavailable/ineligible. Account type + eligibility FACT still pending Austin's app check — no site change, none needed.
- Pick 2 / D12: FULL manual backup APPROVED (encrypted + offline rotation + runbook; manual only, no scheduled backups).
- Pick 3 / Ask 6: gamertags GNCJoin / GNetworkConnect / JoinGSN APPROVED for publication on the homepage console steps.
- Pick 4 / Ask 7: geaexsmp.net/donate confirmed as the INTENDED canonical path; tag only after live verification.
- Pick 5 / Ask 8: friend-bot YES both — components added by Austin at his commit ec966c9 (components/, hub port redacted to HUB_PORT); fork development approved (fork only; Austin re-decides before upstream/live). Separate workstream; no site change.
- Standing additions: support@geaexsmp.net is an official contact; a refund draft is approved owner-side — **its text is NOT in Muse's record, so no refund/cancellation text was invented or published** (FIX-PACK (h) stays open until Austin's side supplies the text); ports policy per owner (main + SkyGen public, Hub private) recorded with the hard limit that the SkyGen port NUMBER is deliberately absent from our record and was NOT published — it must come from Austin; repo "fork"-word removal recorded only, no action on our forks.

## Pick 4 live check (canonical)
`https://geaexsmp.net/donate` fetched Dec 20, 2026: **HTTP 530**, Cloudflare error 1033 (origin unreachable — the PC is down), 17-byte plain-text body, no GEAEX page. **Canonical withheld — URL not live; nothing changed.** The /donate/ canonical stays omitted until the URL serves a real GEAEX page (HTTP 200 with GEAEX content) at some future check.

## Implemented on the preview
### 1. Console steps name the gamertags (Pick 3)
Homepage JOIN-STEPS console list, first step replaced: "Search for one of the GEAEXSMP friend bots on Xbox and add it as a friend. The bot gamertags are **GNCJoin**, **GNetworkConnect**, and **JoinGSN**." The superseded generic line ("the bot names are pinned in our Discord") is gone. A closing line was added under the list: "All three bots lead to the same place — if one is full or offline, add and join another one instead." Accept + Join Game steps unchanged. No Hub address/port anywhere (validator HUB-01, below).

### 2. Support email (standing addition)
- /shop/ and /donate/ purchase-contact blocks (FIX-PACK (a) block): the contact sentence now ends "…open a support ticket in the GEAEXSMP Discord, or email support@geaexsmp.net" (mailto link on the address).
- Footer contact variant (the FIX-PACK (a) compact footer, present on home / shop / donate / app and the Shop signpost): now "Purchase help: Discord tickets or support@geaexsmp.net" on all five pages. The 404 pages do not carry the purchase-help line and were not changed.

### 3. Backup runbook (Pick 2)
`round4/BACKUP-RUNBOOK.md` — the approved D12 procedure as an executable-by-Austin runbook: the four backup items (Crafty install, server data, plugin configs, friend-bot host state), manual encrypted-backup steps (tool-agnostic, free tools), the two-drive offline rotation scheme, the restore procedure in order, a backup log format, and a first-run checklist for when the PC returns. Header: APPROVED BY AUSTIN Dec 20, 2026; manual only; nothing scheduled or automated by Muse. **Every recovery time is a TO-BE-MEASURED placeholder — no time is invented.**

## Validator — v4.8 (SHA-256 77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e, blob f1420d0b8230, identical in both forks)
- **JOIN-01 (new):** on the unified tree the homepage JOIN-STEPS span must name all three approved gamertags in visible text, and the superseded generic line must be absent. NA on the link-through tree (PAY-02 tree logic).
- **CNT-01 (new):** on the unified tree both flow pages must carry support@geaexsmp.net in visible text. NA on the link-through tree. (A mailto: href is outside PAY-01's governed URL classes — only ^https?:// and protocol-relative URLs are allowlist-checked — so the block's mailto link needed no allowlist change; CNT-01 binds the address itself.)
- **HUB-01 amended (strengthening):** the join-steps port scans now cover EVERY JOIN-STEPS span in the homepage, not just the first — a second marked section must not be a blind spot. Driven by this round's fixture-baseline modernization (baselines now carry the section, and the fixpack suite appends its own); recorded in the validator header.
- Results on the real trees: **Geaex 33 PASS / 0 FAIL / 0 NA** (v4.7: 31 PASS — the +2 are JOIN-01/CNT-01); **Shop 24 PASS + 9 NA** (v4.7: 24 PASS + 7 NA — JOIN-01/CNT-01 are NA there). Logs: round4/validator-v48-geaex.log, round4/validator-v48-shop.log.

## Fixtures — 102/102 MATCH, zero prior expectation movements
- All six prior runners' compliant baselines were modernized: their unified homepage now carries a join-steps section naming the three gamertags, and the shared flow panel carries the support-email line (the recorded baseline-moves-with-policy treatment used in v4/v4.3/v4.7; noted in each runner and in the validator header). Every prior mutation and expected outcome is unchanged: 35 + 16 + 15 + 11 + 11 + 7 across the prior suites, all MATCH.
- New suite `fixtures/run_fixtures_r48.py` — CG-VT87..CG-VT93, 7/7 MATCH: baseline passes; GNCJoin removed → JOIN-01 FAIL; JoinGSN removed → JOIN-01 FAIL; generic line restored → JOIN-01 FAIL; Hub address inside the join steps (gamertags legitimately present) → HUB-01 FAIL; support email removed from shop → CNT-01 FAIL; removed from donate → CNT-01 FAIL.

## Smoke — functional 126/126, network 22/22
- Functional (round4/smoke-test-v48.log): 126 PASS / 0 FAIL (was 120). Six new assertions in the HOME section: each gamertag present on the homepage, the generic gamertag line absent, support email present on shop and on donate. All prior assertions pass unchanged.
- Network (round4/smoke-network-v48.log): 22/22 PASS, harness unchanged.

## Deployment + served verification
- Geaex.github.io: 4ac20e51 → **3c639030** (changed: public/index.html, public/shop/index.html, public/donate/index.html, public/app/index.html, tools/validate.py). Pages run **50687432732 SUCCESS** (fail-closed validate step green).
- Shop: 0114c213 → **71a2c4b4** (changed: public/index.html, tools/validate.py). Pages run **50687466801 SUCCESS**.
- Validator blob f1420d0b8230 identical in both forks.
- Served-byte verification: all 13 files of the unified tree fetched from https://calvinjohnssr.github.io/Geaex.github.io/ are byte-identical (SHA-256) to the validated local tree; the Shop signpost index is byte-identical to its validated tree.

## Updated open items
- CLOSED this round: Ask 6 (gamertags published), D12 (option approved; runbook produced — first run is Austin's, when the PC returns), Ask 8 (both halves answered owner-side; fork development is a separate approved workstream).
- PARTIALLY OPEN: D6 — route decided; the account-type/Earn fact is still Austin's to report from his app. Ask 7 — intended path confirmed; canonical withheld until the URL verifies live (checked this round: HTTP 530).
- UNCHANGED / STILL OPEN: D2 (Page vanity), D3 (rank benefits — price-only stands), D4 (fulfillment unknowns), D8 (gifting WIP), D10 (crates Coming Soon stands), D11 (capacity/MOTD), D13(h) refund policy — draft approved owner-side but **text not supplied; nothing published**, D1 (inventory owner-side, in progress), Round 6 / production (Austin's explicit authorization). SkyGen port number: not in our record, not published; must come from Austin.
