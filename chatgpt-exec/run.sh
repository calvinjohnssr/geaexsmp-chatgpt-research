#!/usr/bin/env bash
set -euo pipefail
umask 077
out=lane-results/poc-2026-001
mkdir -p "$out"
url='https://raw.githubusercontent.com/calvinjohnssr/geaexsmp-chatgpt-research/3a9aee1c80df221d422d6decfd7486fc3d45ca18/poc/poc-2026-001.bin'
printf '%s\n' "$url" > "$out/requested-url.txt"
date -u +%FT%TZ > "$out/started-utc.txt"
curl --version > "$out/curl-version.txt"
set +e
curl --disable --silent --show-error --location --max-redirs 5 --connect-timeout 10 --max-time 60 --max-filesize 65536 --proto '=https' --proto-redir '=https' -H 'Accept-Encoding: identity' --dump-header "$out/headers.txt" --output "$out/body.bin" --write-out '%{json}\n' "$url" > "$out/curl.json" 2> "$out/curl-stderr.txt"
rc=$?
set -e
printf '%s\n' "$rc" > "$out/curl-exit-code.txt"
date -u +%FT%TZ > "$out/finished-utc.txt"
python3 - "$out" <<'PY'
import hashlib, json, pathlib, re, sys, urllib.parse
p=pathlib.Path(sys.argv[1])
def read(n): return (p/n).read_text().strip()
raw=(p/'headers.txt').read_bytes() if (p/'headers.txt').exists() else b''
blocks=[]
for block in re.split(rb'\r?\n\r?\n',raw):
    lines=block.splitlines()
    if not lines or not lines[0].startswith(b'HTTP/'): continue
    status=lines[0].decode('latin1')
    headers={}
    for line in lines[1:]:
        if b':' in line:
            k,v=line.split(b':',1)
            headers.setdefault(k.decode('latin1').lower(),[]).append(v.decode('latin1').strip())
    blocks.append({'status_line':status,'headers':headers})
requested=read('requested-url.txt')
cur=requested
chain=[]
for block in blocks:
    code=int(block['status_line'].split()[1])
    loc=block['headers'].get('location',[])
    if code in (301,302,303,307,308) and loc:
        nxt=urllib.parse.urljoin(cur,loc[-1])
        chain.append({'status':code,'from':cur,'location':loc[-1],'to':nxt})
        cur=nxt
try: curl=json.loads(read('curl.json'))
except (ValueError,OSError): curl={}
last=blocks[-1]['headers'] if blocks else {}
body=(p/'body.bin').read_bytes() if (p/'body.bin').exists() else None
digest=hashlib.sha256(body).hexdigest() if body is not None else None
expected='6f6f6e8f8a1c14e722ef3b782cefe1e7a9d3d0df8ce2025539ae8d371040cd52'
rc=int(read('curl-exit-code.txt'))
status=curl.get('http_code')
encoding=last.get('content-encoding',[])
metadata={key:last.get(key) for key in ('content-type','content-encoding','cache-control','etag','last-modified')}
result={'requested_url':requested,'final_url':curl.get('url_effective'),'redirect_history':chain,'header_blocks':blocks,'http_status':status,'headers_of_interest':metadata,'started_utc':read('started-utc.txt'),'finished_utc':read('finished-utc.txt'),'body_bytes':len(body) if body is not None else None,'sha256':digest,'expected_sha256':expected,'expected_bytes':1024,'curl_exit_code':rc,'representation':'HTTP response body after transfer framing removal; Accept-Encoding: identity, no --compressed; content encoding retained if supplied. Not wire bytes or DOM. Null header values mean not supplied.','checks':{'curl_ok':rc==0,'status_200':status==200,'body_size':body is not None and len(body)==1024,'hash_equal':digest==expected,'headers_captured':bool(blocks),'redirect_count_matches':curl.get('num_redirects')==len(chain),'identity_encoding':not encoding or all(x.lower()=='identity' for x in encoding),'final_url_matches_chain':curl.get('url_effective')==cur}}
result['pass']=all(result['checks'].values())
(p/'result.json').write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
print(json.dumps(result,indent=2,sort_keys=True))
sys.exit(0 if result['pass'] else 1)
PY
