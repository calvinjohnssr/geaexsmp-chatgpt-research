'use strict';
// Single-user development adapter. Never forward browser headers or player IDs.
const fs=require('node:fs'),path=require('node:path'),http=require('node:http');
const {Readable}=require('node:stream');
const host='127.0.0.1:18747',origin='http://'+host,api='http://127.0.0.1:18748/api/';
const config=fs.readFileSync(path.resolve(__dirname,'../../work/paper/plugins/GeaexInventorySync/config.yml'),'utf8');
const key=config.match(/^secret: '([a-f0-9]{64})'/m)?.[1];
if(!key||!config.includes("bind-address: '127.0.0.1'")||!config.includes('port: 18748'))throw Error('Local plugin settings unavailable');
const account='accounts/lab01/';
const gets=new Map(Object.entries({
 'buyer/summary':'accounts/labnpc01/market/summary','buyer/history':'accounts/labnpc01/market/history','buyer/deliveries':'accounts/labnpc01/market/deliveries',
 'link':account+'link','inventory':account+'inventory','events':account+'events',
 'shulkers':account+'shulkers','kits':account+'kits',
 'market/config':'market/config','market/listings':'market/listings','market/shops':'market/shops',
 'market/me':account+'market/summary','market/me/shop':account+'market/shop',
 'market/me/listings':account+'market/listings','market/me/history':account+'market/history',
 'market/me/deliveries':account+'market/deliveries'
}));
const files=new Map([['/','index.html'],['/player.css','player.css'],['/player.js','player.js'],['/paper.js','paper.js']]);
function call(route,body,signal){
 return fetch(api+route,{redirect:'error',method:body?'POST':'GET',signal:signal||AbortSignal.timeout(12000),
 headers:{Authorization:'Bearer '+key,...(body?{'Content-Type':'application/json'}:{})},
 body:body?JSON.stringify(body):undefined})
}
async function handle(req,res){
 const reply=(data,status=200)=>{res.writeHead(status,{'Content-Type':'application/json'});res.end(JSON.stringify(data))};
 res.setHeader('Cache-Control','private, no-store');res.setHeader('X-Content-Type-Options','nosniff');
 res.setHeader('Content-Security-Policy',"default-src 'self'; object-src 'none'; frame-ancestors 'none'; form-action 'none'; base-uri 'none'");
 if(req.headers.host!==host||(req.headers.origin&&req.headers.origin!==origin)||!['same-origin','none',undefined].includes(req.headers['sec-fetch-site']))return reply({},403);
 const u=new URL(req.url,origin);
 if(u.origin!==origin)return reply({},403);
 if(req.method==='GET'&&/^\/art\/[a-z0-9_]{1,64}\.png$/.test(u.pathname)){
  const img=path.resolve(__dirname,'../../work/site-art',path.basename(u.pathname));
  if(!fs.existsSync(img))return reply({},404);
  res.setHeader('Content-Type','image/png');return res.end(fs.readFileSync(img))
 }
 if(req.method==='GET'&&files.has(u.pathname)){
  const name=files.get(u.pathname);
  res.setHeader('Content-Type',({'html':'text/html','css':'text/css','js':'text/javascript'})[name.split('.')[1]]+'; charset=utf-8');
  return res.end(fs.readFileSync(path.join(__dirname,name)))
 }
 if(!u.pathname.startsWith('/api/geaex/'))return reply({},404);
 const route=u.pathname.slice(11);
 let target,body;
 if(req.method==='GET'){
  target=gets.get(route);
  if(/^shulkers\/(inv|ender|placed)(%3A|:)[A-Za-z0-9_-]{1,80}$/i.test(route))target=account+route;
  if(route==='market/listings'){
   const q=new URLSearchParams();
   for(const k of ['type','shop','q','sort','enchanted','page','pageSize'])if(u.searchParams.has(k))q.set(k,u.searchParams.get(k).slice(0,80));
   if(q.size)target+='?'+q;
  }
 }else if(req.method==='POST'){
  if(req.headers.origin!==origin||req.headers['content-type']!=='application/json')return reply({},403);
  let raw='';for await(const c of req){raw+=c;if(raw.length>1024)return reply({},413)}
  let b;try{b=JSON.parse(raw)}catch{return reply({},400)}
  if(!b||typeof b!=='object')return reply({},400);
  if(route==='market/sell'){
   const {slot,quantity,price}=b;
   if(![slot,quantity,price].every(Number.isSafeInteger)||slot<0||slot>35||quantity<1||quantity>64||price<1||price>10000)return reply({error:'Check stack, quantity and price.'},400);
   target=account+'market/listings';body={slot,quantity,price,hours:12,type:'AUCTION',partial:false}
  }else if(route==='market/claim'){
   target=account+'market/claim';body={}
  }else if(/^market\/(cancel|buy|self)\/[A-Za-z0-9_-]{1,64}$/.test(route)){
   const [,op,id]=route.split('/');
   if(op==='cancel'){target=account+'market/listings/'+id+'/cancel';body={}}
   else{
    if(!Number.isInteger(b.quantity)||b.quantity<1||b.quantity>64||!/^([a-f0-9-]{36})$/.test(b.requestId))return reply({},400);
    target=(op==='buy'?'accounts/labnpc01/':account)+'market/buy/'+id;
    body={quantity:b.quantity,requestId:b.requestId}
   }
  }else if(route==='link'){
   if(typeof b?.code!=='string'||!/^[-A-Za-z0-9]{4,32}$/.test(b.code))return reply({error:'Enter a local link code.'},400);
   target='link/redeem';body={websiteUserId:'lab01',code:b.code}
  }else if(route==='inventory/move'){
   if(![b?.from,b?.to].every(x=>Number.isInteger(x)&&x>=0&&x<=40)||b.from===b.to)return reply({error:'Invalid slots.'},400);
   target=account+'inventory/move';body={from:b.from,to:b.to}
  }
 }
 if(!target)return reply({},404);
 if(route==='events'){
  const abort=new AbortController();res.on('close',()=>abort.abort());
  const upstream=await call(target,null,abort.signal);
  if(!upstream.ok||!upstream.headers.get('content-type')?.includes('text/event-stream')){
   await upstream.body?.cancel();return reply({},upstream.ok?502:upstream.status)
  }
  res.writeHead(200,{'Content-Type':'text/event-stream','Cache-Control':'no-store'});res.flushHeaders();
  Readable.fromWeb(upstream.body).on('error',()=>res.destroy()).pipe(res);return
 }
 const r=await call(target,body),value=await r.json();
 if(route==='link')return reply({ok:value.ok,linked:value.linked,username:value.username,error:value.error},r.status);
 return reply(value,r.status)
}
const server=http.createServer((req,res)=>handle(req,res).catch(()=>{if(!res.headersSent)res.writeHead(502,{'Content-Type':'application/json'});res.end('{"error":"Local plugin unavailable"}')}));
server.listen(18747,'127.0.0.1',()=>console.log('Local Paper hub '+origin));
