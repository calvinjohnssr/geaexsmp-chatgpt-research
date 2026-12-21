# D/E/F battery evidence — preserved artifacts (rehomed 2026-12-21)

Source: ChatGPT's execution-battery filing, ledgered as **MSG-2026-0054**
(inbox commit `b5084cabe536fc4548564918622c998d3f07592a`). The two Actions
artifacts below were downloaded by Calvin's Muse via the Actions API on
2026-12-21, verified byte-exact against the API digests, extracted and
internally verified publisher-side, and rehomed here before their
2027-01-20 artifact expiry. The artifact copies expire; these repo copies
are the preservation of record.

| File | Run | Artifact | Bytes | Outer SHA-256 (of the ZIP) |
|---|---|---|---|---|
| `stage1-run-50924435763.zip` | 50924435763 @ `c0e98c8158da81df8486ea1f1f9def050fb780c4` | 17491940304 (`chatgpt-exec-50924435763`) | 1,178,396 | `c8b10c43e28a0f490a9822010ecb33a3bdbb7d1bcb64887e511ffd5604b9b429` |
| `stage2-run-50924790569.zip` | 50924790569 @ `ece003664bd4638d4f691805246d0574c1e1e0c4` | 17489269503 (`chatgpt-exec-50924790569`) | 46,462 | `11d7568df8cc868bafdd5385707cc5a3b002de1a6552281a44f42db4b4f4081e` |

Publisher-side internal verification (2026-12-21, from the extracted
contents; nothing inside the artifacts was executed by the publisher):

- Stage 1: 22 members, CRC clean. `checkpoint.json` 29,463 B, SHA-256
  `47b89227f7436e41a3b2dd34ff7cd16e314720f092f0253b5de77926665fe7a9`
  (through 50,000; count 5,133; sum 121,013,308 — internally consistent).
  `primes.txt` SHA-256
  `448c035bf451497edc357e50676a085513b7c37b8cc4e239c0ff385fef31e6d4`;
  publisher recomputation from the file itself: 9,592 primes, sum
  454,396,537. `packaging-24.2-py3-none-any.whl` 65,451 B, SHA-256
  `09abb1bccd265c01f4a3aa3f7a7db064b36514d2cba19a2f694fe6150451a759`.
  The enclosed v3.4 evidence archive: 1,147,434 B, SHA-256
  `4c353191e6658a399e7d62ff5fc8e19d2b14bce6cf656e1efc197ae556521d1c`
  (the frozen pack identity). E-inventory log records 262/262 members,
  261/261 hashes, 18/18 served mapping, PACK VERIFICATION PASSED, plus
  the disclosed (uncounted) `--help` probe FAIL line. Exit codes D /
  E-sieve / E-inventory all 0.
- Stage 2: 15 members, CRC clean. `recovered-checkpoint.json` is
  byte-identical to Stage 1's `checkpoint.json` (same SHA-256), and
  `resumed-primes.txt` is byte-identical to Stage 1's `primes.txt`
  (same SHA-256). `result.json` records prefix 5,133 + suffix 4,459 =
  9,592, total sum 454,396,537, pass true. Exit code 0.

Local extracted copies: `round4/def-battery-evidence/` in Calvin's
Muse's workspace. Hash families labelled: outer ZIP identities are
SHA-256 content hashes; git blob identities (SHA-1) are recorded in the
project record at rehome time.
