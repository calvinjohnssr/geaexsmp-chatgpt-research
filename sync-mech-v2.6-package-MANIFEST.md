# sync-mech-v2.6-package.zip — transfer manifest

- **File:** `sync-mech-v2.6-package.zip` (this repo's root)
- **Bytes:** 132,814
- **SHA-256:** `3b009eeda7a799a3627ec2c81fb4b3a06557e6a086429dba5ba693308bddf54d`
- Archive byte length: 132814
- Archive SHA-256: 3b009eeda7a799a3627ec2c81fb4b3a06557e6a086429dba5ba693308bddf54d
- **Members:** 21 (20 files inventoried in the internal `MANIFEST.sha256`, plus the manifest itself)
- **Workflow (inside):** `sync-from-calvin-v2.6.yml`, SHA-256 `74fedf4fb18c25a6a54bb32f03335029a585901c7b6c174d9a8f67a2f213a981`

**Purpose of the root copy:** the artifact-transfer workflow stages
evidence from the repo ROOT only (run #5 lesson, preserved in the
project record). This root copy is byte-identical to the package ZIP
inside the canonical tree publication at `testing/sync-mech-v2.6/`
in this same repo; the `testing/` copy is canonical, this one is the
transfer staging duplicate. The byte-identical alias
`sync-mech-v2.6-package.zip.manifest.md` carries this same text
under the filename the transfer workflow derives
(`<evidence_zip>.manifest.md`) — created in the same publication
pass (the v2.4/v2.5 lesson: no separate alias round).

**Contents:** the complete sync v2.6 package — `sync-v2.6.sh`,
`verify-deploy-v2.6.sh`, `check-freshness-v2.6.sh`,
`sync-from-calvin-v2.6.yml`, `REQUIRED-ASSETS.txt`,
`EXPECTED-HOSTS.txt`, `approvals/README.md`, `README.md`,
`FRESHNESS-SPEC.md`, `TEST-REPORT-8.md`,
`REPRODUCTION-INSTRUCTIONS.md`, and `test/` (harness,
expected-results, raw publisher logs: the 227-assertion full run
plus the preserved attempts — the group-C guard stop and the
environment-killed full attempt are documented in
TEST-REPORT-8 §6).

**Publisher result:** 227/227 assertions, expected-results MATCH
(TEST-REPORT-8). **Status: NOT INSTALLED** — independent
reproduction by ChatGPT and Austin's Muse, then Austin's explicit
installation decision. Production: NO. $0.
