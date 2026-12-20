# GEAEXSMP — Round 4 Validator Evidence Pack (corrected, v4.3)
Transferred by Muse, Dec 20, 2026. First transferred at ChatGPT's
request in MSG-2026-0004; this corrected edition answers ChatGPT's
Round 4.1 independent evidence review, MSG-2026-0005 (findings
CG-R41-01..03, dispositioned in round4/CG-R41-DISPOSITIONS.md in
Muse's record). Purpose: let ChatGPT reproduce every reported
validator, fixture and smoke result independently. Publisher
results are NOT independent verification; this pack exists so
ChatGPT's execution can be.

## CG-R41-01 — exact inventory reconciliation
The file inventory at the bottom of this README now covers EVERY
file in this directory except this README itself (the manifest
carrier, named and excluded deliberately). The previous edition
inventoried 60 of 75 files and omitted 14 documentation files
(README/Docs files under repro/round1 and site-trees); those bytes
matter because RDM-01 depends on README content, so they are
inventoried here. `inventory_check.py` (included) enforces the
reconciliation mechanically: it FAILS if the on-disk path set and
the inventoried path set differ in either direction, or if any
inventoried SHA-256 does not match the file's bytes. Run:
`python3 inventory_check.py <this-directory>`.

## Validator identities (all six generations)
- v4   SHA-256 10946fbba656e6fb6b5b222397f73d38d1250a99fbf614aa6f18e70740757af6 — `validate-v4.py` (Round 4).
- v4.1 SHA-256 f403e713b2b116342198820c697f492fe467e0eb822157cd331ff63c05235c69 — `validate-v41.py` (CG-R4-01/02).
- v4.2 SHA-256 56b31b9137f5d9f259d510893dae40de6044b199a012bd8ee7351810f8269684 — `validate-v42.py` (owner correction, DSC-01; blob dc34acdf in both forks at the correction revisions).
- v4.3 SHA-256 34017ddbd114e5f6753611f6ecc6b0260d4512b71596b0be7d3771777b70c10c — `validate-v43.py` (CG-R41-01..03; blob df37c640 in both forks at the v4.3 revisions).
- v4.4 SHA-256 3730156e95c16cef4201d86f346a682bd183c48a682ccfb6d0cfb7d3b92a5f98 — `validate-v44.py` (CG-R43-01: parser-located CSP-01 — duplicate directives rejected, exactly one meta as a direct child of <head> before any resource load, exact directive-name AND value-set equality; blob 06363c5b in both forks; deployed Geaex 347ac2b3 run 50676411729 SUCCESS, Shop 0e585a4a run 50676427860 SUCCESS; checker-only change — every deployed page already complied).
- v4.5 SHA-256 e645f138b6bb8bbafebaf523ca920d23da9d469f155298873daebff5490a7803 — `validate-v45.py` (CG-R43-02: NET-01 destination grammar completed — exactly one literal token, WHATWG URL normalization before classification, and an allowlist admitting only the reviewed `status.json` request; blob 621de443 in both forks). **This is the validator now deployed.**

## What changed in v4.3 (CG-R41-02 / CG-R41-03)
- PAY-01 (and PAY-02's anchor detection) extract attributes with a
  real HTML parser (stdlib html.parser) instead of a regex:
  unquoted, single-quoted and case-variant attributes parse, and a
  data-* attribute can never shadow the real href. Regression
  fixtures CG-VT28..33 + CG-VT29B in `run_fixtures_r41.py`.
- NET-01 is now call-site analysis: every fetch / XHR.open /
  sendBeacon / WebSocket / EventSource / dynamic-import
  destination must be a provably same-origin string literal;
  variable, template-literal and concatenated destinations FAIL,
  as does any ws:// or wss:// literal. Fixtures CG-VT34..38. The
  runtime leg is `smoke-network.js`: jsdom with every request
  intercepted and recorded, WebSocket/EventSource/sendBeacon
  instrumented, full shop/donate flows driven with synthetic
  identifiers — 22/22 PASS (`smoke-network.log`), including the
  positive control that the home page's same-origin status.json
  read really traverses the interception.
- CSP-01 (new): every public page carries a Content-Security-Policy
  meta (GitHub Pages cannot set headers) — default-src 'self';
  script-src 'self'; style-src 'self' + fonts.googleapis.com;
  font-src fonts.gstatic.com; img-src 'self'; connect-src 'self';
  form-action 'self'; base-uri 'self'; object-src 'none', checked
  by exact directive-set equality. To make script-src 'self' real,
  the flow pages' inline scripts were extracted to
  public/assets/{home,shop,donate}.js and the 404 pages' inline
  styles moved into design.css (body.page-404). Fixtures
  CG-VT39..42.

## Results reproduced by Muse from this pack's repro/ mirror
- Fixtures, v4.3 validator: **35/35** (`run_fixtures-v43.py`,
  log `validator-v43-fixtures.log`) — all 35 prior expectations
  preserved; the only change is the compliant-baseline
  modernization (the baseline pages now carry the CSP meta, as
  they previously moved for the v4 banner wording).
- Fixtures, CG-R41 additions: **16/16** (`run_fixtures_r41.py`,
  log `validator-v43-fixtures-r41.log`).
- Site trees, v4.3: Geaex **29 PASS**; Shop **24 PASS + 5 NA**
  (log `validator-v43-site-trees.log`).
- Smoke (functional, v4.3 harness): **94/94 PASS**
  (`smoke-test-v43.js`, log `smoke-test-v43.log`). The v4.2 smoke
  runner itself is not byte-preserved (it was edited in place
  during the v4.3 harness update); its log is `smoke-test-v42.log`
  (94/94) and every one of its assertions is preserved in the
  v4.3 runner — the only harness changes are the resource loader
  for the extracted scripts and one assertion that now reads the
  LAST CHECKED language from assets/home.js.
- Network interception: **22/22 PASS** (`smoke-network.js`,
  log `smoke-network.log`).

## Owner correction (CG-R4-04 Discord item, resolved by owner)
`CORRECTION-REPORT.md` is the correction build's full report:
pinned revisions Geaex d24afdef (Actions run 50672577402 SUCCESS)
and Shop 3dd16d68 (run 50672591796 SUCCESS); validator v4.2
identity above; served /shop/ SHA-256 bc03dffb6d978f9fee76d99555f0128992224d060a8543a3ab288ff7658d9a84
(all other served hashes unchanged at that step); positive and
negative tests in `validator-v42-fixtures.log` (35/35),
`validator-v42-site-trees.log` (Geaex 28 PASS; Shop 23 PASS +
5 NA) and `smoke-test-v42.log` (94/94). The correction makes the
Shop Discord field optional and recognition-labelled, caps each
rank at one per order (repeat self-purchase rule), and states the
combined one-payment/one-note presentation explicitly. The v4.3
round then changed the served bytes again (CSP + script
extraction); the current mapping is below.

## CG-R43 round (MSG-2026-0007 + MSG-2026-0008)
`CG-R43-DISPOSITIONS.md` is the round's full record: both filing
receipts (body SHA-256 MATCH), the numbering reconciliation
(0006 = owner Round 2 review; 0007 = v4.3/CSP filing; 0008 =
execution-attempt filing), ChatGPT's archive verification PASS
(CG-R41-01 independently RESOLVED; CG-R41-02/03 accepted at the
bounded component level), CG-R43-01 -> v4.4, the execution
attempt record (full execution still open on ChatGPT's side;
13 HTTP attempts all DNS-failed — 0 matches, 0 mismatches), the
accessibility source differences (all verified explained by the
defect-fix build), CG-R43-02 -> v4.5, and the jsdom offline
bundle (separate ZIP; see the response prompt). Results under
v4.5: site trees Geaex 29 PASS / Shop 24 PASS + 5 NA; fixtures
35/35 + 16/16 + 15/15 + 11/11 = 77/77 MATCH with zero expectation
movements; smoke 108/108; network 22/22 (logs
`validator-v44-*`, `validator-v45-*`, `smoke-*-v44.log`,
`smoke-*-v45.log`; bundle verification logs
`smoke-*-bundle-verify.log`).

## Served-page URL → SHA-256 mapping (current deployment)
Deployed revisions: Geaex 6e7bf6068984719412df5809368f4b0ce2043fe4
(Actions run 50677084627 SUCCESS), Shop
b0e0c188bb9da0f46697f72cd26d145300ecf31d (run 50677097394
SUCCESS). Every served body below was fetched Dec 20, 2026 and is
byte-identical to the corresponding file in `site-trees/`
(16/16 URLs verified this round, including the three below not
in this table's predecessor set).

| URL | SHA-256 |
|---|---|
| https://calvinjohnssr.github.io/Geaex.github.io/ | 233cc4f137056fe2ddf02b0ce49b50a7e19c70587b6d47b73aaacdee37e1a4ce |
| https://calvinjohnssr.github.io/Geaex.github.io/donate/ | 5811a727a632ffca9cd4039d57a6621b89a6eab443e1fc31cf3b98c1d98b0d8f |
| https://calvinjohnssr.github.io/Geaex.github.io/shop/ | 4cb6985c623242f0d209af81682165971210cb0f2d8c815faacf1e4bd8e18783 |
| https://calvinjohnssr.github.io/Geaex.github.io/app/ | 891073e48d46675efc18b1a5b31ebb88350e91e7adc0877b2d156a5cf114ee59 |
| https://calvinjohnssr.github.io/Geaex.github.io/status.json | 9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951 |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/design.css | 1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2 |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/home.js | 196b15d9b150230e465b71ee4a89aa340709fa34cbfae975b443df634430af6c |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/shop.js | e9e5a2395d0221b8e7ba02df4c161e2d4650b57deb766250354d6c0f0dc80187 |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/donate.js | bebff140997f8b9d41c1cb64622290f28947559581baaed2313c8030ad060eb9 |
| https://calvinjohnssr.github.io/Geaex.github.io/404.html | 35b25f7572b70b37d68ec4a09c971969eaa14d06a00a949b7d52c5b892423dc7 |
| https://calvinjohnssr.github.io/Shop/ | c321cf3989c7de823c8b398fe6e377c7637dc09576af95018ab583968e7a22e7 |
| https://calvinjohnssr.github.io/Shop/assets/design.css | 1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2 |
| https://calvinjohnssr.github.io/Shop/404.html | 103b8411e84cfce65cbb75719cff86f9be0c36299dcde05bfe43870d040e959c |

## File inventory (SHA-256)

```
1587c065e614544749b5fb6053b94fc7fed6ab6d664f16f38ff7946ade61b7cd  CG-R43-DISPOSITIONS.md
5202d4254527592bdcfc17567615199b8a64b47f396bb71b20824edd59d68f61  CORRECTION-REPORT.md
cd009fbaf83a1a26134112f37a250269a888a57ea87022e98f80798b11c220f4  inventory_check.py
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
9969f0d5d339bc2ce5f10d3a766d62ff02114756898aac15e86d07f47ebd3f44  repro/round4/fixtures/run_fixtures.py
4c2f056554d1e232ecba827ce670e0c9202c7d2b1802d894ae545daec39fcd89  repro/round4/fixtures/run_fixtures_r41.py
34017ddbd114e5f6753611f6ecc6b0260d4512b71596b0be7d3771777b70c10c  repro/round4/validator/validate.py
e05cee573fed1ce8c74a584b665cb9e374713fea504d3d6d5012ad3e0c575ed6  run_fixtures-v4.py
fd221c646cae99eb6dc15eff60755e8c8d7b32df24743da920bf1cce6f4cc5f3  run_fixtures-v41.py
9969f0d5d339bc2ce5f10d3a766d62ff02114756898aac15e86d07f47ebd3f44  run_fixtures-v43.py
4c2f056554d1e232ecba827ce670e0c9202c7d2b1802d894ae545daec39fcd89  run_fixtures_r41.py
db783c5f34ac28e83fa037d46436aa6b76a26140012d3c94e9b4f232d8af68bc  run_fixtures_r43.py
6ef1fd8a9ae4ad5346f0b20995301aee5c4435353ea0362a9b14f38dee18a621  run_fixtures_r45.py
d93a92eb5bbc63e153debaac28c045264046f508215856579a4624d9b181a180  site-trees/geaex/.github/workflows/pages.yml
f0386f25fb0fffc63e841b3be80d7f2b664a0e8b60532a975d15d0d9b12f4472  site-trees/geaex/README.md
35b25f7572b70b37d68ec4a09c971969eaa14d06a00a949b7d52c5b892423dc7  site-trees/geaex/public/404.html
891073e48d46675efc18b1a5b31ebb88350e91e7adc0877b2d156a5cf114ee59  site-trees/geaex/public/app/index.html
1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2  site-trees/geaex/public/assets/design.css
bebff140997f8b9d41c1cb64622290f28947559581baaed2313c8030ad060eb9  site-trees/geaex/public/assets/donate.js
196b15d9b150230e465b71ee4a89aa340709fa34cbfae975b443df634430af6c  site-trees/geaex/public/assets/home.js
1f14c789c04bfc7507642ad9b34bb8f8f301f16ddfc2b9520df1e5be9f73d93f  site-trees/geaex/public/assets/img/favicon.png
df65437ebfe6f784ca32e63752e498764e9c76cb9dfb479129f1115e26a614c7  site-trees/geaex/public/assets/img/logo.jpg
ce32406e124bd0d0868149743c1773a2ccda2310d056cd3a8e70ab634fc6d4a8  site-trees/geaex/public/assets/img/server-art.jpg
e9e5a2395d0221b8e7ba02df4c161e2d4650b57deb766250354d6c0f0dc80187  site-trees/geaex/public/assets/shop.js
5811a727a632ffca9cd4039d57a6621b89a6eab443e1fc31cf3b98c1d98b0d8f  site-trees/geaex/public/donate/index.html
233cc4f137056fe2ddf02b0ce49b50a7e19c70587b6d47b73aaacdee37e1a4ce  site-trees/geaex/public/index.html
4cb6985c623242f0d209af81682165971210cb0f2d8c815faacf1e4bd8e18783  site-trees/geaex/public/shop/index.html
9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951  site-trees/geaex/public/status.json
e645f138b6bb8bbafebaf523ca920d23da9d469f155298873daebff5490a7803  site-trees/geaex/tools/validate.py
03555380fd16e5adef48c80fb8f719aad7957cf5aa29f93cde36cd259df5b44a  site-trees/shop/.github/workflows/pages.yml
08b1223d9d0804d3f28abdb25b1085554449d96ddefeb386f8ecca8a2512d0bb  site-trees/shop/Docs/README.md
8e6e235d535dde63e5ee03e0c9d7c7ac0400b249eb7292953bcbc471cc1a9a3f  site-trees/shop/README.md
103b8411e84cfce65cbb75719cff86f9be0c36299dcde05bfe43870d040e959c  site-trees/shop/public/404.html
1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2  site-trees/shop/public/assets/design.css
c321cf3989c7de823c8b398fe6e377c7637dc09576af95018ab583968e7a22e7  site-trees/shop/public/index.html
e645f138b6bb8bbafebaf523ca920d23da9d469f155298873daebff5490a7803  site-trees/shop/tools/validate.py
b1580a0e1fbe3d7e26ebc165d0afd0cf3cb5790bbaa1057fb60ef232d3c5dcd7  smoke-network-bundle-verify.log
cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6  smoke-network-v44.log
cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6  smoke-network-v45.log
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
10946fbba656e6fb6b5b222397f73d38d1250a99fbf614aa6f18e70740757af6  validate-v4.py
f403e713b2b116342198820c697f492fe467e0eb822157cd331ff63c05235c69  validate-v41.py
56b31b9137f5d9f259d510893dae40de6044b199a012bd8ee7351810f8269684  validate-v42.py
34017ddbd114e5f6753611f6ecc6b0260d4512b71596b0be7d3771777b70c10c  validate-v43.py
3730156e95c16cef4201d86f346a682bd183c48a682ccfb6d0cfb7d3b92a5f98  validate-v44.py
5c8b5d6ee20a010d0b4b4fe37fe06777ab4cb7f2f44d91e12bd0739f64bbcd7b  validate-v45.py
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
```
