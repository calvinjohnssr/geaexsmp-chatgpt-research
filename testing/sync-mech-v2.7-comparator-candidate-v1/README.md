# Sync v2.7 comparator repair candidate v1

## Purpose and result

The accepted sync v2.7 package's `test/check-expected.py` imports `strict_json` from an unshipped `round4` directory. A clean independent group J run reached **10 passing assertions** but then exited **1** at that missing import. This candidate makes the expected-results comparator self-contained using only the Python standard library and demonstrates it in a fresh extraction of the exact accepted source archives.

**Candidate result: 10 J assertions PASS, zero assertion failures, `EXPECTED-RESULTS: MATCH`, exit 0.** The candidate run took 1.176 seconds. **Focused comparator checks: 35 PASS, 0 FAIL** (six acceptance cases and 29 rejection cases).

This candidate does not revise the accepted v2.7 ZIP, its historical report, or the original failed attempt. It has not been installed. The other **227 publisher assertions were not executed in this work**. No server, plugin, production configuration, deployment, or payment changed.

## What changed and why

`check-expected.py` retains the original command-line order:

```sh
python3 check-expected.py results.tsv expected-results.json J
```

It compares the complete actual ID/status map to the selected expected map; omitted groups select the full map. Matching `PASS` and matching explicit `FAIL` expectations both follow the source contract. A mismatched status, missing assertion, or extra assertion fails. Result order does not matter, descriptions remain documentation, and blank result lines retain the old comparator's behavior.

The missing external import is removed. JSON duplicate-key rejection is implemented locally with `object_pairs_hook`; nonfinite constants and numeric overflow to infinity are rejected. The candidate also fails closed on duplicate actual or expected IDs, malformed TSV rows, invalid statuses, malformed expected records, empty expected maps, and empty or unknown group selections. These are explicit validation improvements beyond the old dictionary-overwrite behavior, not a claim that the unavailable canonical `strict_json` implementation has been reconstructed.

`test-comparator.py` exercises the comparator through its CLI, including missing/extra/duplicate IDs; wrong PASS/FAIL expectations; invalid status types; malformed and duplicate-key JSON at both nesting levels; NaN, both infinities, numeric overflow; malformed TSV; invalid groups; and the positive contract cases. `comparator-test-results.json` records every case's expected and actual exit status.

## Reproduce the candidate

The comparator and focused checks require Python 3.11+ and no external packages:

```sh
python3 test-comparator.py
```

The complete J candidate demonstration additionally requires Bash and Git, plus the five published ZIP files already used by the original reproduction:

- `geaexsmp-sync-reproduction-bundle-v1-v2.3.zip`
- `sync-mech-v2.4-package.zip`
- `sync-mech-v2.5-package.zip`
- `sync-mech-v2.6-package.zip`
- `sync-mech-v2.7-package.zip`

```sh
python3 run-candidate-j.py /absolute/path/to/archive-directory /absolute/path/to/new-output-directory
```

The wrapper pins archive byte lengths and SHA-256 values, checks ZIP CRCs and all source manifests, then replaces **only the comparator in the new candidate copy**. It runs the original harness with group J, captures the actual exit code, retains all J fixtures, and records both old and new comparator hashes. An existing output directory is rejected so earlier attempts cannot be overwritten. There are no downloads or production calls; all Git remotes used by the selected test are synthetic local directories.

The original comparator hash is `6b70b47320c53cce6f208638dfa29cbb36541212d42f49e11798f8300bfc71c6`.

The candidate comparator hash is `43e9983f67deed14fa1a9215c3a342fb6dc57d9878697fda101711a3fdb2386f`.

## Review and evidence

Suggested repository path: `testing/sync-mech-v2.7-comparator-candidate-v1/`.

`comparator-review.diff` is a review comparison between the frozen comparator and this separately named candidate; it is not an instruction to replace the historical source in place. The original accepted ZIP and the original `geaexsmp-v27-independent-j-20261224.zip` (SHA-256 `c05eabb576114e8775192c4af89d8be8026e1b344f1d9c20e3acdbdbeb53e8be`) remain unchanged.

The new candidate evidence archive includes that original evidence archive unchanged, the candidate source and checks, and a distinct candidate run log/receipt/results/fixture set. The original failed terminal result and the candidate's successful terminal result remain separately identifiable.

Source publication: `calvinjohnssr/geaexsmp-chatgpt-research`, head `93f0a55917471efb04925414900e8388a2f73f98`.

Next review action is to accept or revise this candidate, then publish a new package identity with its own manifest and grouped reproduction results. Broader sync installation and deployment gates remain outside this candidate's scope.
