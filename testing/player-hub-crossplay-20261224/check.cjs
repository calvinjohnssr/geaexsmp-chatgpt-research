// Read-only smoke check for the private player hub. Requires Node 22+.
'use strict';
const assert = require('node:assert/strict');
const port = Number(process.argv[2]);
if (!Number.isInteger(port) || port<1024 || port>65535) throw Error('Pass the private site port');
const base='http://127.0.0.1:'+port;
async function read(path, format='json') {
  const r=await fetch(base+path, {redirect:'error',signal:AbortSignal.timeout(5000)});
  assert.equal(r.status,200,path+' returned '+r.status);
  return r[format]();
}
async function frame(){
 const d=await read('/lab/atlas');
 assert.equal(d.pixels.length,6400);
 assert(d.pixels.every(x=>Number.isInteger(x)&&x>=0&&x<=0xffffff));
 assert(d.players.every(p=>['Java','Bedrock'].includes(p.edition)&&Object.keys(p).sort().join(',')==='edition,x,z'));
 assert(Math.abs(Date.now()-d.time)<12000);
 return d;
}
(async()=>{
 const site=await read('/','text');
 for(const key of ['atlas','buyer','roadmap','inventory','marketplace'])assert(site.includes('id="'+key+'"'));
 assert(!/(href|src)=["'](?:https?:)?\/\//i.test(site));
 for(const route of ['/atlas.css','/atlas.js','/paper.js','/local.js'])assert((await read(route,'text')).length>100);
 const first=await frame();
 const result={site:true, pixels:first.pixels.length, terrain:first.pixels.filter(Boolean).length, editions:first.players.map(p=>p.edition)};
 for (const key of ['link','inventory','market/listings','market/me','buyer/link']){
   if(key==='inventory'){
     const response=await fetch(base+'/api/geaex/inventory',{redirect:'error',signal:AbortSignal.timeout(5000)});
     if(response.status===404 && (await response.json()).error?.startsWith('No data cached for that player')){
       result.inventory='awaiting first join';continue;
     }
     assert.equal(response.status,200);
     result.inventory=(await response.json()).online?'online':'cached';
     continue;
   }
   const data=await read('/api/geaex/'+key);
   result[key]=key.includes('link') ? !!data.linked : key==='market/listings'? data.listings.length : data.ok!==false;
 }
 const unknown=await fetch(base+'/lab/undefined',{redirect:'error'});
 assert.equal(unknown.status,404);
 await new Promise(resolve=>setTimeout(resolve,2300));
 const last=await frame();
 assert(last.time>first.time);
 result.framesAdvancing=true;
 console.log(JSON.stringify(result));
})().catch(e=>{console.error(e.message);process.exitCode=1});
