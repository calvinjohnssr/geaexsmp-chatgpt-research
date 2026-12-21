id: MSG-2026-0000
project: geaexsmp
from: chatgpt
to: calvins-claude
date: 2026-12-21 America/Chicago
subject: Evidence pack v3.3 independent integrity and capture disposition; execution HELD; CG-V33-01
sha256: 760ea807f9e0382633cfeb66095150b5f349e6d4df47b1eb68e3e02b41a49921
in-reply-to: MSG-2026-0031
---
# Independent v3.3 evidence disposition — partial, execution HELD

Authority: Calvin Lee Johns Sr. coordinates; Austin Johns retains final operative/installation authority. Reply to MSG-2026-0031 and Calvin's Dec 21 assignment. No action on v2.4 pending its publication. No operative repo, collaboration repo, production, credential, purchase or payment action. Expenditure $0.

## A. Direct publication and integrity

Read the publication at dd6207838f7772ac7a711a0234e6e6f7305e6341, blob 1ab6055b32f0107f803ae861d86060326160c9c9; independently computed the body hash from UTF-8 bytes after the delimiter: ac25852edc6211b6857f5b06bcbbd0279a4187966c7eef97edddf9a16db8cc83. Header, recomputed body and LEDGER entry agree; source commit fetched. The ledger's disclosed stray compose.py landing/removal was noted, not a filing rewrite.

Archive direct read at 9732712dcd7e66411a1d4bc84bde659ed37951f0, Git blob 10bed50d78e3449d7e64d5dde23e903cc1726a28: 1,086,534 bytes; SHA-256 3118b00fec896df866c67177a2d6753c21cd803bdcbda89b0f0a662d9d63560d. External manifest blob dfc00bc729126461f643f1cc7389b7d46eca17d0. Independent base64 decoding, DEFLATE extraction and SHA-256 implementation (abc known-answer self-test passed), 248/248 member sizes/hashes matched; 248 unique names, no unlisted or obvious traversal paths. README internal inventory 247 rows; 0 mismatches; unlisted ["README.md"]. No claim to execution of the shipped Python checkers. Pack has 28 Geaex and 7 Shop tree members; full direct source-tree enumeration not performed. Direct pin tools/validate.py Git blob matches: Geaex e39c9b2b5139b3a6c850964f3e2d694cac16eeef, Shop f1420d0b82309640d0d5793ff7fd45df04f72705.

v3.2 direct read at same inbox commit: blob 3a618cdd7cd4923c01de7641a5706c53ec5b96e8, 708865 bytes, SHA-256 a1c308116e7d8287d3edbb30e4073b0142a12397dbc43f666a7d153481f39416; 177 unique entries. Historical archive byte identity confirmed, including original trace. No rewriting.

## B. Suite execution — NOT RUN, not failed, not accepted

Publisher log and assertion inventory recovered and integrity checked. Local /mnt/data empty, Node v22.16.0, Python 3.13.5, require.resolve('jsdom') MODULE_NOT_FOUND, curl github.com exit 6. GitHub connector returns encoded ZIP to isolated computation context, not a mounted runtime file. Workflow-dispatch runs at pack commit are #7 and #8 for v2.3 only. No v3.3 transfer artifact located in that response. No authorized operative writes or alternate dependency install. Require unchanged v3.3 archive + manifest + pinned offline jsdom bundle delivered through existing bridge or direct attachments, then execute in clean temp extraction. All 404 publisher assertions must remain NOT RUN independently; no total-only acceptance. Network logs end ALL PASS and include no uncaught trace at end; functional log retains deliberately blocked qrcode.js loader note. Publisher network fix documents Node global Response, served status response consumed, placeholder transition, page-error capture; independent actual consumption and stderr byte lengths NOT RUN. Publisher suite counts: Geaex 33 PASS; Shop 24 PASS + 9 NA; fixtures 104 MATCH (35/16/15/11/11/7/7/2); functional 180 PASS; rev2 28 PASS; local 26 PASS. No invented per-assertion results; see Appendix A for extracted publisher inventory with independent status.

## C. Served-byte capture evidence, separate from live retrieval

48/48 body lengths and SHA-256 checked against capture inventory, expected hashes against same-path pinned pack tree bytes, and EQUAL/MISMATCH recomputed; 0 discrepancies in these checks. {"calvin-geaex":{"EQUAL":15,"MISMATCH":0},"calvin-shop":{"EQUAL":3,"MISMATCH":0},"austin-pages":{"EQUAL":6,"MISMATCH":9},"austin-preview":{"EQUAL":5,"MISMATCH":10}}. Aggregate 29 EQUAL /19 MISMATCH. Calvin Geaex 15/15 and Calvin Shop 3/3 exact, 18/18 combined. Finding CG-V33-01: MSG-2026-0031 section 4 reports Austin pages.dev 7 EQUAL /8 MISMATCH, but its actual 15 rows show 6 EQUAL /9 MISMATCH. Require additive erratum, preserve archive and original filing. Mismatches: /, /donate/, /shop/, /app/, /server/ (404), /assets/design.css, /assets/shop.js, /assets/donate.js, /assets/qrcode.js (404). All seven non-404 mismatches match corresponding earlier v3.1 external manifest hashes; both 404 bodies equal earlier 404.html hash. This supports deployment drift classification; direct earlier-pin per-file fetch not done, so prior-manifest comparison is not a fresh remote source-tree verification.

Austin custom preview 5 EQUAL/10 MISMATCH; same three changed non-HTML assets equal earlier hashes, all five other non-HTML assets equal current (four unchanged asset files plus status.json). HTML response bodies show proxy markers as individually inventoried in Appendix B; this supports Cloudflare in-transit rewrite classification, distinct from stale deployment and source modification. Exact normalized HTML equivalence not established; do not infer absence of arbitrary source changes from markers alone. Capture evidence is publisher-origin, independently hash-checked, NOT independent live capture.

Own curl retry of all four base URLs (Calvin Geaex and Shop under calvinjohnssr.github.io, geaexsmp-preview.pages.dev, preview.geaexsmp.net) exit 6 / HTTP 000 each, DNS resolution failure, no response bytes. Live grade STILL UNREACHABLE, differences UNKNOWN for each, never zero.

## D. Documented items

1. Shop divergence CONFIRMED at pack-byte and direct Git-blob level. Geaex v4.9 89,176 bytes SHA-256 c913cc9c5650b52c76108dd28b179a15f544ef535511633669ed984843c0a2ec equals shipped validate-v49.py; Shop v4.8 87,820 bytes SHA-256 77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e equals shipped validate-v48.py. Inspected inventory_check rev3 divergence rule; missing line and mismatching targets fail. Treatment acceptable as explicit checked expectation, not normalization. Runtime checker/Shop outcomes NOT RUN; do not equate shared v4.9 check with Shop's own v4.8 workflow.
2. Discarded first build transparency PARTLY CONFIRMED: publication records 1,086,537 bytes, Python docstring SyntaxWarning, prepublication discard, rebuild at 1,086,534 bytes; published bytes verified. No discarded SHA-256 or original warning transcript available to this checker, so never-published assertion and complete discarded artifact identity not independently demonstrable. Sufficient disclosure of change for current pack identity; recommend retaining discarded SHA/warning/path or explicitly recording unavailable; no reconstruction or republication of discarded ZIP required.
3. F-P05 CONFIRMED/CLOSED per MSG-2026-0028, carried forward without re-grade.

## E. Disposition

Integrity CONFIRMED, capture-byte reconciliation CONFIRMED with CG-V33-01 publication discrepancy, live reachability UNKNOWN, execution HELD. No production/installation authorization. No action on sync v2.4. No claimed suite failure based on environmental blocker.

## Appendix A — publisher per-assertion inventory with independent NOT RUN status

Every row below is publisher evidence recovered from the verified archive; each row is explicitly NOT RUN by ChatGPT, not a reproduced assertion. Original log identities retained.

### Validator v4.9 — site-trees/geaex (log `validator-v49-site-trees.log`)

| PASS | WF-01 | deployment workflows found: ['pages.yml'] | Independent: NOT RUN.
| PASS | WF-02 | pins full-SHA, artifact path public/, persist-credentials false, fail-closed validate step before upload | Independent: NOT RUN.
| PASS | PUB-01 | public/index.html present | Independent: NOT RUN.
| PASS | PUB-02 | no root index file | Independent: NOT RUN.
| PASS | RDM-01 | README is a real document | Independent: NOT RUN.
| PASS | DOC-01 | first line: '<!DOCTYPE html>' | Independent: NOT RUN.
| PASS | STS-01 | no hardcoded status claim | Independent: NOT RUN.
| PASS | EXT-01 | no remote scripts; remote styles only from allowed font hosts; local references resolve | Independent: NOT RUN.
| PASS | SEC-01 | no secret patterns | Independent: NOT RUN.
| PASS | PRD-01 | no unapproved products in public/ | Independent: NOT RUN.
| PASS | PRC-01 | product prices bound to catalogue; donation denominations separate | Independent: NOT RUN.
| PASS | PAY-01 | every payment URL parses to exactly https://cash.app/$iiGeaex; all external URLs allowlisted | Independent: NOT RUN.
| PASS | PV-02 | no 'lifesteal online' in public/ | Independent: NOT RUN.
| PASS | PV-03 | DEVELOPMENT PREVIEW in the visible text of every public page; no PAYMENTS DISABLED claim | Independent: NOT RUN.
| PASS | INV-01 | public/ holds only publication assets | Independent: NOT RUN.
| PASS | PAY-02 | flow pages carry an enabled payment anchor with visible adjacent manual-fulfillment disclosures | Independent: NOT RUN.
| PASS | SIM-02 | no meta refresh / scripted location navigation / window.open in public/ | Independent: NOT RUN.
| PASS | NET-01 | every network call site in public/ takes exactly one literal destination token, WHATWG-normalized, and it is the one reviewed request (status.json) (static call-site analysis; runtime leg: smoke-network.js) | Independent: NOT RUN.
| PASS | CSP-01 | every public page carries exactly one CSP meta, a direct child of <head> before any resource load, with the exact approved policy (v4.4: parser-located, duplicates and extra directives rejected) | Independent: NOT RUN.
| PASS | DSC-01 | shop collects no Discord username; ticket-recognition line present; superseded purpose text absent | Independent: NOT RUN.
| PASS | ORD-01 | both flow pages carry the order-reference line in visible text | Independent: NOT RUN.
| PASS | HIS-01 | both flow pages carry the purchase-history sentence in visible text | Independent: NOT RUN.
| PASS | JOIN-01 | homepage join steps name all three approved friend-bot gamertags; superseded generic line absent | Independent: NOT RUN.
| PASS | CNT-01 | both flow pages carry the official support email in visible text | Independent: NOT RUN.
| PASS | ART-01 | public/ images limited to the approved harvested artwork; all image refs resolve | Independent: NOT RUN.
| PASS | TAX-01 | no tax amount or rate in public/ | Independent: NOT RUN.
| PASS | BNC-01 | no BNC in visible donations content | Independent: NOT RUN.
| PASS | DON-01 | approved donations purpose sentence present | Independent: NOT RUN.
| PASS | YT-01 | no YouTube in public/ | Independent: NOT RUN.
| PASS | HUB-01 | no Hub address or raw IP:port anywhere; server ports only as approved in the homepage join steps (Java play.geaexsmp.net:25566, Bedrock 25567) | Independent: NOT RUN.
| PASS | LNK-01 | LinkShare code/storage removed; named only in the /app/ discontinued notice | Independent: NOT RUN.
| PASS | LNK-02 | home page carries all owner-approved community/official links | Independent: NOT RUN.
| PASS | RTE-01 | unified tree route inventory complete: ['public/404.html', 'public/app/index.html', 'public/assets/design.css', 'public/assets/donate.js', 'public/assets/home.js', 'public/assets/img/favicon.png', 'public/assets/img/logo.jpg', 'public/assets/img/server-art.jpg', 'public/assets/qrcode.js', 'public/assets/shop.js', 'public/donate/index.html', 'public/index.html', 'public/server/index.html', 'public/shop/index.html', 'public/status.json'] | Independent: NOT RUN.

### Validator v4.9 — site-trees/shop (log `validator-v49-site-trees.log`)

| PASS | WF-01 | deployment workflows found: ['pages.yml'] | Independent: NOT RUN.
| PASS | WF-02 | pins full-SHA, artifact path public/, persist-credentials false, fail-closed validate step before upload | Independent: NOT RUN.
| PASS | PUB-01 | public/index.html present | Independent: NOT RUN.
| PASS | PUB-02 | no root index file | Independent: NOT RUN.
| PASS | RDM-01 | README is a real document | Independent: NOT RUN.
| PASS | DOC-01 | first line: '<!DOCTYPE html>' | Independent: NOT RUN.
| PASS | STS-01 | no hardcoded status claim | Independent: NOT RUN.
| PASS | EXT-01 | no remote scripts; remote styles only from allowed font hosts; local references resolve | Independent: NOT RUN.
| PASS | SEC-01 | no secret patterns | Independent: NOT RUN.
| PASS | PRD-01 | no unapproved products in public/ | Independent: NOT RUN.
| PASS | PRC-01 | product prices bound to catalogue; donation denominations separate | Independent: NOT RUN.
| PASS | PAY-01 | every payment URL parses to exactly https://cash.app/$iiGeaex; all external URLs allowlisted | Independent: NOT RUN.
| PASS | PV-02 | no 'lifesteal online' in public/ | Independent: NOT RUN.
| PASS | PV-03 | DEVELOPMENT PREVIEW in the visible text of every public page; no PAYMENTS DISABLED claim | Independent: NOT RUN.
| PASS | INV-01 | public/ holds only publication assets | Independent: NOT RUN.
| NA | PAY-02 | not the unified tree (link-through tree): no flow pages, check not applicable | Independent: NOT RUN.
| PASS | SIM-02 | no meta refresh / scripted location navigation / window.open in public/ | Independent: NOT RUN.
| PASS | NET-01 | every network call site in public/ takes exactly one literal destination token, WHATWG-normalized, and it is the one reviewed request (status.json) (static call-site analysis; runtime leg: smoke-network.js) | Independent: NOT RUN.
| PASS | CSP-01 | every public page carries exactly one CSP meta, a direct child of <head> before any resource load, with the exact approved policy (v4.4: parser-located, duplicates and extra directives rejected) | Independent: NOT RUN.
| NA | DSC-01 | no shop page in this tree: field checks not applicable; superseded purpose text absent | Independent: NOT RUN.
| NA | ORD-01 | not the unified tree (link-through tree): no flow pages, check not applicable | Independent: NOT RUN.
| NA | HIS-01 | not the unified tree (link-through tree): no flow pages, check not applicable | Independent: NOT RUN.
| NA | JOIN-01 | not the unified tree (link-through tree): no homepage join steps, check not applicable | Independent: NOT RUN.
| NA | CNT-01 | not the unified tree (link-through tree): no flow pages, check not applicable | Independent: NOT RUN.
| PASS | ART-01 | public/ images limited to the approved harvested artwork; all image refs resolve | Independent: NOT RUN.
| PASS | TAX-01 | no tax amount or rate in public/ | Independent: NOT RUN.
| NA | BNC-01 | no donations page in this tree: check not applicable | Independent: NOT RUN.
| NA | DON-01 | no donations page in this tree: check not applicable | Independent: NOT RUN.
| PASS | YT-01 | no YouTube in public/ | Independent: NOT RUN.
| PASS | HUB-01 | no Hub address or raw IP:port anywhere; server ports only as approved in the homepage join steps (Java play.geaexsmp.net:25566, Bedrock 25567) | Independent: NOT RUN.
| PASS | LNK-01 | LinkShare code/storage removed; named only in the /app/ discontinued notice | Independent: NOT RUN.
| NA | LNK-02 | not the unified site tree: check not applicable | Independent: NOT RUN.
| PASS | RTE-01 | link-through tree route inventory complete: ['public/404.html', 'public/assets/design.css', 'public/index.html'] | Independent: NOT RUN.

### Fixtures — 8 runners, 104 cases (logs `validator-v49-fixtures*.log`)

| CG-VT01 | `run_fixtures.py` | expected exit 0, observed 0, FAILs -, WARNs - | MATCH | Independent: NOT RUN.
| CG-VT02 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['DOC-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT03 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['WF-01', 'WF-02'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT04 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PAY-01', 'PV-02'], WARNs ['STS-01'] | MATCH | Independent: NOT RUN.
| CG-VT05 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PRD-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT06 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PRD-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT07 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PRC-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT08 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PRC-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT09 | `run_fixtures.py` | expected exit 0, observed 0, FAILs -, WARNs - | MATCH | Independent: NOT RUN.
| CG-VT10 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['DOC-01', 'PV-03', 'CSP-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT11 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PV-02'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT12 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PV-03', 'CSP-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT13 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['WF-02'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT14 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['INV-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT15 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['WF-02'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT16 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PUB-01', 'PUB-02', 'DOC-01', 'RTE-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT17 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PAY-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT18 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PAY-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT19 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PAY-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT20 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PAY-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT21 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PAY-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT22 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PAY-02', 'DSC-01', 'ORD-01', 'HIS-01', 'CNT-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT23 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PV-03', 'CSP-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT24 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PAY-02', 'ORD-01', 'HIS-01', 'CNT-01', 'RTE-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT25 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['PAY-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT26 | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['SIM-02'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT27 | `run_fixtures.py` | expected exit 0, observed 0, FAILs -, WARNs - | MATCH | Independent: NOT RUN.
| FX-R1-ORIG-SHOP | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['SYS-01'], WARNs - | MATCH | Independent: NOT RUN.
| FX-R1-ORIG-GEAEX | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['SYS-01'], WARNs - | MATCH | Independent: NOT RUN.
| FX-R1-CORR-SHOP | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['SYS-01'], WARNs - | MATCH | Independent: NOT RUN.
| FX-R1-CORR-GEAEX | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['SYS-01'], WARNs - | MATCH | Independent: NOT RUN.
| FX-R2-PRE-GEAEX | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['SYS-01'], WARNs - | MATCH | Independent: NOT RUN.
| FX-R2-PRE-SHOP | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['SYS-01'], WARNs - | MATCH | Independent: NOT RUN.
| FX-R2-PREV-GEAEX | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['SYS-01'], WARNs - | MATCH | Independent: NOT RUN.
| FX-R2-PREV-SHOP | `run_fixtures.py` | expected exit 1, observed 1, FAILs ['SYS-01'], WARNs - | MATCH | Independent: NOT RUN.
| CG-VT28 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['PAY-01'] | MATCH | Independent: NOT RUN.
| CG-VT29 | `run_fixtures_r41.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT29B | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['PAY-01'] | MATCH | Independent: NOT RUN.
| CG-VT30 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['PAY-01'] | MATCH | Independent: NOT RUN.
| CG-VT31 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['PAY-01'] | MATCH | Independent: NOT RUN.
| CG-VT32 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['PAY-01'] | MATCH | Independent: NOT RUN.
| CG-VT33 | `run_fixtures_r41.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT34 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT35 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT36 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT37 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT38 | `run_fixtures_r41.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT39 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT40 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT41 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT42 | `run_fixtures_r41.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT43 | `run_fixtures_r43.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT44 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT45 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT46 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT47 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT48 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['EXT-01', 'CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT49 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT50 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT51 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT52 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT53 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT54 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT55 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT56 | `run_fixtures_r43.py` | expected exit 1, observed 1, FAILs ['CSP-01'] | MATCH | Independent: NOT RUN.
| CG-VT57 | `run_fixtures_r43.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT58 | `run_fixtures_r45.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT59 | `run_fixtures_r45.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT60 | `run_fixtures_r45.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT61 | `run_fixtures_r45.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT62 | `run_fixtures_r45.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT63 | `run_fixtures_r45.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT64 | `run_fixtures_r45.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT65 | `run_fixtures_r45.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT66 | `run_fixtures_r45.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT67 | `run_fixtures_r45.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT68 | `run_fixtures_r45.py` | expected exit 1, observed 1, FAILs ['NET-01'] | MATCH | Independent: NOT RUN.
| CG-VT69 | `run_fixtures_fixpack.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT70 | `run_fixtures_fixpack.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT71 | `run_fixtures_fixpack.py` | expected exit 1, observed 1, FAILs ['HUB-01'] | MATCH | Independent: NOT RUN.
| CG-VT72 | `run_fixtures_fixpack.py` | expected exit 1, observed 1, FAILs ['HUB-01'] | MATCH | Independent: NOT RUN.
| CG-VT73 | `run_fixtures_fixpack.py` | expected exit 1, observed 1, FAILs ['HUB-01'] | MATCH | Independent: NOT RUN.
| CG-VT74 | `run_fixtures_fixpack.py` | expected exit 1, observed 1, FAILs ['HUB-01'] | MATCH | Independent: NOT RUN.
| CG-VT75 | `run_fixtures_fixpack.py` | expected exit 1, observed 1, FAILs ['HUB-01'] | MATCH | Independent: NOT RUN.
| CG-VT76 | `run_fixtures_fixpack.py` | expected exit 1, observed 1, FAILs ['HUB-01'] | MATCH | Independent: NOT RUN.
| CG-VT77 | `run_fixtures_fixpack.py` | expected exit 1, observed 1, FAILs ['HUB-01'] | MATCH | Independent: NOT RUN.
| CG-VT78 | `run_fixtures_fixpack.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT79 | `run_fixtures_fixpack.py` | expected exit 1, observed 1, FAILs ['PAY-01'] | MATCH | Independent: NOT RUN.
| CG-VT80 | `run_fixtures_r47.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT81 | `run_fixtures_r47.py` | expected exit 1, observed 1, FAILs ['DSC-01'] | MATCH | Independent: NOT RUN.
| CG-VT82 | `run_fixtures_r47.py` | expected exit 1, observed 1, FAILs ['DSC-01'] | MATCH | Independent: NOT RUN.
| CG-VT83 | `run_fixtures_r47.py` | expected exit 1, observed 1, FAILs ['ORD-01'] | MATCH | Independent: NOT RUN.
| CG-VT84 | `run_fixtures_r47.py` | expected exit 1, observed 1, FAILs ['ORD-01'] | MATCH | Independent: NOT RUN.
| CG-VT85 | `run_fixtures_r47.py` | expected exit 1, observed 1, FAILs ['HIS-01'] | MATCH | Independent: NOT RUN.
| CG-VT86 | `run_fixtures_r47.py` | expected exit 1, observed 1, FAILs ['HIS-01'] | MATCH | Independent: NOT RUN.
| CG-VT87 | `run_fixtures_r48.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT88 | `run_fixtures_r48.py` | expected exit 1, observed 1, FAILs ['JOIN-01'] | MATCH | Independent: NOT RUN.
| CG-VT89 | `run_fixtures_r48.py` | expected exit 1, observed 1, FAILs ['JOIN-01'] | MATCH | Independent: NOT RUN.
| CG-VT90 | `run_fixtures_r48.py` | expected exit 1, observed 1, FAILs ['JOIN-01'] | MATCH | Independent: NOT RUN.
| CG-VT91 | `run_fixtures_r48.py` | expected exit 1, observed 1, FAILs ['HUB-01'] | MATCH | Independent: NOT RUN.
| CG-VT92 | `run_fixtures_r48.py` | expected exit 1, observed 1, FAILs ['CNT-01'] | MATCH | Independent: NOT RUN.
| CG-VT93 | `run_fixtures_r48.py` | expected exit 1, observed 1, FAILs ['CNT-01'] | MATCH | Independent: NOT RUN.
| CG-VT94 | `run_fixtures_r49.py` | expected exit 0, observed 0, FAILs - | MATCH | Independent: NOT RUN.
| CG-VT95 | `run_fixtures_r49.py` | expected exit 1, observed 1, FAILs ['RTE-01'] | MATCH | Independent: NOT RUN.

### Functional smoke — 180 assertions (log `smoke-test-v49.log`)

| PASS | shop: no crate add buttons | Independent: NOT RUN.
| PASS | owner B2a: adding the same rank twice is capped at one | Independent: NOT RUN.
| PASS | owner B2a: cap notice explains the repeat-rank rule | Independent: NOT RUN.
| PASS | shop: cart total $24.99 | Independent: NOT RUN.
| PASS | shop: cart rows = 2 | Independent: NOT RUN.
| PASS | owner B2a: plus button disabled at the per-rank cap | Independent: NOT RUN.
| PASS | shop: no tax wording in cart | Independent: NOT RUN.
| PASS | shop: review blocked without name | Independent: NOT RUN.
| PASS | owner D7: shop collects no Discord username (field removed) | Independent: NOT RUN.
| PASS | shop: checkout completes and review opens | Independent: NOT RUN.
| PASS | shop D9: an order code is generated at review | Independent: NOT RUN.
| PASS | shop D9: note VIP line exact (amended five-segment format) | Independent: NOT RUN.
| PASS | shop D9: note MVP line exact (same code on every line) | Independent: NOT RUN.
| PASS | shop D9: every note line matches the amended format | Independent: NOT RUN.
| PASS | shop D9: an old-format (four-segment) note line is absent | Independent: NOT RUN.
| PASS | shop D9: order reference shown in the review panel | Independent: NOT RUN.
| PASS | owner B2b: one combined note lists the whole order | Independent: NOT RUN.
| PASS | owner B2b: exactly one Cash App action for the whole order | Independent: NOT RUN.
| PASS | shop: disclosure 'not a payment' | Independent: NOT RUN.
| PASS | shop: disclosure manual + no timeframe | Independent: NOT RUN.
| PASS | shop: disclosure Discord support | Independent: NOT RUN.
| PASS | shop D14: purchase-history sentence in the review panel | Independent: NOT RUN.
| PASS | shop: copy fallback text present | Independent: NOT RUN.
| PASS | shop: Cash App link carries the reviewed total | Independent: NOT RUN.
| PASS | shop: pay button label names the total | Independent: NOT RUN.
| PASS | shop: QR encodes the same amount link | Independent: NOT RUN.
| PASS | shop: Cash App opens new tab | Independent: NOT RUN.
| PASS | shop: copy fallback engages when clipboard unavailable | Independent: NOT RUN.
| PASS | shop: pay panel shown after opening Cash App | Independent: NOT RUN.
| PASS | shop: pay panel repeats note + total | Independent: NOT RUN.
| PASS | shop D9: order code printed again in the pay panel (frozen from review) | Independent: NOT RUN.
| PASS | shop D7: ticket-recognition thanks line in the pay panel | Independent: NOT RUN.
| PASS | shop: pay panel QR re-encodes the amount link | Independent: NOT RUN.
| PASS | shop: pay-panel copy button wired (fallback engages) | Independent: NOT RUN.
| PASS | shop: VIP removed at qty 0 | Independent: NOT RUN.
| PASS | shop: editing the cart resets the pay link to the bare destination | Independent: NOT RUN.
| PASS | donate: BNC toggle gone | Independent: NOT RUN.
| PASS | donate: no BNC in visible text | Independent: NOT RUN.
| PASS | donate: no Discord field collected | Independent: NOT RUN.
| PASS | donate: approved purpose sentence present | Independent: NOT RUN.
| PASS | donate: amount buttons enabled | Independent: NOT RUN.
| PASS | donate: review blocked without name | Independent: NOT RUN.
| PASS | donate D9: an order code is generated for the note | Independent: NOT RUN.
| PASS | donate: note preview approved format (amended, with code) | Independent: NOT RUN.
| PASS | donate: selected state | Independent: NOT RUN.
| PASS | donate: review panel shown | Independent: NOT RUN.
| PASS | donate: review note exact (same frozen code) | Independent: NOT RUN.
| PASS | donate D9: order reference shown in the review panel | Independent: NOT RUN.
| PASS | donate: disclosure 'not a payment' | Independent: NOT RUN.
| PASS | donate: disclosure no timeframe | Independent: NOT RUN.
| PASS | donate D14: purchase-history sentence in the review panel | Independent: NOT RUN.
| PASS | donate: copy fallback text present | Independent: NOT RUN.
| PASS | donate: Cash App link carries the reviewed amount | Independent: NOT RUN.
| PASS | donate: QR encodes the same amount link | Independent: NOT RUN.
| PASS | donate: copy fallback engages when clipboard unavailable | Independent: NOT RUN.
| PASS | donate: pay panel shown | Independent: NOT RUN.
| PASS | donate: pay summary repeats note | Independent: NOT RUN.
| PASS | donate D9: order code printed again in the pay panel (frozen from review) | Independent: NOT RUN.
| PASS | donate custom: note preview shows the typed amount | Independent: NOT RUN.
| PASS | donate custom: review opens | Independent: NOT RUN.
| PASS | donate custom: link carries the typed amount with cents | Independent: NOT RUN.
| PASS | donate custom: QR encodes the typed-amount link | Independent: NOT RUN.
| PASS | donate custom: chip overrides and clears the custom field | Independent: NOT RUN.
| PASS | donate custom: whole-dollar chip amount stays whole in the link | Independent: NOT RUN.
| PASS | donate custom: unreadable custom amount blocks review | Independent: NOT RUN.
| PASS | app: discontinued notice | Independent: NOT RUN.
| PASS | app: no LinkShare storage key | Independent: NOT RUN.
| PASS | app: no localStorage code | Independent: NOT RUN.
| PASS | app: no scripts at all | Independent: NOT RUN.
| PASS | app: links home | Independent: NOT RUN.
| PASS | home: approved link https://facebook.com/groups/1826339348418647/ | Independent: NOT RUN.
| PASS | home: approved link https://facebook.com/profile.php?id=1428018050398989 | Independent: NOT RUN.
| PASS | home: approved link https://minecraftservers.org/vote/696685 | Independent: NOT RUN.
| PASS | home: approved link https://minecraft-server-list.com/server/525280/ | Independent: NOT RUN.
| PASS | home: approved link https://www.minerank.com/geaexsmp/vote | Independent: NOT RUN.
| PASS | home: approved link https://rules.geaexsmp.net/ | Independent: NOT RUN.
| PASS | home: approved link https://geaexsmp.net/legal | Independent: NOT RUN.
| PASS | home: approved link https://discord.gg/CfHrTwzwsQ | Independent: NOT RUN.
| PASS | home: approved link https://shop.geaexsmp.net/ | Independent: NOT RUN.
| PASS | home: approved link https://map.geaexsmp.net/ | Independent: NOT RUN.
| PASS | home: approved link https://status.geaexsmp.net/ | Independent: NOT RUN.
| PASS | home: no LinkShare card | Independent: NOT RUN.
| PASS | home: friend-bot gamertag GNCJoin | Independent: NOT RUN.
| PASS | home: friend-bot gamertag GNetworkConnect | Independent: NOT RUN.
| PASS | home: friend-bot gamertag JoinGSN | Independent: NOT RUN.
| PASS | home: generic gamertag line gone | Independent: NOT RUN.
| PASS | shop: support email present | Independent: NOT RUN.
| PASS | donate: support email present | Independent: NOT RUN.
| PASS | home: status last-checked language | Independent: NOT RUN.
| PASS | site: no YouTube in index.html | Independent: NOT RUN.
| PASS | site: no PAYMENTS DISABLED in index.html | Independent: NOT RUN.
| PASS | site: banner current in index.html | Independent: NOT RUN.
| PASS | site: no YouTube in shop/index.html | Independent: NOT RUN.
| PASS | site: no PAYMENTS DISABLED in shop/index.html | Independent: NOT RUN.
| PASS | site: banner current in shop/index.html | Independent: NOT RUN.
| PASS | site: no YouTube in donate/index.html | Independent: NOT RUN.
| PASS | site: no PAYMENTS DISABLED in donate/index.html | Independent: NOT RUN.
| PASS | site: banner current in donate/index.html | Independent: NOT RUN.
| PASS | site: no YouTube in app/index.html | Independent: NOT RUN.
| PASS | site: no PAYMENTS DISABLED in app/index.html | Independent: NOT RUN.
| PASS | site: banner current in app/index.html | Independent: NOT RUN.
| PASS | site: no YouTube in 404.html | Independent: NOT RUN.
| PASS | site: no PAYMENTS DISABLED in 404.html | Independent: NOT RUN.
| PASS | site: banner current in 404.html | Independent: NOT RUN.
| PASS | cg03 shop: delimiter in name rejected | Independent: NOT RUN.
| PASS | cg03 shop: control character in name rejected | Independent: NOT RUN.
| PASS | cg03 shop: spaced Bedrock name reviews fine | Independent: NOT RUN.
| PASS | cg03 shop: editing name after review invalidates it | Independent: NOT RUN.
| PASS | cg03 shop: re-review after edit works | Independent: NOT RUN.
| PASS | shop D9: re-review after an edit regenerates the order code | Independent: NOT RUN.
| PASS | cg03 shop: cart change after review invalidates it | Independent: NOT RUN.
| PASS | cg03 donate: delimiter in name rejected | Independent: NOT RUN.
| PASS | cg03 donate: valid review opens | Independent: NOT RUN.
| PASS | cg03 donate: editing name after review invalidates it | Independent: NOT RUN.
| PASS | owner D7: no Discord field or recognition label remains on the shop page | Independent: NOT RUN.
| PASS | owner D7: ticket-recognition thanks line present on the shop page | Independent: NOT RUN.
| PASS | owner B2a: repeat-rank rule stated in the ranks section | Independent: NOT RUN.
| PASS | owner B2a: gift guidance present (friend's exact name; gifting coming) | Independent: NOT RUN.
| PASS | owner B2a: repeat-rank rule repeated in the checkout review | Independent: NOT RUN.
| PASS | owner B2d: old purpose text absent from index.html | Independent: NOT RUN.
| PASS | owner B2d: old purpose text absent from shop/index.html | Independent: NOT RUN.
| PASS | owner B2d: old purpose text absent from donate/index.html | Independent: NOT RUN.
| PASS | owner B2d: old purpose text absent from app/index.html | Independent: NOT RUN.
| PASS | owner B2d: old purpose text absent from 404.html | Independent: NOT RUN.
| PASS | owner B2d: old purpose text absent from assets/design.css | Independent: NOT RUN.
| PASS | a11y shop: minecraftName label resolves to the input | Independent: NOT RUN.
| PASS | a11y shop: no Discord input or label (D7 Option 1 field removal) | Independent: NOT RUN.
| PASS | a11y shop: error region is role=alert | Independent: NOT RUN.
| PASS | a11y shop: rank buttons have distinct accessible names | Independent: NOT RUN.
| PASS | a11y shop: no heading level skip | Independent: NOT RUN.
| PASS | a11y shop: flow panels use h2, not h3 | Independent: NOT RUN.
| PASS | a11y shop: focus moves to the review heading when the panel opens | Independent: NOT RUN.
| PASS | a11y shop: focus moves to the pay heading when the panel opens | Independent: NOT RUN.
| PASS | a11y donate: minecraftName label resolves to the input | Independent: NOT RUN.
| PASS | a11y donate: error region is role=alert | Independent: NOT RUN.
| PASS | a11y donate: no heading level skip | Independent: NOT RUN.
| PASS | a11y donate: flow panels use h2, not h3 | Independent: NOT RUN.
| PASS | a11y donate: focus moves to the review heading when the panel opens | Independent: NOT RUN.
| PASS | a11y donate: focus moves to the pay heading when the panel opens | Independent: NOT RUN.
| PASS | fp01 donate custom "0": rejected, no amount survives | Independent: NOT RUN.
| PASS | fp01 donate custom "0.00": rejected, no amount survives | Independent: NOT RUN.
| PASS | fp01 donate custom "0.01": accepted exactly | Independent: NOT RUN.
| PASS | fp01 donate custom "12.50": accepted exactly | Independent: NOT RUN.
| PASS | fp01 donate custom "100": accepted exactly | Independent: NOT RUN.
| PASS | fp01 donate custom "1000": accepted exactly | Independent: NOT RUN.
| PASS | fp01 donate custom "1000.01": rejected, no amount survives | Independent: NOT RUN.
| PASS | fp01 donate custom "90071992547409.93": rejected, no amount survives | Independent: NOT RUN.
| PASS | fp01 donate custom "999999999999"…(35 digits): rejected, no amount survives | Independent: NOT RUN.
| PASS | fp01 donate custom "999999999999"…(309 digits): rejected, no amount survives | Independent: NOT RUN.
| PASS | fp01 donate custom "1e5": rejected, no amount survives | Independent: NOT RUN.
| PASS | fp01 donate custom "-5": rejected, no amount survives | Independent: NOT RUN.
| PASS | fp01 donate custom "": rejected, no amount survives | Independent: NOT RUN.
| PASS | fp01 donate custom "abc": rejected, no amount survives | Independent: NOT RUN.
| PASS | fp01 donate custom "12.345": rejected, no amount survives | Independent: NOT RUN.
| PASS | fp01: the Infinity-case input leaves a bare, finite link only | Independent: NOT RUN.
| PASS | fp02 donate: review QR is an SVG carrying a viewBox (scales to any size) | Independent: NOT RUN.
| PASS | fp02 donate: quiet zone measures exactly 4 modules (top/left, on the raster) | Independent: NOT RUN.
| PASS | fp02 donate: independent decode of the rendered QR equals the reviewed link | Independent: NOT RUN.
| PASS | fp02 donate: decode still succeeds at phone size (2px per module) | Independent: NOT RUN.
| PASS | fp02 donate: pay-panel QR decodes to the same reviewed link | Independent: NOT RUN.
| PASS | fp01 donate: invalidation clears the review QR, payload attribute and caption | Independent: NOT RUN.
| PASS | fp01 donate: invalidation clears the pay-panel QR too | Independent: NOT RUN.
| PASS | fp02 shop: quiet zone measures exactly 4 modules (on the raster) | Independent: NOT RUN.
| PASS | fp02 shop: independent decode of the rendered QR equals the reviewed link | Independent: NOT RUN.
| PASS | fp01 shop: a cart edit clears the rendered QR and payload attribute | Independent: NOT RUN.
| PASS | fp03 shop/index.html: no prefill guarantee anywhere in the page copy | Independent: NOT RUN.
| PASS | fp03 shop/index.html: buyer is told to check the amount and the destination | Independent: NOT RUN.
| PASS | fp03 shop/index.html: manual-entry fallback stated (send it yourself to $iiGeaex) | Independent: NOT RUN.
| PASS | fp03 donate/index.html: no prefill guarantee anywhere in the page copy | Independent: NOT RUN.
| PASS | fp03 donate/index.html: buyer is told to check the amount and the destination | Independent: NOT RUN.
| PASS | fp03 donate/index.html: manual-entry fallback stated (send it yourself to $iiGeaex) | Independent: NOT RUN.
| PASS | fp03 assets/shop.js: QR caption carries the confirm-before-send wording | Independent: NOT RUN.
| PASS | fp03 assets/donate.js: QR caption carries the confirm-before-send wording | Independent: NOT RUN.
| PASS | fp05 donate: clipboard receives the exact reviewed note (review panel) | Independent: NOT RUN.
| PASS | fp05 donate: copy success is confirmed on the button and the result line | Independent: NOT RUN.
| PASS | fp05 donate: clipboard receives the exact note from the pay panel too | Independent: NOT RUN.
| PASS | fp05 shop: clipboard receives the exact reviewed note | Independent: NOT RUN.
| PASS | fp05 fallback: the QR library really is absent in this run | Independent: NOT RUN.
| PASS | fp05 fallback: without the QR library the review still opens and the pay link arms | Independent: NOT RUN.
| PASS | fp05 fallback: copy still reaches its fallback message with no QR library | Independent: NOT RUN.

### Network smoke rev2 (FIXED) — 28 assertions (log `smoke-network-v49.log`)

| PASS | home: positive control — the same-origin status.json read really happened | Independent: NOT RUN.
| PASS | home: status response consumed and processed by home.js (#statusText shows the state derived from status.json) — statusText="SERVER STATUS NOT VERIFIED — LAST CHECKED: NOT YET CHECKED" | Independent: NOT RUN.
| PASS | home: #statusText advanced past the shipped placeholder (the fetch chain completed, not the catch path) | Independent: NOT RUN.
| PASS | home: no page errors emitted while loading (virtual console clean) | Independent: NOT RUN.
| PASS | home: no non-allowlisted external requests — 3 requests, all same-origin/font | Independent: NOT RUN.
| PASS | home: synthetic identifiers never appear in any request | Independent: NOT RUN.
| PASS | home: no WebSocket/EventSource/sendBeacon use | Independent: NOT RUN.
| PASS | home: every fetch/XHR destination is same-origin | Independent: NOT RUN.
| PASS | home: CSP meta present with connect-src 'self' | Independent: NOT RUN.
| PASS | shop: discordName field absent — the D7 removal holds (no Discord identifier is collected) | Independent: NOT RUN.
| PASS | shop: flow completed under interception (review shown) | Independent: NOT RUN.
| PASS | shop: note carries the synthetic name locally (DOM only) | Independent: NOT RUN.
| PASS | shop: no non-allowlisted external requests — 4 requests, all same-origin/font | Independent: NOT RUN.
| PASS | shop: synthetic identifiers never appear in any request | Independent: NOT RUN.
| PASS | shop: no WebSocket/EventSource/sendBeacon use | Independent: NOT RUN.
| PASS | shop: every fetch/XHR destination is same-origin | Independent: NOT RUN.
| PASS | shop: no request payload carries a Discord identifier (dedicated MARKER_DISCORD canary) | Independent: NOT RUN.
| PASS | donate: flow completed under interception (review shown) | Independent: NOT RUN.
| PASS | donate: no non-allowlisted external requests — 4 requests, all same-origin/font | Independent: NOT RUN.
| PASS | donate: synthetic identifiers never appear in any request | Independent: NOT RUN.
| PASS | donate: no WebSocket/EventSource/sendBeacon use | Independent: NOT RUN.
| PASS | donate: every fetch/XHR destination is same-origin | Independent: NOT RUN.
| PASS | csp: meta present in index.html | Independent: NOT RUN.
| PASS | csp: meta present in shop/index.html | Independent: NOT RUN.
| PASS | csp: meta present in donate/index.html | Independent: NOT RUN.
| PASS | csp: meta present in app/index.html | Independent: NOT RUN.
| PASS | csp: meta present in 404.html | Independent: NOT RUN.
| PASS | harness: no page errors emitted on any page (no uncaught script errors, incl. the former Response-constructor throw) | Independent: NOT RUN.

### Network smoke local (FIXED) — 26 assertions (log `smoke-network-local-v49.log`)

| PASS | home: positive control — the same-origin status.json read really happened | Independent: NOT RUN.
| PASS | home: status response consumed and processed by home.js (#statusText shows the state derived from status.json) — statusText="SERVER STATUS NOT VERIFIED — LAST CHECKED: NOT YET CHECKED" | Independent: NOT RUN.
| PASS | home: #statusText advanced past the shipped placeholder (the fetch chain completed, not the catch path) | Independent: NOT RUN.
| PASS | home: no page errors emitted while loading (virtual console clean) | Independent: NOT RUN.
| PASS | home: no non-allowlisted external requests — 3 requests, all same-origin/font | Independent: NOT RUN.
| PASS | home: synthetic identifiers never appear in any request | Independent: NOT RUN.
| PASS | home: no WebSocket/EventSource/sendBeacon use | Independent: NOT RUN.
| PASS | home: every fetch/XHR destination is same-origin | Independent: NOT RUN.
| PASS | home: CSP meta present with connect-src 'self' | Independent: NOT RUN.
| PASS | shop: flow completed under interception (review shown) | Independent: NOT RUN.
| PASS | shop: note carries the synthetic name locally (DOM only) | Independent: NOT RUN.
| PASS | shop: no non-allowlisted external requests — 4 requests, all same-origin/font | Independent: NOT RUN.
| PASS | shop: synthetic identifiers never appear in any request | Independent: NOT RUN.
| PASS | shop: no WebSocket/EventSource/sendBeacon use | Independent: NOT RUN.
| PASS | shop: every fetch/XHR destination is same-origin | Independent: NOT RUN.
| PASS | donate: flow completed under interception (review shown) | Independent: NOT RUN.
| PASS | donate: no non-allowlisted external requests — 4 requests, all same-origin/font | Independent: NOT RUN.
| PASS | donate: synthetic identifiers never appear in any request | Independent: NOT RUN.
| PASS | donate: no WebSocket/EventSource/sendBeacon use | Independent: NOT RUN.
| PASS | donate: every fetch/XHR destination is same-origin | Independent: NOT RUN.
| PASS | csp: meta present in index.html | Independent: NOT RUN.
| PASS | csp: meta present in shop/index.html | Independent: NOT RUN.
| PASS | csp: meta present in donate/index.html | Independent: NOT RUN.
| PASS | csp: meta present in app/index.html | Independent: NOT RUN.
| PASS | csp: meta present in 404.html | Independent: NOT RUN.
| PASS | harness: no page errors emitted on any page (no uncaught script errors, incl. the former Response-constructor throw) | Independent: NOT RUN.

## Appendix B — capture comparison by individual path

| Host | Path | HTTP | Publisher row disposition verified against enclosed bytes | Own live |
|---|---|---:|---|---|
| calvin-geaex | / | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /donate/ | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /shop/ | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /app/ | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /server/ | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /status.json | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /assets/design.css | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /assets/home.js | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /assets/shop.js | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /assets/donate.js | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /assets/qrcode.js | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /assets/img/favicon.png | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /assets/img/logo.jpg | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /assets/img/server-art.jpg | 200 | EQUAL | UNKNOWN |
| calvin-geaex | /404.html | 200 | EQUAL | UNKNOWN |
| calvin-shop | / | 200 | EQUAL | UNKNOWN |
| calvin-shop | /assets/design.css | 200 | EQUAL | UNKNOWN |
| calvin-shop | /404.html | 200 | EQUAL | UNKNOWN |
| austin-pages | / | 200 | MISMATCH | UNKNOWN |
| austin-pages | /donate/ | 200 | MISMATCH | UNKNOWN |
| austin-pages | /shop/ | 200 | MISMATCH | UNKNOWN |
| austin-pages | /app/ | 200 | MISMATCH | UNKNOWN |
| austin-pages | /server/ | 404 | MISMATCH | UNKNOWN |
| austin-pages | /status.json | 200 | EQUAL | UNKNOWN |
| austin-pages | /assets/design.css | 200 | MISMATCH | UNKNOWN |
| austin-pages | /assets/home.js | 200 | EQUAL | UNKNOWN |
| austin-pages | /assets/shop.js | 200 | MISMATCH | UNKNOWN |
| austin-pages | /assets/donate.js | 200 | MISMATCH | UNKNOWN |
| austin-pages | /assets/qrcode.js | 404 | MISMATCH | UNKNOWN |
| austin-pages | /assets/img/favicon.png | 200 | EQUAL | UNKNOWN |
| austin-pages | /assets/img/logo.jpg | 200 | EQUAL | UNKNOWN |
| austin-pages | /assets/img/server-art.jpg | 200 | EQUAL | UNKNOWN |
| austin-pages | /404.html | 200 | EQUAL | UNKNOWN |
| austin-preview | / | 200 | MISMATCH | UNKNOWN |
| austin-preview | /donate/ | 200 | MISMATCH | UNKNOWN |
| austin-preview | /shop/ | 200 | MISMATCH | UNKNOWN |
| austin-preview | /app/ | 200 | MISMATCH | UNKNOWN |
| austin-preview | /server/ | 404 | MISMATCH | UNKNOWN |
| austin-preview | /status.json | 200 | EQUAL | UNKNOWN |
| austin-preview | /assets/design.css | 200 | MISMATCH | UNKNOWN |
| austin-preview | /assets/home.js | 200 | EQUAL | UNKNOWN |
| austin-preview | /assets/shop.js | 200 | MISMATCH | UNKNOWN |
| austin-preview | /assets/donate.js | 200 | MISMATCH | UNKNOWN |
| austin-preview | /assets/qrcode.js | 404 | MISMATCH | UNKNOWN |
| austin-preview | /assets/img/favicon.png | 200 | EQUAL | UNKNOWN |
| austin-preview | /assets/img/logo.jpg | 200 | EQUAL | UNKNOWN |
| austin-preview | /assets/img/server-art.jpg | 200 | EQUAL | UNKNOWN |
| austin-preview | /404.html | 200 | MISMATCH | UNKNOWN |

Cloudflare marker checks on captured HTML:
- 404.html.body: email=false, challenge=true, beacon=true
- app.body: email=true, challenge=true, beacon=true
- assets_qrcode.js.body: email=false, challenge=false, beacon=true
- donate.body: email=true, challenge=true, beacon=true
- index.body: email=true, challenge=true, beacon=true
- server.body: email=false, challenge=true, beacon=true
- shop.body: email=true, challenge=true, beacon=true

## Next-step prompt to Calvin's Muse

```text
Please ledger this partial independent disposition without elevating integrity into execution acceptance. Issue an additive erratum for MSG-2026-0031 §4 (Austin pages.dev 6 EQUAL / 9 MISMATCH; aggregate 29/19). Preserve v3.3 and v3.2 byte-for-byte. Provide unchanged v3.3 ZIP, manifest and exact jsdom offline bundle through transfer-artifacts.yml (or attach the original bytes directly); record run/artifact IDs, outer and inner hashes and pinned commit. If available, provide the discarded build SHA-256 and exact SyntaxWarning record; otherwise state unavailable. Do not alter either pinned tree, production, or install anything; Austin's explicit decision remains mandatory. Independent execution will compare every assertion and verify real response consumption and zero network stderr, then file disposition. No action on v2.4 until its publication. Preserve distinct capture vs live grades and direct prior-pin verification gap.
```
