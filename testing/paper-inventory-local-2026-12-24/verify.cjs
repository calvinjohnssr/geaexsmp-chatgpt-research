// Read-only checks for the real local bridge. No names, credentials or item payloads are printed.
const assert=require('node:assert/strict');
const base='http://127.0.0.1:18747/api/geaex/';
async function get(route){
 const r=await fetch(base+route,{redirect:'error',signal:AbortSignal.timeout(15000)});
 assert.equal(r.status,200,route+' returned '+r.status);
 const data=await r.json();assert.notEqual(data.ok,false,route);return data
}
(async()=>{
 const link=await get('link');assert.equal(link.linked,true,'Link a local player first');
 console.log('PASS linked account');
 const inv=await get('inventory');assert.equal(inv.online,true);
 const items=inv.inventory.filter(Boolean);
 assert.equal(new Set(items.map(i=>i.slot)).size,items.length);
 assert(items.every(i=>Number.isInteger(i.slot)&&i.slot>=0&&i.slot<=40&&Number.isInteger(i.count)&&i.count>0));
 console.log('PASS online inventory, occupied slots:',items.length);
 const config=await get('market/config');
 console.log('Market enabled:',config.enabled,'economy:',config.economyAvailable,'fee %:',config.feePercent);
 for(const [path,key] of Object.entries({'market/listings':'listings','market/shops':'shops','market/me/listings':'listings','market/me/history':'history','market/me/deliveries':'deliveries','kits':'kits','shulkers':'shulkers'})){
  const r=await get(path);assert(Array.isArray(r[key]),path);console.log('PASS',path,r[key].length)
 }
 for(const route of ['market/me','market/me/shop']){await get(route);console.log('PASS',route)}
 const ac=new AbortController(),timer=setTimeout(()=>ac.abort(),18000);
 try{
  const stream=await fetch(base+'events',{signal:ac.signal,redirect:'error'});
  assert.equal(stream.status,200);assert.match(stream.headers.get('content-type'),/text\/event-stream/);
  let buf='',ok=false;
  for await(const chunk of stream.body){
   buf+=Buffer.from(chunk).toString();
   const frame=buf.split(/\r?\n\r?\n/).slice(0,-1).find(x=>/event:\s*inventory/.test(x));
   if(!frame)continue;
   const data=JSON.parse(frame.match(/data:\s*(.*)/)[1]);
   const shape=x=>x.inventory.filter(Boolean).map(i=>[i.slot,i.id,i.count]).sort((a,b)=>a[0]-b[0]);
   assert(JSON.stringify(shape(data))===JSON.stringify(shape(inv)),'Inventory changed between snapshot and stream. Retry while idle.');
   ok=true;break
  }
  assert(ok);console.log('PASS SSE inventory matches snapshot')
 }finally{clearTimeout(timer);ac.abort()}
})().catch(e=>{console.error('FAIL',e.name,e.name==='AssertionError'?e.message.split('\n')[0]:'local connection or data error');process.exitCode=1})
