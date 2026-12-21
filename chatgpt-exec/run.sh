#!/usr/bin/env bash
set -euo pipefail
out="$PWD/lane-results/checkpoint-resume"
mkdir -p "$out"
{ date -u +%FT%TZ; python3 --version; bash --version | head -1; git --version; node --version || true; java -version || true; } > "$out/runtime.txt" 2>&1
python3 - "$out" <<'PY'
import base64,zlib,itertools,hashlib,json,math,pathlib,sys
out=pathlib.Path(sys.argv[1])
g=zlib.decompress(base64.b64decode(pathlib.Path('chatgpt-exec/checkpoint-gaps.b64').read_text().strip(),validate=True))
assert len(g)==5133
assert hashlib.sha256(g).hexdigest()=='fe4e764a74bc9db30f8f1b010672c26b9c542fbaa4d5728e5ff33ae8a14bc357'
p=list(itertools.accumulate(g))
ck={'schema':'cg-prime-checkpoint/1','through':50000,'primes':p,'count':len(p),'sum':sum(p)}
c=(json.dumps(ck,sort_keys=True,separators=(',',':'))+'\n').encode()
assert len(c)==29463 and hashlib.sha256(c).hexdigest()=='47b89227f7436e41a3b2dd34ff7cd16e314720f092f0253b5de77926665fe7a9'
(out/'recovered-checkpoint.json').write_bytes(c)
def pairs(ps):
 d={}
 for k,v in ps:
  if k in d: raise ValueError('duplicate '+k)
  d[k]=v
 return d
ck=json.loads(c.decode('ascii'),object_pairs_hook=pairs)
p=ck['primes']; assert (ck['through'],len(p),sum(p))==(50000,5133,121013308)
# Reuse verified prefix; only classify candidates in the uncompleted interval.
suffix=[]
for n in range(ck['through']+1,100001):
 if all(n%q for q in p if q<=math.isqrt(n)): suffix.append(n)
a=p+suffix
b=('\n'.join(map(str,a))+'\n').encode()
h=hashlib.sha256(b).hexdigest()
assert (len(a),sum(a),h)==(9592,454396537,'448c035bf451497edc357e50676a085513b7c37b8cc4e239c0ff385fef31e6d4')
(out/'resumed-primes.txt').write_bytes(b)
res={'source_run':50924435763,'source_artifact':17491940304,'checkpoint_sha256':hashlib.sha256(c).hexdigest(),'prefix_count':len(p),'new_candidates':50000,'suffix_count':len(suffix),'total_count':len(a),'total_sum':sum(a),'output_sha256':h,'pass':True}
(out/'result.json').write_text(json.dumps(res,indent=2,sort_keys=True)+'\n')
print(json.dumps(res))
PY
