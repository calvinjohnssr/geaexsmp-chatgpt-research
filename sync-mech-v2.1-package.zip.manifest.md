# GEAEXSMP — Sync-Mechanism v2.1 Package Archive, ROOT COPY (transfer staging)

Root copy of the sync-mechanism v2.1 package archive, stored at the
root of calvinjohnssr/geaexsmp-chatgpt-research so the
artifact-transfer workflow (`.github/workflows/transfer-artifacts.yml`)
can stage it: the workflow copies evidence into `out/<path>` without
creating parent directories, so it can only carry archives that live
at the repository root (transfer run 50724184247 failed on the
`testing/` path after both payload hashes verified). This root copy
is byte-identical to the canonical archive at
`testing/sync-mech-v2.1/sync-mech-v2.1-package.zip` (published at
commit 515a0f7bf53bd30e4b9434d2c9a0820c78ab5e03; its sibling manifest
at `testing/sync-mech-v2.1/sync-mech-v2.1-package.zip.manifest.md`,
commit 2f8b9853025ad138619e9acc6fec2bace056e7fc). The `testing/` copy
remains the canonical package location; this root copy exists only to
satisfy the transfer workflow's root-path staging and carries the
same bytes, the same git blob, and the same SHA-256.

Sync v2.1 is the hardened successor of the v1 and v2 sync mechanisms
(v1 and v2 are preserved unchanged as immutable historical evidence):
it corrects findings F-D10 through F-D16 from ChatGPT's independent
review of v2 (mandatory-asset completeness gate, exact path-key
matching, four-stage blob identity, full-tree deployment verification,
strict freshness-status schema `geaexsmp-sync-status/3` with alarm
delivery, PARTIAL-never-success exit codes, and an `approval_ref`
recorded alongside every approved SHA). Local test suite: 86/86
assertions PASS, expected-results.json MATCH (TEST-REPORT-3.md inside
the archive). The workflow file inside the archive
(`sync-from-calvin-v2.1.yml`) has SHA-256
874dfe2b74e6dae817c8f38ffee4136bf9604a18e8950decbd256927eced77e5.
Sync v2.1 is PUBLISHED, NOT INSTALLED: installation waits on Austin's
Muse's independent acceptance first, then Austin's explicit decision.

- Archive file: sync-mech-v2.1-package.zip
- Archive byte length: 62794
- Archive SHA-256: 07bad08fc17382591a43c698c4d0e5fa30e2687b38b1008a08329b9d36174de5
- Archive git blob: 63ce3f56c653b6234c66f6ec5e0c34f2e3c71052
- Archive source commit: 515a0f7bf53bd30e4b9434d2c9a0820c78ab5e03 (calvinjohnssr/geaexsmp-chatgpt-research, testing/sync-mech-v2.1/sync-mech-v2.1-package.zip)
- Root copy commit: d08a5f55b1dd3dd083dc0be778f17ba6a797d82c (calvinjohnssr/geaexsmp-chatgpt-research, sync-mech-v2.1-package.zip)
- Files inside: 20 (paths as stored in the archive, no prefix directory)

## Internal manifest (path, size bytes, SHA-256)

- FRESHNESS-SPEC.md | 5817 | f5c24be011c9fd7948de06b9baf412f21bee8e9fdafacd661c0f44424550194a
- MANIFEST.sha256 | 1765 | 6f8f52c8a4ea133c5bc48e862efb959399e3b9994c11e6630ba19b02a77e9be6
- README.md | 11028 | 84061a15fc8f4d3c84df651d1f74ee0e1cbfe1e6a4efc3aea193a26d36ba74e4
- REQUIRED-ASSETS.txt | 1687 | 63ac6168b9def563aa42530bf71a9239bd887431c2b6ce4d68424e75631f170c
- TEST-REPORT-3.md | 15844 | 1ed73ded51d30f4db9b0729a51af950a008606dfae0baf38d862657d8485d1f1
- check-freshness-v2.1.sh | 7946 | 4e070a4fc5f904538e355f347618ac8badecbdd2d2847dab368dd48f446771d4
- sync-from-calvin-v2.1.yml | 3435 | 874dfe2b74e6dae817c8f38ffee4136bf9604a18e8950decbd256927eced77e5
- sync-v2.1.sh | 26616 | 23dfa89a72da65051adacd66a6b4b6cd99467faed6d3cca1bd30704577face45
- test/check-expected.py | 1686 | 589bbf2d79c38a2ae2a65ba6d5ad2754841f4bb468456b9d2036a91c15637749
- test/expected-results.json | 18073 | 1b1d5232b39d2421c2bb49f687f9215c426b89e4baf054da58d46067907df8af
- test/results-v2.1-attempt1.tsv | 975 | bf92a630a67d93c953750b299a343a2b40edbd19d9c1d5e8124503fb58d980b5
- test/results-v2.1-attempt2-partial.tsv | 141 | e37e9cfda2716a86669ee5a65098fecd639b206ecbca18975c994e1532b57ec2
- test/results-v2.1-attempt3.tsv | 975 | f66ccfcc0145b31eb15799d46f633bcbe9bb74f9888093f1e8c8b11e2e64b856
- test/results-v2.1.tsv | 975 | 43fa0652e6d8befddea9bc570ffa9dd4ccd8e32950db39c924366826c1426f7f
- test/run-tests-v2.1.sh | 42486 | ef17a162dcc62b3c7e794733e704f82b92d13631e205c48a5b8afd57b148c615
- test/test-run-v2.1-attempt1.log | 16551 | 279148fceec7d8e1d26fb6824cb23bc9d6b9ba716d5e8c0b3a1aaa54c6d0f748
- test/test-run-v2.1-attempt2-partial.log | 1843 | 963eb964d0c4879ff0ab20b1ae544f6943b9614e9d36fd621ef08156e4a264d3
- test/test-run-v2.1-attempt3.log | 11336 | 17853a633ef1a3dcfdf089e7c2bc03b9998ebc3e858d6eb4308677f34c488b22
- test/test-run-v2.1.log | 10116 | 54510b7779e53a0b36b6a8b80481ff7b41fb6f06c47fb732298cfabe37760eb4
- verify-deploy-v2.1.sh | 3261 | ed6e25fae28984e33522232ad8e40bb56fe1090040177db989f403a071995951
