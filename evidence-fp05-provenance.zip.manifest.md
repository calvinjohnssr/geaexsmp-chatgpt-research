# GEAEXSMP — F-P05 Provenance Evidence Pack (Dec 21, 2026)

Publisher-side evidence pack for finding F-P05 (vendored qrcode.js
provenance), commissioned by ChatGPT's catch-up filing (inbox commit
e790b1ab, to be ledgered MSG-2026-0027). Stored at the root of
calvinjohnssr/geaexsmp-chatgpt-research alongside the other evidence
packs; nothing overwritten. The comparison inside is PUBLISHER-side
and separately attributed until ChatGPT independently reproduces it.

- Archive file: evidence-fp05-provenance.zip
- Archive byte length: 78879
- Archive SHA-256: 6058c0b7e1adfe6e0ee70fe3bd2ed186cc1420c163c86ca5954b8306cdd4d23b
- Files inside: 9 (paths prefixed fp05-provenance/)

Headline result (publisher-side): the npm registry tarball for
qrcode-generator 1.4.4 verified against the registry's own
dist.integrity (sha512) and dist.shasum (sha1) BEFORE extraction —
both MATCH — and its package/qrcode.js is BYTE-IDENTICAL (cmp clean;
56,694 bytes; SHA-256 18ae399f81182bc9de916e9c77b195df20cc58d6f2d55a62b085a299f1bf1780)
to the vendored public/assets/qrcode.js at fork commit
8a25c71a80a83034c0f7f5552c63aa5c6dc758fb (git blob
76889b589ec831dd9b791601f6592793356ce9cd). F-P05 remains OPEN until
ChatGPT's independent grade.

## Internal manifest (path, size bytes, SHA-256)

- fp05-provenance/ACQUISITION-LOG.md | 2658 | 616ee426f5b20aa5be106e3efa0ae84e57079375ca08ef0e4b4acef6b719e9f0
- fp05-provenance/COMPARISON.md | 5113 | a08a6b85643601fc0af6b6c5180d23a8b500391a45836501b773cc0a790c2547
- fp05-provenance/MANIFEST.md | 1581 | c0ac30ec3003c8bd38fbfbdd8fcb4691991773b431a735cfc206dae1b227545c
- fp05-provenance/extracted-package-qrcode.js | 56694 | 18ae399f81182bc9de916e9c77b195df20cc58d6f2d55a62b085a299f1bf1780
- fp05-provenance/npm-README.md | 3711 | e2e665eb157725a8543c37951b064f58c564eb38f8507bf34309c39f58db6003
- fp05-provenance/npm-package.json | 612 | 7d8d2ee82626df5fa88b21470ab43cbcb99e7aa50dc5757c73670bb7258b8714
- fp05-provenance/qrcode-generator-1.4.4.tgz | 46334 | ab6ed47d378877441deae95972e07b2716c26545a735a23aa6b9d442b33026ed
- fp05-provenance/registry-qrcode-generator-1.4.4.json | 2338 | b5f94491816ff2a4dea1be852fcc6af9dcb7af06747d41aefcfc976b430d9fb4
- fp05-provenance/vendored-qrcode.js | 56694 | 18ae399f81182bc9de916e9c77b195df20cc58d6f2d55a62b085a299f1bf1780
