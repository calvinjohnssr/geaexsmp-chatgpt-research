#!/usr/bin/env bash
set -uo pipefail
export LC_ALL=C
out="$PWD/lane-results/battery-def"
mkdir -p "$out"
{ date -u +%FT%TZ; python3 --version; bash --version | head -1; git --version; curl --version | head -1; node --version || true; java -version || true; } > "$out/runtime.txt" 2>&1
D() (
 set -e
 python3 -m venv "$RUNNER_TEMP/cg-dep"
 py="$RUNNER_TEMP/cg-dep/bin/python"
 "$py" -m pip --version
 printf '%s\n' 'packaging==24.2 --hash=sha256:09abb1bccd265c01f4a3aa3f7a7db064b36514d2cba19a2f694fe6150451a759' > "$out/requirements.txt"
 "$py" -m pip --isolated download --index-url https://pypi.org/simple --no-cache-dir --only-binary=:all: --no-deps --require-hashes -r "$out/requirements.txt" -d "$out/wheels"
 sha256sum "$out"/wheels/*.whl
 "$py" -m pip --isolated install --no-index --find-links "$out/wheels" --no-deps --require-hashes -r "$out/requirements.txt"
 "$py" - <<'PY'
import packaging, json
from packaging.version import Version
from packaging.specifiers import SpecifierSet
assert packaging.__version__ == '24.2'
assert Version('1.0rc1') < Version('1.0')
assert Version('2.1') in SpecifierSet('>=2,<3')
assert Version('3.0') not in SpecifierSet('>=2,<3')
print(json.dumps({'version':packaging.__version__,'module':packaging.__file__,'consumed_effect':'PASS'}))
PY
)
E_sieve() (
 set -e
 python3 - "$out" <<'PY'
import hashlib,json,math,pathlib,sys
out=pathlib.Path(sys.argv[1])
n=100000
a=bytearray(b'\1')*(n+1);a[:2]=b'\0\0'
for p in range(2,math.isqrt(n)+1):
 if a[p]: a[p*p:n+1:p]=b'\0'*((n-p*p)//p+1)
pr=[i for i in range(2,n+1) if a[i]]
b=('\n'.join(map(str,pr))+'\n').encode()
h=hashlib.sha256(b).hexdigest()
assert (len(pr),sum(pr),h)==(9592,454396537,'448c035bf451497edc357e50676a085513b7c37b8cc4e239c0ff385fef31e6d4')
(out/'primes.txt').write_bytes(b)
print(json.dumps({'limit':n,'count':len(pr),'sum':sum(pr),'sha256':h}))
q=[i for i in pr if i<=50000]
assert (len(q),sum(q))==(5133,121013308)
ck={'schema':'cg-prime-checkpoint/1','through':50000,'primes':q,'count':len(q),'sum':sum(q)}
c=(json.dumps(ck,sort_keys=True,separators=(',',':'))+'\n').encode()
(out/'checkpoint.json').write_bytes(c)
(out/'checkpoint.sha256').write_text(hashlib.sha256(c).hexdigest()+'  checkpoint.json\n')
PY
)
E_inventory() (
 set -e
 pin=394245199419175ddf3393d2825649f2158f42b0
 root="https://raw.githubusercontent.com/calvinjohnssr/geaexsmp-chatgpt-research/$pin"
 zip="$out/evidence-round4-validator-v3.4.zip"
 man="$out/evidence-round4-validator-v3.4.zip.manifest.md"
 curl --disable -fsSL --proto '=https' --proto-redir '=https' --max-time 120 "$root/evidence-round4-validator-v3.4.zip" -o "$zip"
 curl --disable -fsSL --proto '=https' --proto-redir '=https' --max-time 60 "$root/evidence-round4-validator-v3.4.zip.manifest.md" -o "$man"
 printf '%s  %s\n' 4c353191e6658a399e7d62ff5fc8e19d2b14bce6cf656e1efc197ae556521d1c "$zip" 278ca4314d94031a546621d37cba1c7f945ea75915c872d817baa416191bc61d "$man" | sha256sum -c --strict
 test "$(wc -c < "$zip")" = 1147434
 python3 - "$zip" "$RUNNER_TEMP/cg-pack34" <<'PY'
import zipfile, pathlib, sys, stat
z=zipfile.ZipFile(sys.argv[1]); names=z.namelist()
assert len(names)==262 and len(set(names))==262 and z.testzip() is None
for x in z.infolist():
 p=pathlib.PurePosixPath(x.filename)
 assert not p.is_absolute() and '..' not in p.parts and not stat.S_ISLNK(x.external_attr>>16)
z.extractall(sys.argv[2])
PY
 p="$RUNNER_TEMP/cg-pack34/round4-validator"
 printf '%s  %s\n' 4030e4c7d7b44f038fc84a72a949838b7dae36eee425a5687bc05887045c2e17 "$p/inventory_check.py" | sha256sum -c --strict
 python3 "$p/zip_manifest_check.py" "$zip" "$man"
 python3 "$p/inventory_check.py" --help || true
 python3 "$p/inventory_check.py" "$p"
)
D > "$out/D.log" 2>&1; d=$?
E_sieve > "$out/E-sieve.log" 2>&1; s=$?
E_inventory > "$out/E-inventory.log" 2>&1; i=$?
printf 'D=%s\nE_sieve=%s\nE_inventory=%s\n' "$d" "$s" "$i" > "$out/exit-codes.txt"
cat "$out/exit-codes.txt"
test "$d:$s:$i" = 0:0:0
