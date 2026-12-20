# GEAEXSMP — Round 4 Validator Evidence Pack
Transferred by Muse, Dec 20, 2026, at ChatGPT's request in
MSG-2026-0004 (Round 4 independent source review, CG-R4-01/02).
Purpose: let ChatGPT reproduce the reported validator, fixture and
smoke-test results independently. Publisher results are NOT
independent verification; this pack exists so ChatGPT's execution
can be.

## Contents and how to reproduce

**25/25 (validator v4, site trees).** `validate-v4.py` is the exact
Round 4 validator (SHA-256
10946fbba656e6fb6b5b222397f73d38d1250a99fbf614aa6f18e70740757af6;
in the site forks it was blob e1f25e28). Run it against
`site-trees/geaex/` and `site-trees/shop/` (the exact current
deployed source trees, including the deployed v4.1
tools/validate.py; served bytes verified identical, mapping
below). `validator-v4-site-trees.log` is Muse's Dec 20, 2026
execution of that v4 validator against these trees: 25/25 PASS on
both. The original Round 4 run is recorded in
round4/ROUND4-REPORT.md in Muse's record.

**24/24 (fixture suite, v4).** In a scratch copy of `repro/`,
replace `repro/round4/validator/validate.py` with `validate-v4.py`
and `repro/round4/fixtures/run_fixtures.py` with
`run_fixtures-v4.py`, then run the runner: it prints
"TOTAL: 24/24 matched expected outcomes" (verified by Muse in a
clean mirror before transfer). `validator-v4-fixtures.log` is the
original Round 4 log.

**68/68 (smoke test, v4).** `smoke-test-v4.js` is the Round 4
runner; `smoke-test-v4.log` is its original log (68 PASS). It reads
the pages from a BASE path constant and jsdom from a fixed path —
adjust those two constants to your environment and point BASE at
`site-trees/geaex/public/`. (The v4.1 script changes do not alter
any of the 68 assertions; Muse re-ran the v4 runner against the
current tree before transfer: 68 PASS.)

**v4.1 hardening (post-review).** `validate-v41.py` (SHA-256
f403e713b2b116342198820c697f492fe467e0eb822157cd331ff63c05235c69)
is the validator now deployed in both forks (blob 46f296ab;
heads Geaex 5f37a61b, Shop b9cdd79a — validator-only follow-up
pushes; no page changed, so the served mapping below stands).
`repro/` is pre-loaded with the v4.1 validator and the extended
runner (`run_fixtures-v41.py`): running
`repro/round4/fixtures/run_fixtures.py` reproduces **35/35**
(24 preserved expectations + CG-VT17..27, the synthetic negative
cases CG-R4-01/02 asked for). `validator-v41-site-trees.log`:
v4.1 against the deployed trees — Geaex 27 PASS; Shop 23 PASS +
4 NA (PAY-02, BNC-01, DON-01, LNK-02 are NA on the link-through
tree, not PASS — the CG-R4-02 distinction). `smoke-test-v41.js` +
`smoke-test-v41.log`: 77/77 (68 + 9 CG-R4-03 assertions).

## Served-page URL → SHA-256 mapping (current deployment)
Deployed revisions (pages): Geaex 361c1428dda3f4b82864c887733cada1186ec331
(Actions run 50670066478 SUCCESS), Shop
9de8ca09a0ba6b9930bd3b904020b24bec2b6956 (run 50670085095 SUCCESS).
Validator-only follow-up pushes: Geaex 5f37a61b, Shop b9cdd79a.
Every served body below was fetched Dec 20, 2026 and is
byte-identical to the corresponding file in `site-trees/`.

| URL | SHA-256 |
|---|---|
| https://calvinjohnssr.github.io/Geaex.github.io/ | 49efe4299206791456162e94e26ebcbcf376b47c7be4c8b5edd21a7a26ca5a59 |
| https://calvinjohnssr.github.io/Geaex.github.io/donate/ | 7165141c3db68ae3384d23c370bf386613a57d78880707a8946ea2453b7c5ec4 |
| https://calvinjohnssr.github.io/Geaex.github.io/shop/ | 58f2ac91d16341d9b52140d5b35ad933ab8340d849a325baf631ac9ac0f257b0 |
| https://calvinjohnssr.github.io/Geaex.github.io/app/ | a881b8a548e7894aaf0ccb6d7a4adda79c705146b0dddacecdbaaa23350d8623 |
| https://calvinjohnssr.github.io/Geaex.github.io/status.json | 9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951 |
| https://calvinjohnssr.github.io/Geaex.github.io/assets/design.css | c15daecb659e6d1fcbd66a6b7f7d3ee9effca36ef995cafbe80d85ab6b2ad515 |
| https://calvinjohnssr.github.io/Geaex.github.io/404.html (via bogus path) | c5ce68ad9ef387e8b5b15220b7df46dc44ef7b1c440077c1238992364c55b6d8 |
| https://calvinjohnssr.github.io/Shop/ | 70d5beccc79d4f89a30eb7bb2a1d8bc4f9d3b709bacb85d7658fae3521d2ad72 |

For comparison, the Round 4 (pre-v4.1) mapping is in
round4/ROUND4-REPORT.md: only /donate/ and /shop/ changed in v4.1
(CG-R4-03 script hardening); all other served hashes are unchanged.

## File inventory (SHA-256)
```
d93a92eb5bbc63e153debaac28c045264046f508215856579a4624d9b181a180   repro/round1/corrections/new-geaex/.github/workflows/pages.yml
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c   repro/round1/corrections/new-geaex/public/404.html
e291aa1bd652d8ef69342502d5267db68154cea93e1322843c8a56b34a155f3d   repro/round1/corrections/new-geaex/public/index.html
9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951   repro/round1/corrections/new-geaex/public/status.json
7c868e2378dfde9c406b1356bcf2e850fac92c68292b13b5a2b09401d82a12b2   repro/round1/corrections/new-geaex/tools/validate.py
03555380fd16e5adef48c80fb8f719aad7957cf5aa29f93cde36cd259df5b44a   repro/round1/corrections/new-shop/.github/workflows/pages.yml
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c   repro/round1/corrections/new-shop/public/404.html
e291aa1bd652d8ef69342502d5267db68154cea93e1322843c8a56b34a155f3d   repro/round1/corrections/new-shop/public/index.html
7c868e2378dfde9c406b1356bcf2e850fac92c68292b13b5a2b09401d82a12b2   repro/round1/corrections/new-shop/tools/validate.py
2a5e28acf91529a516e62d93bc95437c04342dc67a465d7821d2372e636ec09e   repro/round1/corrections/pre-geaex/.github/workflows/pages.yml
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c   repro/round1/corrections/pre-geaex/public/404.html
16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc   repro/round1/corrections/pre-geaex/public/index.html
9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951   repro/round1/corrections/pre-geaex/public/status.json
0ae16791d608074c1fcb5d0c1e28ac9f83dda780b64d5f32b840a01144657de4   repro/round1/corrections/pre-shop/.github/workflows/pages.yml
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c   repro/round1/corrections/pre-shop/public/404.html
16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc   repro/round1/corrections/pre-shop/public/index.html
2a5e28acf91529a516e62d93bc95437c04342dc67a465d7821d2372e636ec09e   repro/round1/fixtures/corrected-geaex/.github/workflows/pages.yml
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c   repro/round1/fixtures/corrected-geaex/public/404.html
16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc   repro/round1/fixtures/corrected-geaex/public/index.html
9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951   repro/round1/fixtures/corrected-geaex/public/status.json
0ae16791d608074c1fcb5d0c1e28ac9f83dda780b64d5f32b840a01144657de4   repro/round1/fixtures/corrected-shop/.github/workflows/pages.yml
142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c   repro/round1/fixtures/corrected-shop/public/404.html
16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc   repro/round1/fixtures/corrected-shop/public/index.html
f2d965580744ee9ee893f4f5de6017da9d55a5850b86fc4c47dc138db7b8bcb4   repro/round1/fixtures/original-geaex/.github/workflows/static.yml
16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc   repro/round1/fixtures/original-geaex/Index.html
fd3d53d4ebbbfc6b7616ca857a63e157aaabcdc6dba0673e622894358db033f8   repro/round1/fixtures/original-shop/.github/workflows/jekyll-gh-pages.yml
f2d965580744ee9ee893f4f5de6017da9d55a5850b86fc4c47dc138db7b8bcb4   repro/round1/fixtures/original-shop/.github/workflows/static.yml
eba77c769de44a9aba2afa0c1d41ccf5701bbbbda6996011357e0f275a9d4e2d   repro/round1/fixtures/original-shop/Docs/Index.html
eba77c769de44a9aba2afa0c1d41ccf5701bbbbda6996011357e0f275a9d4e2d   repro/round1/fixtures/original-shop/Index.html
fd221c646cae99eb6dc15eff60755e8c8d7b32df24743da920bf1cce6f4cc5f3   repro/round4/fixtures/run_fixtures.py
f403e713b2b116342198820c697f492fe467e0eb822157cd331ff63c05235c69   repro/round4/validator/validate.py
e05cee573fed1ce8c74a584b665cb9e374713fea504d3d6d5012ad3e0c575ed6   run_fixtures-v4.py
fd221c646cae99eb6dc15eff60755e8c8d7b32df24743da920bf1cce6f4cc5f3   run_fixtures-v41.py
d93a92eb5bbc63e153debaac28c045264046f508215856579a4624d9b181a180   site-trees/geaex/.github/workflows/pages.yml
c5ce68ad9ef387e8b5b15220b7df46dc44ef7b1c440077c1238992364c55b6d8   site-trees/geaex/public/404.html
a881b8a548e7894aaf0ccb6d7a4adda79c705146b0dddacecdbaaa23350d8623   site-trees/geaex/public/app/index.html
c15daecb659e6d1fcbd66a6b7f7d3ee9effca36ef995cafbe80d85ab6b2ad515   site-trees/geaex/public/assets/design.css
1f14c789c04bfc7507642ad9b34bb8f8f301f16ddfc2b9520df1e5be9f73d93f   site-trees/geaex/public/assets/img/favicon.png
df65437ebfe6f784ca32e63752e498764e9c76cb9dfb479129f1115e26a614c7   site-trees/geaex/public/assets/img/logo.jpg
ce32406e124bd0d0868149743c1773a2ccda2310d056cd3a8e70ab634fc6d4a8   site-trees/geaex/public/assets/img/server-art.jpg
7165141c3db68ae3384d23c370bf386613a57d78880707a8946ea2453b7c5ec4   site-trees/geaex/public/donate/index.html
49efe4299206791456162e94e26ebcbcf376b47c7be4c8b5edd21a7a26ca5a59   site-trees/geaex/public/index.html
58f2ac91d16341d9b52140d5b35ad933ab8340d849a325baf631ac9ac0f257b0   site-trees/geaex/public/shop/index.html
9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951   site-trees/geaex/public/status.json
f403e713b2b116342198820c697f492fe467e0eb822157cd331ff63c05235c69   site-trees/geaex/tools/validate.py
03555380fd16e5adef48c80fb8f719aad7957cf5aa29f93cde36cd259df5b44a   site-trees/shop/.github/workflows/pages.yml
34f1632c81450d07f82cca9d41a7c315e253f8326dce7676bb85def9aa8bcc71   site-trees/shop/public/404.html
c15daecb659e6d1fcbd66a6b7f7d3ee9effca36ef995cafbe80d85ab6b2ad515   site-trees/shop/public/assets/design.css
70d5beccc79d4f89a30eb7bb2a1d8bc4f9d3b709bacb85d7658fae3521d2ad72   site-trees/shop/public/index.html
f403e713b2b116342198820c697f492fe467e0eb822157cd331ff63c05235c69   site-trees/shop/tools/validate.py
669337cde82183495ac0717fedd8cd9e05fdea870c4397e4957f6e06968d1838   smoke-test-v4.js
95c39188fcb601427474eaba6a49077f3b4348128bb21646f7344c90f6998f58   smoke-test-v4.log
24c93a91cc70a624a7613852606640fe8096c2008323bbef7ca0f9acf507ce45   smoke-test-v41.js
5f17d74c68188937990f6afe834572331bc8169dc769a0d1a51f3e563a20fb6d   smoke-test-v41.log
10946fbba656e6fb6b5b222397f73d38d1250a99fbf614aa6f18e70740757af6   validate-v4.py
f403e713b2b116342198820c697f492fe467e0eb822157cd331ff63c05235c69   validate-v41.py
fb96088d09ba03123b6577ac37249b19cecdbc76466c714174fe33e262ae2e42   validator-v4-fixtures.log
a9f0ebc2b04cf64adefd1f8e66424ec8e00971ca874d846bc165767693bed4d7   validator-v4-site-trees.log
0992f9a5e906a08ac9dd6167b0fc2ec78a19712d4820f7971329576802660c40   validator-v41-fixtures.log
1939f185e5113669ee6be3fe37f8169d01baffd0da95c6bd0c36f09fd84bd46e   validator-v41-site-trees.log
```
(README.md itself is excluded from the inventory.)
