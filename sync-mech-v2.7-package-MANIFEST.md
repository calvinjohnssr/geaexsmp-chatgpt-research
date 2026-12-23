# sync-mech-v2.7-package.zip — canonical manifest

- File: `sync-mech-v2.7-package.zip`
- Bytes: 132203
- SHA-256: `6c54371de949fa1813f6c2e0e90c8876783e5342f350b52983041fc37ccd71e3`
- Members: 19 (archive members, sorted by name; fixed ZIP timestamp 2026-12-22T00:00:00; no directory entries)
- Workflow: `sync-from-calvin-v2.7.yml` (inside the package, sha256 `d0a6fd084907b685182a71708122430d700ee14e9e47a7b7e57466e9c0190a6f`)
- Purpose: F-D38 corrective package for the sync mechanism — the expected-hosts comparison now folds case only through the authority component and preserves path bytes exactly (schema `geaexsmp-sync-status/9`; full suite 237/237 PASS). Independent checking only; installation remains Austin's separate call.
- Contents: the complete sync-mech/v2.7/ tree (checker, sync script, verifier, workflow, specs, TEST-REPORT-9, harness with group J, run logs, MANIFEST.sha256).
- Publisher result: publisher full suite 237 passed / 0 failed (groups B13 M26 N47 C25 X9 R25 G33 H38 I11 J10); independent reproduction pending (ChatGPT).

Canonical contract lines (consumed by the transfer workflow's verifier):

- Archive byte length: 132203
- Archive SHA-256: 6c54371de949fa1813f6c2e0e90c8876783e5342f350b52983041fc37ccd71e3
