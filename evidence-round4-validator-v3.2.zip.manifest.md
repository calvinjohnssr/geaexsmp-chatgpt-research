# GEAEXSMP — Round 4 Validator Evidence Archive (v3.2: current pack, validator v4.8)
Archive of the complete evidence directory
`evidence/round4-validator/` from calvinjohnssr/geaexsmp-chatgpt-research
(pack v3.2 state, Dec 20, 2026). Stored OUTSIDE the evidence directory,
so it is not part of the directory's internal inventory (CG-R41-01
reconciliation covers the directory only). The v1 archive
(evidence-round4-validator.zip, 320,412 bytes, SHA-256
c37a89a24e74f0ff5f2dd392ac87cf733364edf4b32e35a9444a641ee3ee2627),
the v2 archive (evidence-round4-validator-v2.zip, 421,004 bytes,
SHA-256 6d0d0a9f290158bb051d3893bd3f18bc4e42787975492ed9e0054852b98a8014),
the v3 archive (evidence-round4-validator-v3.zip, 586,263 bytes,
SHA-256 4c48b5d05e834d2f62c0df449b9cac0c4bb1aff96c831e3511bfee457fba0359)
and the v3.1 archive (evidence-round4-validator-v3.1.zip, 599,385 bytes,
SHA-256 f86b7a39fc2f8106c51b4f2605da0a068732d479551828347a6da82b3a604b28)
are retained unchanged alongside this one. Pack v3.2 is the evidence
pack for the payment build: it covers Geaex.github.io
c6dc8d22089be8d55285e7eebe5616e69d7b9911 (payment round 1 + payment
corrections round 2; Shop unchanged at
71a2c4b43b397ca144e44af8b492608621bec74c), ships fresh logs for every
suite (validator 33 / 24+9 NA, fixtures 102/102, functional smoke
180/180, network rev2 24/24 + local 22/22 with the explicit mapping),
both network harnesses, the payment-round2/ evidence folder and
expected-results.json. The checkers are unchanged from v3.1
(inventory_check.py SABOTAGE2 revision 2; zip_manifest_check.py).
Verify this archive with the shipped verifier:
`python3 zip_manifest_check.py evidence-round4-validator-v3.2.zip
evidence-round4-validator-v3.2.zip.manifest.md`.

- Archive file: evidence-round4-validator-v3.2.zip
- Archive byte length: 708865
- Archive SHA-256: a1c308116e7d8287d3edbb30e4073b0142a12397dbc43f666a7d153481f39416
- Files inside: 177 (paths prefixed round4-validator/)

## Internal manifest (path, size bytes, SHA-256)

- round4-validator/CG-0006-0007-DISPOSITIONS.md | 4102 | 061c2640234bfaa0991be518d82d2349dcf1cf162a6c99aff8db7d75504d5f4f
- round4-validator/CG-R43-DISPOSITIONS.md | 16679 | 8e5ac8f11137dfaff0f05a437d3ecb9bab8338751c3b0fc7dc7a5d6f496b9233
- round4-validator/CG-R46-DISPOSITIONS.md | 4254 | 5e9ee1649b4d694bd2fe4ca5c957ce50c6da331fb00b60df73129afdee21975f
- round4-validator/CORRECTION-REPORT.md | 9863 | 5202d4254527592bdcfc17567615199b8a64b47f396bb71b20824edd59d68f61
- round4-validator/DECISIONS2-REPORT.md | 10201 | af74786892041dcf8b28010299495534e147312410fe77692edcc88c866d3afa
- round4-validator/DECISIONS3-REPORT.md | 8051 | e1a9837c469c05110ce81ba82afaefd62e61665f4f1addcebd8eed005ba9725e
- round4-validator/DEFECT-FIX-REPORT.md | 7385 | 8943e8a30ffb990adc1b6b512671e3d974dde89bfbb5b8bc06e8dfc78c4e2934
- round4-validator/FIXPACK-DEPLOY-REPORT.md | 8008 | 7135208afe329c8c9853c0f4a6de1af230ea4495a4c2fdeb76fd1a8310692d48
- round4-validator/PAYMENT-CORRECTIONS-R2-REPORT.md | 11871 | 1d8bdc7a672ac5d5b7db55a0c7044903a6cd4fcd15f7ef01c0da482df270a843
- round4-validator/README.md | 36134 | 5091c0ce81c06697926282f280e562a426d5fc5722e478c2ba2a702a1feb95b9
- round4-validator/expected-results.json | 9829 | c838c9407f474577e8262bf0fcb9460679ae12b9de7532726147a0f77811d655
- round4-validator/inventory_check.py | 15050 | 8ecfd9a3c0883b735a4ad67f3ad855ef89188a86ef19d0f2b59e0db7e8b04b58
- round4-validator/payment-round2/DEPENDENCIES.md | 2796 | 653d6a9be8f4be3586fbaf4f2d47dc6943aa35f448bd326a4b29dcde842de3e3
- round4-validator/payment-round2/EXECUTION-RECORD.md | 4068 | ef9ca82f510dfb83979850b70a72292e400bf567acabc3b2fae55b5aed0a1477
- round4-validator/payment-round2/NETWORK-MAPPING-22-24.md | 1890 | f2ce28923cb6dda836f4ab24e0db5fa20ab2cb696edf2903f05cb2fe5d244b9e
- round4-validator/payment-round2/QR-DECODE-RESULTS.md | 2780 | d005d0a6aaca541646caa8a265eaa5404d481bb1a07baa20d66d7e92ea04e327
- round4-validator/payment-round2/STATUS.md | 1153 | 47559e71f8d72b177d1e909c5d03b555a6b7f2a0f049681a64be8761e0dd84d9
- round4-validator/payment-round2/deps/jsQR-LICENSE.txt | 11358 | c6596eb7be8581c18be736c846fb9173b69eccf6ef94c5135893ec56bd92ba08
- round4-validator/payment-round2/deps/jsQR.js | 256885 | bc40c8a15196236b2314db0856f72ca0b49980cd5413b8c852a7349f5fee0859
- round4-validator/repro/round1/corrections/new-geaex/.github/workflows/pages.yml | 1174 | d93a92eb5bbc63e153debaac28c045264046f508215856579a4624d9b181a180
- round4-validator/repro/round1/corrections/new-geaex/README.md | 984 | f0386f25fb0fffc63e841b3be80d7f2b664a0e8b60532a975d15d0d9b12f4472
- round4-validator/repro/round1/corrections/new-geaex/public/404.html | 618 | 142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c
- round4-validator/repro/round1/corrections/new-geaex/public/index.html | 15880 | e291aa1bd652d8ef69342502d5267db68154cea93e1322843c8a56b34a155f3d
- round4-validator/repro/round1/corrections/new-geaex/public/status.json | 237 | 9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951
- round4-validator/repro/round1/corrections/new-geaex/tools/validate.py | 8022 | 7c868e2378dfde9c406b1356bcf2e850fac92c68292b13b5a2b09401d82a12b2
- round4-validator/repro/round1/corrections/new-shop/.github/workflows/pages.yml | 1163 | 03555380fd16e5adef48c80fb8f719aad7957cf5aa29f93cde36cd259df5b44a
- round4-validator/repro/round1/corrections/new-shop/Docs/README.md | 218 | 08b1223d9d0804d3f28abdb25b1085554449d96ddefeb386f8ecca8a2512d0bb
- round4-validator/repro/round1/corrections/new-shop/README.md | 1233 | 8e6e235d535dde63e5ee03e0c9d7c7ac0400b249eb7292953bcbc471cc1a9a3f
- round4-validator/repro/round1/corrections/new-shop/public/404.html | 618 | 142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c
- round4-validator/repro/round1/corrections/new-shop/public/index.html | 15880 | e291aa1bd652d8ef69342502d5267db68154cea93e1322843c8a56b34a155f3d
- round4-validator/repro/round1/corrections/new-shop/tools/validate.py | 8022 | 7c868e2378dfde9c406b1356bcf2e850fac92c68292b13b5a2b09401d82a12b2
- round4-validator/repro/round1/corrections/pre-geaex/.github/workflows/pages.yml | 1037 | 2a5e28acf91529a516e62d93bc95437c04342dc67a465d7821d2372e636ec09e
- round4-validator/repro/round1/corrections/pre-geaex/README.md | 984 | f0386f25fb0fffc63e841b3be80d7f2b664a0e8b60532a975d15d0d9b12f4472
- round4-validator/repro/round1/corrections/pre-geaex/public/404.html | 618 | 142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c
- round4-validator/repro/round1/corrections/pre-geaex/public/index.html | 17280 | 16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc
- round4-validator/repro/round1/corrections/pre-geaex/public/status.json | 237 | 9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951
- round4-validator/repro/round1/corrections/pre-shop/.github/workflows/pages.yml | 1026 | 0ae16791d608074c1fcb5d0c1e28ac9f83dda780b64d5f32b840a01144657de4
- round4-validator/repro/round1/corrections/pre-shop/Docs/README.md | 218 | 08b1223d9d0804d3f28abdb25b1085554449d96ddefeb386f8ecca8a2512d0bb
- round4-validator/repro/round1/corrections/pre-shop/README.md | 1233 | 8e6e235d535dde63e5ee03e0c9d7c7ac0400b249eb7292953bcbc471cc1a9a3f
- round4-validator/repro/round1/corrections/pre-shop/public/404.html | 618 | 142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c
- round4-validator/repro/round1/corrections/pre-shop/public/index.html | 17280 | 16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc
- round4-validator/repro/round1/fixtures/corrected-geaex/.github/workflows/pages.yml | 1037 | 2a5e28acf91529a516e62d93bc95437c04342dc67a465d7821d2372e636ec09e
- round4-validator/repro/round1/fixtures/corrected-geaex/README.md | 984 | f0386f25fb0fffc63e841b3be80d7f2b664a0e8b60532a975d15d0d9b12f4472
- round4-validator/repro/round1/fixtures/corrected-geaex/public/404.html | 618 | 142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c
- round4-validator/repro/round1/fixtures/corrected-geaex/public/index.html | 17280 | 16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc
- round4-validator/repro/round1/fixtures/corrected-geaex/public/status.json | 237 | 9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951
- round4-validator/repro/round1/fixtures/corrected-shop/.github/workflows/pages.yml | 1026 | 0ae16791d608074c1fcb5d0c1e28ac9f83dda780b64d5f32b840a01144657de4
- round4-validator/repro/round1/fixtures/corrected-shop/Docs/README.md | 218 | 08b1223d9d0804d3f28abdb25b1085554449d96ddefeb386f8ecca8a2512d0bb
- round4-validator/repro/round1/fixtures/corrected-shop/README.md | 1233 | 8e6e235d535dde63e5ee03e0c9d7c7ac0400b249eb7292953bcbc471cc1a9a3f
- round4-validator/repro/round1/fixtures/corrected-shop/public/404.html | 618 | 142a2fecca952ddefc74cee20b893325ebb5fc702a860e06cf4f29972212030c
- round4-validator/repro/round1/fixtures/corrected-shop/public/index.html | 17280 | 16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc
- round4-validator/repro/round1/fixtures/original-geaex/.github/workflows/static.yml | 1250 | f2d965580744ee9ee893f4f5de6017da9d55a5850b86fc4c47dc138db7b8bcb4
- round4-validator/repro/round1/fixtures/original-geaex/Index.html | 17280 | 16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc
- round4-validator/repro/round1/fixtures/original-geaex/README.md | 17280 | 16fa24a46b748149e750e6c283755fead52cd96937abfca0c07f050aab36e0bc
- round4-validator/repro/round1/fixtures/original-shop/.github/workflows/jekyll-gh-pages.yml | 1409 | fd3d53d4ebbbfc6b7616ca857a63e157aaabcdc6dba0673e622894358db033f8
- round4-validator/repro/round1/fixtures/original-shop/.github/workflows/static.yml | 1250 | f2d965580744ee9ee893f4f5de6017da9d55a5850b86fc4c47dc138db7b8bcb4
- round4-validator/repro/round1/fixtures/original-shop/Docs/Index.html | 17278 | eba77c769de44a9aba2afa0c1d41ccf5701bbbbda6996011357e0f275a9d4e2d
- round4-validator/repro/round1/fixtures/original-shop/Index.html | 17278 | eba77c769de44a9aba2afa0c1d41ccf5701bbbbda6996011357e0f275a9d4e2d
- round4-validator/repro/round1/fixtures/original-shop/README.md | 8 | 73ad6d39a8956ce0ae0ce6e12d89649d41a7165811860cb9bfb176e3eb3cb6fb
- round4-validator/repro/round4/fixtures/run_fixtures.py | 13058 | ae7dc858ca49b7b2065c7357681ce4b1dd85b25578fa53b12ab3d31e8d180788
- round4-validator/repro/round4/fixtures/run_fixtures_fixpack.py | 10132 | c1638617135ac93e3c1a170dd7a2ae827c416eb7e6ac444a70490f1c622e9d44
- round4-validator/repro/round4/fixtures/run_fixtures_r41.py | 10440 | b8d714f338c9b09dcdc74531e30d1492a31df59f03268f15a759fbdf50aa44ca
- round4-validator/repro/round4/fixtures/run_fixtures_r43.py | 10668 | 4090d6ed5f94b8d5bd401edecb906249d47e52e78a28417e33b3819a174cc34f
- round4-validator/repro/round4/fixtures/run_fixtures_r45.py | 9414 | 3c8963e64e557de67d9457d3b603eedd0f99bc19dc82fc09066769ffc3bcc8c5
- round4-validator/repro/round4/fixtures/run_fixtures_r47.py | 8931 | a5578c4bfb6e39f32a04b49eb035156d7faff033348238d12d490a754ff7ff73
- round4-validator/repro/round4/fixtures/run_fixtures_r48.py | 8843 | 05a203f57603c8eb0bfa0e6281c3e4c28cc7609d91c3cca3205e9a667509cb98
- round4-validator/repro/round4/validator/validate.py | 87820 | 77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e
- round4-validator/run_fixtures-v4.py | 7120 | e05cee573fed1ce8c74a584b665cb9e374713fea504d3d6d5012ad3e0c575ed6
- round4-validator/run_fixtures-v41.py | 10651 | fd221c646cae99eb6dc15eff60755e8c8d7b32df24743da920bf1cce6f4cc5f3
- round4-validator/run_fixtures-v43.py | 11351 | 9969f0d5d339bc2ce5f10d3a766d62ff02114756898aac15e86d07f47ebd3f44
- round4-validator/run_fixtures.py | 13058 | ae7dc858ca49b7b2065c7357681ce4b1dd85b25578fa53b12ab3d31e8d180788
- round4-validator/run_fixtures_fixpack.py | 10132 | c1638617135ac93e3c1a170dd7a2ae827c416eb7e6ac444a70490f1c622e9d44
- round4-validator/run_fixtures_r41.py | 10440 | b8d714f338c9b09dcdc74531e30d1492a31df59f03268f15a759fbdf50aa44ca
- round4-validator/run_fixtures_r43.py | 10668 | 4090d6ed5f94b8d5bd401edecb906249d47e52e78a28417e33b3819a174cc34f
- round4-validator/run_fixtures_r45.py | 9414 | 3c8963e64e557de67d9457d3b603eedd0f99bc19dc82fc09066769ffc3bcc8c5
- round4-validator/run_fixtures_r47.py | 8931 | a5578c4bfb6e39f32a04b49eb035156d7faff033348238d12d490a754ff7ff73
- round4-validator/run_fixtures_r48.py | 8843 | 05a203f57603c8eb0bfa0e6281c3e4c28cc7609d91c3cca3205e9a667509cb98
- round4-validator/sabotage2/run_sabotage2.py | 9980 | b75e9ffe65fdafc150080db747852a9f420a60d3e3036fbf998d39e44a61c023
- round4-validator/sabotage2/run_zip_cases.py | 3785 | 5486a98ea47b826fcbacf23db5479f0f5aa762bbb90714d391b7fc9760535e40
- round4-validator/site-trees/geaex/.devcontainer/devcontainer.json | 413 | 050d401fca78076463ceae40454794a89339efe20a05d395a284404989bed88d
- round4-validator/site-trees/geaex/.github/workflows/pages.yml | 1174 | d93a92eb5bbc63e153debaac28c045264046f508215856579a4624d9b181a180
- round4-validator/site-trees/geaex/README.md | 10362 | 2303cd02d81e8681610a365202e073cfca74b005f76fde2d31c2f322008193f5
- round4-validator/site-trees/geaex/public/404.html | 1315 | 482fd549740efcc4973ece540753af85c8c3ce06861301e39d71ed4d416d3071
- round4-validator/site-trees/geaex/public/app/index.html | 2536 | 41b12c4f80f383f76844bc0d4e78ec4db3013af87c40d999c00d49f8f3b9abbb
- round4-validator/site-trees/geaex/public/assets/design.css | 25445 | 6064c2cba200475154e350fad2a20e3030c149c255870b1678b9d0b060199ed9
- round4-validator/site-trees/geaex/public/assets/donate.js | 20554 | 5e662059d716ea8dd38c0cc1af1e8dfe19319524e3a48ff7c78241c10552b44f
- round4-validator/site-trees/geaex/public/assets/home.js | 1937 | 196b15d9b150230e465b71ee4a89aa340709fa34cbfae975b443df634430af6c
- round4-validator/site-trees/geaex/public/assets/img/favicon.png | 9552 | 1f14c789c04bfc7507642ad9b34bb8f8f301f16ddfc2b9520df1e5be9f73d93f
- round4-validator/site-trees/geaex/public/assets/img/logo.jpg | 16002 | df65437ebfe6f784ca32e63752e498764e9c76cb9dfb479129f1115e26a614c7
- round4-validator/site-trees/geaex/public/assets/img/server-art.jpg | 25140 | ce32406e124bd0d0868149743c1773a2ccda2310d056cd3a8e70ab634fc6d4a8
- round4-validator/site-trees/geaex/public/assets/qrcode.js | 56694 | 18ae399f81182bc9de916e9c77b195df20cc58d6f2d55a62b085a299f1bf1780
- round4-validator/site-trees/geaex/public/assets/shop.js | 20195 | 58d9809a19de9413a1a2d2d795a31777e693d0480c6152ebe074070e6eb867b5
- round4-validator/site-trees/geaex/public/donate/index.html | 12484 | 427efc31383a0581cb5f5b71fe1738c57bdf873b86f7747d637248df7ca55e3a
- round4-validator/site-trees/geaex/public/index.html | 8691 | f847d707cba1b3b399f9644a8b61f8010147975b46da1095f77b54dce0a0e82f
- round4-validator/site-trees/geaex/public/shop/index.html | 12963 | ff2b8745cb171192442b86110a90f32c68a97a34908e32e96fb5357c935a8e27
- round4-validator/site-trees/geaex/public/status.json | 237 | 9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951
- round4-validator/site-trees/geaex/tools/validate.py | 87820 | 77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e
- round4-validator/site-trees/shop/.github/workflows/pages.yml | 1163 | 03555380fd16e5adef48c80fb8f719aad7957cf5aa29f93cde36cd259df5b44a
- round4-validator/site-trees/shop/Docs/README.md | 218 | 08b1223d9d0804d3f28abdb25b1085554449d96ddefeb386f8ecca8a2512d0bb
- round4-validator/site-trees/shop/README.md | 1233 | 8e6e235d535dde63e5ee03e0c9d7c7ac0400b249eb7292953bcbc471cc1a9a3f
- round4-validator/site-trees/shop/public/404.html | 1105 | 7ae4ee6e3f39d231d991da2675d971f0710dfaf2d4a702e318ece7f8fbb7b8cf
- round4-validator/site-trees/shop/public/assets/design.css | 24549 | 1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2
- round4-validator/site-trees/shop/public/index.html | 1919 | d7a90463db3902d112e75eaef95c3f82d0d8e055deffadd215ddd8100f6cab81
- round4-validator/site-trees/shop/tools/validate.py | 87820 | 77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e
- round4-validator/smoke-network-bundle-verify.log | 2320 | b1580a0e1fbe3d7e26ebc165d0afd0cf3cb5790bbaa1057fb60ef232d3c5dcd7
- round4-validator/smoke-network-local-v48.log | 2481 | 4b7479c6d5a746e30b49e4f03553e7518b7439f99a3a69a1cf40606d1fbaa385
- round4-validator/smoke-network-local.js | 9111 | f4f4d3ac458d4e0281eaf71b149aafecd56cf9726e6b389ea906ffcc1781fc65
- round4-validator/smoke-network-v44.log | 2211 | cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6
- round4-validator/smoke-network-v45.log | 2211 | cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6
- round4-validator/smoke-network-v46.log | 2211 | cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6
- round4-validator/smoke-network-v47.log | 2211 | cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6
- round4-validator/smoke-network-v48.log | 2675 | 658878ed72880919a0c0db3545c3bd8f704fc8de50b8361c9262cdfbb2a1093a
- round4-validator/smoke-network.js | 10467 | f2a3156166e25165f030d73ab24831df24eeb190284076924c7b9ce65dbe4081
- round4-validator/smoke-network.log | 2211 | cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6
- round4-validator/smoke-test-bundle-verify.log | 5131 | f5b9c040a9383534189b0c0c314ce64bb83a33b893ffacd3073bf5d8ec577a4b
- round4-validator/smoke-test-v4.js | 8446 | 669337cde82183495ac0717fedd8cd9e05fdea870c4397e4957f6e06968d1838
- round4-validator/smoke-test-v4.log | 2852 | 95c39188fcb601427474eaba6a49077f3b4348128bb21646f7344c90f6998f58
- round4-validator/smoke-test-v41.js | 10937 | 24c93a91cc70a624a7613852606640fe8096c2008323bbef7ca0f9acf507ce45
- round4-validator/smoke-test-v41.log | 3295 | 5f17d74c68188937990f6afe834572331bc8169dc769a0d1a51f3e563a20fb6d
- round4-validator/smoke-test-v42.log | 4361 | 6f77f3babcbe02e5ad10c674f72b147a5a6b448b5f38c05dc08bf9c96721209c
- round4-validator/smoke-test-v43.js | 15922 | 1aa559ca31a460e2f75f231ef921ea25a88630b91c5b75fd6d4c0241a78cb4f9
- round4-validator/smoke-test-v43.log | 4361 | 6f77f3babcbe02e5ad10c674f72b147a5a6b448b5f38c05dc08bf9c96721209c
- round4-validator/smoke-test-v44.log | 5131 | f5b9c040a9383534189b0c0c314ce64bb83a33b893ffacd3073bf5d8ec577a4b
- round4-validator/smoke-test-v45.log | 5131 | f5b9c040a9383534189b0c0c314ce64bb83a33b893ffacd3073bf5d8ec577a4b
- round4-validator/smoke-test-v46.log | 5131 | f5b9c040a9383534189b0c0c314ce64bb83a33b893ffacd3073bf5d8ec577a4b
- round4-validator/smoke-test-v47.log | 6010 | 7668644cbb4ef13732d206ac6cc939ca5ce17693c2f3539a76d854016bda3868
- round4-validator/smoke-test-v48.log | 9973 | eaff6fff606f6184aa4683655d9c7fe26ec6a758477c20cb019e97d769b92544
- round4-validator/smoke-test.js | 40352 | 8cb6d200c34fc9b38f6042f2c5a315369e8f0e52d2687bb21506d36c0c25d6c0
- round4-validator/validate-v4.py | 30604 | 10946fbba656e6fb6b5b222397f73d38d1250a99fbf614aa6f18e70740757af6
- round4-validator/validate-v41.py | 40684 | f403e713b2b116342198820c697f492fe467e0eb822157cd331ff63c05235c69
- round4-validator/validate-v42.py | 45473 | 56b31b9137f5d9f259d510893dae40de6044b199a012bd8ee7351810f8269684
- round4-validator/validate-v43.py | 59176 | 34017ddbd114e5f6753611f6ecc6b0260d4512b71596b0be7d3771777b70c10c
- round4-validator/validate-v44.py | 67071 | 3730156e95c16cef4201d86f346a682bd183c48a682ccfb6d0cfb7d3b92a5f98
- round4-validator/validate-v45.py | 71308 | e645f138b6bb8bbafebaf523ca920d23da9d469f155298873daebff5490a7803
- round4-validator/validate-v46.py | 75837 | 5c8b5d6ee20a010d0b4b4fe37fe06777ab4cb7f2f44d91e12bd0739f64bbcd7b
- round4-validator/validate-v47.py | 81995 | bde6d3e48874455667ab83edb06b521bb3d690f413fcad3271c305b33989a15f
- round4-validator/validate-v48.py | 87820 | 77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e
- round4-validator/validator-v4-fixtures.log | 2088 | fb96088d09ba03123b6577ac37249b19cecdbc76466c714174fe33e262ae2e42
- round4-validator/validator-v4-site-trees.log | 3695 | a9f0ebc2b04cf64adefd1f8e66424ec8e00971ca874d846bc165767693bed4d7
- round4-validator/validator-v41-fixtures.log | 2961 | 0992f9a5e906a08ac9dd6167b0fc2ec78a19712d4820f7971329576802660c40
- round4-validator/validator-v41-site-trees.log | 4274 | 1939f185e5113669ee6be3fe37f8169d01baffd0da95c6bd0c36f09fd84bd46e
- round4-validator/validator-v42-fixtures.log | 2961 | 0992f9a5e906a08ac9dd6167b0fc2ec78a19712d4820f7971329576802660c40
- round4-validator/validator-v42-site-trees.log | 4148 | 7130e6e8c97b40d0d96e8446d1e84bf5870fa60ba9080468c69c51057d59e810
- round4-validator/validator-v43-fixtures-r41.log | 1038 | 4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619
- round4-validator/validator-v43-fixtures.log | 3051 | 5c3977ec49a54ae89259ed5411c9c713045194cb88a900b397eb19fcd44181da
- round4-validator/validator-v43-site-trees.log | 4541 | 9a3e2ef9f5dcc4adc2a67e48b8f431bccbf9bf7b142540c4a3d6f4805b0bda01
- round4-validator/validator-v44-fixtures-r41.log | 1038 | 4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619
- round4-validator/validator-v44-fixtures-r43.log | 971 | f6528593d601f16ffc563a17b85980e711080c0021dfcbd3b46e6e20b93f08b5
- round4-validator/validator-v44-fixtures.log | 3051 | 5c3977ec49a54ae89259ed5411c9c713045194cb88a900b397eb19fcd44181da
- round4-validator/validator-v44-site-trees.log | 4841 | 6eb425c021f00a2c33ec956466aea7de1fae064d606b1c9323bb563db26f2b41
- round4-validator/validator-v45-fixtures-r41.log | 1038 | 4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619
- round4-validator/validator-v45-fixtures-r43.log | 971 | f6528593d601f16ffc563a17b85980e711080c0021dfcbd3b46e6e20b93f08b5
- round4-validator/validator-v45-fixtures-r45.log | 696 | b5de03076ec7359a5bf2914da325081fefdf963c8f1eacff9f20d88d47602dcb
- round4-validator/validator-v45-fixtures.log | 3051 | 5c3977ec49a54ae89259ed5411c9c713045194cb88a900b397eb19fcd44181da
- round4-validator/validator-v45-site-trees.log | 4969 | 04c28598e1b4471827bb68367a06208912b9c6c8f2647ebc72aa2436bf75bcce
- round4-validator/validator-v46-run_fixtures.log | 3051 | 5c3977ec49a54ae89259ed5411c9c713045194cb88a900b397eb19fcd44181da
- round4-validator/validator-v46-run_fixtures_fixpack.log | 696 | 324082a96db7dd27893959f8eb47eb42e4e01a71ba5cb4017a7dbf6acfcfcb0e
- round4-validator/validator-v46-run_fixtures_r41.log | 1038 | 4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619
- round4-validator/validator-v46-run_fixtures_r43.log | 971 | f6528593d601f16ffc563a17b85980e711080c0021dfcbd3b46e6e20b93f08b5
- round4-validator/validator-v46-run_fixtures_r45.log | 696 | b5de03076ec7359a5bf2914da325081fefdf963c8f1eacff9f20d88d47602dcb
- round4-validator/validator-v46-site-trees.log | 5071 | fd4f4f6f8a447a1c5b16c642f40d5fad7f542b6f26899a16bb863ebb840ffa6c
- round4-validator/validator-v47-fixtures-fixpack.log | 696 | 324082a96db7dd27893959f8eb47eb42e4e01a71ba5cb4017a7dbf6acfcfcb0e
- round4-validator/validator-v47-fixtures-r41.log | 1038 | 4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619
- round4-validator/validator-v47-fixtures-r43.log | 971 | f6528593d601f16ffc563a17b85980e711080c0021dfcbd3b46e6e20b93f08b5
- round4-validator/validator-v47-fixtures-r45.log | 696 | b5de03076ec7359a5bf2914da325081fefdf963c8f1eacff9f20d88d47602dcb
- round4-validator/validator-v47-fixtures-r47.log | 456 | b2bcb063895ddbcc13ea5294de8367cfc1e1dc82211fa1ead001b63d87165b7b
- round4-validator/validator-v47-fixtures.log | 3101 | 68a783ef7064111306c40df9a5829a5cb8022c6422a0d6801d603aa6e5b61ecd
- round4-validator/validator-v47-site-trees.log | 5421 | 899ad9a1c536cbe96cfeb5ed1a5b0bb7575e704d49668a881c7c4487ab7d71be
- round4-validator/validator-v48-fixtures-fixpack.log | 696 | 324082a96db7dd27893959f8eb47eb42e4e01a71ba5cb4017a7dbf6acfcfcb0e
- round4-validator/validator-v48-fixtures-r41.log | 1038 | 4926277e4f6e7a1fd79933d18624382180f7c67a0846ca6d1614c9c7d9c08619
- round4-validator/validator-v48-fixtures-r43.log | 971 | f6528593d601f16ffc563a17b85980e711080c0021dfcbd3b46e6e20b93f08b5
- round4-validator/validator-v48-fixtures-r45.log | 696 | b5de03076ec7359a5bf2914da325081fefdf963c8f1eacff9f20d88d47602dcb
- round4-validator/validator-v48-fixtures-r47.log | 456 | b2bcb063895ddbcc13ea5294de8367cfc1e1dc82211fa1ead001b63d87165b7b
- round4-validator/validator-v48-fixtures-r48.log | 459 | 555aa29a2722c6d627ce4431b5d5cecf58d685f8dc931fe1aeef2c5445f08f60
- round4-validator/validator-v48-fixtures.log | 3121 | e4a0c7da584a264dba641c74a4c02deafffa73950b09ed34bb29f4b12b078177
- round4-validator/validator-v48-site-trees.log | 5908 | 315bd097343db326e0e0cbcac722a287dd44b842de456929c48271b54ed41b36
- round4-validator/zip_manifest_check.py | 4794 | 9931767ad19f03c75bf3302b118887c56804e855ed7b76a09da8f3194dccdb32
