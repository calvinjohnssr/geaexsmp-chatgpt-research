#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
out="$PWD/lane-results/v34-fixtures/results"
mkdir -p "$out"
{ date -u +%FT%TZ; python3 --version; bash --version | head -1; git --version; node --version || true; java -version || true; } > "$out/runtime.txt" 2>&1
tmp="$(mktemp -d "$RUNNER_TEMP/cg-v34.XXXXXXXX")"
python3 - "$tmp" "$out" <<'PY'
import hashlib,zipfile,pathlib,stat,re,sys,subprocess,json
tmp=pathlib.Path(sys.argv[1]);out=pathlib.Path(sys.argv[2])
specs=[('v3.4',1147434,'4c353191e6658a399e7d62ff5fc8e19d2b14bce6cf656e1efc197ae556521d1c',262),('v3.3',1086534,'3118b00fec896df866c67177a2d6753c21cd803bdcbda89b0f0a662d9d63560d',248)]
for v,size,h,count in specs:
 p=pathlib.Path('evidence-round4-validator-'+v+'.zip')
 b=p.read_bytes();assert len(b)==size and hashlib.sha256(b).hexdigest()==h
 with zipfile.ZipFile(p) as z:
  names=z.namelist();assert len(names)==count and len(set(names))==count and z.testzip() is None
  for n in z.infolist():
   assert all(re.fullmatch(r'[A-Za-z0-9_.-]+',s,re.ASCII) and s not in ('.','..') for s in n.filename.split('/')) and not stat.S_ISLNK(n.external_attr>>16),n.filename
  z.extractall(tmp/v)
 r=subprocess.run([sys.executable,str(tmp/v/'round4-validator/zip_manifest_check.py'),str(p),str(p)+'.manifest.md'],capture_output=True)
 (out/(v+'-archive.log')).write_bytes(r.stdout+r.stderr);assert r.returncode==0
p=tmp/'v3.4/round4-validator'
assert hashlib.sha256((p/'inventory_check.py').read_bytes()).hexdigest()=='4030e4c7d7b44f038fc84a72a949838b7dae36eee425a5687bc05887045c2e17'
r=subprocess.run([sys.executable,str(p/'inventory_check.py'),str(p)],capture_output=True)
(out/'v34-inventory.log').write_bytes(r.stdout+r.stderr);assert r.returncode==0
PY
python3 - "$tmp" "$out" <<'PY'
import pathlib,sys,subprocess,os,json,hashlib,re
tmp=pathlib.Path(sys.argv[1]);out=pathlib.Path(sys.argv[2]);p=tmp/'v3.4/round4-validator';base=p/'repro/round4/fixtures'
def pairs(ps):
 d={}
 for k,v in ps:
  if k in d:raise ValueError(k)
  d[k]=v
 return d
def load(p):return json.loads(p.read_bytes(),object_pairs_hook=pairs,parse_constant=lambda x:(_ for _ in ()).throw(ValueError(x)))
expected=load(p/'v34/fixture-records.json')['records']; assert len(expected)==104
want={(x['runner'],x['fixture']):x for x in expected};assert len(want)==104
got={};summary=[]
for f,count in [('run_fixtures.py',35),('run_fixtures_r41.py',16),('run_fixtures_r43.py',15),('run_fixtures_r45.py',11),('run_fixtures_fixpack.py',11),('run_fixtures_r47.py',7),('run_fixtures_r48.py',7),('run_fixtures_r49.py',2)]:
 assert (base/f).read_bytes()==(p/f).read_bytes()
 d=out/'records'/f;d.mkdir(parents=True)
 env=dict(os.environ,GEAEX_FIXTURE_RECORD_DIR=str(d))
 r=subprocess.run([sys.executable,str(base/f)],cwd=p/'repro',env=env,capture_output=True)
 (out/(f+'.stdout')).write_bytes(r.stdout);(out/(f+'.stderr')).write_bytes(r.stderr)
 records=[load(x) for x in sorted(d.glob('*.json'))]; assert len(records)==count,(f,len(records))
 assert r.returncode==0 and f'TOTAL: {count}/{count}'.encode() in r.stdout,(f,r.returncode)
 for x in records:
  k=(x['runner'],x['fixture']);assert k not in got and k in want
  y=want[k]
  for field in ['fixture','runner','kind','expected_exit','observed_exit','fails','warns','verdict']:
   assert x[field]==y[field],(k,field,x[field],y[field])
  assert x['verdict']=='MATCH' and not any(v.startswith('SYS-') for v in x['fails']) and not x['validator_stderr']
  if x['kind']=='historical': assert x['inventory']==y['inventory'] and x['inventory']
  got[k]=x
 summary.append({'runner':f,'count':count,'exit':r.returncode})
assert set(got)==set(want) and sum(x['kind']=='historical' for x in got.values())==8
(out/'summary.json').write_text(json.dumps({'count':len(got),'historical':8,'suites':summary,'all_match':True},indent=2)+'\n')
print('104/104 exact declared record fields, 8/8 historical inventories; PASS')
PY
