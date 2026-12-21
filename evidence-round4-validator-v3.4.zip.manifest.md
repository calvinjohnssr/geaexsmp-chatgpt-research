# GEAEXSMP — Round 4 Validator Evidence Archive (v3.4: current pack, validator v4.9)
Archive of the complete evidence directory
`evidence/round4-validator/` from calvinjohnssr/geaexsmp-chatgpt-research
(pack v3.4 state, Dec 21, 2026). Stored OUTSIDE the evidence directory,
so it is not part of the directory's internal inventory (CG-R41-01
reconciliation covers the directory only). The v1 archive
(evidence-round4-validator.zip, 320,412 bytes, SHA-256
c37a89a24e74f0ff5f2dd392ac87cf733364edf4b32e35a9444a641ee3ee2627),
the v2 archive (evidence-round4-validator-v2.zip, 421,004 bytes,
SHA-256 6d0d0a9f290158bb051d3893bd3f18bc4e42787975492ed9e0054852b98a8014),
the v3 archive (evidence-round4-validator-v3.zip, 586,263 bytes,
SHA-256 4c48b5d05e834d2f62c0df449b9cac0c4bb1aff96c831e3511bfee457fba0359),
the v3.1 archive (evidence-round4-validator-v3.1.zip, 599,385 bytes,
SHA-256 f86b7a39fc2f8106c51b4f2605da0a068732d479551828347a6da82b3a604b28),
the v3.2 archive (evidence-round4-validator-v3.2.zip, 708,865 bytes,
SHA-256 a1c308116e7d8287d3edbb30e4073b0142a12397dbc43f666a7d153481f39416)
and the v3.3 archive (evidence-round4-validator-v3.3.zip, 1,086,534 bytes,
SHA-256 3118b00fec896df866c67177a2d6753c21cd803bdcbda89b0f0a662d9d63560d)
are retained unchanged alongside this one. Pack v3.4 covers the SAME
fork revisions as v3.3: Geaex.github.io
8a25c71a80a83034c0f7f5552c63aa5c6dc758fb (validator v4.9 RTE-01
amendment + /server/ route + PR #1 merge; Shop unchanged at
71a2c4b43b397ca144e44af8b492608621bec74c). It is the CG-V33-04
corrective pack: ChatGPT's independent v3.3 execution found that
the eight historical-fixture records in v3.3's base-suite log
rested on SYS-01 infrastructure failures the original runner's
exit-code-only verdicts recorded as policy rejections. Pack v3.4
ships the diagnosis (v34/CG-V33-04-DIAGNOSIS.md), the FIXED
fixture runners (SYS outcome = INFRA-FAIL, expected policy-check
ID sets asserted, historical-tree inventory pre-flight, per-case
records preserved in v34/fixture-records.json), the sabotage
proof pair (v34/sabotage/), fresh logs for every suite under the
fixed runners (validator 33 / 24+9 NA, fixtures 104/104 with the
FX cases carrying their real policy FAIL sets, functional smoke
180/180, network rev2 28/28 + local 26/26, both stderr 0 bytes),
the preserved v3.3 defective base log
(validator-v49-fixtures-v33-defective.log), the v33/ evidence
folder unchanged, and expected-results.json. The checkers are
inventory_check.py SABOTAGE2 revision 4 (adds the CG-V33-04
false-green rejection + fixture-records reconciliation) and the
unchanged zip_manifest_check.py.
Verify this archive with the shipped verifier:
`python3 zip_manifest_check.py evidence-round4-validator-v3.4.zip
evidence-round4-validator-v3.4.zip.manifest.md`.

- Archive file: evidence-round4-validator-v3.4.zip
- Archive byte length: 1147434
- Archive SHA-256: 4c353191e6658a399e7d62ff5fc8e19d2b14bce6cf656e1efc197ae556521d1c
- Files inside: 262 (paths prefixed round4-validator/)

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
- round4-validator/README.md | 47563 | 26e83c2a4447d0035037e18ca61b42e4d93d662b1f1997c94a729f3acc8443ad
- round4-validator/expected-results.json | 14537 | 6d8236fc94338a2cb3d6ab17d020528d70f60161fed8a99af2253a84b8a1a692
- round4-validator/inventory_check.py | 22782 | 4030e4c7d7b44f038fc84a72a949838b7dae36eee425a5687bc05887045c2e17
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
- round4-validator/repro/round4/fixtures/run_fixtures.py | 25037 | e95b80f3020acb28050338d9bbfc264040ecc64dd2c77868b433911cfb2a7c00
- round4-validator/repro/round4/fixtures/run_fixtures_fixpack.py | 14142 | ddd47edf952f042217fe3a20aed304c6643d4f0aa15efcf5cd41e5049652e94c
- round4-validator/repro/round4/fixtures/run_fixtures_r41.py | 14690 | 82244ac441b51a7ce8b74aa704b9ba0c445c0d2341257a48e68e0e339cd5dc34
- round4-validator/repro/round4/fixtures/run_fixtures_r43.py | 14908 | d27fc7ea84a192fd2a78ed145caae5a4a11408ddbe14e06310d3fcbdca22455d
- round4-validator/repro/round4/fixtures/run_fixtures_r45.py | 13528 | f73a54f6e9815f214437d342baa18f5f81fe280e879ab6e89dc33ebc778039b5
- round4-validator/repro/round4/fixtures/run_fixtures_r47.py | 12849 | 92f3f654f7017c59eef541687ee7f94bba5ef1f157036cee9a6979fe3b25b12c
- round4-validator/repro/round4/fixtures/run_fixtures_r48.py | 12764 | b09a8f92913b5429c0f35f3b9525dab1a5e6b7b3a49b8db4aefdc0d3a1f754ea
- round4-validator/repro/round4/fixtures/run_fixtures_r49.py | 12094 | fdc7750238b24552ba59d37db68d8654eda55562de58390fb7b7b9c10637f694
- round4-validator/repro/round4/validator/validate.py | 89176 | c913cc9c5650b52c76108dd28b179a15f544ef535511633669ed984843c0a2ec
- round4-validator/run_fixtures-v4.py | 7120 | e05cee573fed1ce8c74a584b665cb9e374713fea504d3d6d5012ad3e0c575ed6
- round4-validator/run_fixtures-v41.py | 10651 | fd221c646cae99eb6dc15eff60755e8c8d7b32df24743da920bf1cce6f4cc5f3
- round4-validator/run_fixtures-v43.py | 11351 | 9969f0d5d339bc2ce5f10d3a766d62ff02114756898aac15e86d07f47ebd3f44
- round4-validator/run_fixtures.py | 25037 | e95b80f3020acb28050338d9bbfc264040ecc64dd2c77868b433911cfb2a7c00
- round4-validator/run_fixtures_fixpack.py | 14142 | ddd47edf952f042217fe3a20aed304c6643d4f0aa15efcf5cd41e5049652e94c
- round4-validator/run_fixtures_r41.py | 14690 | 82244ac441b51a7ce8b74aa704b9ba0c445c0d2341257a48e68e0e339cd5dc34
- round4-validator/run_fixtures_r43.py | 14908 | d27fc7ea84a192fd2a78ed145caae5a4a11408ddbe14e06310d3fcbdca22455d
- round4-validator/run_fixtures_r45.py | 13528 | f73a54f6e9815f214437d342baa18f5f81fe280e879ab6e89dc33ebc778039b5
- round4-validator/run_fixtures_r47.py | 12849 | 92f3f654f7017c59eef541687ee7f94bba5ef1f157036cee9a6979fe3b25b12c
- round4-validator/run_fixtures_r48.py | 12764 | b09a8f92913b5429c0f35f3b9525dab1a5e6b7b3a49b8db4aefdc0d3a1f754ea
- round4-validator/run_fixtures_r49.py | 12094 | fdc7750238b24552ba59d37db68d8654eda55562de58390fb7b7b9c10637f694
- round4-validator/sabotage2/run_sabotage2.py | 9980 | b75e9ffe65fdafc150080db747852a9f420a60d3e3036fbf998d39e44a61c023
- round4-validator/sabotage2/run_zip_cases.py | 3785 | 5486a98ea47b826fcbacf23db5479f0f5aa762bbb90714d391b7fc9760535e40
- round4-validator/site-trees/geaex/.devcontainer/devcontainer.json | 413 | 050d401fca78076463ceae40454794a89339efe20a05d395a284404989bed88d
- round4-validator/site-trees/geaex/.github/workflows/pages.yml | 1174 | d93a92eb5bbc63e153debaac28c045264046f508215856579a4624d9b181a180
- round4-validator/site-trees/geaex/CONTRIBUTING.md | 286 | 075c54c59331b0e5715c4dcdf0c24f039332dd01bf2a4cf763290a001a2c0ea5
- round4-validator/site-trees/geaex/README.md | 15763 | 53fc1b70ad88b8c79ca77fb6844365fd830a102776247c00edfd587af57b6f4e
- round4-validator/site-trees/geaex/fixtures/run_fixtures.py | 13493 | e1e3038b4d4ba140fffbf28b8b001c32aeecc959d5611d2bf6bea0d4bd86e3d1
- round4-validator/site-trees/geaex/fixtures/run_fixtures_fixpack.py | 10567 | 3bc85567142ac4ca7c50a215c921319d4ed49a4e9fc85ce1fa906ad33ae6de82
- round4-validator/site-trees/geaex/fixtures/run_fixtures_r41.py | 10875 | 4ce86d1a90d0ed6670eeeb229fddd6b3050078555813e09097b9e3e041b12a93
- round4-validator/site-trees/geaex/fixtures/run_fixtures_r43.py | 11103 | 13194a68b81178134233a10ccb6f3d222e2bb749b1edc6ed568057686b02818f
- round4-validator/site-trees/geaex/fixtures/run_fixtures_r45.py | 9849 | 8b7306ecc4b4f4519ab5dca944b465392c948c62f263ac425b3d1eaa4c2211c3
- round4-validator/site-trees/geaex/fixtures/run_fixtures_r47.py | 9366 | 8047e78ec00bc77c640c80022c5adc7d4c5424aacc85f91327b80e9adfaea44d
- round4-validator/site-trees/geaex/fixtures/run_fixtures_r48.py | 9278 | 8fb09ab2fe81f4724ee177932c11125d5dd536eaac440f21ac3c42b94c7da2be
- round4-validator/site-trees/geaex/fixtures/run_fixtures_r49.py | 8593 | a063cfe43326c0ca1c37f7f8833bb0502ea01fab1ab1296e9b48e42d34dbfeed
- round4-validator/site-trees/geaex/public/404.html | 1315 | 482fd549740efcc4973ece540753af85c8c3ce06861301e39d71ed4d416d3071
- round4-validator/site-trees/geaex/public/app/index.html | 3385 | b742198201f956bdc2f5dff4cbf281707fc6a1a5cb8b5df2146960324961bcd4
- round4-validator/site-trees/geaex/public/assets/design.css | 26066 | 9818b9e9e9c9d8a48c4528d709ba4af36de368ad58699902e227a6a4f4992ac4
- round4-validator/site-trees/geaex/public/assets/donate.js | 20554 | 5e662059d716ea8dd38c0cc1af1e8dfe19319524e3a48ff7c78241c10552b44f
- round4-validator/site-trees/geaex/public/assets/home.js | 1937 | 196b15d9b150230e465b71ee4a89aa340709fa34cbfae975b443df634430af6c
- round4-validator/site-trees/geaex/public/assets/img/favicon.png | 9552 | 1f14c789c04bfc7507642ad9b34bb8f8f301f16ddfc2b9520df1e5be9f73d93f
- round4-validator/site-trees/geaex/public/assets/img/logo.jpg | 16002 | df65437ebfe6f784ca32e63752e498764e9c76cb9dfb479129f1115e26a614c7
- round4-validator/site-trees/geaex/public/assets/img/server-art.jpg | 25140 | ce32406e124bd0d0868149743c1773a2ccda2310d056cd3a8e70ab634fc6d4a8
- round4-validator/site-trees/geaex/public/assets/qrcode.js | 56694 | 18ae399f81182bc9de916e9c77b195df20cc58d6f2d55a62b085a299f1bf1780
- round4-validator/site-trees/geaex/public/assets/shop.js | 20195 | 58d9809a19de9413a1a2d2d795a31777e693d0480c6152ebe074070e6eb867b5
- round4-validator/site-trees/geaex/public/donate/index.html | 13133 | f0a5dfcbd12c61adb524075f1f677cefe84499e743491edeb818d1cd3df99c97
- round4-validator/site-trees/geaex/public/index.html | 8856 | 8ae2595436594f2ed66aa0c53cc1b7b6cc456407de0a57971f8790a3ad1c5400
- round4-validator/site-trees/geaex/public/server/index.html | 10030 | ffbc42f9d8772144d6445a64241db49aea38a3f41d1d82c1afff78f3f516739a
- round4-validator/site-trees/geaex/public/shop/index.html | 13630 | 450d3394268f88d0066c294ece94005dbcad78ac96d3efa44b7bffc51f845109
- round4-validator/site-trees/geaex/public/status.json | 237 | 9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951
- round4-validator/site-trees/geaex/tools/validate.py | 89176 | c913cc9c5650b52c76108dd28b179a15f544ef535511633669ed984843c0a2ec
- round4-validator/site-trees/shop/.github/workflows/pages.yml | 1163 | 03555380fd16e5adef48c80fb8f719aad7957cf5aa29f93cde36cd259df5b44a
- round4-validator/site-trees/shop/Docs/README.md | 218 | 08b1223d9d0804d3f28abdb25b1085554449d96ddefeb386f8ecca8a2512d0bb
- round4-validator/site-trees/shop/README.md | 1233 | 8e6e235d535dde63e5ee03e0c9d7c7ac0400b249eb7292953bcbc471cc1a9a3f
- round4-validator/site-trees/shop/public/404.html | 1105 | 7ae4ee6e3f39d231d991da2675d971f0710dfaf2d4a702e318ece7f8fbb7b8cf
- round4-validator/site-trees/shop/public/assets/design.css | 24549 | 1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2
- round4-validator/site-trees/shop/public/index.html | 1919 | d7a90463db3902d112e75eaef95c3f82d0d8e055deffadd215ddd8100f6cab81
- round4-validator/site-trees/shop/tools/validate.py | 87820 | 77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e
- round4-validator/smoke-network-bundle-verify.log | 2320 | b1580a0e1fbe3d7e26ebc165d0afd0cf3cb5790bbaa1057fb60ef232d3c5dcd7
- round4-validator/smoke-network-local-v49.log | 1799 | 6b431030a9179fc77eb1fd090ebfb75fe3b638d5f490fadbd21d9753c0b027d2
- round4-validator/smoke-network-local.js | 13990 | 849d77c07fe2f3b279334aef33467d68b9263a99029efba6bffa74bd6d54befc
- round4-validator/smoke-network-v44.log | 2211 | cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6
- round4-validator/smoke-network-v45.log | 2211 | cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6
- round4-validator/smoke-network-v46.log | 2211 | cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6
- round4-validator/smoke-network-v47.log | 2211 | cf92bc580f249b098ad7e4158f2560cf40b934c79a224006f44246d12fe9a3c6
- round4-validator/smoke-network-v49.log | 1990 | 510a0aae2ddb2d7f94d988f5a760d3a1a9aa7e4b8842f3367342e25aa0c7b358
- round4-validator/smoke-network.js | 15649 | 3385898c2b443eea1bbd03a00c8b822279458fb496e72de0f3b8f47267de4897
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
- round4-validator/smoke-test-v49.log | 9973 | eaff6fff606f6184aa4683655d9c7fe26ec6a758477c20cb019e97d769b92544
- round4-validator/smoke-test.js | 40352 | 8cb6d200c34fc9b38f6042f2c5a315369e8f0e52d2687bb21506d36c0c25d6c0
- round4-validator/v33/ASSERTION-INVENTORY.md | 32478 | ca023e59ace935422d6d609dc89560d216ddfc0e700c4870d32eb53b6232922b
- round4-validator/v33/DEPENDENCIES.md | 2919 | 957829a44e87af7b3ffe880bb59dd1ab6991c6bbd6f8d61fcb77a8058112926c
- round4-validator/v33/EXECUTION-RECORD.md | 5767 | b833674c35f10ade2e0d532abc9e326b6a124a8a7f6fee35de9226a7af9db0a4
- round4-validator/v33/NETWORK-HARNESS-FIX.md | 6376 | d4e233a08549ff1f0d33b8da5e0576050872691ecb6a01d562cd0bce58362b61
- round4-validator/v33/NETWORK-MAPPING-26-28.md | 2459 | 6663c10a242a1e69c0e7ad78a520a3ff875a987a9ca9c5363141c18be35001f4
- round4-validator/v33/QR-DECODE-RESULTS.md | 1384 | acd60231bbf4f5f1cab8abe85114bd8311d911b29d37e6386e599253e4cefbe8
- round4-validator/v33/SERVED-CAPTURE-INVENTORY.md | 24202 | 3619b65d1867ffa9b88a37b51d8d7f73f7e0a2548e9a17981a2053551ee1b3bd
- round4-validator/v33/SHOP-VALIDATOR-DIVERGENCE.md | 2373 | 18cdbc87d9ce770701168fdfa5ae92067ea26773a27286feecace27f4e61212b
- round4-validator/v33/STATUS.md | 1504 | 1c88cb4ee5e76248be039b0d6710c8d2a031b29cda87a06194bd2605de9fa4ab
- round4-validator/v33/served-captures/austin-pages/404.html.body | 1315 | 482fd549740efcc4973ece540753af85c8c3ce06861301e39d71ed4d416d3071
- round4-validator/v33/served-captures/austin-pages/app.body | 2536 | 41b12c4f80f383f76844bc0d4e78ec4db3013af87c40d999c00d49f8f3b9abbb
- round4-validator/v33/served-captures/austin-pages/assets_design.css.body | 24549 | 1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2
- round4-validator/v33/served-captures/austin-pages/assets_donate.js.body | 8871 | 27aaccc3d993aebc255ba045b528d80c2bc686c7b06fbe4f1149f179c1b6f125
- round4-validator/v33/served-captures/austin-pages/assets_home.js.body | 1937 | 196b15d9b150230e465b71ee4a89aa340709fa34cbfae975b443df634430af6c
- round4-validator/v33/served-captures/austin-pages/assets_img_favicon.png.body | 9552 | 1f14c789c04bfc7507642ad9b34bb8f8f301f16ddfc2b9520df1e5be9f73d93f
- round4-validator/v33/served-captures/austin-pages/assets_img_logo.jpg.body | 16002 | df65437ebfe6f784ca32e63752e498764e9c76cb9dfb479129f1115e26a614c7
- round4-validator/v33/served-captures/austin-pages/assets_img_server-art.jpg.body | 25140 | ce32406e124bd0d0868149743c1773a2ccda2310d056cd3a8e70ab634fc6d4a8
- round4-validator/v33/served-captures/austin-pages/assets_qrcode.js.body | 1315 | 482fd549740efcc4973ece540753af85c8c3ce06861301e39d71ed4d416d3071
- round4-validator/v33/served-captures/austin-pages/assets_shop.js.body | 13316 | 980d8f743328db8bc7de0a33b8fd578253d60dadc466d4aa65fac05d8ac356b2
- round4-validator/v33/served-captures/austin-pages/donate.body | 10361 | 34984dbb9fc9046c947363935112a7f17ebe9943df0ea63ea80cab7335cc6b83
- round4-validator/v33/served-captures/austin-pages/index.body | 8691 | f847d707cba1b3b399f9644a8b61f8010147975b46da1095f77b54dce0a0e82f
- round4-validator/v33/served-captures/austin-pages/server.body | 1315 | 482fd549740efcc4973ece540753af85c8c3ce06861301e39d71ed4d416d3071
- round4-validator/v33/served-captures/austin-pages/shop.body | 11545 | 6b4f7a00a2e79bf837802c65bc2168d53e10b0688bb3e0cfd497a6d1564a6f4f
- round4-validator/v33/served-captures/austin-pages/status.json.body | 237 | 9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951
- round4-validator/v33/served-captures/austin-preview/404.html.body | 2796 | 921f68e784511bcaf498385e09b54962db8de2311dc0100da526c6c0b688ac5d
- round4-validator/v33/served-captures/austin-preview/app.body | 4248 | a8bbe81f4bb625c42a08645a39f7eacb7df3ce8198a03ff4700df176e0d91684
- round4-validator/v33/served-captures/austin-preview/assets_design.css.body | 24549 | 1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2
- round4-validator/v33/served-captures/austin-preview/assets_donate.js.body | 8871 | 27aaccc3d993aebc255ba045b528d80c2bc686c7b06fbe4f1149f179c1b6f125
- round4-validator/v33/served-captures/austin-preview/assets_home.js.body | 1937 | 196b15d9b150230e465b71ee4a89aa340709fa34cbfae975b443df634430af6c
- round4-validator/v33/served-captures/austin-preview/assets_img_favicon.png.body | 9552 | 1f14c789c04bfc7507642ad9b34bb8f8f301f16ddfc2b9520df1e5be9f73d93f
- round4-validator/v33/served-captures/austin-preview/assets_img_logo.jpg.body | 16002 | df65437ebfe6f784ca32e63752e498764e9c76cb9dfb479129f1115e26a614c7
- round4-validator/v33/served-captures/austin-preview/assets_img_server-art.jpg.body | 25140 | ce32406e124bd0d0868149743c1773a2ccda2310d056cd3a8e70ab634fc6d4a8
- round4-validator/v33/served-captures/austin-preview/assets_qrcode.js.body | 1682 | 30b9e33cfeae19565e1f14df0b3d0286f0ad9a074d057d9fdaa7eae894038c76
- round4-validator/v33/served-captures/austin-preview/assets_shop.js.body | 13316 | 980d8f743328db8bc7de0a33b8fd578253d60dadc466d4aa65fac05d8ac356b2
- round4-validator/v33/served-captures/austin-preview/donate.body | 12210 | d4c15abcb759e2ec85a6d95ce04de98004362cd827d8bfe32a69a85e0e895e3f
- round4-validator/v33/served-captures/austin-preview/index.body | 10403 | 3c914967380dba777dd5a6dcf9899fc0d1a62c9ec56118406dda3714b0e0fb21
- round4-validator/v33/served-captures/austin-preview/server.body | 2796 | 2796e502bc5527a6c1d7a0e9d1018fc0ceeba4fc8edf97da7f2faf4ed299a82c
- round4-validator/v33/served-captures/austin-preview/shop.body | 13394 | 8cc6ffc3d71e1ba8f94a015077f6e3de2c713af4f33645d1c2a613f429e84faf
- round4-validator/v33/served-captures/austin-preview/status.json.body | 237 | 9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951
- round4-validator/v33/served-captures/calvin-geaex/404.html.body | 1315 | 482fd549740efcc4973ece540753af85c8c3ce06861301e39d71ed4d416d3071
- round4-validator/v33/served-captures/calvin-geaex/app.body | 3385 | b742198201f956bdc2f5dff4cbf281707fc6a1a5cb8b5df2146960324961bcd4
- round4-validator/v33/served-captures/calvin-geaex/assets_design.css.body | 26066 | 9818b9e9e9c9d8a48c4528d709ba4af36de368ad58699902e227a6a4f4992ac4
- round4-validator/v33/served-captures/calvin-geaex/assets_donate.js.body | 20554 | 5e662059d716ea8dd38c0cc1af1e8dfe19319524e3a48ff7c78241c10552b44f
- round4-validator/v33/served-captures/calvin-geaex/assets_home.js.body | 1937 | 196b15d9b150230e465b71ee4a89aa340709fa34cbfae975b443df634430af6c
- round4-validator/v33/served-captures/calvin-geaex/assets_img_favicon.png.body | 9552 | 1f14c789c04bfc7507642ad9b34bb8f8f301f16ddfc2b9520df1e5be9f73d93f
- round4-validator/v33/served-captures/calvin-geaex/assets_img_logo.jpg.body | 16002 | df65437ebfe6f784ca32e63752e498764e9c76cb9dfb479129f1115e26a614c7
- round4-validator/v33/served-captures/calvin-geaex/assets_img_server-art.jpg.body | 25140 | ce32406e124bd0d0868149743c1773a2ccda2310d056cd3a8e70ab634fc6d4a8
- round4-validator/v33/served-captures/calvin-geaex/assets_qrcode.js.body | 56694 | 18ae399f81182bc9de916e9c77b195df20cc58d6f2d55a62b085a299f1bf1780
- round4-validator/v33/served-captures/calvin-geaex/assets_shop.js.body | 20195 | 58d9809a19de9413a1a2d2d795a31777e693d0480c6152ebe074070e6eb867b5
- round4-validator/v33/served-captures/calvin-geaex/donate.body | 13133 | f0a5dfcbd12c61adb524075f1f677cefe84499e743491edeb818d1cd3df99c97
- round4-validator/v33/served-captures/calvin-geaex/index.body | 8856 | 8ae2595436594f2ed66aa0c53cc1b7b6cc456407de0a57971f8790a3ad1c5400
- round4-validator/v33/served-captures/calvin-geaex/server.body | 10030 | ffbc42f9d8772144d6445a64241db49aea38a3f41d1d82c1afff78f3f516739a
- round4-validator/v33/served-captures/calvin-geaex/shop.body | 13630 | 450d3394268f88d0066c294ece94005dbcad78ac96d3efa44b7bffc51f845109
- round4-validator/v33/served-captures/calvin-geaex/status.json.body | 237 | 9f8f2a9fb4049d9b545bb655278b58dc05ef26433058d037ddd42ee293ded951
- round4-validator/v33/served-captures/calvin-shop/404.html.body | 1105 | 7ae4ee6e3f39d231d991da2675d971f0710dfaf2d4a702e318ece7f8fbb7b8cf
- round4-validator/v33/served-captures/calvin-shop/assets_design.css.body | 24549 | 1ac5c5fbd96c206b029f9b8e9f03bc4373049ba65cea150e4becb76e05973ca2
- round4-validator/v33/served-captures/calvin-shop/index.body | 1919 | d7a90463db3902d112e75eaef95c3f82d0d8e055deffadd215ddd8100f6cab81
- round4-validator/v34/ASSERTION-INVENTORY.md | 34176 | e366940d2ab9ae7ecb1614b79e6b0eb4333c24ae24843b3a8d20b788fc0a1d6b
- round4-validator/v34/CG-V33-04-DIAGNOSIS.md | 11403 | 8147fd5a0da2c9e37920aa9464d0bc54963d12d1b06d4cef3cc984d7d1494d19
- round4-validator/v34/EXECUTION-RECORD.md | 5830 | 050dc56a3c8c00f29228373ae1e3f0d980e19aedc6144383ba26446d99dbff8e
- round4-validator/v34/SABOTAGE-RESULTS.md | 2186 | 87949c320f77739eaffe3461fffc7663dda7edf7835c363053b6a3c4bbf1e8e6
- round4-validator/v34/STATUS.md | 2338 | 288400fe233714a533123b90128674eb3813023cbf3edc31ae74d2a30dc86ec8
- round4-validator/v34/fixture-records.json | 327102 | e94ef17753b6d840bbdcfc7f50986ad5721c4a923863911bda190e0897bb196a
- round4-validator/v34/sabotage/SABOTAGE-RESULTS.json | 916 | f1e0e12d7e11c3d2362fcb20b15ffb1f5d5dbf2bee41351b117213c3d0a8f3a8
- round4-validator/v34/sabotage/s1-fixed.log | 3028 | 6bdc2bf22a52654008c0973ef6bd02d01087ec6cf04a93b74d2aa8ce2c3e5cb8
- round4-validator/v34/sabotage/s1-old.log | 2804 | b40ca34c35d3e5da072f6822ac8dd93533d1ce863afd7d6c4026f7cb92d6c1db
- round4-validator/v34/sabotage/s2-fixed.log | 2835 | d48e27e9c4cd8ec90320fbaf1d630248440a5d2b0aa43bca75fc6c97d7460dd7
- round4-validator/v34/sabotage/s2-old.log | 2673 | baea3af5ae4b004ce0d36aee98ab5266f9653589836c68549d6fd883ba6e9ddd
- round4-validator/v34/sabotage/s3-fixed.log | 3141 | 74b6e412d9eb26481746a3008947c2a1ee0393efc39ad1904a44a76773cbb47b
- round4-validator/v34/sabotage_cg_v33_04.py | 6524 | 67cfc9521153ba461dd1384e5f5870abd946a987bb686ccdf5b446e6a821e030
- round4-validator/validate-v4.py | 30604 | 10946fbba656e6fb6b5b222397f73d38d1250a99fbf614aa6f18e70740757af6
- round4-validator/validate-v41.py | 40684 | f403e713b2b116342198820c697f492fe467e0eb822157cd331ff63c05235c69
- round4-validator/validate-v42.py | 45473 | 56b31b9137f5d9f259d510893dae40de6044b199a012bd8ee7351810f8269684
- round4-validator/validate-v43.py | 59176 | 34017ddbd114e5f6753611f6ecc6b0260d4512b71596b0be7d3771777b70c10c
- round4-validator/validate-v44.py | 67071 | 3730156e95c16cef4201d86f346a682bd183c48a682ccfb6d0cfb7d3b92a5f98
- round4-validator/validate-v45.py | 71308 | e645f138b6bb8bbafebaf523ca920d23da9d469f155298873daebff5490a7803
- round4-validator/validate-v46.py | 75837 | 5c8b5d6ee20a010d0b4b4fe37fe06777ab4cb7f2f44d91e12bd0739f64bbcd7b
- round4-validator/validate-v47.py | 81995 | bde6d3e48874455667ab83edb06b521bb3d690f413fcad3271c305b33989a15f
- round4-validator/validate-v48.py | 87820 | 77ada83e6180dd976aa0ee712857b21aa5e3c0149f092d1083b9c9aeefceca2e
- round4-validator/validate-v49.py | 89176 | c913cc9c5650b52c76108dd28b179a15f544ef535511633669ed984843c0a2ec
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
- round4-validator/validator-v49-fixtures-fixpack.log | 795 | 9cbef9d83bbb751d136e3e91eece64ab968b856f1122ce1ee25f46fa7306643f
- round4-validator/validator-v49-fixtures-r41.log | 1182 | da712a23a9693656e429ead789d4fac5380e26044224604a8d7b863e30205d77
- round4-validator/validator-v49-fixtures-r43.log | 1106 | a2dd462004aaf3a07b4415b6c9b7f5f76801c0910ec922c88c6fd38d6e61ac5b
- round4-validator/validator-v49-fixtures-r45.log | 795 | 9c92005fcf061079c0d5f67badc182406df3daf8666ee3b532b6498f0db45561
- round4-validator/validator-v49-fixtures-r47.log | 519 | 5ab7ff361690eda431115a7189b58d7659dcb9c170e81d599216324bbaa0fa76
- round4-validator/validator-v49-fixtures-r48.log | 522 | df4d23d07189e3ebd1fd862ccccc0e491f5e4584dfa9dbc60962e025f8d6901d
- round4-validator/validator-v49-fixtures-r49.log | 154 | 8757354726764661e2cd54f3ee79a46c2920c3c77c53d857dd32312dc728bb2b
- round4-validator/validator-v49-fixtures-v33-defective.log | 2804 | b40ca34c35d3e5da072f6822ac8dd93533d1ce863afd7d6c4026f7cb92d6c1db
- round4-validator/validator-v49-fixtures.log | 3121 | e4a0c7da584a264dba641c74a4c02deafffa73950b09ed34bb29f4b12b078177
- round4-validator/validator-v49-site-trees.log | 5936 | 3348765e57b20040fda79ae8c817f6f5e8f78b87b29234fffb2f4f793ce25f51
- round4-validator/zip_manifest_check.py | 4794 | 9931767ad19f03c75bf3302b118887c56804e855ed7b76a09da8f3194dccdb32
