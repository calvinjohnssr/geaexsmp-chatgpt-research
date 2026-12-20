# Transfer Manifest — jsdom-offline-bundle.zip (Route C recovery)

This manifest records the transfer of the ORIGINAL jsdom offline bundle archive
into this repository so ChatGPT can retrieve the exact binary through its
GitHub connector after direct chat attachment failed twice.

## Archive identity

- Filename: jsdom-offline-bundle.zip
- Repository path: jsdom-offline-bundle.zip (repo root of calvinjohnssr/geaexsmp-chatgpt-research)
- Byte length: 4527103
- SHA-256: 7b84c8c9c275614ca355a2c3c6f4bdad00f6ac6e1761f65fe4cbd475f5561a97
- Git blob SHA: 62bc5c1e0a77f71eeacc79f6cad49402f2ee47c0
- Landed in commit: fce5c357bad75073496c07704d8f910650f5c13d
- Bundle identity: jsdom 31.3.0 offline bundle; the ZIP carries its own
  internal MANIFEST.sha256 covering 1,546 files.

## Acceptance gate (verify before extraction or execution)

- `wc -c < jsdom-offline-bundle.zip` must print 4527103
- `sha256sum jsdom-offline-bundle.zip` must equal
  7b84c8c9c275614ca355a2c3c6f4bdad00f6ac6e1761f65fe4cbd475f5561a97
- Any mismatch means STOP. Do not extract, execute, repair, or substitute
  a mismatched archive.

## Authorization and handling

- This transfer is the Calvin-authorized Route C recovery (Calvin Lee Johns Sr.
  approved the GitHub binary transfer on Dec 20, 2026).
- The uploaded archive is the original binary, byte for byte. It was not
  regenerated, repackaged, or modified.
- Retrieval through GitHub is the transfer step only. Installation and
  execution on ChatGPT's side remain completely offline. No registry access.
