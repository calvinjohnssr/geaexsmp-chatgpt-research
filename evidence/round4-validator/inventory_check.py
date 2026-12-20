#!/usr/bin/env python3
"""GEAEXSMP evidence-pack verification (CG-R41-01 + CG-R46-01).

The evidence pack's README.md is the manifest carrier: it holds a
"File inventory (SHA-256)" section of sha256sum-style lines
    <64-hex-sha256>   <path-relative-to-pack-root>
covering EVERY file in the pack except the carrier itself.

This checker enforces, and exits 0 only if ALL pass:

1. INVENTORY reconciliation (CG-R41-01, ChatGPT MSG-2026-0005):
   exact path-set reconciliation in both directions, and every
   inventoried SHA-256 matches the file's actual bytes.

2. README VALIDATOR-IDENTITY consistency (CG-R46-01, ChatGPT
   MSG-2026-0009): the v2 pack's README stated a v4.5 SHA-256 for
   `validate-v45.py` whose bytes were actually the v4.6 validator
   (the fix-pack round had refreshed the file in place). Pack v3
   therefore GENERATES every identity line from the shipped file
   at build time, and this checker recomputes them independently:
   * every `- vX.Y SHA-256 <hex> — `validate-vNN.py`` line in the
     README must equal the shipped file's computed SHA-256;
   * every validate-v*.py file in the pack root must be listed
     exactly once (no unlisted or phantom validator);
   * the `Current validator: vX.Y, SHA-256 <hex>` line must equal
     the computed hash of the named current file AND of
     site-trees/geaex/tools/validate.py AND
     site-trees/shop/tools/validate.py.

3. README SERVED-MAPPING consistency: every
   `| <url> | <hex> |` row in the served-page table must equal
   the computed SHA-256 of the corresponding file under
   site-trees/ (URL -> file mapping derived from the URL path;
   directory URLs map to index.html). This binds the README's
   served claims to the pack's own bytes; the build additionally
   verified them against the live sites at build time.

4. README RESULTS consistency: the machine-checked summary lines
   in the README (`fixtures-total: N`, `smoke-functional: N`,
   `smoke-network: N`, `validator-geaex: ...`, `validator-shop: ...`)
   must equal values recomputed from the pack's included logs:
   fixture TOTAL lines in validator-v48-fixtures*.log, PASS counts
   in smoke-test-v48.log / smoke-network-v48.log, and the RESULT
   lines in validator-v48-site-trees.log.

Usage: python3 inventory_check.py <pack-dir> [carrier-name]
"""
import hashlib, os, re, sys

LINE = re.compile(r"^([0-9a-f]{64})\s{2,}(\S.*?)\s*$")
IDENT = re.compile(r"^- (v[0-9.]+) SHA-256 ([0-9a-f]{64}) — `(validate-v[0-9]+\.py)`", re.M)
CURRENT = re.compile(r"^Current validator: (v[0-9.]+), SHA-256 ([0-9a-f]{64}), file `(validate-v[0-9]+\.py)`", re.M)
SERVED = re.compile(r"^\| (https://\S+) \| ([0-9a-f]{64}) \|$", re.M)
SUMMARY = re.compile(r"^(fixtures-total|smoke-functional|smoke-network|validator-geaex|validator-shop): (.+)$", re.M)

def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()

def served_target(root, url):
    """Map a served URL to its pack site-tree file, or None."""
    g = "https://calvinjohnssr.github.io/Geaex.github.io"
    s = "https://calvinjohnssr.github.io/Shop"
    if url.startswith(g):
        rel = url[len(g):].lstrip("/")
        tree = os.path.join(root, "site-trees", "geaex", "public")
    elif url.startswith(s):
        rel = url[len(s):].lstrip("/")
        tree = os.path.join(root, "site-trees", "shop", "public")
    else:
        return None
    if rel == "" or rel.endswith("/"):
        rel += "index.html"
    return os.path.join(tree, rel)

def main():
    root = sys.argv[1]
    carrier = sys.argv[2] if len(sys.argv) > 2 else "README.md"
    carrier_path = os.path.join(root, carrier)
    if not os.path.isfile(carrier_path):
        print(f"FAIL carrier {carrier} not found in {root}")
        return 1
    with open(carrier_path, encoding="utf-8") as f:
        readme = f.read()
    problems = []

    # --- 1. inventory reconciliation -------------------------------------
    inventoried = {}
    for ln in readme.splitlines():
        m = LINE.match(ln.rstrip("\n"))
        if m:
            inventoried[m.group(2)] = m.group(1)
    on_disk = set()
    for base, _dirs, names in os.walk(root):
        for n in names:
            rel = os.path.relpath(os.path.join(base, n), root)
            rel = rel.replace(os.sep, "/")
            if rel != carrier:
                on_disk.add(rel)
    inv_paths = set(inventoried)
    for p in sorted(on_disk - inv_paths):
        problems.append(f"NOT INVENTORIED: {p}")
    for p in sorted(inv_paths - on_disk):
        problems.append(f"INVENTORIED BUT ABSENT: {p}")
    bad = []
    for p in sorted(inv_paths & on_disk):
        actual = sha256(os.path.join(root, p))
        if actual != inventoried[p]:
            bad.append(f"HASH MISMATCH: {p} inventoried {inventoried[p]} actual {actual}")
    problems += bad
    print(f"files on disk (excl. carrier): {len(on_disk)}")
    print(f"files inventoried:             {len(inv_paths)}")
    print(f"hashes verified:                {len(inv_paths & on_disk) - len(bad)}")

    # --- 2. validator identities ------------------------------------------
    listed = {}
    for ver, hexv, fname in IDENT.findall(readme):
        if fname in listed:
            problems.append(f"IDENTITY LISTED TWICE: {fname}")
        listed[fname] = hexv
        fpath = os.path.join(root, fname)
        if not os.path.isfile(fpath):
            problems.append(f"IDENTITY FILE ABSENT: {fname}")
        elif sha256(fpath) != hexv:
            problems.append(f"IDENTITY MISMATCH: {fname} README {hexv} actual {sha256(fpath)}")
    shipped = {n for n in os.listdir(root)
               if re.fullmatch(r"validate-v[0-9]+\.py", n)}
    for fname in sorted(shipped - set(listed)):
        problems.append(f"VALIDATOR NOT LISTED IN README: {fname}")
    for fname in sorted(set(listed) - shipped):
        problems.append(f"README LISTS UNSHIPPED VALIDATOR: {fname}")
    print(f"validator identities listed:    {len(listed)}")
    m = CURRENT.search(readme)
    if not m:
        problems.append("CURRENT VALIDATOR LINE MISSING")
    else:
        _ver, chex, cfile = m.groups()
        for label, rel in (("current file", cfile),
                           ("geaex tree", "site-trees/geaex/tools/validate.py"),
                           ("shop tree", "site-trees/shop/tools/validate.py")):
            p = os.path.join(root, rel)
            if not os.path.isfile(p):
                problems.append(f"CURRENT VALIDATOR TARGET ABSENT: {rel}")
            elif sha256(p) != chex:
                problems.append(f"CURRENT VALIDATOR MISMATCH ({label}): README {chex} actual {sha256(p)}")

    # --- 3. served mapping --------------------------------------------------
    rows = SERVED.findall(readme)
    served_bad = 0
    for url, hexv in rows:
        target = served_target(root, url)
        if target is None or not os.path.isfile(target):
            problems.append(f"SERVED ROW UNMAPPABLE: {url}")
            served_bad += 1
        elif sha256(target) != hexv:
            problems.append(f"SERVED HASH MISMATCH: {url} README {hexv} actual {sha256(target)}")
            served_bad += 1
    print(f"served mapping rows verified:   {len(rows) - served_bad}/{len(rows)}")

    # --- 4. results summary -------------------------------------------------
    summary = dict(SUMMARY.findall(readme))
    def log_text(name):
        p = os.path.join(root, name)
        return open(p, encoding="utf-8", errors="replace").read() if os.path.isfile(p) else None
    fx_total = 0
    fx_logs = sorted(n for n in os.listdir(root)
                     if re.fullmatch(r"validator-v48-fixtures.*\.log", n))
    for n in fx_logs:
        t = log_text(n)
        mm = re.findall(r"TOTAL: (\d+)/(\d+)", t or "")
        if not mm:
            problems.append(f"FIXTURE LOG WITHOUT TOTAL: {n}")
        for a, b in mm:
            if a != b:
                problems.append(f"FIXTURE LOG NOT FULLY MATCHED: {n} {a}/{b}")
            fx_total += int(a)
    if summary.get("fixtures-total") != str(fx_total):
        problems.append(f"RESULTS MISMATCH fixtures-total: README {summary.get('fixtures-total')} logs {fx_total}")
    for key, name in (("smoke-functional", "smoke-test-v48.log"),
                      ("smoke-network", "smoke-network-v48.log")):
        t = log_text(name)
        if t is None:
            problems.append(f"SMOKE LOG ABSENT: {name}")
            continue
        n_pass = len(re.findall(r"^PASS ", t, re.M))
        if "ALL PASS" not in t:
            problems.append(f"SMOKE LOG NOT ALL PASS: {name}")
        if summary.get(key) != str(n_pass):
            problems.append(f"RESULTS MISMATCH {key}: README {summary.get(key)} log {n_pass}")
    t = log_text("validator-v48-site-trees.log")
    if t is None:
        problems.append("VALIDATOR SITE-TREE LOG ABSENT: validator-v48-site-trees.log")
    else:
        results = re.findall(r"RESULT: PASS \((\d+) PASS, 0 FAIL, 0 WARN, (\d+) NA", t)
        if len(results) != 2:
            problems.append("VALIDATOR SITE-TREE LOG: expected exactly 2 RESULT: PASS lines")
        else:
            g = f"{results[0][0]} PASS" if results[0][1] == "0" else f"{results[0][0]} PASS + {results[0][1]} NA"
            s = f"{results[1][0]} PASS" if results[1][1] == "0" else f"{results[1][0]} PASS + {results[1][1]} NA"
            if summary.get("validator-geaex") != g:
                problems.append(f"RESULTS MISMATCH validator-geaex: README {summary.get('validator-geaex')} log {g}")
            if summary.get("validator-shop") != s:
                problems.append(f"RESULTS MISMATCH validator-shop: README {summary.get('validator-shop')} log {s}")
    print(f"results summary verified:       fixtures {fx_total}, "
          f"smoke {summary.get('smoke-functional')}/{summary.get('smoke-network')}")

    if problems:
        for p in problems:
            print("FAIL", p)
        print("PACK VERIFICATION: FAILED")
        return 1
    print("INVENTORY: RECONCILED (path sets identical, all hashes match)")
    print("README CONSISTENCY: VERIFIED (validator identities, served mapping, results summary)")
    print("PACK VERIFICATION: PASSED")
    return 0

if __name__ == "__main__":
    sys.exit(main())
