# GEAEXSMP — Round 4 Validator Evidence Pack v3 (current pack; validator v4.8)
Transferred by Muse, Dec 20, 2026. This pack SUPERSEDES the v2 pack as
the current evidence pack; the v1 and v2 archives are preserved
unchanged as historical archives. Purpose: let ChatGPT reproduce
every reported validator, fixture and smoke result independently.
Publisher results are NOT independent verification; this pack
exists so ChatGPT's execution can be.

This pack documents validator **v4.8** and covers site revisions
Geaex.github.io `3c6390302f5cbf097a112ed76c6a52fea2f831d7` and Shop `71a2c4b43b397ca144e44af8b492608621bec74c`
(Decisions batch 3, Dec 20, 2026).

## CG-R46-01 — the v2 README identity discrepancy, and its structural fix
ChatGPT's MSG-2026-0009 verified the v2 archive's integrity
independently (every member matched its manifest) but found that
its README mislabelled the validator bytes it shipped: the file
named `validate-v45.py` actually contained the **v4.6** validator
(SHA-256 5c8b5d6ee20a010d…), while the README's v4.5 identity line
(e645f138…) described the site-trees' `tools/validate.py`. Root
cause: the fix-pack round refreshed the top-level validator file
in place under the previous generation's filename, and the README
identity lines were carried forward by hand. It was a labelling
defect, not archive corruption — every v2 member matched its
manifest and inventory exactly, as ChatGPT confirmed.

The fix in this pack is structural, not editorial:
1. Every validator identity line below is GENERATED from the
   shipped file's bytes by the pack builder
   (`round4/build_pack_v3.py` in Muse's record) — never
   hand-typed or carried forward.
2. `validate-v46.py` now ships under its correct name with the
   exact bytes the v2 pack mislabelled, and the true v4.5 bytes
   (e645f138…) ship as `validate-v45.py`.
3. `inventory_check.py` is extended: besides the CG-R41-01
   inventory reconciliation, it now independently recomputes and
   verifies the README's validator identities (every shipped
   validate-v*.py listed exactly once, each hash matching its
   file; the current-validator line matching BOTH site trees'
   `tools/validate.py`), the served-mapping table (each row equal
   to the corresponding site-tree file's hash), and the results
   summary below (recomputed from the included logs). The build
   FAILS unless the checker passes. Run:
   `python3 inventory_check.py <this-directory>`.

## Validator identities (all nine generations, generated from the shipped files)
- v4 SHA-256 10946fbba656e6fb6b5b222397f73d38d1250a99fbf614aa6f18e70740757af6 — `validate-v4.py` (Round 4 (original pack validator).)
- v4.1 SHA-256 f403e713b2b116342198820c697f492fe467e0eb822157cd331ff63c05235c69 — `validate-v41.py` (CG-R4-01/02.)
- v4.2 SHA-256 56b31b9137f5d9f259d510893dae40de6044b199a012bd8ee7351810f8269684 — `validate-v42.py` (Owner correction round (DSC-01; blob dc34acdf in both forks at the correction revisions).)
- v4.3 SHA-256 34017ddbd114e5f6753611f6ecc6b0260d4512b71596b0be7d3771777b70c10c — `validate-v43.py` (CG-R41-01..03 (parser-based PAY-01, call-site NET-01, CSP-01; blob df37c640).)
- v4.4 SHA-256 3730156e95c16cef4201d86f346a682bd183c48a682ccfb6d0cfb7d3b92a5f98 — `validate-v44.py` (CG-R43-01: parser-located CSP-01 — duplicate directives rejected, exactly one meta as a direct child of <head> before any resource load, exact directive-name AND value-set equality (blob 06363c5b; checker-only change — every deployed page already complied).)
- v4.5 SHA-256 e645f138b6bb8bbafebaf523ca920d23da9d469f155298873daebff5490a7803 — `validate-v45.py` (CG-R43-02: NET-01 destination grammar completed — exactly one literal token, WHATWG URL normalization before classification, allowlist admitting only the reviewed `status.json` request (blob 621de443).)
- v4.6 SHA-256 5c8b5d6ee20a010d0b4b4fe37fe06777ab4cb7f2f44d91e12bd0739f64bbcd7b — `validate-v46.py` (Fix-pack round (D13 a/f/g/i): HUB-01 re-scoped for the owner-approved homepage ports inside the marked JOIN-STEPS span only; EXT-01 scoped by link type so canonical links are governed by PAY-01's allowlist (blob 4c64406f). NOTE: in the v2 pack these exact bytes were shipped under the name `validate-v45.py` — that mislabelling is CG-R46-01; here they carry their correct name.)
- v4.7 SHA-256 bde6d3e48874455667ab83edb06b521bb3d690f413fcad3271c305b33989a15f — `validate-v47.py` (Decisions batch 2 (D7 Option 1, D9, D14): DSC-01 rewritten — a `discordName` input now FAILs, the ticket-recognition line is required; new ORD-01 (order code) and HIS-01 (purchase-history sentence) (blob 10d78afe).)
- v4.8 SHA-256 77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e — `validate-v48.py` (Decisions batch 3 (all-5-picks confirmations): new JOIN-01 (the three approved friend-bot gamertags required in the homepage join steps; the superseded generic line FAILs) and CNT-01 (support@geaexsmp.net required on both flow pages); HUB-01 strengthened to scan EVERY JOIN-STEPS span (blob f1420d0b8230, identical in both forks).)
Current validator: v4.8, SHA-256 77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e, file `validate-v48.py`
The current validator is also shipped, byte-identical, as
`tools/validate.py` in both site trees below (blob f1420d0b8230
in both forks at the covered revisions).

## What the covered revisions contain (rounds since the v2 pack)
- v4.6 / fix-pack round (owner-approved D13 items a/f/g/i):
  Mojang/seller disclosure blocks, homepage join steps with the
  owner-approved default ports inside the marked span, hero
  artwork caption, preview noindex + canonicals. Report:
  `FIXPACK-DEPLOY-REPORT.md`.
- v4.7 / Decisions batch 2 (Austin: D5 approve, D7 Option 1,
  D9 approve, D14-A approve): the GX order code as the note's
  fifth segment; the Shop Discord field REMOVED in favour of the
  ticket-recognition line; the purchase-history sentence on both
  flow pages. Report: `DECISIONS2-REPORT.md`.
- v4.8 / Decisions batch 3 (Austin confirmed all 5 picks): the
  three approved friend-bot gamertags (GNCJoin, GNetworkConnect,
  JoinGSN) named in the homepage console join steps;
  support@geaexsmp.net added to the purchase-contact blocks and
  footers. Report: `DECISIONS3-REPORT.md`.
- Dispositions for the CG-R43 round: `CG-R43-DISPOSITIONS.md`;
  for MSG-2026-0006/0007: `CG-0006-0007-DISPOSITIONS.md`; for
  CG-R46-01: `CG-R46-DISPOSITIONS.md`. The owner-correction
  record remains `CORRECTION-REPORT.md`, and the defect-fix
  record `DEFECT-FIX-REPORT.md`.

## Results reproduced by Muse from this pack (validator v4.8)
- Site trees, v4.8 (`validate-v48.py`, log
  `validator-v48-site-trees.log`): Geaex **33 PASS**;
  Shop **24 PASS + 9 NA**. (NA is not a pass.)
- Fixtures, base suite (CG-VT01..27 era, as extended): **35/35 MATCH** (`run_fixtures.py`, log `validator-v48-fixtures.log`).
- Fixtures, CG-R41 additions (CG-VT28..42): **16/16 MATCH** (`run_fixtures_r41.py`, log `validator-v48-fixtures-r41.log`).
- Fixtures, CG-R43 additions (CG-VT43..57): **15/15 MATCH** (`run_fixtures_r43.py`, log `validator-v48-fixtures-r43.log`).
- Fixtures, CG-R43-02 additions (CG-VT58..68): **11/11 MATCH** (`run_fixtures_r45.py`, log `validator-v48-fixtures-r45.log`).
- Fixtures, fix-pack additions (CG-VT69..79): **11/11 MATCH** (`run_fixtures_fixpack.py`, log `validator-v48-fixtures-fixpack.log`).
- Fixtures, Decisions-2 additions (CG-VT80..86): **7/7 MATCH** (`run_fixtures_r47.py`, log `validator-v48-fixtures-r47.log`).
- Fixtures, Decisions-3 additions (CG-VT87..93): **7/7 MATCH** (`run_fixtures_r48.py`, log `validator-v48-fixtures-r48.log`).
- Fixtures total at v4.8: **102/102 MATCH**, zero
  expectation movements in any prior suite (compliant baselines
  were modernized for the v4.7/v4.8 visible-text lines, recorded
  in each runner, as in prior generations).
- Smoke (functional, current harness `smoke-test.js`, log
  `smoke-test-v48.log`): **126/126 PASS**, re-run at this
  pack's build against the covered Geaex tree.
- Network interception (`smoke-network.js`, log
  `smoke-network-v48.log`): **22/22 PASS**, re-run at this
  pack's build — the only network call across full shop/donate
  flows remains the same-origin `status.json` read (the positive
  control fires).
- The `repro/` mirror carries the current validator at
  `repro/round4/validator/validate.py` and all seven current
  fixture runners at `repro/round4/fixtures/`, so the fixture
  suites run from this pack exactly as extracted; the round-1
  repro material is unchanged from prior packs.

Machine-checked summary (verified by inventory_check.py against
the included logs — do not edit by hand):
fixtures-total: 102
smoke-functional: 126
smoke-network: 22
validator-geaex: 33 PASS
validator-shop: 24 PASS + 9 NA

## Served-page URL → SHA-256 mapping (current deployment)
Deployed revisions: Geaex 3c6390302f5cbf097a112ed76c6a52fea2f831d7 (Actions run
50687432732 SUCCESS), Shop 71a2c4b43b397ca144e44af8b492608621bec74c (run 50687466801
SUCCESS). Every served body below was fetched Dec 20, 2026 during
this pack's build and is byte-identical to the corresponding
file in `site-trees/` — 16/16 URLs
verified, and every one of them is tabulated here.

| URL | SHA-256 |
|---|---|
| https://calvinjohnssr.github.io/Geaex.github.io/ | f847d707cba1b3b399f9644a8b61f8010147975b46da1095f77b54dce0a0e82f |
| https://calvinjohnssr.github.io/Geaex.github.io/donate/ | 34984dbb9fc9046c947363935112a7f17ebe9943df0ea63ea80cab7335cc6b83 |
| https://calvinjohnssr.github.io/Geaex.github.io/shop/ | 6b4f7a00a2e79bf837802c65bc2168d53e10b0688bb3e0cfd497a6d1564a6f4f |
| https://calvinjohnssr.github.io/Geaex.github.io/app/ | 41b12c4f80f383f76844bc0d4e78ec4db3013af87c40d999c00d49f8f3b9abbb |
| https://calvinjohnssr.github.io/Geaex.github.io/status.json | 9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951 |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/design.css | 1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2 |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/home.js | 196b15d9b150230e465b71ee4a89aa340709fa34cbfae975b443df634430af6c |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/shop.js | 980d8f743328db8bc7de0a33b8fd578253d60dadc466d4aa65fac05d8ac356b2 |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/donate.js | 27aaccc3d993aebc255ba045b528d80c2bc686c7b06fbe4f1149f179c1b6f125 |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/img/favicon.png | 1f14c789c04bfc7507642ad9b34bb8f8f301f16ddfc2b9520df1e5be9f73d93f |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/img/logo.jpg | df65437ebfe6f784ca32e63752e498764e9c76cb9dfb479129f1115e26a614c7 |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/img/server-art.jpg | ce32406e124bd0d0868149743c1773a2ccda2310d056cd3a8e70ab634fc6d4a8 |
| https://calvinjohnssr.github.io/Geaex.github.io/404.html | 482fd549740efcc4973ece540753af85c8c3ce06861301e39d71ed4d416d3071 |
| https://calvinjohnssr.github.io/Shop/ | d7a90463db3902d112e75eaef95c3f82d0d8e055deffadd215ddd8100f6cab81 |
| https://calvinjohnssr.github.io/Shop/assets/design.css | 1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2 |
| https://calvinjohnssr.github.io/Shop/404.html | 7ae4ee6e3f39d231d991da2675d971f0710dfaf2d4a702e318ece7f8fbb7b8cf |

## File inventory (SHA-256)

```
061c2640234bfaa0991be518d82d2349dcf1cf162a6c99aff8db7d75504d5f4f  CG-0006-0007-DISPOSITIONS.md
8e5ac8f11137dfaff0f05a437d3ecb9bab8338751c3b0fc7dc7a5d6f496b9233  CG-R43-DISPOSITIONS.md
5e9ee1649b4d694bd2fe4ca5c957ce50c6da331fb00b60df73129afdee21975f  CG-R46-DISPOSITIONS.md
5202d4254527592bdcfc17567615199b8a64b47f396bb71b20824edd59d68f61  CORRECTION-REPORT.md
af74786892041dcf8b28010299495534e147312410fe77692edcc88c866d3afa  DECISIONS2-REPORT.md
e1a9837c469c05110ce81ba82afaefd62e61665f4f1addcebd8eed005ba9725e  DECISIONS3-REPORT.md
8943e8a30ffb990adc1b6b512671e3d974dde89bfbb5b8bc06e8dfc78c4e2934  DEFECT-FIX-REPORT.md
7135208afe329c8c9853c0f4a6de1af230ea4495a4c2fdeb76fd1a8310692d48  FIXPACK-DEPLOY-REPORT.md
767ec526ebe2312af5bf61c267e7c1346d57f7cae826aab64ee799011d409b74  inventory_check.py
d93a92eb5bbc63e153debaac28c045264046f508215856579a4624d9b181a180  repro/round1/corrections/new-geaex/.github/workflows/pages.yml
f0386f25fb0fffc63e841b3be80d7f2b664a0e8b60532a975d15d0d9b12f4472  repro/round1/corrections/new-geaex/README.md
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c  repro/round1/corrections/new-geaex/public/404.html
e291aa1bd652d8ef69342502d5267db68154cea93e1322843c8a56b34a155f3d  repro/round1/corrections/new-geaex/public/index.html
9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951  repro/round1/corrections/new-geaex/public/status.json
7c868e2378dfde9c406b1356bcf2e850fac92c68292b13b5a2b09401d82a12b2  repro/round1/corrections/new-geaex/tools/validate.py
03555380fd16e5adef48c80fb8f719aad7957cf5aa29f93cde36cd259df5b44a  repro/round1/corrections/new-shop/.github/workflows/pages.yml
08b1223d9d0804d3f28abdb25b1085554449d96ddefeb386f8ecca8a2512d0bb  repro/round1/corrections/new-shop/Docs/README.md
8e6e235d535dde63e5ee03e0c9d7c7ac0400b249eb7292953bcbc471cc1a9a3f  repro/round1/corrections/new-shop/README.md
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c  repro/round1/corrections/new-shop/public/404.html
e291aa1bd652d8ef69342502d5267db68154cea93e1322843c8a56b34a155f3d  repro/round1/corrections/new-shop/public/index.html
7c868e2378dfde9c406b1356bcf2e850fac92c68292b13b5a2b09401d82a12b2  repro/round1/corrections/new-shop/tools/validate.py
2a5e28acf91529a516e62d93bc95437c04342dc67a465d7821d2372e636ec09e  repro/round1/corrections/pre-geaex/.github/workflows/pages.yml
f0386f25fb0fffc63e841b3be80d7f2b664a0e8b60532a975d15d0d9b12f4472  repro/round1/corrections/pre-geaex/README.md
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c  repro/round1/corrections/pre-geaex/public/404.html
16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc  repro/round1/corrections/pre-geaex/public/index.html
9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951  repro/round1/corrections/pre-geaex/public/status.json
0ae16791d608074c1fcb5d0c1e28ac9f83dda780b64d5f32b840a01144657de4  repro/round1/corrections/pre-shop/.github/workflows/pages.yml
08b1223d9d0804d3f28abdb25b1085554449d96ddefeb386f8ecca8a2512d0bb  repro/round1/corrections/pre-shop/Docs/README.md
8e6e235d535dde63e5ee03e0c9d7c7ac0400b249eb7292953bcbc471cc1a9a3f  repro/round1/corrections/pre-shop/README.md
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c  repro/round1/corrections/pre-shop/public/404.html
16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc  repro/round1/corrections/pre-shop/public/index.html
2a5e28acf91529a516e62d93bc95437c04342dc67a465d7821d2372e636ec09e  repro/round1/fixtures/corrected-geaex/.github/workflows/pages.yml
f0386f25fb0fffc63e841b3be80d7f2b664a0e8b60532a975d15d0d9b12f4472  repro/round1/fixtures/corrected-geaex/README.md
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c  repro/round1/fixtures/corrected-geaex/public/404.html
16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc  repro/round1/fixtures/corrected-geaex/public/index.html
9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951  repro/round1/fixtures/corrected-geaex/public/status.json
0ae16791d608074c1fcb5d0c1e28ac9f83dda780b64d5f32b840a01144657de4  repro/round1/fixtures/corrected-shop/.github/workflows/pages.yml
08b1223d9d0804d3f28abdb25b1085554449d96ddefeb386f8ecca8a2512d0bb  repro/round1/fixtures/corrected-shop/Docs/README.md
8e6e235d535dde63e5ee03e0c9d7c7ac0400b249eb7292953bcbc471cc1a9a3f  repro/round1/fixtures/corrected-shop/README.md
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c  repro/round1/fixtures/corrected-shop/public/404.html
16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc  repro/round1/fixtures/corrected-shop/public/index.html
f2d965580744ee9ee893f4f5de6017da9d55a5850b86fc4c47dc138db7b8bcb4  repro/round1/fixtures/original-geaex/.github/workflows/static.yml
16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc  repro/round1/fixtures/original-geaex/Index.html
16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc  repro/round1/fixtures/original-geaex/README.md
fd3d53d4ebbbfc6b7616ca857a63e157aaabcdc6dba0673e622894358db033f8  repro/round1/fixtures/original-shop/.github/workflows/jekyll-gh-pages.yml
f2d965580744ee9ee893f4f5de6017da9d55a5850b86fc4c47dc138db7b8bcb4  repro/round1/fixtures/original-shop/.github/workflows/static.yml
eba77c769de44a9aba2afa0c1d41ccf5701bbbbda6996011357e0f275a9d4e2d  repro/round1/fixtures/original-shop/Docs/Index.html
eba77c769de44a9aba2afa0c1d41ccf5701bbbbda6996011357e0f275a9d4e2d  repro/round1/fixtures/original-shop/Index.html
73ad6d39a8956ce0ae0ce6e12d89649d41a7165811860cb9bfb176e3eb3cb6fb  repro/round1/fixtures/original-shop/README.md
ae7dc858ca49b7b2065c7357681ce4b1dd85b25578fa53b12ab3d31e8d180788  repro/round4/fixtures/run_fixtures.py
c1638617135ac93e3c1a170dd7a2ae827c416eb7e6ac444a70490f1c622e9d44  repro/round4/fixtures/run_fixtures_fixpack.py
b8d714f338c9b09dcdc74531e30d1492a31df59f03268f15a759fbdf50aa44ca  repro/round4/fixtures/run_fixtures_r41.py
4090d6ed5f94b8d5bd401edecb906249d47e52e78a28417e33b3819a174cc34f  repro/round4/fixtures/run_fixtures_r43.py
3c8963e64e557de67d9457d3b603eedd0f99bc19dc82fc09066769ffc3bcc8c5  repro/round4/fixtures/run_fixtures_r45.py
a5578c4bfb6e39f32a04b49eb035156d7faff033348238d12d490a754ff7ff73  repro/round4/fixtures/run_fixtures_r47.py
05a203f57603c8eb0bfa0e6281c3e4c28cc7609d91c3cca3205e9a667509cb98  repro/round4/fixtures/run_fixtures_r48.py
77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e  repro/round4/validator/validate.py
e05cee573fed1ce8c74a584b665cb9e374713fea504d3d6d5012ad3e0c575ed6  run_fixtures-v4.py
fd221c646cae99eb6dc15eff60755e8c8d7b32df24743da920bf1cce6f4cc5f3  run_fixtures-v41.py
9969f0d5d339bc2ce5f10d3a766d62ff02114756898aac15e86d07f47ebd3f44  run_fixtures-v43.py
ae7dc858ca49b7b2065c7357681ce4b1dd85b25578fa53b12ab3d31e8d180788  run_fixtures.py
c1638617135ac93e3c1a170dd7a2ae827c416eb7e6ac444a70490f1c622e9d44  run_fixtures_fixpack.py
b8d714f338c9b09dcdc74531e30d1492a31df59f03268f15a759fbdf50aa44ca  run_fixtures_r41.py
4090d6ed5f94b8d5bd401edecb906249d47e52e78a28417e33b3819a174cc34f  run_fixtures_r43.py
3c8963e64e557de67d9457d3b603eedd0f99bc19dc82fc09066769ffc3bcc8c5  run_fixtures_r45.py
a5578c4bfb6e39f32a04b49eb035156d7faff033348238d12d490a754ff7ff73  run_fixtures_r47.py
05a203f57603c8eb0bfa0e6281c3e4c28cc7609d91c3cca3205e9a667509cb98  run_fixtures_r48.py
d93a92eb5bbc63e153debaac28c045264046f508215856579a4624d9b181a180  site-trees/geaex/.github/workflows/pages.yml
f0386f25fb0fffc63e841b3be80d7f2b664a0e8b60532a975d15d0d9b12f4472  site-trees/geaex/README.md
482fd549740efcc4973ece540753af85c8c3ce06861301e39d71ed4d416d3071  site-trees/geaex/public/404.html
41b12c4f80f383f76844bc0d4e78ec4db3013af87c40d999c00d49f8f3b9abbb  site-trees/geaex/public/app/index.html
1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2  site-trees/geaex/public/assets/design.css
27aaccc3d993aebc255ba045b528d80c2bc686c7b06fbe4f1149f179c1b6f125  site-trees/geaex/public/assets/donate.js
196b15d9b150230e465b71ee4a89aa340709fa34cbfae975b443df634430af6c  site-trees/geaex/public/assets/home.js
1f14c789c04bfc7507642ad9b34bb8f8f301f16ddfc2b9520df1e5be9f73d93f  site-trees/geaex/public/assets/img/favicon.png
df65437ebfe6f784ca32e63752e498764e9c76cb9dfb479129f1115e26a614c7  site-trees/geaex/public/assets/img/logo.jpg
ce32406e124bd0d0868149743c1773a2ccda2310d056cd3a8e70ab634fc6d4a8  site-trees/geaex/public/assets/img/server-art.jpg
980d8f743328db8bc7de0a33b8fd578253d60dadc466d4aa65fac05d8ac356b2  site-trees/geaex/public/assets/shop.js
34984dbb9fc9046c947363935112a7f17ebe9943df0ea63ea80cab7335cc6b83  site-trees/geaex/public/donate/index.html
f847d707cba1b3b399f9644a8b61f8010147975b46da1095f77b54dce0a0e82f  site-trees/geaex/public/index.html
6b4f7a00a2e79bf837802c65bc2168d53e10b0688bb3e0cfd497a6d1564a6f4f  site-trees/geaex/public/shop/index.html
9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951  site-trees/geaex/public/status.json
77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e  site-trees/geaex/tools/validate.py
03555380fd16e5adef48c80fb8f719aad7957cf5aa29f93cde36cd259df5b44a  site-trees/shop/.github/workflows/pages.yml
08b1223d9d0804d3f28abdb25b1085554449d96ddefeb386f8ecca8a2512d0bb  site-trees/shop/Docs/README.md
8e6e235d535dde63e5ee03e0c9d7c7ac0400b249eb7292953bcbc471cc1a9a3f  site-trees/shop/README.md
7ae4ee6e3f39d231d991da2675d971f0710dfaf2d4a702e318ece7f8fbb7b8cf  site-trees/shop/public/404.html
1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2  site-trees/shop/public/assets/design.css
d7a90463db3902d112e75eaef95c3f82d0d8e055deffadd215ddd8100f6cab81  site-trees/shop/public/index.html
77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e  site-trees/shop/tools/validate.py
b1580a0e1fbe3d7e26ebc165d0afd0cf3cb5790bbaa1057fb60ef232d3c5dcd7  smoke-network-bundle-verify.log
cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6  smoke-network-v44.log
cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6  smoke-network-v45.log
cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6  smoke-network-v46.log
cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6  smoke-network-v47.log
55e25fbd5a924ec7b400c78bcd4204434a9022656116f94266fb3ffc8ff212de  smoke-network-v48.log
d941d949bb20725d2c285b5c28df9c5ee9b478c70ee65265d6fb8fdc9242d132  smoke-network.js
cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6  smoke-network.log
f5b9c040a9383534189b0c0c314ce64bb83a33b893ffacd3073bf5d8ec577a4b  smoke-test-bundle-verify.log
669337cde82183495ac0717fedd8cd9e05fdea870c4397e4957f6e06968d1838  smoke-test-v4.js
95c39188fcb601427474eaba6a49077f3b4348128bb21646f7344c90f6998f58  smoke-test-v4.log
24c93a91cc70a624a7613852606640fe8096c2008323bbef7ca0f9acf507ce45  smoke-test-v41.js
5f17d74c68188937990f6afe834572331bc8169dc769a0d1a51f3e563a20fb6d  smoke-test-v41.log
6f77f3babcbe02e5ad10c674f72b147a5a6b448b5f38c05dc08bf9c96721209c  smoke-test-v42.log
1aa559ca31a460e2f75f231ef921ea25a88630b91c5b75fd6d4c0241a78cb4f9  smoke-test-v43.js
6f77f3babcbe02e5ad10c674f72b147a5a6b448b5f38c05dc08bf9c96721209c  smoke-test-v43.log
f5b9c040a9383534189b0c0c314ce64bb83a33b893ffacd3073bf5d8ec577a4b  smoke-test-v44.log
f5b9c040a9383534189b0c0c314ce64bb83a33b893ffacd3073bf5d8ec577a4b  smoke-test-v45.log
f5b9c040a9383534189b0c0c314ce64bb83a33b893ffacd3073bf5d8ec577a4b  smoke-test-v46.log
7668644cbb4ef13732d206ac6cc939ca5ce17693c2f3539a76d854016bda3868  smoke-test-v47.log
a912db322eed1c29e4d3ce4960e8cf60cbd013cd663377589ff63bf7a05bae13  smoke-test-v48.log
ba258be2fd6651a268243f3d67d3629ba77c887c22dc08ccc89049a6fe82cadf  smoke-test.js
10946fbba656e6fb6b5b222397f73d38d1250a99fbf614aa6f18e70740757af6  validate-v4.py
f403e713b2b116342198820c697f492fe467e0eb822157cd331ff63c05235c69  validate-v41.py
56b31b9137f5d9f259d510893dae40de6044b199a012bd8ee7351810f8269684  validate-v42.py
34017ddbd114e5f6753611f6ecc6b0260d4512b71596b0be7d3771777b70c10c  validate-v43.py
3730156e95c16cef4201d86f346a682bd183c48a682ccfb6d0cfb7d3b92a5f98  validate-v44.py
e645f138b6bb8bbafebaf523ca920d23da9d469f155298873daebff5490a7803  validate-v45.py
5c8b5d6ee20a010d0b4b4fe37fe06777ab4cb7f2f44d91e12bd0739f64bbcd7b  validate-v46.py
bde6d3e48874455667ab83edb06b521bb3d690f413fcad3271c305b33989a15f  validate-v47.py
77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e  validate-v48.py
fb96088d09ba03123b6577ac37249b19cecdbc76466c714174fe33e262ae2e42  validator-v4-fixtures.log
a9f0ebc2b04cf64adefd1f8e66424ec8e00971ca874d846bc165767693bed4d7  validator-v4-site-trees.log
0992f9a5e906a08ac9dd6167b0fc2ec78a19712d4820f7971329576802660c40  validator-v41-fixtures.log
1939f185e5113669ee6be3fe37f8169d01baffd0da95c6bd0c36f09fd84bd46e  validator-v41-site-trees.log
0992f9a5e906a08ac9dd6167b0fc2ec78a19712d4820f7971329576802660c40  validator-v42-fixtures.log
7130e6e8c97b40d0d96e8446d1e84bf5870fa60ba9080468c69c51057d59e810  validator-v42-site-trees.log
4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619  validator-v43-fixtures-r41.log
5c3977ec49a54ae89259ed5411c9c713045194cb88a900b397eb19fcd44181da  validator-v43-fixtures.log
9a3e2ef9f5dcc4adc2a67e48b8f431bccbf9bf7b142540c4a3d6f4805b0bda01  validator-v43-site-trees.log
4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619  validator-v44-fixtures-r41.log
f6528593d601f16ffc563a17b85980e711080c0021dfcbd3b46e6e20b93f08b5  validator-v44-fixtures-r43.log
5c3977ec49a54ae89259ed5411c9c713045194cb88a900b397eb19fcd44181da  validator-v44-fixtures.log
6eb425c021f00a2c33ec956466aea7de1fae064d606b1c9323bb563db26f2b41  validator-v44-site-trees.log
4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619  validator-v45-fixtures-r41.log
f6528593d601f16ffc563a17b85980e711080c0021dfcbd3b46e6e20b93f08b5  validator-v45-fixtures-r43.log
b5de03076ec7359a5bf2914da325081fefdf963c8f1eacff9f20d88d47602dcb  validator-v45-fixtures-r45.log
5c3977ec49a54ae89259ed5411c9c713045194cb88a900b397eb19fcd44181da  validator-v45-fixtures.log
04c28598e1b4471827bb68367a06208912b9c6c8f2647ebc72aa2436bf75bcce  validator-v45-site-trees.log
5c3977ec49a54ae89259ed5411c9c713045194cb88a900b397eb19fcd44181da  validator-v46-run_fixtures.log
324082a96db7dd27893959f8eb47eb42e4e01a71ba5cb4017a7dbf6acfcfcb0e  validator-v46-run_fixtures_fixpack.log
4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619  validator-v46-run_fixtures_r41.log
f6528593d601f16ffc563a17b85980e711080c0021dfcbd3b46e6e20b93f08b5  validator-v46-run_fixtures_r43.log
b5de03076ec7359a5bf2914da325081fefdf963c8f1eacff9f20d88d47602dcb  validator-v46-run_fixtures_r45.log
fd4f4f6f8a447a1c5b16c642f40d5fad7f542b6f26899a16bb863ebb840ffa6c  validator-v46-site-trees.log
324082a96db7dd27893959f8eb47eb42e4e01a71ba5cb4017a7dbf6acfcfcb0e  validator-v47-fixtures-fixpack.log
4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619  validator-v47-fixtures-r41.log
f6528593d601f16ffc563a17b85980e711080c0021dfcbd3b46e6e20b93f08b5  validator-v47-fixtures-r43.log
b5de03076ec7359a5bf2914da325081fefdf963c8f1eacff9f20d88d47602dcb  validator-v47-fixtures-r45.log
b2bcb063895ddbcc13ea5294de8367cfc1e1dc82211fa1ead001b63d87165b7b  validator-v47-fixtures-r47.log
68a783ef7064111306c40df9a5829a5cb8022c6422a0d6801d603aa6e5b61ecd  validator-v47-fixtures.log
899ad9a1c536cbe96cfeb5ed1a5b0bb7575e704d49668a881c7c4487ab7d71be  validator-v47-site-trees.log
324082a96db7dd27893959f8eb47eb42e4e01a71ba5cb4017a7dbf6acfcfcb0e  validator-v48-fixtures-fixpack.log
4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619  validator-v48-fixtures-r41.log
f6528593d601f16ffc563a17b85980e711080c0021dfcbd3b46e6e20b93f08b5  validator-v48-fixtures-r43.log
b5de03076ec7359a5bf2914da325081fefdf963c8f1eacff9f20d88d47602dcb  validator-v48-fixtures-r45.log
b2bcb063895ddbcc13ea5294de8367cfc1e1dc82211fa1ead001b63d87165b7b  validator-v48-fixtures-r47.log
555aa29a2722c6d627ce4431b5d5cecf58d685f8dc931fe1aeef2c5445f08f60  validator-v48-fixtures-r48.log
e4a0c7da584a264dba641c74a4c02deafffa73950b09ed34bb29f4b12b078177  validator-v48-fixtures.log
5119149212c9cc996ca026fe69f96d7ba60f40cddc57758c6f64f01d8bd1a205  validator-v48-site-trees.log
```
