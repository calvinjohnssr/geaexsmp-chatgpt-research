#!/usr/bin/env python3
"""GEAEXSMP validator v4.5 fixture additions — CG-VT58..CG-VT68.
From ChatGPT MSG-2026-0008 (CG-R43-02 HIGH): the seven exact
destination expressions ChatGPT ran against the extracted v4.3
_classify_destination helper (CG-VT58..64 = its cases A..G),
plus the v4.5 allowlist cases. Self-contained: builds the same
compliant baselines as run_fixtures.py and runs the v4.5
validator (round4/validator/validate.py).
Prints one summary line per fixture and a TOTAL line.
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

CSP_META = ('<meta http-equiv="Content-Security-Policy" content="'
            "default-src 'self'; script-src 'self'; "
            "style-src 'self' https://fonts.googleapis.com; "
            "font-src 'self' https://fonts.gstatic.com; "
            "img-src 'self'; connect-src 'self'; form-action 'self'; "
            "base-uri 'self'; object-src 'none'\">")

BASE_INDEX = """<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8">""" + CSP_META + """<title>Fixture</title></head>
<body>
<div class="preview-banner">DEVELOPMENT PREVIEW — PAYMENTS LIVE (MANUAL FULFILLMENT)</div>
<div class="server-status">SERVER STATUS NOT VERIFIED</div>
<h1>GEAEXSMP fixture page</h1>
</body>
</html>
"""

FLOW_PANEL = """<div class="flow-panel">
<p><strong>Opening Cash App is not a payment.</strong> Fulfillment
is manual. <strong>No timeframe is promised.</strong> Support is
through Discord tickets.</p>
<a class="btn" href="https://cash.app/$iiGeaex" target="_blank"
   rel="noopener">Open Cash App</a>
</div>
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

def unified_baseline(tree):
    baseline(tree)
    links = "\n".join(
        f'<a href="{u}">link</a>' for u in [
            "https://facebook.com/groups/1826339348418647/",
            "https://facebook.com/profile.php?id=1428018050398989",
            "https://minecraftservers.org/vote/696685",
            "https://minecraft-server-list.com/server/525280/",
            "https://www.minerank.com/geaexsmp/vote",
            "https://rules.geaexsmp.net/",
            "https://geaexsmp.net/legal",
            "https://discord.gg/CfHrTwzwsQ",
            "https://shop.geaexsmp.net/",
            "https://map.geaexsmp.net/",
            "https://status.geaexsmp.net/",
        ])
    write(tree, "public/index.html", BASE_INDEX.replace(
        "</body>", links + "\n</body>"))
    write(tree, "public/shop/index.html", BASE_INDEX.replace(
        "</body>", FLOW_PANEL + "</body>"))
    write(tree, "public/donate/index.html", BASE_INDEX.replace(
        "</body>",
        "<p>Donations help cover the costs of running GEAEXSMP.</p>\n"
        + FLOW_PANEL + "</body>"))
    write(tree, "public/app/index.html", BASE_INDEX.replace(
        "</body>", "<p>LinkShare was discontinued by the owner.</p></body>"))
    write(tree, "public/status.json", "{}\n")

def run_validator(tree):
    r = subprocess.run([sys.executable, VALIDATOR, tree],
                       capture_output=True, text=True)
    fails = [ln.split()[1] for ln in r.stdout.splitlines()
             if ln.startswith("FAIL ")]
    tb = "Traceback" in (r.stdout + r.stderr)
    return r.returncode, fails, tb

results = []
def record(fid, expected_exit, tree):
    code, fails, tb = run_validator(tree)
    ok = (code == expected_exit) and not tb
    results.append(ok)
    print(f"{fid}: expected exit {expected_exit}, observed {code}, "
          f"FAILs {fails or '-'}"
          f"{', TRACEBACK!' if tb else ''} -> {'MATCH' if ok else 'DEVIATION'}")

def vt(fid, expected, mutate=None, unified=False):
    tree = tempfile.mkdtemp(prefix=fid + "-")
    (unified_baseline if unified else baseline)(tree)
    if mutate:
        mutate(tree)
    record(fid, expected, tree)
    shutil.rmtree(tree, ignore_errors=True)

def add_to_index(snippet):
    return lambda t: write(t, "public/index.html",
        BASE_INDEX.replace("</body>", snippet + "</body>"))


# ---- CG-R43-02: NET-01 destination grammar (v4.5) ----
# ChatGPT's exact seven helper cases, driven through the FULL
# validator call-site path (script -> call-site extraction ->
# classifier), which is stronger than the isolated-helper leg.
# A: the one permitted request, single-quoted -> ACCEPT.
vt("CG-VT58", 0, add_to_index(
    "<script>fetch('status.json');</script>"))
# B: absolute external literal -> REJECT.
vt("CG-VT59", 1, add_to_index(
    "<script>fetch('https://example.invalid/');</script>"))
# C: bare variable -> REJECT.
vt("CG-VT60", 1, add_to_index(
    "<script>fetch(destination);</script>"))
# D: conditional expression whose first literal is the permitted
# one. v4.3 ACCEPTED (read the first literal, ignored the rest).
vt("CG-VT61", 1, add_to_index(
    "<script>fetch('status.json' ? 'https://example.invalid/' "
    ": 'status.json');</script>"))
# E: whitespace-prefixed protocol-relative destination. WHATWG
# URL parsing strips the leading space and resolves it
# off-origin; v4.3 classified the raw value and ACCEPTED.
vt("CG-VT62", 1, add_to_index(
    "<script>fetch(' //example.invalid/');</script>"))
# F: template literal + concatenation. v4.3's template branch
# never examined the trailing tokens and ACCEPTED.
vt("CG-VT63", 1, add_to_index(
    "<script>fetch(`status.json` + suffix);</script>"))
# G: quoted literal + concatenation -> REJECT (v4.3 already
# caught this one; pinned so it cannot regress).
vt("CG-VT64", 1, add_to_index(
    "<script>fetch('status.json' + suffix);</script>"))
# Allowlist: a benign same-origin relative literal that is NOT
# the reviewed request now FAILS (v4.5 behaviour, CG-R43-02).
vt("CG-VT65", 1, add_to_index(
    '<script>fetch("assets/other.json");</script>'))
# WHATWG normalization control: a space-padded permitted literal
# normalizes to exactly the permitted request -> ACCEPT. (The
# dangerous direction — padded EXTERNAL — is CG-VT62.)
vt("CG-VT66", 0, add_to_index(
    "<script>fetch(' status.json ');</script>"))
# The allowlist applies to XHR destinations too.
vt("CG-VT67", 0, add_to_index(
    '<script>var x = new XMLHttpRequest(); '
    'x.open("GET", "status.json");</script>'))
# An absolute URL to the site's OWN origin is still not the
# permitted literal -> REJECT.
vt("CG-VT68", 1, add_to_index(
    '<script>fetch("https://calvinjohnssr.github.io/'
    'Geaex.github.io/status.json");</script>'))

print(f"TOTAL: {sum(results)}/{len(results)} MATCH")
sys.exit(0 if all(results) else 1)
