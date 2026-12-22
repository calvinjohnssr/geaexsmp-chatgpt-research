#!/usr/bin/env bash
set -euo pipefail
out="$PWD/lane-results/design-served/results"
mkdir -p "$out"
{ date -u +%FT%TZ; python3 --version; bash --version | head -1; git --version; } > "$out/runtime.txt"
python3 - "$out" <<'PY'
import datetime,hashlib,http.client,json,pathlib,ssl,sys,urllib.parse,re
from html.parser import HTMLParser
out=pathlib.Path(sys.argv[1]);base='https://calvinjohnssr.github.io/Geaex.github.io/'
pin='0533498adf2f8554737d4cb03a5c79a0392faf14'
raw='https://raw.githubusercontent.com/calvinjohnssr/Geaex.github.io/'+pin+'/public/'
rows=[
('home','index.html','',200,9010,'f937ad9777039817a63a19810d8dd0e2595f3befb649a2f0a1fe7c432623e3b0'),
('shop','shop/index.html','shop/',200,13807,'35f291b1c8ed90697e209dd87e113170057bc0f6d6b92f2e734128aaf2423a95'),
('donate','donate/index.html','donate/',200,13316,'5fd9c9fd18afab1909e3275f82805b16dad2cf5bb652f45935a20fa28d2d4a57'),
('app','app/index.html','app/',200,3572,'4a771c61adbd33b340ba8d19827a5c54609be00903c00535a288f5409b43f73a'),
('server','server/index.html','server/',200,10205,'1e025b7db2aa544c1193c288441cbb55b7448e65a6ee2f053171766761773f80'),
('css','assets/design.css','assets/design.css',200,22853,'25d36f04c7133fa2a6a2d893cc6d96fd0a240d1045f3ecc38878a03ba9b095c5'),
('404','404.html','cg-independent-nonexistent-0533498a-20261221/',404,1437,'49b34a52cd2c39939e0cac0084cc5f430041833239b200adcf8b97e4e343ee61')]
def now():return datetime.datetime.now(datetime.timezone.utc).isoformat()
def H(b):return hashlib.sha256(b).hexdigest()
def get(url,origin,path_prefix):
 history=[];start=now();requested=url
 for _ in range(6):
  u=urllib.parse.urlsplit(url)
  assert u.scheme=='https' and u.netloc==origin and u.path.startswith(path_prefix) and not u.query and not u.fragment,'redirect left approved path'
  c=http.client.HTTPSConnection(u.hostname,timeout=35,context=ssl.create_default_context())
  try:
   c.request('GET',u.path,headers={'Accept-Encoding':'identity','User-Agent':'GEAEXSMP-independent-readonly-verifier/1'})
   r=c.getresponse();hdr=r.getheaders();status=r.status;b=r.read(2000001);assert len(b)<=2000000
  finally:c.close()
  history.append({'url':url,'status':status,'reason':r.reason,'headers':hdr,'bytes':len(b),'sha256':H(b),'utc':now()})
  if status in (301,302,303,307,308):
   loc=next(v for k,v in hdr if k.lower()=='location');url=urllib.parse.urljoin(url,loc);continue
  return b,{'requested_url':requested,'final_url':url,'status':status,'utc_start':start,'utc_end':now(),'history':history,'bytes':len(b),'sha256':H(b),'representation':'HTTP entity body after transfer framing, no decompression; identity requested'}
 raise ValueError('redirect limit')
class Markers(HTMLParser):
 def __init__(self):super().__init__();self.h1=0;self.h2=0;self.skip=0;self.target=0;self.nav=0;self.theme=0;self.robots=[];self.canonical=[];self.inline=0
 def handle_starttag(self,t,attrs):
  a=dict(attrs)
  self.h1+=t=='h1';self.h2+=t=='h2';self.skip+=t=='a' and a.get('href')=='#main';self.target+=t=='main' and a.get('id')=='main' and a.get('tabindex')=='-1';self.nav+=t=='nav' and a.get('aria-label')=='Explore this site';self.theme+=t=='meta' and a.get('name')=='theme-color' and a.get('content')=='#06090d';self.inline+='style' in a
  if t=='meta' and a.get('name')=='robots':self.robots.append(a.get('content'))
  if t=='link' and a.get('rel')=='canonical':self.canonical.append(a.get('href'))
result=[]
for name,path,route,status,size,h in rows:
 d=out/name;d.mkdir()
 x={'name':name,'expected_status':status,'expected_bytes':size,'expected_sha256':h}
 try:
  a,am=get(raw+path,'raw.githubusercontent.com','/calvinjohnssr/Geaex.github.io/'+pin+'/public/')
  (d/'source.body').write_bytes(a);(d/'source.json').write_text(json.dumps(am,indent=2)+'\n')
  b,bm=get(base+route,'calvinjohnssr.github.io','/Geaex.github.io/')
  (d/'served.body').write_bytes(b);(d/'served.json').write_text(json.dumps(bm,indent=2)+'\n')
  x.update(source_status=am['status'],served_status=bm['status'],source_sha256=H(a),served_sha256=H(b),source_bytes=len(a),served_bytes=len(b))
  x['pass']=am['status']==200 and len(a)==size and H(a)==h and bm['status']==status and a==b
  if name!='css':
   p=Markers();p.feed(b.decode('utf-8'));x['markers']={k:getattr(p,k) for k in ['h1','h2','skip','target','nav','theme','robots','canonical','inline']}
 except Exception as e:x.update(pass_=False,error=str(e));x['pass']=False
 result.append(x)
(out/'summary.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2));sys.exit(0 if all(x['pass'] for x in result) else 1)
PY
