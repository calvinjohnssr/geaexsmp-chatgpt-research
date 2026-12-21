# sync-mech-v2.5-package.zip — transfer manifest

- **File:** `sync-mech-v2.5-package.zip` (this repo's root)
- **Bytes:** 133,645
- **SHA-256:** `a303530850552ac8d78ce8bbff03d415b729136d800b5541881268526bcad3ac`
- Archive byte length: 133645
- Archive SHA-256: a303530850552ac8d78ce8bbff03d415b729136d800b5541881268526bcad3ac
- **Members:** 22 (21 files inventoried in the internal `MANIFEST.sha256`, plus the manifest itself)
- **Workflow (inside):** `sync-from-calvin-v2.5.yml`, SHA-256 `dcabe8365521df50b8b7e886a8f6acf5b8617973b8fbccbe613072a859a0e1a4`

**Purpose of the root copy:** the artifact-transfer workflow stages
evidence from the repo ROOT only (run #5 lesson, preserved in the
project record). This root copy is byte-identical to the package ZIP
inside the canonical tree publication at `testing/sync-mech-v2.5/`
in this same repo; the `testing/` copy is canonical, this one is the
transfer staging duplicate.

**Contents:** the complete sync v2.5 package — `sync-v2.5.sh`,
`verify-deploy-v2.5.sh`, `check-freshness-v2.5.sh`,
`sync-from-calvin-v2.5.yml`, `REQUIRED-ASSETS.txt`,
`EXPECTED-HOSTS.txt`, `approvals/README.md`, `README.md`,
`FRESHNESS-SPEC.md`, `TEST-REPORT-7.md`,
`REPRODUCTION-INSTRUCTIONS.md`, and `test/` (harness,
expected-results, raw publisher logs: the 216-assertion full run
plus the preserved group attempts — G attempt 1's failure and its
root cause are documented in TEST-REPORT-7 §6).

**Publisher result:** 216/216 assertions, expected-results MATCH
(TEST-REPORT-7). **Status: NOT INSTALLED** — independent
reproduction by ChatGPT and Austin's Muse, then Austin's explicit
installation decision. Production: NO. $0.
