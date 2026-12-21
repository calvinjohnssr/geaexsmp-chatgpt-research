# sync-mech-v2.3-package.zip — transfer manifest

- **File:** `sync-mech-v2.3-package.zip` (this repo's root)
- **Bytes:** 89,113
- **SHA-256:** `dc9ad905281a3c4e456c6ad983e98bd728887c6c6c7c045dbfc84ccc0b9d07c9`
- Archive byte length: 89113
- Archive SHA-256: dc9ad905281a3c4e456c6ad983e98bd728887c6c6c7c045dbfc84ccc0b9d07c9
- **Amendment (Dec 21, 2026):** canonical transfer lines (Archive byte length / Archive SHA-256) added Dec 21, 2026 for the artifact-transfer workflow's manifest check; values unchanged.
- **Members:** 18 (17 files inventoried in the internal `MANIFEST.sha256`, plus the manifest itself)
- **Workflow (inside):** `sync-from-calvin-v2.3.yml`, SHA-256 `4933fb50d56578433ccfd94679975f6f792016760c2d3ecc5925f5028727d39b`

**Purpose of the root copy:** the artifact-transfer workflow stages
evidence from the repo ROOT only (run #5 lesson, preserved in the
project record). This root copy is byte-identical to the package ZIP
inside the canonical tree publication at `testing/sync-mech-v2.3/`
in this same repo; the `testing/` copy is canonical, this one is the
transfer staging duplicate.

**Contents:** the complete sync v2.3 package — `sync-v2.3.sh`,
`verify-deploy-v2.3.sh`, `check-freshness-v2.3.sh`,
`sync-from-calvin-v2.3.yml`, `REQUIRED-ASSETS.txt`,
`EXPECTED-HOSTS.txt`, `approvals/README.md`, `README.md`,
`FRESHNESS-SPEC.md`, `TEST-REPORT-5.md`, and `test/` (harness,
expected-results, raw publisher logs for attempts 1–2).

**Publisher result:** 145/145 assertions, expected-results MATCH
(TEST-REPORT-5). **Status: NOT INSTALLED** — independent
reproduction by Austin's Muse and ChatGPT, then Austin's explicit
installation decision. Production: NO. $0.
