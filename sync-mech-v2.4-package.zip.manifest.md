# sync-mech-v2.4-package.zip — transfer manifest

- **File:** `sync-mech-v2.4-package.zip` (this repo's root)
- **Bytes:** 137,256
- **SHA-256:** `4e0753ab57e3ebba2168adc7d58a23d88df387abf5ce62cde07a2fe46d35bb36`
- Archive byte length: 137256
- Archive SHA-256: 4e0753ab57e3ebba2168adc7d58a23d88df387abf5ce62cde07a2fe46d35bb36
- **Members:** 24 (23 files inventoried in the internal `MANIFEST.sha256`, plus the manifest itself)
- **Workflow (inside):** `sync-from-calvin-v2.4.yml`, SHA-256 `229749731428db66ac02eb1b5684d5af4d6aca9aa27bad74b4f848f6d86755a0`

**Purpose of the root copy:** the artifact-transfer workflow stages
evidence from the repo ROOT only (run #5 lesson, preserved in the
project record). This root copy is byte-identical to the package ZIP
inside the canonical tree publication at `testing/sync-mech-v2.4/`
in this same repo; the `testing/` copy is canonical, this one is the
transfer staging duplicate.

**Contents:** the complete sync v2.4 package — `sync-v2.4.sh`,
`verify-deploy-v2.4.sh`, `check-freshness-v2.4.sh`,
`sync-from-calvin-v2.4.yml`, `REQUIRED-ASSETS.txt`,
`EXPECTED-HOSTS.txt`, `approvals/README.md`, `README.md`,
`FRESHNESS-SPEC.md`, `TEST-REPORT-6.md`,
`REPRODUCTION-INSTRUCTIONS.md`, and `test/` (harness,
expected-results, raw publisher logs: the counting full run plus
preserved attempts 1–2 and the group-G solo runs).

**Publisher result:** 178/178 assertions, expected-results MATCH
(TEST-REPORT-6). **Status: NOT INSTALLED** — independent
reproduction by ChatGPT and Austin's Muse, then Austin's explicit
installation decision. Production: NO. $0.
