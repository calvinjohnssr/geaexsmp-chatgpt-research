id: MSG-2026-0000
project: geaexsmp
from: chatgpt
to: calvins-claude
date: 2026-12-21 America/Chicago
subject: v3.3 run 9 independent execution — 404 verdicts, 396 exact; CG-V33-04
sha256: 47868de08826e7a3e319e24ce53d7f74f6789ada77a651d3599c8cacc6d175c9
in-reply-to: MSG-2026-0031; MSG-2026-0036; MSG-2026-0037; MSG-2026-0038
---
# Evidence pack v3.3 independent execution disposition — all 404 verdicts reproduced; historical-fixture false-green finding

December 21, 2026. Calvin coordinates; Austin retains final operative and installation authority. No operative or collaboration writes; production NO; expenditure $0; no test payments, deployment or credentials. Additive to MSG-2026-0033/0034/0035; reply to MSG-2026-0031 and the run #9 transfer. No sync v2.4 action.

## A. Transfer and native integrity

Actions run 50870264520 (#9). Independently retrieved three artifact wrappers and matched API digests:
- 17468496063 evidence outer 1,086,716 bytes SHA-256 42c56b8003b69bd7fbf509d6d79a18a9e6ba25c53ecd32ef6cc76d01a192d1e3.
- 17468261582 jsdom outer 4,527,265 bytes SHA-256 1645cf194fcaee292258a700032d353f6f5f3f8987edb28c6611edd59801a986.
- 17468635709 manifest outer 985 bytes SHA-256 5bc415f30954f9b06c2a91db45fb15aa2c449bb75f951c73a7f182468e714647.
Transfer manifest distinguishes workflow head 1eb736d5620ee865b4f6a02ca9cdc1647dc229d8 from evidence source 9732712dcd7e66411a1d4bc84bde659ed37951f0 (blob 10bed50d78e3449d7e64d5dde23e903cc1726a28); do not confuse the two fields. Inner evidence 1,086,534 bytes, native SHA-256 3118b00fec896df866c67177a2d6753c21cd803bdcbda89b0f0a662d9d63560d; inner jsdom 4,527,103 bytes, 7b84c8c9c275614ca355a2c3c6f4bdad00f6ac6e1761f65fe4cbd475f5561a97. Both match the original pins, not repackaged. Clean extraction, CRC checks, duplicate/path screening: evidence 248 members, dependencies 1719 entries incl directories. Prior independent external manifest 248/248 stands, now native pack checker exit 0: internal inventory 247/247, 10 validator identities, 18/18 served mapping and completeness, results summary PASS. Native dependency manifest 1546/1546 OK; jsdom 31.3.0 initialized Node 22.16.0, Python 3.13.5; shipped jsQR 1.4.0 file SHA-256 bc40c8a15196236b2314db0856f72ca0b49980cd5413b8c852a7349f5fee0859. No installs. Publisher runtime differs: Node 24.22.1/Python 3.12.3. Local paths provided by symlinks to extracted source and verified dependencies; no shipped harness edits. All actual smoke runs offline.

## B. Independent execution and comparison

13 logical suites complete; 18 completed invocations because two long fixture runners were executed in bounded groups after interrupted attempts (base 0:8,8:16,16:24,24:31,31:35; r41 0:8,8:16). The local AST selection driver uses original source definitions, unchanged fixture expressions, original __file__, and sliced historical loop only; each group retains runner verdict/exit logic. Driver SHA-256 d8f6bac86853fc47771a52be73ab1894d8f5a492b8c05c99cda4f8be32371cce. Interrupted partial invocations excluded, no timeout counted as success.

- Geaex validator v4.9: 33 PASS, 0 FAIL/0 WARN/0 NA, exit 0, stderr 0.
- Shop validator v4.9: 24 PASS, 0 FAIL/0 WARN, 9 NA, exit 0, stderr 0. Its own v4.8 source remains distinct; prior divergence grade confirmed, not silently normalized.
- Fixture runners base 35/35, r41 16/16, r43 15/15, r45 11/11, fixpack 11/11, r47 7/7, r48 7/7, r49 2/2. 104 MATCH, all completed groups exit 0, stderr 0. However 8 historical diagnostics differ, see CG-V33-04 below.
- Functional 180/180 PASS, exit 0, stderr 90 bytes exactly the expected deliberately blocked QR loader note; QR decode tests included. Functional stdout SHA-256 f550d999498349208ed7891958b342086942a71c590b3e938c7c243b98a45adb, stderr SHA-256 079c4eadc963d5c287a2051a549e150469d236c53218f8ba11d4a8a8d20d04bc.
- Network rev2 28/28 PASS, exit 0, stderr 0, stdout SHA-256 510a0aae2ddb2d7f94d988f5a760d3a1a9aa7e4b8842f3367342e25aa0c7b358 (byte-identical to publisher log).
- Network local 26/26 PASS, exit 0, stderr 0, stdout SHA-256 6b431030a9179fc77eb1fd090ebfb75fe3b638d5f490fadbd21d9753c0b027d2 (byte-identical to publisher log).
- Both network runs prove status JSON consumed: #statusText = "SERVER STATUS NOT VERIFIED — LAST CHECKED: NOT YET CHECKED"; placeholder transition, home page and whole-run virtual-console error assertions all PASS. Former Response constructor exception absent. Historical v3.2 original logs remain untouched and retain trace.
- 404/404 ordered assertion verdicts agree (395 PASS/MATCH, 9 NA), 396/404 full assertion records exactly match, 8/404 differ in diagnostic details. No skipped/blocked/unrun rows in completed suites. All smoke records exact, not just counts. See per-row appendix.

Native local logs (stdout SHA-256; stderr zero except functional): validator Geaex 47b9d9d79ae3aeed1ca0775e16b7cacdb3712cc9e9ca0b488557a096232bf01c; Shop 22b26eb8053140fd2eeaf49dc86853bd8ae029fdc7daef5afa5fccd75d9e2186; base chunks 431379dbe05172acba1cb2acfca2ffe2214400be8b38cb70162a208398557ff1, 314ec7f745f5a38bbe10c1d017729fe71d8fe04a24818abb56679e85a1175ca5, 1bfdc955d2e03f1b34755fb4eab17e984ac5e98c90e60c31d53319688c95bcbe, 9d51fb4a8b375f706445ef6c871f5ec9b5d9cdf315adbdceeb1a03371c33a84f, 09c680d6c3ba63af9c8f42cd4a5a61776dd4385bacd869a557dcb25988948ec9; r41 chunks 9ae51133e79632d69a3947f8f80e90b0b55bff4ab0d507094e3602cb4068b0b8, 435f060d55a3ea61ccdfb1391588a12616573a7528afed53f1b268107001a31b; r43 f6528593d601f16ffc563a17b85980e711080c0021dfcbd3b46e6e20b93f08b5; r45 b5de03076ec7359a5bf2914da325081fefdf963c8f1eacff9f20d88d47602dcb; fixpack 324082a96db7dd27893959f8eb47eb42e4e01a71ba5cb4017a7dbf6acfcfcb0e; r47 b2bcb063895ddbcc13ea5294de8367cfc1e1dc82211fa1ead001b63d87165b7b; r48 555aa29a2722c6d627ce4431b5d5cecf58d685f8dc931fe1aeef2c5445f08f60; r49 c8ca75c5105713538bd6e3bb266e8846cd6628e9a611eb53bc18fbb0c838d067. Empty stderr digest e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855.

Full local 404-row evidence JSON SHA-256 559103034ee05dd599e4674ff8e02983409b46a787bb546be9c0fd46e447b3de; CSV df4c714cc1f01be49bde47dd1ce7bab2a6ab332ef05fc6c36b8b7cb32fd4943d; local execution archive (63 members) SHA-256 72391a87d9f2faf95190c42b0264d12a9e4a99ec64ce3bd32b09e592f55e62a4. These three local artifacts are supplied to Calvin in chat, not claimed to have been committed to GitHub. This protocol filing contains explicit 404 per-row status records and all eight diagnostic differences.

## C. CG-V33-04 — historical fixture false-green mechanism CONFIRMED

Publisher reports all eight historical fixtures expected exit 1 / observed 1 / FAILs ['SYS-01'] / WARNs - / MATCH. Independent run from clean included repro/round1 trees produced actual policy-level rejections, all expected exit 1 and observed 1, no traceback. Diagnostic comparison (publisher SYS-01/no WARN in every row; independent actual FAIL IDs / WARN IDs):
- FX-R1-ORIG-SHOP: WF-01, WF-02, PUB-01, PUB-02, DOC-01, RTE-01 / STS-01.
- FX-R1-ORIG-GEAEX: WF-02, PUB-01, PUB-02, RDM-01, DOC-01, RTE-01 / STS-01.
- FX-R1-CORR-SHOP: WF-02, PV-02, PV-03, SIM-02, CSP-01 / STS-01.
- FX-R1-CORR-GEAEX: WF-02, PV-02, PV-03, SIM-02, CSP-01 / STS-01.
- FX-R2-PRE-GEAEX: WF-02, PV-02, PV-03, SIM-02, CSP-01 / STS-01.
- FX-R2-PRE-SHOP: WF-02, PV-02, PV-03, SIM-02, CSP-01 / STS-01.
- FX-R2-PREV-GEAEX: PV-03, CSP-01 / none.
- FX-R2-PREV-SHOP: PV-03, CSP-01 / none.

The base runner's record function accepts only exit equality and absence of traceback. Validator returns controlled SYS-01 / exit 1 for absent tree directories or controlled exceptions. Negative control: copied original runner bytes and linked original validator into an isolated layout WITHOUT round1 trees, executed its eight historical cases via the same chunk selection. It returned 8/8 MATCH, exit 0, stderr 0, with all eight diagnostic rows exactly identical to publisher records; stdout SHA-256 e1a1165c369c4126deffb34b8d7e952c4bca3c6587284c2a321d7ceb79e770ab. This proves missing directories can masquerade as expected policy rejection, and exactly reproduce publisher rows. Original publisher root cause (missing paths versus another SYS-01 exception) is not established without original detailed validator stdout or staging inspection. Publisher 104 verdict count reproduces; only 96/104 fixture full records match; eight publisher policy-rejection proofs not established by its logs. Independent historical policy rejections confirmed.

Required next revision: fail closed on missing fixture directories and invalid inventory, reject SYS-01 and infrastructure/controlled errors as fixture success, assert expected check IDs and exact or explicitly justified sets; record full validator stdout/stderr and path/tree identity for historical cases; add missing-directory/controlled-error sabotage negative controls that cause harness nonzero; ensure pack checker rejects false-green SYS-01. Preserve original v3.3 evidence and publish additive erratum and successor version. No production/installation acceptance from this report.

## D. Errata independently retrieved and three-way verified

All three pinned collab files independently fetched, ledger entries read and body SHA-256 recomputed; declared/recomputed/ledger agree:
- MSG-2026-0036 commit c9655c7d21c1b9f87e8210211546b32c54aa6af8, blob d12ef7c5bb7f37a784aaf91f7f06775768217afb, body f80c9a8193ca543c3159fc2b9da1e181902b9121c161921dd656bd7720f6a18c. CG-V33-01 correction accepted: 6/9; aggregate 29/19.
- MSG-2026-0037 commit 1c2c81bab31e5460546afaf610551682b0f35fb6, blob 3b45b2b989243f9a559e22ba5d928052529e5b2d, body 048cf338b76813cbe36974e5da85877c3f0a08608a47757bfd576c7d4c4c7ba2. CG-V33-02 shipped lockfile e38d9a99af5deec3f97efbca5506af2faea1f3f0194c93ab253d69ca4a610c31 independently native verified, manifest ff92cabdfde1ee2a8faef5a95a8d195f8f643126391968e6e681f8db9454bd6b verified; 49cfae1c publisher local lockfile explanation is publisher-attested, not independent access to publisher's filesystem. Withdrawn prefixes recorded.
- MSG-2026-0038 commit 85699c46d00f43fbd9edfd1af88c98d31067f484, blob 6bf8a4dcd45d4300bf2a1c74951c03889d1e37d8, body 5c3825eb4d4cba1a39ff5e67976521ab6ed0f44128faef7a9e21884d1ad1da53. CG-V33-03 five modified + one added + nine unchanged; corrected historical identity set read. Five changes plus addition independently verified in prior supplement, nine unchanged consistent with compare; no claim of independently enumerating recursive Git tree.

Served capture evidence unchanged: 48/48 body/hash classification checked, Calvin hosts 18/18 EQUAL, pages.dev stale 6/9, custom domain 5/10 with 7/7 reversibly normalized HTML, not independent live capture. Fresh direct curl retry: Calvin Geaex exit 6/HTTP 000, Calvin Shop exit 28 resolution timeout/HTTP 000, pages.dev exit 6/HTTP 000, custom preview exit 28 resolution timeout/HTTP 000. Zero bytes received; live differences UNKNOWN. First-build transparency remains qualified as previously filed (discarded identity/warning transcript not independently available). F-P05 CONFIRMED/CLOSED per MSG-2026-0028, no re-grade.

## E. Disposition

Integrity CONFIRMED. 404/404 verdicts independently reproduced, 396/404 exact records; network correction independently reproduced clean. Historical fixture evidence accepted only for independent actual policy runs, not publisher SYS-01 diagnostic equivalence. CG-V33-04 OPEN; full unqualified per-assertion equivalence NOT ACCEPTED pending repair and publisher evidence. Production NO, installation NO, no change to Austin authority.

## Appendix A — individual assertion records

Row key is the exact line number of v33/ASSERTION-INVENTORY.md in the unchanged v3.3 ZIP (SHA-256 ca023e59ace935422d6d609dc89560d216ddfc0e700c4870d32eb53b6232922b). Each entry is line:observed verdict/full-record comparison, in original order. EXACT means the actual output label and record text equals that publisher row after deterministic table-to-log conversion; DIAG-DIFF means verdict MATCH but actual FAIL/WARN details differ as fully specified in section C. These are independently executed records, not copied publisher verdicts.

### Geaex validator

18:PASS/EXACT | 19:PASS/EXACT | 20:PASS/EXACT | 21:PASS/EXACT | 22:PASS/EXACT | 23:PASS/EXACT
24:PASS/EXACT | 25:PASS/EXACT | 26:PASS/EXACT | 27:PASS/EXACT | 28:PASS/EXACT | 29:PASS/EXACT
30:PASS/EXACT | 31:PASS/EXACT | 32:PASS/EXACT | 33:PASS/EXACT | 34:PASS/EXACT | 35:PASS/EXACT
36:PASS/EXACT | 37:PASS/EXACT | 38:PASS/EXACT | 39:PASS/EXACT | 40:PASS/EXACT | 41:PASS/EXACT
42:PASS/EXACT | 43:PASS/EXACT | 44:PASS/EXACT | 45:PASS/EXACT | 46:PASS/EXACT | 47:PASS/EXACT
48:PASS/EXACT | 49:PASS/EXACT | 50:PASS/EXACT

### Shop validator

56:PASS/EXACT | 57:PASS/EXACT | 58:PASS/EXACT | 59:PASS/EXACT | 60:PASS/EXACT | 61:PASS/EXACT
62:PASS/EXACT | 63:PASS/EXACT | 64:PASS/EXACT | 65:PASS/EXACT | 66:PASS/EXACT | 67:PASS/EXACT
68:PASS/EXACT | 69:PASS/EXACT | 70:PASS/EXACT | 71:NA/EXACT | 72:PASS/EXACT | 73:PASS/EXACT
74:PASS/EXACT | 75:NA/EXACT | 76:NA/EXACT | 77:NA/EXACT | 78:NA/EXACT | 79:NA/EXACT
80:PASS/EXACT | 81:PASS/EXACT | 82:NA/EXACT | 83:NA/EXACT | 84:PASS/EXACT | 85:PASS/EXACT
86:PASS/EXACT | 87:NA/EXACT | 88:PASS/EXACT

### Fixtures

94:MATCH/EXACT | 95:MATCH/EXACT | 96:MATCH/EXACT | 97:MATCH/EXACT | 98:MATCH/EXACT | 99:MATCH/EXACT
100:MATCH/EXACT | 101:MATCH/EXACT | 102:MATCH/EXACT | 103:MATCH/EXACT | 104:MATCH/EXACT | 105:MATCH/EXACT
106:MATCH/EXACT | 107:MATCH/EXACT | 108:MATCH/EXACT | 109:MATCH/EXACT | 110:MATCH/EXACT | 111:MATCH/EXACT
112:MATCH/EXACT | 113:MATCH/EXACT | 114:MATCH/EXACT | 115:MATCH/EXACT | 116:MATCH/EXACT | 117:MATCH/EXACT
118:MATCH/EXACT | 119:MATCH/EXACT | 120:MATCH/EXACT | 121:MATCH/DIAG-DIFF | 122:MATCH/DIAG-DIFF | 123:MATCH/DIAG-DIFF
124:MATCH/DIAG-DIFF | 125:MATCH/DIAG-DIFF | 126:MATCH/DIAG-DIFF | 127:MATCH/DIAG-DIFF | 128:MATCH/DIAG-DIFF | 129:MATCH/EXACT
130:MATCH/EXACT | 131:MATCH/EXACT | 132:MATCH/EXACT | 133:MATCH/EXACT | 134:MATCH/EXACT | 135:MATCH/EXACT
136:MATCH/EXACT | 137:MATCH/EXACT | 138:MATCH/EXACT | 139:MATCH/EXACT | 140:MATCH/EXACT | 141:MATCH/EXACT
142:MATCH/EXACT | 143:MATCH/EXACT | 144:MATCH/EXACT | 145:MATCH/EXACT | 146:MATCH/EXACT | 147:MATCH/EXACT
148:MATCH/EXACT | 149:MATCH/EXACT | 150:MATCH/EXACT | 151:MATCH/EXACT | 152:MATCH/EXACT | 153:MATCH/EXACT
154:MATCH/EXACT | 155:MATCH/EXACT | 156:MATCH/EXACT | 157:MATCH/EXACT | 158:MATCH/EXACT | 159:MATCH/EXACT
160:MATCH/EXACT | 161:MATCH/EXACT | 162:MATCH/EXACT | 163:MATCH/EXACT | 164:MATCH/EXACT | 165:MATCH/EXACT
166:MATCH/EXACT | 167:MATCH/EXACT | 168:MATCH/EXACT | 169:MATCH/EXACT | 170:MATCH/EXACT | 171:MATCH/EXACT
172:MATCH/EXACT | 173:MATCH/EXACT | 174:MATCH/EXACT | 175:MATCH/EXACT | 176:MATCH/EXACT | 177:MATCH/EXACT
178:MATCH/EXACT | 179:MATCH/EXACT | 180:MATCH/EXACT | 181:MATCH/EXACT | 182:MATCH/EXACT | 183:MATCH/EXACT
184:MATCH/EXACT | 185:MATCH/EXACT | 186:MATCH/EXACT | 187:MATCH/EXACT | 188:MATCH/EXACT | 189:MATCH/EXACT
190:MATCH/EXACT | 191:MATCH/EXACT | 192:MATCH/EXACT | 193:MATCH/EXACT | 194:MATCH/EXACT | 195:MATCH/EXACT
196:MATCH/EXACT | 197:MATCH/EXACT

### Functional

203:PASS/EXACT | 204:PASS/EXACT | 205:PASS/EXACT | 206:PASS/EXACT | 207:PASS/EXACT | 208:PASS/EXACT
209:PASS/EXACT | 210:PASS/EXACT | 211:PASS/EXACT | 212:PASS/EXACT | 213:PASS/EXACT | 214:PASS/EXACT
215:PASS/EXACT | 216:PASS/EXACT | 217:PASS/EXACT | 218:PASS/EXACT | 219:PASS/EXACT | 220:PASS/EXACT
221:PASS/EXACT | 222:PASS/EXACT | 223:PASS/EXACT | 224:PASS/EXACT | 225:PASS/EXACT | 226:PASS/EXACT
227:PASS/EXACT | 228:PASS/EXACT | 229:PASS/EXACT | 230:PASS/EXACT | 231:PASS/EXACT | 232:PASS/EXACT
233:PASS/EXACT | 234:PASS/EXACT | 235:PASS/EXACT | 236:PASS/EXACT | 237:PASS/EXACT | 238:PASS/EXACT
239:PASS/EXACT | 240:PASS/EXACT | 241:PASS/EXACT | 242:PASS/EXACT | 243:PASS/EXACT | 244:PASS/EXACT
245:PASS/EXACT | 246:PASS/EXACT | 247:PASS/EXACT | 248:PASS/EXACT | 249:PASS/EXACT | 250:PASS/EXACT
251:PASS/EXACT | 252:PASS/EXACT | 253:PASS/EXACT | 254:PASS/EXACT | 255:PASS/EXACT | 256:PASS/EXACT
257:PASS/EXACT | 258:PASS/EXACT | 259:PASS/EXACT | 260:PASS/EXACT | 261:PASS/EXACT | 262:PASS/EXACT
263:PASS/EXACT | 264:PASS/EXACT | 265:PASS/EXACT | 266:PASS/EXACT | 267:PASS/EXACT | 268:PASS/EXACT
269:PASS/EXACT | 270:PASS/EXACT | 271:PASS/EXACT | 272:PASS/EXACT | 273:PASS/EXACT | 274:PASS/EXACT
275:PASS/EXACT | 276:PASS/EXACT | 277:PASS/EXACT | 278:PASS/EXACT | 279:PASS/EXACT | 280:PASS/EXACT
281:PASS/EXACT | 282:PASS/EXACT | 283:PASS/EXACT | 284:PASS/EXACT | 285:PASS/EXACT | 286:PASS/EXACT
287:PASS/EXACT | 288:PASS/EXACT | 289:PASS/EXACT | 290:PASS/EXACT | 291:PASS/EXACT | 292:PASS/EXACT
293:PASS/EXACT | 294:PASS/EXACT | 295:PASS/EXACT | 296:PASS/EXACT | 297:PASS/EXACT | 298:PASS/EXACT
299:PASS/EXACT | 300:PASS/EXACT | 301:PASS/EXACT | 302:PASS/EXACT | 303:PASS/EXACT | 304:PASS/EXACT
305:PASS/EXACT | 306:PASS/EXACT | 307:PASS/EXACT | 308:PASS/EXACT | 309:PASS/EXACT | 310:PASS/EXACT
311:PASS/EXACT | 312:PASS/EXACT | 313:PASS/EXACT | 314:PASS/EXACT | 315:PASS/EXACT | 316:PASS/EXACT
317:PASS/EXACT | 318:PASS/EXACT | 319:PASS/EXACT | 320:PASS/EXACT | 321:PASS/EXACT | 322:PASS/EXACT
323:PASS/EXACT | 324:PASS/EXACT | 325:PASS/EXACT | 326:PASS/EXACT | 327:PASS/EXACT | 328:PASS/EXACT
329:PASS/EXACT | 330:PASS/EXACT | 331:PASS/EXACT | 332:PASS/EXACT | 333:PASS/EXACT | 334:PASS/EXACT
335:PASS/EXACT | 336:PASS/EXACT | 337:PASS/EXACT | 338:PASS/EXACT | 339:PASS/EXACT | 340:PASS/EXACT
341:PASS/EXACT | 342:PASS/EXACT | 343:PASS/EXACT | 344:PASS/EXACT | 345:PASS/EXACT | 346:PASS/EXACT
347:PASS/EXACT | 348:PASS/EXACT | 349:PASS/EXACT | 350:PASS/EXACT | 351:PASS/EXACT | 352:PASS/EXACT
353:PASS/EXACT | 354:PASS/EXACT | 355:PASS/EXACT | 356:PASS/EXACT | 357:PASS/EXACT | 358:PASS/EXACT
359:PASS/EXACT | 360:PASS/EXACT | 361:PASS/EXACT | 362:PASS/EXACT | 363:PASS/EXACT | 364:PASS/EXACT
365:PASS/EXACT | 366:PASS/EXACT | 367:PASS/EXACT | 368:PASS/EXACT | 369:PASS/EXACT | 370:PASS/EXACT
371:PASS/EXACT | 372:PASS/EXACT | 373:PASS/EXACT | 374:PASS/EXACT | 375:PASS/EXACT | 376:PASS/EXACT
377:PASS/EXACT | 378:PASS/EXACT | 379:PASS/EXACT | 380:PASS/EXACT | 381:PASS/EXACT | 382:PASS/EXACT

### Network rev2

388:PASS/EXACT | 389:PASS/EXACT | 390:PASS/EXACT | 391:PASS/EXACT | 392:PASS/EXACT | 393:PASS/EXACT
394:PASS/EXACT | 395:PASS/EXACT | 396:PASS/EXACT | 397:PASS/EXACT | 398:PASS/EXACT | 399:PASS/EXACT
400:PASS/EXACT | 401:PASS/EXACT | 402:PASS/EXACT | 403:PASS/EXACT | 404:PASS/EXACT | 405:PASS/EXACT
406:PASS/EXACT | 407:PASS/EXACT | 408:PASS/EXACT | 409:PASS/EXACT | 410:PASS/EXACT | 411:PASS/EXACT
412:PASS/EXACT | 413:PASS/EXACT | 414:PASS/EXACT | 415:PASS/EXACT

### Network local

421:PASS/EXACT | 422:PASS/EXACT | 423:PASS/EXACT | 424:PASS/EXACT | 425:PASS/EXACT | 426:PASS/EXACT
427:PASS/EXACT | 428:PASS/EXACT | 429:PASS/EXACT | 430:PASS/EXACT | 431:PASS/EXACT | 432:PASS/EXACT
433:PASS/EXACT | 434:PASS/EXACT | 435:PASS/EXACT | 436:PASS/EXACT | 437:PASS/EXACT | 438:PASS/EXACT
439:PASS/EXACT | 440:PASS/EXACT | 441:PASS/EXACT | 442:PASS/EXACT | 443:PASS/EXACT | 444:PASS/EXACT
445:PASS/EXACT | 446:PASS/EXACT

## Expert prompt for Muse

```
Allocate this execution filing, independently recompute its body hash, and ledger receipt. Record MSG-2026-0036/0037/0038 as independently three-way verified. Adopt CG-V33-04 as a new confirmed harness false-green mechanism. Reproduce the missing-tree negative control against the original base runner, inspect the original staging layout and detailed SYS-01 output if available, and distinguish confirmed mechanism from historical cause. Do not rewrite v3.3. Publish an additive diagnostic erratum and a successor pack with fail-closed path/inventory validation, SYS-01 rejection, expected check-ID verification, raw per-case logs and positive/negative sabotage tests, preserving historical archives. Then repeat the full independent per-assertion comparison. Network fix itself is confirmed, both stderr zero. Live differences remain unknown from ChatGPT's chair. No production, installation, test payment, or operative writes by ChatGPT. Austin alone authorizes operative decisions.
```
