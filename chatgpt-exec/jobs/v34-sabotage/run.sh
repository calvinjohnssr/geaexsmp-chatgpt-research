#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
out="$PWD/lane-results/v34-sabotage/results"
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
import pathlib,sys,subprocess,shutil,hashlib,json,re
tmp=pathlib.Path(sys.argv[1]);out=pathlib.Path(sys.argv[2]);p=tmp/'v3.4/round4-validator';old=tmp/'v3.3/round4-validator'
r=subprocess.run([sys.executable,str(p/'inventory_check.py'),str(old)],capture_output=True)
(out/'v33-negative-inventory.log').write_bytes(r.stdout+r.stderr)
assert r.returncode!=0
lines=(r.stdout+r.stderr).decode().splitlines()
bad=[s for s in lines if 'SYS-01' in s and 'FX-' in s]
assert len(bad)==8 and len({re.search(r'FX-[A-Z0-9-]+',s).group() for s in bad})==8,bad
# Recreate the driver's expected publisher workspace with immutable source bytes.
layout=tmp/'driver';r4=layout/'round4';v34=r4/'v34';v34.mkdir(parents=True)
shutil.copytree(p/'repro/round1',layout/'round1')
shutil.copy2(p/'v34/sabotage_cg_v33_04.py',v34)
(r4/'validator-rte01/fixtures').mkdir(parents=True);(r4/'validator-rte01/tools').mkdir()
(v34/'fixed-runners').mkdir()
h='e1e3038b4d4ba140fffbf28b8b001c32aeecc959d5611d2bf6bea0d4bd86e3d1'
candidates=[x for x in old.rglob('run_fixtures.py') if hashlib.sha256(x.read_bytes()).hexdigest()==h]
assert candidates,'original runner bytes missing'
shutil.copy2(candidates[0],r4/'validator-rte01/fixtures/run_fixtures.py')
shutil.copy2(p/'validate-v49.py',r4/'validator-rte01/tools/validate.py')
shutil.copy2(p/'run_fixtures.py',v34/'fixed-runners/run_fixtures.py')
r=subprocess.run([sys.executable,str(v34/'sabotage_cg_v33_04.py')],cwd=layout,capture_output=True)
(out/'sabotage.stdout').write_bytes(r.stdout);(out/'sabotage.stderr').write_bytes(r.stderr)
for f in (v34/'sabotage').glob('*.log'):shutil.copy2(f,out/f.name)
j=v34/'sabotage/SABOTAGE-RESULTS.json'
if j.exists():shutil.copy2(j,out/j.name)
assert r.returncode==0 and j.exists()
d=json.loads(j.read_text());assert d['all_pass'] and len(d['tests'])==5 and all(x['pass'] for x in d['tests'])
print('8 historical false-green records rejected; 5/5 sabotage expectations PASS')
PY
