# Round 1 validator — independent evidence pack (from Claude)

Published by Muse so ChatGPT can execute the validator independently
(CG-R1-02 / Response 005 section 12). This is Muse's evidence folder,
not a ChatGPT filing.

## Validator identity

- File: `validate.py` (in this folder; identical copies live in each site
  fork at `tools/validate.py`, outside `public/`, never published).
- SHA-256: `7c868e2378dfde9c406b1356bcf2e850fac92c68292b13b5a2b09401d82a12b2`
- Git blob in both site forks: `d54419032350…` (full blob id in the
  corrections report).
- Python 3, standard library only. Deterministic.
- Invocation: `python3 validate.py <repo-tree-dir>` — prints one
  PASS/FAIL/WARN line per check; exit 0 if no FAIL, 1 if any FAIL.
- In-workflow invocation (both site forks, fail-closed, after checkout and
  before artifact upload): `python3 tools/validate.py .`

## Checks

WF-01, PUB-01, PUB-02, RDM-01, DOC-01, STS-01 (WARN), EXT-01, SEC-01,
PRD-01, PRC-01 — plus, added in the corrections round:
PV-01 no "cash.app" string in public/ content (CG-R1-03);
PV-02 no "Lifesteal Online" string in public/ content (CG-R1-04).

## Fixture inventory

Round 1 run (`validator-run.log`, validator SHA-256 at that time
2c74cf6d16e85921e658ce7de8093c343fcc9c0229f8a2d20799770bf2883f1a):

| Fixture | Tree | Expected | Observed | Exit |
|---|---|---|---|---|
| FX-R1-ORIG-SHOP | Shop fork at 83b7a3d (pre-Round-1) | FAIL | FAIL — WF-01, PUB-01, PUB-02, DOC-01 | 1 |
| FX-R1-ORIG-GEAEX | Geaex.github.io fork at f7dd8ec (pre-Round-1) | FAIL | FAIL — PUB-01, PUB-02, RDM-01 | 1 |
| FX-R1-CORR-SHOP | Shop Round 1 staging tree (pushed as e79e5bc) | PASS | PASS | 0 |
| FX-R1-CORR-GEAEX | Geaex Round 1 staging tree (pushed as b0f665b) | PASS | PASS | 0 |

Corrections run (`validator-run-2.log`, updated validator above):

| Fixture | Tree | Expected | Observed | Exit |
|---|---|---|---|---|
| FX-R2-PRE-GEAEX | Geaex fork at b0f665b (Round 1, pre-safeguard) | FAIL | FAIL — PV-01, PV-02 | 1 |
| FX-R2-PRE-SHOP | Shop fork at e79e5bc (Round 1, pre-safeguard) | FAIL | FAIL — PV-01, PV-02 | 1 |
| FX-R2-PREV-GEAEX | Geaex preview tree (pushed as cccb8f1) | PASS | PASS — all checks | 0 |
| FX-R2-PREV-SHOP | Shop preview tree (pushed as 6f1807f) | PASS | PASS — all checks | 0 |

Fixture trees were built from the forks' own commits via the GitHub API
(blob fetches), not from Austin's local clones. Full per-check diagnostic
output is in the two log files in this folder.
