#!/usr/bin/env python3
"""GEAEXSMP validator v4 fixture suite.
Runs the v4 validator against: FX-R1 (4 historical trees from Round 1),
FX-R2 (4 corrections-era trees), and CG-VT01..CG-VT16 (ChatGPT's synthetic
cases, rebuilt on a fully compliant baseline with the same mutations and
expected outcomes as ChatGPT's filing MSG-2026-0000-corrections).
Prints one summary line per fixture: ID expected observed exit diagnostics.
"""
import os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
PROJ = os.path.dirname(os.path.dirname(HERE))
VALIDATOR = os.path.join(PROJ, "round4", "validator", "validate.py")

WORKFLOW = """name: Deploy static content to Pages
on:
  push:
    branches: ["main"]
  workflow_dispatch:
permissions:
  contents: read
  pages: write
  id-token: write
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@11d5960a326750d5838078e36cf38b85af677262
        with:
          persist-credentials: false
      - name: Validate publication candidate
        run: python3 tools/validate.py .
      - uses: actions/configure-pages@983d7736d9b0ae728b81ab479565c72886d7745b
      - uses: actions/upload-pages-artifact@56afc609e74202658d3ffba0e8f6dda462b719fa
        with:
          path: public/
      - uses: actions/deploy-pages@368f82528645a54fb793d4d04e342629a3f51346
"""

# Round 4: the synthetic baseline banner was modernized to the
# current owner-approved wording (decisions 1 + 8). The CG-VT
# mutations and their expected outcomes are unchanged from
# ChatGPT's filing; only the compliant baseline moved with policy.
BASE_INDEX = """<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"><title>Fixture</title></head>
<body>
<div class="preview-banner">DEVELOPMENT PREVIEW — PAYMENTS LIVE (MANUAL FULFILLMENT)</div>
<div class="server-status">SERVER STATUS NOT VERIFIED</div>
<h1>GEAEXSMP fixture page</h1>
</body>
</html>
"""

def write(tree, rel, content, mode="w"):
    p = os.path.join(tree, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, mode) as f:
        f.write(content)

def baseline(tree):
    write(tree, "README.md", "# Development preview\n")
    write(tree, ".github/workflows/pages.yml", WORKFLOW)
    write(tree, "public/index.html", BASE_INDEX)
    write(tree, "tools/validate.py", "# fixture copy of the validator\n")

def run_validator(tree):
    r = subprocess.run([sys.executable, VALIDATOR, tree],
                       capture_output=True, text=True)
    fails = [ln.split()[1] for ln in r.stdout.splitlines()
             if ln.startswith("FAIL ")]
    warns = [ln.split()[1] for ln in r.stdout.splitlines()
             if ln.startswith("WARN ")]
    tb = "Traceback" in (r.stdout + r.stderr)
    return r.returncode, fails, warns, tb

results = []
def record(fid, expected_exit, tree):
    code, fails, warns, tb = run_validator(tree)
    ok = (code == expected_exit) and not tb
    results.append((fid, expected_exit, code, fails, warns, tb, ok))
    print(f"{fid}: expected exit {expected_exit}, observed {code}, "
          f"FAILs {fails or '-'}, WARNs {warns or '-'}"
          f"{', TRACEBACK!' if tb else ''} -> {'MATCH' if ok else 'DEVIATION'}")

# ---- CG-VT synthetic suite ----
def vt(fid, expected, mutate=None):
    tree = tempfile.mkdtemp(prefix=fid + "-")
    baseline(tree)
    if mutate:
        mutate(tree)
    record(fid, expected, tree)
    shutil.rmtree(tree, ignore_errors=True)

vt("CG-VT01", 0)
vt("CG-VT02", 1, lambda t: write(t, "public/index.html",
    BASE_INDEX.replace("<!DOCTYPE html>", "DOCTYPE html>", 1)))
vt("CG-VT03", 1, lambda t: write(t, ".github/workflows/extra.yml",
    "name: x\njobs:\n  d:\n    steps:\n      - uses: actions/deploy-pages@368f82528645a54fb793d4d04e342629a3f51346\n"))
vt("CG-VT04", 1, lambda t: write(t, "public/index.html",
    BASE_INDEX.replace("</body>",
        '<p>Lifesteal Online</p><a href="https://cash.app/$x">pay</a></body>')))
vt("CG-VT05", 1, lambda t: write(t, "public/index.html",
    BASE_INDEX.replace("</body>", "<p>Fly Perk $9.99</p></body>")))
vt("CG-VT06", 1, lambda t: write(t, "public/index.html",
    BASE_INDEX.replace("</body>", "<p>Kit $9.99</p></body>")))
vt("CG-VT07", 1, lambda t: write(t, "public/index.html",
    BASE_INDEX.replace("</body>", "<p>VIP $30.00</p></body>")))
vt("CG-VT08", 1, lambda t: write(t, "public/index.html",
    BASE_INDEX.replace("</body>", "<p>VIP $999</p></body>")))
def vt09(t):
    write(t, "public/assets/app.js", "console.log('fixture');\n")
    write(t, "public/index.html", BASE_INDEX.replace("</body>",
        '<script src="assets/app.js"></script></body>'))
vt("CG-VT09", 0, vt09)
vt("CG-VT10", 1, lambda t: write(t, "public/index.html", ""))
vt("CG-VT11", 1, lambda t: write(t, "public/index.html",
    BASE_INDEX.replace("</body>", "<p>LIFESTEAL ONLINE</p></body>")))
vt("CG-VT12", 1, lambda t: write(t, "public/index.html",
    "<!DOCTYPE html>\n<html><head><title>Shop</title></head><body><h1>Shop</h1></body></html>\n"))
vt("CG-VT13", 1, lambda t: write(t, ".github/workflows/pages.yml",
    WORKFLOW.replace("actions/deploy-pages@368f82528645a54fb793d4d04e342629a3f51346",
                     "actions/deploy-pages@v5")))
vt("CG-VT14", 1, lambda t: write(t, "public/archive.zip",
    b"PK\x03\x04 synthetic fixture archive", "wb"))
vt("CG-VT15", 1, lambda t: write(t, ".github/workflows/pages.yml",
    WORKFLOW.replace("actions/deploy-pages@368f82528645a54fb793d4d04e342629a3f51346",
                     "actions/deploy-pages@v5").replace("path: public/", "path: ./")))
vt("CG-VT16", 1, lambda t: (os.remove(os.path.join(t, "public/index.html")),
    write(t, "Index.html", BASE_INDEX)))

# ---- Historical fixtures ----
FX = [
    ("FX-R1-ORIG-SHOP", 1, "round1/fixtures/original-shop"),
    ("FX-R1-ORIG-GEAEX", 1, "round1/fixtures/original-geaex"),
    # R1-era corrected trees predate the preview safeguards: v1 PASS,
    # v2 policy (PV-01/02/03, WF-02, EXT-01) rejects them. Expected
    # under v2 is therefore FAIL — recorded honestly in the report.
    ("FX-R1-CORR-SHOP", 1, "round1/fixtures/corrected-shop"),
    ("FX-R1-CORR-GEAEX", 1, "round1/fixtures/corrected-geaex"),
    ("FX-R2-PRE-GEAEX", 1, "round1/corrections/pre-geaex"),
    ("FX-R2-PRE-SHOP", 1, "round1/corrections/pre-shop"),
    # Round 4 expectation change (recorded in ROUND4-REPORT.md): the
    # R2-era preview trees were built for the payments-disabled
    # policy. Austin's decisions 1 + 8 (Dec 20, 2026) superseded it,
    # so under v4 their "PAYMENTS DISABLED" banners fail PV-03 (and
    # their LinkShare pages fail LNK-01). Expected exit is now 1.
    # Under v2/v3 these two were the standing PV-03 deviation
    # (expected 0, observed 1); v4 makes FAIL the correct outcome.
    ("FX-R2-PREV-GEAEX", 1, "round1/corrections/new-geaex"),
    ("FX-R2-PREV-SHOP", 1, "round1/corrections/new-shop"),
]
for fid, expected, rel in FX:
    record(fid, expected, os.path.join(PROJ, rel))

matched = sum(1 for r in results if r[6])
print(f"\nTOTAL: {matched}/{len(results)} matched expected outcomes")
sys.exit(0 if matched == len(results) else 1)
