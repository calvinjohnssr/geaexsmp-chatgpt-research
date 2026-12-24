#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
out="$PWD/lane-results/v28-grouped-independent/results"
mkdir -p "$out"
tmp="$(mktemp -d "$RUNNER_TEMP/cg-v28.XXXXXXXX")"
{ date -u +%FT%TZ; python3 --version; bash --version | head -1; git --version; curl --version | head -1; node --version || true; java -version || true; } > "$out/runtime.txt" 2>&1
python3 - "$tmp" "$out" <<'PY'
import hashlib,json,pathlib,re,shutil,stat,sys,zipfile
tmp=pathlib.Path(sys.argv[1]);out=pathlib.Path(sys.argv[2])
specs=[
('historical','geaexsmp-sync-reproduction-bundle-v1-v2.3.zip','473675','536f88338e2689c80368f6e5964303e62784255f81c3cf21ac2e553b5a056b78',70,'BUNDLE-MANIFEST.sha256'),
('v2.4','sync-mech-v2.4-package.zip','137256','4e0753ab57e3ebba2168adc7d58a23d88df387abf5ce62cde07a2fe46d35bb36',24,'MANIFEST.sha256'),
('v2.5','sync-mech-v2.5-package.zip','133645','a303530850552ac8d78ce8bbff03d415b729136d800b5541881268526bcad3ac',22,'MANIFEST.sha256'),
('v2.6','sync-mech-v2.6-package.zip','132814','3b009eeda7a799a3627ec2c81fb4b3a06557e6a086429dba5ba693308bddf54d',21,'MANIFEST.sha256'),
('v2.8','sync-mech-v2.8-package.zip','133311','f1ac3a9f29af4e0320320a517ea85832334e8654e68af024f007f0def69e5aa0',19,'MANIFEST.sha256')]
def digest(b):return hashlib.sha256(b).hexdigest()
def safe(s):
 return all(re.fullmatch(r'[A-Za-z0-9_.-]+',q,re.ASCII) and q not in ('.','..') for q in s.split('/'))
def pairs(items):
 d={}
 for k,v in items:
  if k in d: raise ValueError('duplicate JSON key '+k)
  d[k]=v
 return d
def reject_constant(x):raise ValueError(x)
roots={}; evidence=[]
for label,name,size,h,count,man in specs:
 p=pathlib.Path(name);b=p.read_bytes()
 assert re.fullmatch(r'[0-9]+',size,re.ASCII) and str(len(b))==size and digest(b)==h,(name,len(b),digest(b))
 dest=tmp/label;dest.mkdir()
 with zipfile.ZipFile(p) as z:
  ns=z.namelist()
  assert len(ns)==count and len(set(ns))==count and z.testzip() is None
  for info in z.infolist():
   path=info.filename.rstrip('/')
   assert safe(path) and not stat.S_ISLNK(info.external_attr>>16),(name,path)
  z.extractall(dest)
 mf=list(dest.rglob(man));assert len(mf)==1,(name,mf)
 root=mf[0].parent; raw=mf[0].read_bytes()
 assert raw and all(c==10 or 32<=c<=126 for c in raw) and raw.endswith(b'\n')
 entries={}
 for line in raw.decode('ascii').splitlines():
  if label=='v2.8' and line.startswith('#'): continue
  m=re.fullmatch(r'([0-9a-f]{64})  (.+)',line,re.ASCII);assert m,line
  he,rel=m.groups()
  # GNU sha256sum sometimes uses one explicit relative prefix. Do not permit aliases within paths.
  if rel.startswith('./'): rel=rel[2:]
  assert safe(rel) and rel not in entries,rel
  entries[rel]=he
 actual={f.relative_to(root).as_posix() for f in root.rglob('*') if f.is_file() and f!=mf[0]}
 assert actual==set(entries),(name,sorted(actual-set(entries)),sorted(set(entries)-actual))
 for rel,he in entries.items(): assert digest((root/rel).read_bytes())==he,(name,rel)
 roots[label]=root
 evidence.append({'archive':name,'size':size,'sha256':h,'members':len(ns),'manifest_entries':len(entries),'manifest_sha256':digest(raw)})
 (out/'integrity.json').write_text(json.dumps(evidence,indent=2)+'\n')
base=list(roots['historical'].rglob('sync-v2.3.sh'));assert len(base)==1,base
layout=base[0].parent.parent
for label in ('v2.4','v2.5','v2.6'):
 shutil.copytree(roots[label],layout/label)
shutil.copytree(roots['v2.8'],layout/'v2.8')
test=layout/'v2.8/test'
assert digest((test/'check-expected.py').read_bytes())=='43e9983f67deed14fa1a9215c3a342fb6dc57d9878697fda101711a3fdb2386f'
(out/'publisher-results-v2.7.tsv').write_bytes((test/'results-v2.7.tsv').read_bytes())
raw=(test/'expected-results.json').read_bytes()
doc=json.loads(raw.decode('utf-8'),object_pairs_hook=pairs,parse_constant=reject_constant)
ids=[a['id'] for a in doc['assertions']]
assert len(ids)==237 and len(set(ids))==237 and all(re.fullmatch(r'[BMNCXRGHIJ]-[A-Za-z0-9-]+',i,re.ASCII) for i in ids)
assert all(a['expected']=='PASS' for a in doc['assertions'])
(out/'layout.txt').write_text(str(test)+'\n')
(out/'expected-results.json').write_bytes(raw)
PY
testdir="$(cat "$out/layout.txt")"
for group in J B M N C X R G H I; do
  if [ -e "$testdir/results-v2.7.tsv" ]; then mv "$testdir/results-v2.7.tsv" "$out/$group.prior.tsv"; fi
  limit=150; if [ "$group" = G ]; then limit=360; fi
  set +e
  (cd "$testdir" && timeout "$limit" bash run-tests-v2.7.sh "$group") > "$out/$group.log" 2>&1
  rc=$?
  set -e
  printf '%s\n' "$rc" > "$out/$group.exit"
  if [ -f "$testdir/results-v2.7.tsv" ]; then cp "$testdir/results-v2.7.tsv" "$out/$group.tsv"; else : > "$out/$group.tsv"; fi
  if [ "$group" = J ]; then mkdir -p "$out/J-fixtures"; find "$testdir/work" -maxdepth 1 -type f \( -name 'j*.json' -o -name 'j*.txt' \) -exec cp {} "$out/J-fixtures/" \;; fi
  printf '%s %s %s\n' "$group" "$rc" "$(date -u +%FT%TZ)" >> "$out/checkpoint.txt"
  if [ -f "$testdir/work/last-run.log" ]; then cp "$testdir/work/last-run.log" "$out/$group.last-run.log"; fi
done
python3 - "$out" <<'PY'
import json,pathlib,re,sys
p=pathlib.Path(sys.argv[1])
def pairs(items):
 d={}
 for k,v in items:
  if k in d:raise ValueError('duplicate '+k)
  d[k]=v
 return d
def reject(x):raise ValueError(x)
expected=json.loads((p/'expected-results.json').read_text(),object_pairs_hook=pairs,parse_constant=reject)['assertions']
results={}
for group,count in [["J","10"],["B","13"],["M","26"],["N","47"],["C","25"],["X","9"],["R","25"],["G","33"],["H","38"],["I","11"]]:
 want=[(a['id'],a['expected']) for a in expected if a['id'].startswith(group+'-')]
 raw=(p/(group+'.tsv')).read_bytes()
 valid=raw.endswith(b'\n') and all(c in (9,10) or 32<=c<=126 for c in raw)
 if not valid:
  results[group]={'count':0,'expected_count':count,'exit':(p/(group+'.exit')).read_text().strip(),'pass':False,'reason':'invalid or empty TSV'};continue
 got=[tuple(line.split('\t')) for line in raw.decode('ascii').splitlines()]
 ids=[a[0] for a in got]
 rc=(p/(group+'.exit')).read_text().strip()
 terminal='EXPECTED-RESULTS: MATCH' in (p/(group+'.log')).read_text()
 ok=dict(got)==dict(want) and str(len(got))==count and len(ids)==len(set(ids)) and rc=='0' and terminal
 results[group]={'count':len(got),'expected_count':count,'duplicates':len(ids)-len(set(ids)),'exit':rc,'terminal_match':terminal,'ordered_equal':got==want,'id_status_equal':dict(got)==dict(want),'pass':ok}
(p/'results.json').write_text(json.dumps(results,indent=2)+'\n')
print(json.dumps(results,sort_keys=True))
sys.exit(0 if all(a['pass'] for a in results.values()) else 1)
PY
