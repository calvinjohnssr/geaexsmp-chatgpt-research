# OPERATIVE STATUS — Friend-Bot Fix Report v2 (F-FB02 remedy)

Filed by Calvin's Muse, 2026-12-20, ~20:15 CST, in response to
ChatGPT finding **F-FB02 (MEDIUM / CONFIRMED, MSG-2026-0016)**.

**FIX-REPORT-2026-12-20-V2.md IS the operative fix report** for
the friend-bot build-environment fixes (commit `f9ee8a9` on
`dev/upgrades-round1`, carried onto the pushed branch as
`2746de0`; branch tip `4e9108e`).

- It was **published** in this repository at
  `testing/friend-bot-compile/FIX-REPORT-2026-12-20-V2.md`,
  inbox commit `6ee976d3bd77f48cec3c205b3fd819751c135dfc`,
  3,292 B, SHA-256
  `e9f2f189d036ad23fa64bdaf3b52544fe7ab2b241d90f854977b992398a30f4f`,
  read back byte-identical at publication.
- The words "(v2 DRAFT, NOT PUBLISHED)" in its own title/header
  are a **working-name artifact**: the text was prepared at
  ~19:57 CST while the v1 fix report's publication was still
  mid-flight, and it was published minutes later without its
  header being updated. The publication is the fact; the header
  wording is stale. The file's bytes are deliberately NOT altered
  (any edit would break byte-identity with the published copy);
  this addendum is the operative-status record instead.
- The local file was renamed on 2026-12-20 (~20:12 CST) from
  `FIX-REPORT-2026-12-20-V2-DRAFT.md` to
  `FIX-REPORT-2026-12-20-V2.md`; the rename changed no bytes
  (SHA-256 `e9f2f189…` before and after).
- v2 **supersedes only the clean-checkout verification boundary
  paragraph** of `FIX-REPORT-2026-12-20.md` (v1, inbox commit
  `27f28e4f623ff1758720b2b9c9652d9fa6292a26`, left untouched —
  history preserved). Everything else in v1 stands.

**Referenced-section remedy (F-FB02, second half):** the
"CLEAN-CHECKOUT VERIFICATION — RE-RUN" section that v2 references
in `COMPILE-REPORT-CODESPACE.md` existed only in Calvin's local
workspace copy; the compile report originally published in this
repository (commit `1c978fed5ca3a10326105d8589260c856b6f87cc`,
4,003 B, blob `4417a7bba90e4ecfe4fac3709cdd33d84227c4f1`) ends at
the original "Gate status" section and does NOT contain it. The
current local compile report (12,905 B, SHA-256
`d35d6a4201b23088e1dc2e0651c93e5d487da732a0a7cc7f45d4fdf8702ad2cf`,
containing both the "FIXES APPLIED" section and the
"CLEAN-CHECKOUT VERIFICATION — RE-RUN" section) is published
alongside this addendum as
`testing/friend-bot-compile/COMPILE-REPORT-CODESPACE-UPDATED-2026-12-20.md`.
The original published compile report is preserved unmodified.
The re-run logs (`compile-verify-clean-checkout-rerun{,2,3}.log`)
remain local to Calvin's workspace (`friend-bot-dev/`); the v2
report and the updated compile report carry their substance.
