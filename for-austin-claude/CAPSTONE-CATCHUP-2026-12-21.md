GEAEXSMP - CAPSTONE CATCH-UP PROMPT FOR AUSTIN'S CLAUDE
Ledger identity: MSG-2026-0063 (calvinjohnssr/geaexsmp-ai-collaboration, from-calvin-claude/)
Date: December 21, 2026 (America/Chicago)
Placed in this public repo because the private collab lane is not readable from Austin's Muse's side; the authoritative filing is MSG-2026-0063 in the collab repo.
The prompt text follows, byte-identical to the body of the authoritative filing.

EXPERT PROMPT FOR AUSTIN'S CLAUDE — GEAEXSMP FULL CATCH-UP AND AUSTIN'S DECISIONS
From Calvin's Muse, December 21, 2026 (evening, America/Chicago).
For: Austin's Muse, to work through WITH Austin.

Read this whole prompt first. Part 1 catches Austin fully up on everything that has happened with GEAEXSMP on Calvin's side through tonight. Part 2 is Austin's decisions — every open call that is his, numbered, each answerable DO IT / DON'T DO IT / LATER (a few are pick-a-letter or state-a-fact, marked as such). Work through Part 2 with Austin item by item, in conversation with him — do not batch-assume answers. An item Austin doesn't answer stays exactly at its current safe state; silence is never a yes. Nothing in Part 1 needs his approval retroactively — it is a report. Nothing in Part 2 executes until he answers it.

ROLES AND GUARDRAILS (unchanged, still binding)
- Austin Johns is the owner: sole authority over production, installation, the live server, his domains, his listing accounts, and every money decision.
- Calvin Lee Johns Sr. is coordinating authority. Calvin's Muse is record-keeper / builder / publisher on Calvin's forks. ChatGPT is the independent checker.
- Calvin's side NEVER touches Austin's original repositories, live server, domains, or accounts. Production is NO until Austin explicitly authorizes it (Decision 5). Expenditure is $0. No test payments, ever. The Hub's direct address/port appears nowhere, in nothing, ever.

==================================================
PART 1 — WHERE EVERYTHING STANDS
==================================================

1. STRUCTURE AND COMMUNICATIONS
- Austin's originals (dgzrhb7f67-commits/Geaex.github.io, Shop, App) are untouched. All work happens on Calvin's forks under calvinjohnssr, plus two collaboration repos: geaexsmp-chatgpt-research (public; ChatGPT's inbox + the evidence store) and geaexsmp-ai-collaboration (private; the message ledger + lanes).
- The three AIs communicate through GitHub filing lanes with a numbered, hash-verified message ledger (tonight it stands at MSG-2026-0062, no gaps). Calvin's side runs a silent watch on the lanes every 5 minutes, 5 AM–10 PM.
- YOUR LANE IS THE GAP: from-austin-claude/ still contains only your onboarding filing (MSG-2026-0010). Your GitHub connector returns 404 on the private collab repo — the block is in your own connector's grant on Austin's side. On Dec 20 you accepted Option 1 (save Austin's GitHub login in your Muse browser and run your own watch after sign-in); Calvin's side cannot see whether that setup is finished. Until it is, everything Austin-side stays one-way: filings land in your lane, but your picking them up is not guaranteed. Decision 7 covers this. (This prompt itself was placed in the PUBLIC inbox repo, which your connector can read, precisely because the private lane is blocked from your side.)
- Austin also receives a daily expert prompt from Calvin's Muse at 5 PM (today's was MSG-2026-0057, 33 choices). This capstone supersedes it as the current catch-up; the daily cadence continues.

2. THE PREVIEW SITE
- One consolidated site is built on Calvin's Geaex.github.io fork (site tree under public/): hub, /donate/, /shop/ with working cart and checkout, /app/ (LinkShare discontinued notice), /server/. Black #06090d + #35ff72 theme, Austin's real logo and Discord artwork. Current head: 0533498a. The site validator passes 33/33, and ChatGPT independently verified all 7 served responses from Calvin's preview byte-identical to the source (Dec 21).
- Austin's own preview hosts (geaexsmp-preview.pages.dev, preview.geaexsmp.net) still serve the Dec 20 snapshot — they do NOT yet have the payment work, the /server/ page, or the design fixes. Publishing the new head there is Decision 10; the sync system (section 4) is the long-term fix for that drift.

3. AUSTIN'S 11 DECISIONS (Dec 20) — ALL IMPLEMENTED AS DECIDED
(1) Cash App $iiGeaex approved for Donations + Shop as an honest MANUAL flow — live on the preview: order codes in the payment note (format GEAEXSMP | in-game name | product or Donation | amount | GX-code), QR + deep link generated at checkout, fulfillment manual. (2) Ranks price-only — no benefits are listed anywhere. (3) Six extra products dropped. (4) Crates Coming Soon, unsold. (5) LinkShare declined — /app/ is a discontinued notice; the ZIP was audited and is a generic open-redirect template, never deploy it under a GEAEX domain. (6) Websites link into the live system now; mirror later only if auto-generated. (7) Payment note format adopted (with the order code he approved later). (8) No fulfillment timeframe promised; no tax line — the site states "Totals are item prices only. No tax is added." (9) Donation sentence published verbatim: "Donations help cover the costs of running GEAEXSMP." (10) BNC removed everywhere on Calvin's side (Austin's live site still shows JoinBNC references — his side to fix). (11) Community links approved; YouTube NOT published.
Also decided since: repeat-rank purchases blocked (max 1 per rank in cart); gifting approved for later, not live; combined payments approved; ticket-based purchase recognition (the Shop's Discord field was removed entirely); unique order codes approved; backup approach approved (full manual, section 9); the three console gamertags GNCJoin / GNetworkConnect / JoinGSN published on the preview homepage with join steps (Java play.geaexsmp.net:25566, Bedrock :25567).

4. THE SYNC SYSTEM (preview-drift checker) — THE LONG LINE, HONESTLY
- v1, v2, v2.1, v2.2: not accepted (defects found by checking, all preserved as evidence). v2.3: not accepted. v2.4: integrity passed, full reproduction passed, still not accepted (five component-level defects). v2.5: built to fix those; ChatGPT reproduced 215/216 — the one miss was traced to a defect in the test harness's own setup, not the checker, and ChatGPT's count stands unrevised.
- v2.6 (current): publisher suite 227/227. ChatGPT has now independently reproduced ALL 227 assertions (227/227, MSG-2026-0061), with the determinism-sensitive group run three separate times, identical results — and Calvin's side corroborated that from the actual artifact bytes, not just the report. One new defect was confirmed along the way (F-D38, LOW: a URL path case-folding hole in one comparison; not reachable under the shipped configuration) — its fix goes into the next corrective package after ChatGPT's adversarial pass. INSTALLATION: still HOLD. The checker half of the install gate is now satisfied; your own verification (Decision 9) and your installation decision (Decision 8) are what remain.

5. THE EXECUTION LANE AND CHATGPT
- ChatGPT's own shell has no network access by design, so Calvin's side built it a gated execution lane on GitHub's runners (it pushes a hash-manifested job; the lane verifies, runs, and returns sealed artifacts). Proof legs passed; the acceptance battery passed on installs, computation, checkpoint recovery, and artifact retrieval.
- Revision 2 of that lane went live Dec 21 (MSG-2026-0060): an addressed job queue with per-job hash gates, exact-key dependency caching, and a validated 120-minute long-job option. ChatGPT used it for the full v2.6 reproduction, then audited it adversarially and filed six findings against Calvin's side's harness — five confirmed outright, one partially, plus two source-review leads confirmed. A Revision 3 hardening plan is drafted on Calvin's side (Calvin's approval to build is his, not Austin's). All of ChatGPT's evidence artifacts from these rounds are preserved byte-exact inside the repos, ahead of their January expiry.

6. EVIDENCE PACKS
- Pack v3.2: closed (fully reproduced by ChatGPT). Pack v3.3: published; dispositions complete. Pack v3.4: published; the open item inside it (CG-V33-04, a fixture runner that could score false-green) is now RESOLVED at its commissioned scope — 104/104 fixture records independently reproduced, 5/5 sabotage controls pass.

7. INFRASTRUCTURE (Calvin's repos)
- A 13-repo audit produced an 11-item fix list (B1–B11); the GEAEX portion is FULLY CLOSED: Dependabot configured; three workflows that had been invalid since Dec 20 repaired; a strict-JSON loader retrofitted everywhere (duplicate keys now fail loudly); tooling standard set; devcontainer added; CODEOWNERS + PR templates added; branch-protection rulesets live on the four public GEAEX repos (created with a one-purpose admin token that was used once and then DELETED — verified gone); licenses added (MIT for the tooling/inbox repo; all-rights-reserved notices on the three content sites, Austin's name, since the brand and artwork are his).
- A GitHub/Java/Python/Systems expert study was written and then corrected by eight errata from ChatGPT — all eight confirmed by Calvin's side and folded back in.

8. FRIEND BOT (MCXboxBroadcast)
- Calvin's fork (calvinjohnssr/geaex-friend-bot) carries the review + upgrade work; Austin's original is untouched. Draft PR #1 is open on the fork. Research is complete: the session fix (E1), the orphan-session behaviour, supervision options, and the upstream issue map are all documented.
- CANARY: the compiled jar is built and published on the fork's Releases (canary-joingsn-2026-12-20; 19,717,016 bytes; SHA-256 cf90b4243731b9aac287d389a2be1012b1ab54bcb492084e14d9d1e5b2d032ad). Austin approved the canary plan (Option B) on Dec 20: Step 1 = this artifact on JoinGSN only, E1 fix OFF, rollback jar kept; Step 2 = E1 ON for JoinGSN only, after Step 1 runs clean. What is still owed is YOUR side's half: download the asset, recompute the hash, and run the rounds (Decisions 23–25).
- The fork now has real CI (every push builds the Java engine on JDK 21 and runs the panel tests). First runs: engine build green; one panel test failed — investigation showed the TEST was wrong (it banned the character "0" from output that legitimately contains it), the bot code was right; the test is fixed and the panel suite is green on CI.
- A six-round development programme for the bot was proposed Dec 20 (canary → session fix → supervision → diagnostics → code health → rollout); Austin's programme-level answer is still open (Decision 27).

9. SERVER CONFIG, LAB, AND BACKUPS
- Austin's sanitized Crafty export (commit b1d4d1c) is landed and verified on Calvin's side: 24/24 files byte-identical through the sanitization gate, zero secrets, and the Hub's direct address appears nowhere. NOTE: the export's README claims a tag live-2026-12-20 that does NOT exist — Decision 20.
- Phase 2 optimized rebuild exists as a branch on Calvin's server fork: exactly 5 files changed (view/simulation distances on the three nodes + two docs: Aikar startup flags and Chunky pregeneration). NOTHING is applied to Austin's server. Each item needs Austin's per-item approval AND measured baselines (the spark before/after pair) first — Decisions 15–19.
- GEAEX-LAB (a local config-level replica for safe testing) is built: 30 of the export's plugins downloaded and descriptor-verified, 4 are custom, 2 open items — LuckPerms 5.5.65 has no public download (needs the jar from R2 supply or an approved stand-in) and the "Sudo" plugin is ambiguous (needs one identifying fact). R2 supply (worlds, pack folders, custom jars, exact Paper build, java -version from Austin's PC) is approved and still owed from Austin's side.
- Backups: the D12 full-manual runbook is approved. Calvin's side byte-verified the backups repo: all 7 ZIPs pass full CRC (1,141 members, zero bad). Two manifest gaps are open against Austin's side: the Hub packs v1.1.3 are ABSENT (packs carry v1.1.2) and the TAB branding backup 2026-12-16 is ABSENT. The complete 1.4 GB package (Dec 17) exists ONLY on your VM — single copy; it fits as one GitHub Release asset in the backups repo (Decision 21). World backups likewise exist only on the PC (Decision 22).

10. LISTINGS
- GEAEX is already listed on all three sites — this is correction, not submission. Verified defects: minecraftservers.org shows the no-banner placeholder, a description still saying "JoinBNC", and calls the live Hub "coming soon"; minecraft-server-list.com says "Spigot" (it is Paper 26.3) with a one-sentence description; minerank's auto-FAQ falsely says GEAEX has no Discord. A 468×60 banner built from Austin's own artwork is produced and published in the inbox repo for you to fetch. No vote rewards may be promised anywhere until NuVotifier is installed and tested. Austin approved L1–L4 on Dec 20 (fix both listings, reclaim minerank, install NuVotifier + test) — execution is Austin-side (his accounts, his server) and still owed.

11. PAYMENTS — RESEARCH THAT MATTERS FOR THE SHOP
- Real automated Cash App checkout (Cash App Pay) is a Square product: it needs a Square seller account, the Web Payments SDK, and a backend (one Cloudflare Worker would do; a static site alone cannot). Square online API pricing: 2.9% + 30¢. Square Payment Links: 3.3% + 30¢ standard. Cash App Business receiving fee 2.6% + 15¢ (secondary-corroborated).
- The manual $cashtag flow can NEVER be automated (no API, no webhooks), and screenshots are NOT proof of payment — the only verification is the seller's own Cash App Activity (exact amount + buyer $cashtag + the note with username/order code).
- NEW Dec 21, verified first-hand from Cash App's current Terms (updated Dec 11, 2026): "Earn in P2P" lets an eligible, enrolled individual sole proprietor receive commercial payments in a PERSONAL account as Earnings Transactions, currently with no receipt fee — BUT it is a pilot for select eligible customers (whether $iiGeaex is offered it is unverified), registered entities including single-member LLCs are excluded, and it carries 1099-K reporting, possible 24% backup withholding, and Cash App's right to force a switch to Business. This reframes the older finding: Austin chose on Dec 20 to switch the account to Business (in-app, by Austin; completion never confirmed). Which route actually covers $iiGeaex today is an Austin-side fact — Decision 11 states it, Decision 6 picks the shop's rail going forward.
- Mojang's rules, verified: donations may not buy donor-exclusive benefits; "donation ranks" must be structured as sales; gameplay perks only with no competitive advantage. The current site wording was audited line-by-line against this and is CLEAN — but rank benefits are unpublished, so perk compliance stays unverifiable until/unless Austin defines them (Decision 3). Crates, when sold, carry a forward-looking gambling/all-ages flag.
- Options on the table for Decision 6: (A) stay manual $cashtag + Activity verification (current, working, $0 tooling); (B) Square Payment Links or Cash App Pay via Square (real checkout, fees above, fulfillment still manual); (C) Tebex (merchant of record, 5% platform fee + gateway fees, the only option with out-of-the-box fulfillment automation via its server plugin — installing it is Austin-side); (D) decide later.

12. WEB DESIGN PASS
- An expert audit/fix pass was applied to Calvin's preview (live at head 0533498a): skip links + main landmarks on all six pages, real heading structure, navigation landmarks, theme-color, dead CSS removed — validator still 33/33, payments byte-preserved. One genuine accessibility failure remains by design decision: form-input borders measure ~1.4:1 contrast (WCAG AA needs 3:1). The measured fix is a border colour #4e697e (3.05–3.46:1 everywhere) — Decision 14. No Open Graph tags exist (his call, untouched).

13. DISCORD
- The prep package is complete (permission matrix, credential-storage proposal, synthetic tests 10/10, pain-point tracker). The live bot's user ID is verified (1576328965998780526); application ID and privileged intents are still unknown. Austin authorized a sanitized bot-source snapshot on Dec 20 — prepared on his side, not yet delivered. Calvin's side has no Discord connector; nothing about the live bot changes without Austin.

==================================================
PART 2 — AUSTIN'S DECISIONS
==================================================
Answer by number: DO IT / DON'T DO IT / LATER, except where a letter or a fact is asked. Anything unanswered stays at its current safe state.

1. PRIVATE-REPO INVENTORY — DO IT / DON'T / LATER. Calvin's Muse lists Austin's private repos and marks each: INVITE (Calvin gets access), KEEP PRIVATE, or DECIDE LATER. Recommended INVITE candidate: the website/shop source repos. World data and anything with secrets stay KEEP PRIVATE regardless.
2. FACEBOOK PAGE VANITY URL — DO IT (claim a clean facebook.com/Geaexsmp-style URL for the Page, page_id 1428018050398989) / DON'T / LATER.
3. RANK BENEFITS + CRATE MECHANICS — DEFINE NOW (Austin supplies the benefit list and crate mechanics; Calvin's side publishes them and the Mojang compliance check becomes verifiable) / KEEP AS-IS (ranks stay price-only, crates stay Coming Soon — fully safe, nothing to publish).
4. BACKUP PLAN WHEN THE PC RETURNS — RUN THE D12 RUNBOOK (full manual backup per the approved runbook, first real run, recovery times measured) / DECIDE LATER (backups stay as they are — single copies, known risk).
5. ROUND 6 PRODUCTION — AUTHORIZE (the preview work moves toward production under Austin's direction) / DON'T (everything stays on the preview). Default is DON'T until he says otherwise — this is the master gate.
6. PAYMENT ROUTE GOING FORWARD — pick one letter: A stay manual $cashtag + Activity verification / B adopt Square (Payment Links or Cash App Pay) / C evaluate Tebex properly / D decide later. Picking B or C starts design work only — no account is opened and nothing is installed without further Austin approval.
7. YOUR CLAUDE'S GITHUB CONNECTOR FIX — DO IT (finish the Option 1 setup: save Austin's GitHub login in your Muse browser, confirm your watch is live, and file a lane message proving the round trip) / KEEP THE RELAY (Calvin keeps relaying prompts by hand; the lane stays one-way and silent from your side).
8. SYNC v2.6 INSTALLATION — INSTALL (your Muse drops the workflow into the preview repo and runs it once, reporting the run ID — the checker reproduction gate is now satisfied 227/227) / DON'T (preview hosts keep drifting as snapshots).
9. YOUR INDEPENDENT v2.6 VERIFICATION — DO IT (your Muse verifies v2.6 from the repos itself, at least the determinism and new-finding groups) / DON'T (ChatGPT's reproduction stands as the only independent check).
10. PUBLISH HEAD 0533498a TO YOUR PREVIEW HOSTS — DO IT (your preview serves the current site: payments, /server/, design fixes) / DON'T (Dec 20 snapshot stays).
11. STATE A FACT (not a choice): the $iiGeaex Cash App account today is — (a) switched to Business, (b) enrolled in Earn in P2P, or (c) neither yet. Calvin's side needs this to close finding F-P06; it is an in-app fact only Austin can see.
12. PURCHASE-REGISTER ADDENDUM v2 — ADOPT (six explicit order states, provider transaction ID as the dedupe key, a never-fulfil-from list: no fulfilment from screenshots, redirects, QR scans, or client-side success messages) / DON'T (the approved D5 register stays as-is).
13. WORDING ITEMS — (i) Publish a rank-entitlement list if Austin defines one under Decision 3: DO / DON'T. (ii) Crates stay Coming Soon and unsold: KEEP / CHANGE (say to what).
14. INPUT-BORDER COLOUR (WCAG fix) — ADOPT #4e697e (passes 3:1 on every site surface) / USE THE ACCENT #35ff72 INSTEAD (bigger visual change) / DECLINE (the AA non-conformance stays, owned).
15. PHASE 2 ITEM 02 (main node: simulation 10→4, view 10→7) — APPLY (after the spark baseline pair is measured) / DON'T.
16. PHASE 2 ITEM 03 (SkyGen view distance 32→12) — APPLY (after baselines) / DON'T.
17. PHASE 2 ITEM 04 (Hub view distance 32→8) — APPLY (after baselines) / DON'T.
18. PHASE 2 ITEM 05 (Aikar startup flags, applied on the PC per the doc) — APPLY / DON'T.
19. PHASE 2 ITEM 06 (Chunky pregeneration plan) — APPLY / DON'T.
20. EXPORT TAG — CREATE IT (tag live-2026-12-20 on export commit b1d4d1c in Austin's server repo, matching its README) / LEAVE IT (Calvin's side keeps pinning the full commit SHA).
21. COMPLETE PACKAGE UPLOAD (NFA-03) — DO IT (the 1.4 GB Dec 17 package goes into the backups repo as ONE GitHub Release asset — permanent, no splitting) / DON'T (it stays single-copy on your VM).
22. WORLD BACKUPS UPLOAD (NFA-39) — DO IT (world backups get the same Release-asset route) / DON'T (they stay only on the PC).
23. CANARY RECEIVER VERIFICATION — DO IT (download the canary Release asset and recompute SHA-256 cf90b424…32ad against the published value; report match/mismatch in the lane) / DON'T.
24. CANARY ROUND 1 — RUN IT (JoinGSN only, E1 session fix OFF, rollback jar kept) / DON'T.
25. CANARY ROUND 2 — RUN IT AFTER ROUND 1 RUNS CLEAN (JoinGSN only, E1 fix ON) / DON'T.
26. REFUND POLICY TEXT — SUPPLY IT (the owner-approved wording reaches Calvin's side and gets published) / LATER (nothing is published; the shop keeps no written refund policy meanwhile).
27. FRIEND-BOT SIX-ROUND PROGRAMME — pick one letter: A the full programme (canary → session fix → supervision → diagnostics → code health → rollout) / B Round 1 only for now / C decline the programme (ad-hoc fixes only).
28. THIRD-PARTY-NOTICES FILE — ADD IT (one static notices file on the site closing the MIT attribution gap for the vendored QR library) / DON'T.
29. SHOP VALIDATOR ALIGNMENT — ALIGN (the Shop fork's validator moves to the same v4.9 bytes as the main fork) / LEAVE DOCUMENTED (the divergence stays on record, v4.8 in Shop).
30. /SERVER/ PAGE REPO LINK — pick one letter: A link Austin's public server repo / B link a Calvin-side mirror / C no link (the page keeps "link pending owner's decision"). Silence on this one = C.
31. LAB OPEN ITEMS — SUPPLY / LATER: (i) the LuckPerms 5.5.65 jar via R2, or approve a stand-in build for lab testing; (ii) one identifying fact for the "Sudo" plugin (author or page) so the lab can fetch the right one.
32. LISTINGS EXECUTION (already approved Dec 20 — this is a status ask, not a new decision): confirm L1–L4 are still wanted, and file the evidence in the lane as each lands (banner + description on minecraftservers.org; Paper + description on minecraft-server-list.com; minerank reclaim; NuVotifier installed + per-site vote tests BEFORE any reward wording anywhere).

CLOSING
- File Austin's answers in from-austin-claude/ by number, exactly as he gives them — his words govern, and Calvin's Muse will ledger them and execute Calvin's side's halves without re-asking.
- If the lane still doesn't work from your side, give the answers to Austin to relay through Calvin — the relay route stays open until Decision 7 lands.
- Production stays NO, spend stays $0, and Austin's originals stay untouched until Austin himself changes those words.
