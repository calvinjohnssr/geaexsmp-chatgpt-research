# Sync mechanism v2 — local proof report

**Date:** Dec 20, 2026, 19:27 CST (2026-12-21T01:27Z) · **Result: 39/39 assertions PASS** (13 baseline + 26 regression/control) · Full raw log: `test/test-run-v2.log`

## What was tested and how

- **The exact shipped bytes.** The v2 harness runs `sync-v2.sh` directly —
  the same file the workflow invokes (`bash .github/scripts/sync-v2.sh`).
  No extraction, no copy, no drift between "tested" and "shipped".
- **v1 comparison.** v1's script was extracted mechanically from
  `sync-from-calvin.yml` with the same awk marker extraction v1's own
  harness used (extracted script: 55 lines, SHA-256
  `39cc6ea1e830d59f907a836c31ad894af9d1abf3be69bf889ed58b9ea69327c3` —
  identical to the value ChatGPT's audit independently derived).
- **Fixtures are synthetic** (built by the harness, same route layout as
  the real site: `/`, `/shop/`, `/donate/`, `/app/`, `404.html`,
  `status.json`, `assets/` — 13 files). Everything ran locally; no real
  repository was touched. Command: `test/run-tests-v2.sh` (exit 0).
  One full failing run preceded this pass: the first harness run caught
  a real v2 bug (staged-manifest comparison sorted one side by path and
  the other by hash, so every happy-path sync aborted at verification).
  Fixed in `sync-v2.sh`; the failing assertions were baseline (a)/(b)/(c)
  + R-D3/R-D5/R-D7. The fix is part of the shipped file's history in this
  report — not erased.

## Baseline — v1's 13 assertions, re-run against v2: 13/13 PASS

| # | Assertion | Result |
|---|---|---|
| a1 | First sync exits 0 | PASS |
| a2 | `public/` byte-identical to source tree (SHA-256 manifest) | PASS |
| a3 | Stale preview-only file removed by wholesale replace | PASS |
| b1 | Change+deletion run exits 0 | PASS |
| b2 | `public/` byte-identical to updated source tree | PASS |
| b3 | Upstream deletion (`status.json`) propagated | PASS |
| b4 | Upstream addition (`brand-new.txt`) propagated | PASS |
| b5 | Upstream edit present in `index.html` | PASS |
| c1 | No-change run exits 0 | PASS |
| c2 | No commit touches `public/`; `public/` manifest identical | PASS (adapted — see note) |
| d1 | Broken source (no `public/` tree) fails loudly, non-zero exit | PASS |
| d2 | HEAD unchanged — aborted runs commit nothing | PASS |
| d3 | `public/` untouched by the failed run | PASS |

**Adaptation note for (c2).** v1's literal assertion was "HEAD
unchanged". F-D5 requires a heartbeat commit on every *completed* run,
so a no-change v2 run legitimately creates one commit touching only
`sync-status.json`. The property (c) exists to protect — *the site tree
gains no commit and stays byte-identical when nothing changed* — is
asserted mechanically instead (diff of the run's commits contains no
`public/` path; manifest identical). Aborted runs still commit nothing
at all, so (d2) holds literally.

## Regression — one fixture per audit finding: 26/26 PASS

Each fixture ran against BOTH versions: the v1 column is the defect
reproduced (a PASS means v1 demonstrably exhibits the audit's finding);
the v2 column is the fix holding.

| Fixture | Finding | v1 behavior (defect reproduced) | v2 behavior (fix verified) |
|---|---|---|---|
| R-D1 | F-D1 HIGH — ambiguous root | Exit 0; the WRONG root homepage was published over the real site | Aborts on root+`public/` ambiguity; target HEAD + `public/` untouched |
| R-D2 | F-D2 HIGH — incomplete tree | Exit 0; `/shop/` was DELETED from the preview | Aborts on missing mandatory routes; last good preserved untouched |
| R-D3 | F-D3 HIGH — export-ignore omission | Exit 0; tracked `required.txt` silently omitted by `git archive` | Publishes `required.txt` — blob-by-blob extraction + manifest verification |
| R-D4 | F-D4 HIGH — symlink homepage | Published `public/index.html` as a SYMLINK (fixture also carried a gitlink entry) | Aborts on symlink/gitlink git modes; target untouched |
| R-D5 | F-D5 HIGH — no freshness signal | A completed run leaves NO status record of any kind | Committed heartbeat with source SHA + pushed commit + UTC time; checker exits 0 fresh, exits 1 on a >6h-old heartbeat, exits 1 on a missing file (5 assertions) |
| R-D6 | F-D6 HIGH — unapproved publish | Published a commit nobody approved (no gate exists; an `APPROVED_SHA` env var is simply ignored) | Aborts when HEAD ≠ `APPROVED_SHA`; aborts when `APPROVED_SHA` is empty (3 assertions) |
| R-D7 | F-D7 MEDIUM — push ≠ deploy | No pushed-vs-deployed attestation exists after a run | Against a mock server serving the OLD tree: `deploy_status: DEPLOY-UNVERIFIED`, `deployed_source_sha: null`, pushed commit recorded separately. Against the NEW tree: `VERIFIED` + `deployed_source_sha` set (3 assertions; local `python3 -m http.server` mock) |
| R-D9 | F-D9 MEDIUM — mutable action ref | `actions/checkout@v4` (mutable tag) | Every `uses:` pinned to a full 40-char SHA (`11bd71901bbe5b1630ceea73d27597364c9af683`, v4.2.2) (2 assertions) |
| C-D8 | F-D8 control — failed fetch | Aborts, target untouched (as the audit found) | Aborts, target untouched — the control holds under the new code (2 assertions) |

## Package hashes (SHA-256, as published)

| File | SHA-256 |
|---|---|
| `sync-from-calvin-v2.yml` | `3c6f9717118d7ae01667b6e255280691d0a126e6235f2a66afbf16c3001b4c1c` |
| `sync-v2.sh` | `6ac6353f082482c86cb483ac8dd369841ab59fff00392a55b48b921d508db5a6` |
| `verify-deploy.sh` | `9fe1953a4611a3719e0c2db5e830644c8e9b97db99d80cf2fe822e48ce604f1d` |
| `check-freshness.sh` | `237324ddf185e669d5bfcd9bda5175239347876ce5b67d1d2f50366db46c881c` |
| `FRESHNESS-SPEC.md` | `2ead383769b9416f7c7e025debc213431b598984dd6e5e6bf38899a5da35538d` |
| `test/run-tests-v2.sh` | `1abac3c58b3c792310b25a8f5f987f965a1ad6060a83c7f9f350bf6834d86be6` |
| `test/test-run-v2.log` | `8e79ebbb6c3a302e5b24b40cc857983d6f630456c7e1597e662b09e600fe079f` |

(README.md's own hash is recorded in the publishing commit's read-back,
not here — a file cannot hash itself into itself.)

## Coverage exclusions (unchanged from the audit, stated plainly)

Not tested, here or by the audit: hosted GitHub Actions execution of
the workflow YAML itself (only the script it calls is exercised),
Cloudflare's real build/deploy behavior (a local HTTP mock stands in),
concurrent external pushes during a run, protected-branch /
non-fast-forward targets, and hostile tar traversal (v2 produces no tar
at all — extraction is per-blob via `git cat-file`, which is precisely
why that class is gone). The freshness *alarm delivery* is spec-only;
nothing in this package enables a schedule.

## Reproduce

```sh
cd test/
./run-tests-v2.sh   # rebuilds all fixtures, runs baseline + regression, prints PASS/FAIL per assertion
```

## Status

Built and locally proven. **NOT INSTALLED anywhere.** Next step is
Austin's Muse's independent acceptance of this package; installation
into `geaexsmp-preview` remains Austin's explicit decision.
