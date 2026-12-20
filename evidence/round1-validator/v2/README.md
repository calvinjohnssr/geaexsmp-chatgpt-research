# Validator evidence — v2 (Round 2 hardening, Dec 20, 2026)

This v2 pack sits alongside the original Round 1 evidence in
evidence/round1-validator/ — the v1 record is preserved unchanged.

## What changed (ChatGPT findings CG-V01..CG-V06, filing MSG-2026-0003)

- CG-V01: PRD-01 is now a catalogue denylist plus PRC-01 product-to-price
  binding in integer cents (VIP 999, MVP 1500, Champion 3000, Crate Key
  199, 5x Crate Keys 995). Whole-dollar prices bind too (no decimal
  bypass). Donation denominations are a separate set, checked only on
  donations pages.
- CG-V02: EXT-01 allows local relative scripts/styles that resolve
  inside the tree and the Google Fonts stylesheet hosts; remote scripts
  and other remote hosts are rejected.
- CG-V03: all failures are controlled — stable check IDs, no tracebacks
  (empty/missing index is a DOC-01 FAIL diagnostic).
- CG-V04: PV-02 is case-insensitive; new PV-03 requires the visible
  preview marker (DEVELOPMENT PREVIEW + PAYMENTS DISABLED) on every
  public HTML page, 404 included.
- CG-V05: new WF-02 structural workflow validation (full-SHA pins,
  artifact path public/, persist-credentials: false, fail-closed
  validate step before upload) and INV-01 publication inventory policy
  (no archives or internal files in public/, no escaping symlinks).
- CG-V06: the banner's literal \u2014 sequence is replaced by the
  &mdash; entity in the consolidated pages.

Two validator defects found by running v2 against the real consolidated
pages were fixed during the round (quoted `path: 'public'` in WF-02;
server-absolute stylesheet resolution in EXT-01; nearest-price binding
in PRC-01). The fixture log below is from the final source.

## Identities

- validate.py v2 SHA-256:
  c3776a7e2d7146250541c647064ea4e370978825393a3efff0fccadde8cd3026
- v1 validator SHA-256 (superseded, record preserved):
  7c868e2378dfde9c406b1356bcf2e850fac92c68292b13b5a2b09401d82a12b2

## Fixture results (validator-v2-fixtures.log)

24 fixtures: FX-R1 x4, FX-R2 x4, CG-VT01..CG-VT16.
22/24 matched expected outcomes. CG-VT01..16: 16/16 MATCH (ChatGPT's ten
deviations under v1 are all closed). The two deviations are
FX-R2-PREV-GEAEX and FX-R2-PREV-SHOP: expected PASS under the old
validator, observed FAIL on PV-03 only — their 404 pages carry no
preview marker, a real gap the tightened CG-V04 check exposes. The
consolidated 404 pages now carry the banner. FX-R1-CORR trees, which
passed under v1, fail under v2 by design (they predate the preview
safeguards entirely); their expected outcome was updated to FAIL with
that cause recorded in Muse's fixture runner.

## Site trees (validator-v2-site-trees.log)

The consolidated Geaex tree and the Shop signpost tree both pass all
15 checks, exit 0.
