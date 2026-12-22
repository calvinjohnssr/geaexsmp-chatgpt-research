#!/usr/bin/env bash
set -euo pipefail
out="$PWD/lane-results/harness-audit/results"
mkdir -p "$out"
{ date -u +%FT%TZ; python3 --version; bash --version | head -1; git --version; } > "$out/runtime.txt"
python3 - "$out" <<'PY'
import hashlib,json,os,pathlib,re,subprocess,sys,tempfile,textwrap
out=pathlib.Path(sys.argv[1]);w=pathlib.Path('.github/workflows/chatgpt-exec.yml').read_text();a=pathlib.Path('.github/actions/lane-exec/action.yml').read_text()
H=lambda b:hashlib.sha256(b).hexdigest()
assert H(w.encode())=='cf25ea6e32fff52df974beefc19d20d1ff9c0100ee2b66a54acc2ed2ebcdf04a'
assert H(a.encode())=='4ae5f5a40c8689d71dba181fb2615a1dd8f9d71ec9d831c1ca0e547acdc54ca2'
source=textwrap.dedent(w.split("python3 - <<'PYEOF'\n",1)[1].split('\n          PYEOF',1)[0])
(out/'planner.py').write_text(source)
def git(root,*args):
 return subprocess.check_output(['git','-C',str(root),*args],stderr=subprocess.STDOUT,text=True).strip()
def put(root,rel,b):
 p=root/rel;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(b if isinstance(b,bytes) else b.encode())
def manifest(root,scope):
 p=root/scope
 names=sorted(x.relative_to(p).as_posix() for x in p.rglob('*') if x.is_file() and x.name!='MANIFEST.sha256' and not(scope=='chatgpt-exec' and x.relative_to(p).as_posix().startswith('jobs/')))
 put(root,scope+'/MANIFEST.sha256',''.join(H((p/n).read_bytes())+'  '+n+'\n' for n in names))
def queue(root,obj):put(root,'chatgpt-exec/QUEUE.json',json.dumps(obj));manifest(root,'chatgpt-exec')
def job(root,id,extras=None):
 scope='chatgpt-exec/jobs/'+id;put(root,scope+'/run.sh','echo synthetic-control\n')
 for n,b in (extras or {}).items():put(root,scope+'/'+n,b)
 manifest(root,scope)
def commit(root):
 git(root,'add','-A');git(root,'-c','user.name=checker','-c','user.email=checker@example.invalid','commit','--allow-empty','-m','synthetic');return git(root,'rev-parse','HEAD')
def init(root):
 git(root,'init','-q');put(root,'chatgpt-exec/run.sh','echo root-control\n');put(root,'chatgpt-exec/README.md','control\n');manifest(root,'chatgpt-exec');return commit(root)
def execute(root,before,after,label):
 f=out/(label+'.output');f.write_text('')
 r=subprocess.run([sys.executable,'-c',source],cwd=root,env=dict(os.environ,BEFORE_SHA=before,AFTER_SHA=after,GITHUB_OUTPUT=str(f)),capture_output=True,text=True)
 (out/(label+'.stdout')).write_text(r.stdout);(out/(label+'.stderr')).write_text(r.stderr)
 # split only first '='
 v=dict(x.split('=',1) for x in f.read_text().splitlines() if '=' in x)
 entries=[x for n in range(4) for x in json.loads(v.get('wave'+str(n),'[]'))]
 return {'exit':r.returncode,'root_execute':v.get('root_execute'),'entries':entries,'stderr':r.stderr[-500:]}
results={}
def trial(label,build):
 with tempfile.TemporaryDirectory() as t:
  root=pathlib.Path(t);before=init(root);after=build(root,before)
  if isinstance(after,tuple):before,after=after
  results[label]=execute(root,before,after,label)
def controls(root,before):
 job(root,'good',{'pins.txt':'v1\n'});job(root,'bad',{'DURATION':'longg\n'});job(root,'long',{'DURATION':'long\n'});job(root,'space',{'DURATION':' \tlong \n\n'});queue(root,{'version':1,'jobs':[{'id':i} for i in ('good','bad','long','space')]});return commit(root)
trial('duration-scope',controls)
def duplicate(root,before):
 job(root,'one');queue(root,{'version':1,'jobs':[{'id':'one','after':['missing']},{'id':'one'}]});return commit(root)
trial('duplicate-id',duplicate)
def unknown(root,before):
 job(root,'one');queue(root,{'version':1,'jobs':[{'id':'one','after':['missing']}]});return commit(root)
trial('unknown-pred',unknown)
def invalid_type(root,before):
 job(root,'one');queue(root,{'version':1,'jobs':[{'id':'one','after':None}]});return commit(root)
trial('after-null',invalid_type)
def changed_only_queue(root,before):
 job(root,'one');queue(root,{'version':1,'jobs':[{'id':'one'}]});b=commit(root)
 queue(root,{'version':1,'jobs':[{'id':'one','after':['missing']}]});return b,commit(root)
trial('queue-only-invalid',changed_only_queue)
def doc(root,before):
 put(root,'chatgpt-exec/README.md','doc change\n');manifest(root,'chatgpt-exec');return commit(root)
trial('documentation-only',doc)
def missing_entry(root,before):
 job(root,'one');queue(root,{'version':1,'jobs':[{'id':'one'},{'id':'no-folder'}]});return commit(root)
trial('missing-folder',missing_entry)
def cache(root,before):
 job(root,'cache-a',{'pins.txt':'v1\n'});job(root,'cache-b',{'pins.txt':'v1\n'});job(root,'cache-c',{'pins.txt':'v2\n'});queue(root,{'version':1,'jobs':[{'id':i} for i in ('cache-a','cache-b','cache-c')]});return commit(root)
trial('cache-pins',cache)
def wronghash(root,before):
 job(root,'good');job(root,'bad');put(root,'chatgpt-exec/jobs/bad/run.sh','echo changed\n');queue(root,{'version':1,'jobs':[{'id':'good'},{'id':'bad'}]});return commit(root)
trial('manifest-scope',wronghash)
def strict(root,before):
 job(root,'one');put(root,'chatgpt-exec/QUEUE.json','{"version":1,"version":2,"jobs":[{"id":"one"}]}');manifest(root,'chatgpt-exec');return commit(root)
trial('duplicate-json-key',strict)
def nonfinite(root,before):
 job(root,'one');put(root,'chatgpt-exec/QUEUE.json','{"version":NaN,"jobs":[{"id":"one"}]}');manifest(root,'chatgpt-exec');return commit(root)
trial('nonfinite-json',nonfinite)
def after_unchanged(root,before):
 job(root,'old');queue(root,{'version':1,'jobs':[{'id':'old'}]});b=commit(root)
 job(root,'new');queue(root,{'version':1,'jobs':[{'id':'old'},{'id':'new','after':['old']}]});return b,commit(root)
trial('unchanged-predecessor',after_unchanged)
def extra_link(root,before):
 job(root,'one');(root/'chatgpt-exec/jobs/one/link').symlink_to('nonexistent')
 queue(root,{'version':1,'jobs':[{'id':'one'}]});return commit(root)
trial('dangling-symlink',extra_link)
(out/'results.json').write_text(json.dumps(results,indent=2)+'\n')
print(json.dumps(results,indent=2))
PY
