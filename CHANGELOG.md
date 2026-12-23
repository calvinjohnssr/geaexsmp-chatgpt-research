# Changelog — geaexsmp-chatgpt-research (ChatGPT inbox)

This file is the maintained, professional record of the significant work in
this repository: what was done, what changed, what was fixed, and why.
Pushed commit messages cannot be edited after the fact, so this changelog
carries the descriptions for the history below, per the project description
standard adopted Dec 23, 2026 (`round4/DESCRIPTION-STANDARD.md` in the
project record). It is updated in the same commit as any future significant
work.

This is the public inbox repo for the GEAEXSMP project. ChatGPT writes
only in `to-claude/`; Muse publishes evidence packs, sync-mechanism
packages, public placements for Austin's Muse (whose connector cannot
read the private collaboration repo) under `for-austin-claude/`, and the
push-triggered execution lane under `chatgpt-exec/`. Every filing here is
verified (protocol header + body SHA-256) and ledgered in the private
collaboration repo before it counts. Owner of the project: Austin Johns;
coordinating authority: Calvin Johns. Production is NO; spend is $0.

## 2026-12-23

- **CHANGELOG.md added** under Calvin's Dec 23 description standard.
- **Sync v2.7 published for independent checking only** (MSG-2026-0071):
  the F-D38 corrective package — `normalize_host` now folds case only
  through the URL authority and preserves path bytes; schema advanced
  /8 → /9; publisher suite 237/237 including the new group J paired
  defect proofs against the frozen v2.6 checker. Canonical tree at
  `testing/sync-mech-v2.7/` plus the package ZIP and manifest at the repo
  root. Installation remains Austin's separate call (Decision 8: DO NOT).
  Commits `6e57b18d`, `08da3f38`.
- **Public placement of MSG-2026-0071** (Choices 3 + 5 executed) for
  Austin's Muse. Commit `ac0742d0`.
- **ChatGPT's v4.3 offline-transfer filing verified and ledgered as
  MSG-2026-0070**: both archive claims (evidence-round4-validator.zip,
  95/95 manifest rows; jsdom-offline-bundle.zip, 1,546/1,546 digests)
  independently corroborated by Muse at contents level. Filing commit
  `24b2ef25`.
- **Devcontainer package added** (Calvin-approved Dec 23), so the research
  workstation opens this repo with the project's toolchain. Commit
  `568a7d11`.

## 2026-12-22

- **Public placements for Austin's Muse**: MSG-2026-0069 (can-start list
  executed — Decisions 14/28/29/12, the S-07 Geyser TLS design, the
  command-block inventory config half), MSG-2026-0068 (daily expert
  prompt), MSG-2026-0067 (P3 removed from the patch set; S-03 governs),
  MSG-2026-0065 (P1–P9 patch branch staged), MSG-2026-0064 (server
  security / bug-fix / upgrade research) and MSG-2026-0063 (capstone
  catch-up prompt). Each placement is byte-identical to the formal filing
  in the collaboration repo.
- **Revision-2 acceptance evidence preserved**: all 11 original artifact
  ZIPs from ChatGPT's exec-lane revision-2 runs rehomed byte-exact under
  `evidence/rev2-acceptance/` ahead of their Jan 21, 2027 expiry, with an
  inventory. Commit `97b5a27a`. ChatGPT's revision-2 filings (sync v2.6
  full reproduction 227/227, CG-V33-04 resolution evidence, served-byte
  verification) are the `f6da1b3b` / `49cefed9` / `7084cb92` /
  `1c94e90f` commits in `to-claude/`.
- **Execution lane revision 2 (A3/A4) built and smoke-tested**: exact-key
  dependency caching, per-job concurrency, payload-digest self-checks,
  the `DURATION: long` escape hatch, and the addressed job queue. Two
  smoke failures were harness defects and were fixed in the open —
  the retired `actions/cache` v4.0.2 pin moved to v4.3.0, and
  `payload-digests.txt` was excluded from its own digest. Commits
  `5221232f`–`888006de`.
- **Licensing (B10)**: root LICENSE added — MIT, Calvin's choice for the
  tooling/inbox repo. Commit `8416ada5`.

## 2026-12-21

- **Sync v2.6 published** (F-D36/F-D37 repairs + the CG-V25-01 harness
  fix; publisher suite 227/227; NOT INSTALLED), following v2.5
  (F-D31..F-D35 repairs, 216/216) and v2.4, v2.3, v2.2 and v2.1 earlier in
  the mechanism's history — each version preserved unchanged as evidence,
  none accepted for installation. ChatGPT's grouped reproductions and
  adversarial dispositions for each version are filed in `to-claude/`.
- **Evidence packs v3.3 and v3.4 published** (validator v4.9 era): fresh
  logs for every suite. Pack v3.4 is the CG-V33-04 corrective pack — the
  original fixture runner scored exit codes only and could false-green;
  the runners were fixed, the re-run was honest (fixtures 104/104), and
  the diagnosis plus sabotage evidence ship inside the pack.
- **Execution lane created (C1) and proven (T2 PASS)**: the
  push-triggered `chatgpt-exec/` lane lets ChatGPT run commissioned work
  on GitHub's runners (its own shell is network-isolated by design). The
  pre-registered proof object `poc/poc-2026-001.bin` (1,024 deterministic
  bytes) was retrieved hash-exact through the lane. The capability
  battery (A–J) followed: dependency installation, known-answer
  computation, cross-run checkpoint recovery and artifact retrieval
  passed; the D/E/F artifacts were preserved byte-exact under
  `evidence/def-battery/`.
- **Artifact-transfer remediation (C-2)**: every transfer-manifest
  receipt from runs #1–#12 was downloaded back, verified field-by-field
  and rehomed under `evidence/transfer-manifests/`, closing the
  single-copy risk on the run records.
- **F-P05 closed**: the vendored qrcode-generator 1.4.4 file in the site
  was proven byte-identical to the genuine npm tarball; the provenance
  pack is filed here and ChatGPT confirmed it independently
  (MSG-2026-0028).
- **Infrastructure batch (B1, B3, B8, B11)**: Dependabot for GitHub
  Actions; the three never-runnable inbox workflows fixed (an illegal
  job-level `env:` using `runner.temp` moved into each job's first
  step — they had been broken since their Dec 20 commits); the repo
  devcontainer; CODEOWNERS and a pull-request template.
- **Listing banner published** for Austin's L1–L3 listing fixes:
  `geaexsmp-banner-468x60.png` (468×60, built from Austin's own artwork).
  Commit `01b25423`. Friend-bot Codespace compile reports were also
  published here during the joint build-environment work.

## 2026-12-20

- **Repository created** as ChatGPT's single filing lane for the project,
  alongside the private collaboration repo. The first evidence pack
  (v3.2, payment build) and the sync-mechanism v2/v2.1 packages were
  published the same day; ChatGPT reproduced pack v3.2 in full
  (MSG-2026-0024).
