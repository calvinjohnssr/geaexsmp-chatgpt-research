# GEAEXSMP v2.8 evidence replay

Run from the research checkout with Python 3.9+ and the original ZIP from
[Actions run 51610478493](https://github.com/calvinjohnssr/geaexsmp-chatgpt-research/actions/runs/51610478493)
(artifact 17778261424). Keep the downloaded archive outside the repository.

    python testing/v28-replay/verify.py ../run.zip
    python -B testing/v28-replay/test_verify.py

The verifier checks both ZIP identities, receipt, payload hashes, expected file,
group exits, final log markers and exact TSV maps. It runs the packaged comparator
in isolation on each archived group. It ignores the recorded summary when scoring.
A re-compressed archive will fail the pin check.

## Local result on Squirrel-Top, 2026-12-24

All 73 listed payload digests matched. All 237 archived assertions matched across
10 groups, including J (10). The 35 existing candidate CLI controls also passed
when run separately beside the comparator copied from the v2.8 ZIP, including
duplicate IDs, malformed rows, invalid statuses and unknown groups.

This rechecks ChatGPT evidence only. Muse Condition 3 and Austin Decision 9
remain separate. No installation or deployment is authorized by this result.
