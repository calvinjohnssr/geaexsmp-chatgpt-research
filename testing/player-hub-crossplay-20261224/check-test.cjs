'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const {createServer}=require('node:http');
const {execFile}=require('node:child_process');
const run=require('node:util').promisify(execFile);
const checker=process.argv[2] || require.resolve('./check.cjs');
for(const mode of ['normal','stalled','invalid']){
 test(mode, {concurrency:true}, async t=>{
  let start;
  const server=createServer((req,res)=>{
   const path=req.url;
   if(path==='/')return res.end(['atlas','buyer','roadmap','inventory','marketplace'].map(k=>'<div id="'+k+'"></div>').join(''));
   if(path.endsWith('.css')||path.endsWith('.js'))return res.end(' '.repeat(101));
   if(path==='/lab/atlas'){
    const now=Date.now();
    start??=now;
    const time=mode==='stalled'?start:start+Math.floor((now-start)/2500)*2500;
    return res.end(JSON.stringify({time,x:0,z:0,spawn:[0,0],players:mode==='invalid'?[{edition:'Java',x:'bad',z:2}]:[],pixels:Array(6400).fill(42)}));
   }
   if(path==='/lab/undefined'){res.statusCode=404;return res.end()}
   if(path==='/api/geaex/inventory'){res.statusCode=404;return res.end(JSON.stringify({error:'No data cached for that player'}))}
   res.end(JSON.stringify({linked:false,listings:[],ok:true}));
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const result=run(process.execPath,[checker,String(server.address().port)],{timeout:15000});
  if(mode==='normal'){
   const data=JSON.parse((await result).stdout);
   assert.equal(data.framesAdvancing,true);
   assert.equal(data.inventory,'awaiting first join');
  }else await assert.rejects(result,e=>e.code===1 && e.stderr.includes(mode==='invalid'?'Invalid atlas frame':'Atlas stalled'));
 });
}
