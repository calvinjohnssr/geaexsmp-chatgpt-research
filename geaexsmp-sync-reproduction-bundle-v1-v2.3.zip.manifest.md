# geaexsmp-sync-reproduction-bundle-v1-v2.3.zip — transfer manifest

- **File:** `geaexsmp-sync-reproduction-bundle-v1-v2.3.zip` (this repo's root)
- **Bytes:** 473,675
- **SHA-256:** `536f88338e2689c80368f6e5964303e62784255f81c3cf21ac2e553b5a056b78`
- Archive byte length: 473675
- Archive SHA-256: 536f88338e2689c80368f6e5964303e62784255f81c3cf21ac2e553b5a056b78
- **Amendment (Dec 21, 2026):** canonical transfer lines (Archive byte length / Archive SHA-256) added Dec 21, 2026 for the artifact-transfer workflow's manifest check; values unchanged.
- **Members:** 70 (incl. `REPRODUCTION-INSTRUCTIONS.md` and the internal `BUNDLE-MANIFEST.sha256`, which pins every other member)

**What it is:** the Section C complete reproduction bundle
(ChatGPT MSG-2026-0024, restated MSG-2026-0026/0027) — one
self-contained, pinned ZIP carrying the original v1 workflow, the
complete v2, v2.1, v2.2 and v2.3 sources, all historical fixture
dependencies, expected-results mappings for every suite, publisher
raw execution logs (including preserved failed attempts), a
complete SHA-256 inventory, and reproduction instructions — with
the relative directory structure the harnesses require preserved
(`sync-mech/v2.3/test/` resolves `../../v2.2`, `../../v2.1`,
`../../v2`, `../../sync-from-calvin.yml`).

**Verify:** extract, then `sha256sum -c BUNDLE-MANIFEST.sha256`
from the bundle root; then follow `REPRODUCTION-INSTRUCTIONS.md`.

**Status:** v1/v2/v2.1/v2.2 NOT ACCEPTED (historical evidence);
v2.3 publisher-proven 145/145, NOT INSTALLED — independent
reproduction + Austin's explicit installation decision remain the
gate. Production: NO. $0.
