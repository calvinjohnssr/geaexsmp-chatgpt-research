'use strict';
const $=id=>document.getElementById(id);

let generation=0,stream,controller,boxId=0,boxRequest=0;
const range=(start,n)=>Array.from({length:n},(_,i)=>start+i);
const text=(v,fallback='')=>typeof v==='string'?v.slice(0,100):fallback;
function parse(items,n){
 if(!Array.isArray(items)||items.length>n)throw Error();
 const result=new Map();
 for(const v of items){
  if(v===null)continue;
  if(!v||!Number.isInteger(v.slot)||v.slot<0||v.slot>=n||result.has(v.slot)||!text(v.id)||!Number.isSafeInteger(v.count)||v.count<1)throw Error();
  result.set(v.slot,{name:text(v.name)||v.id.replace(/^minecraft:/,'').replaceAll('_',' '),count:v.count,id:text(v.id)});
 }
 return result;
}
function grid(id,indices,map,zone){
 const root=$(id);root.replaceChildren();
 for(const s of indices){
  const item=map.get(s),b=document.createElement('button');
  const label=zone==='Equipment'?['Helmet','Chest','Leggings','Boots','Offhand'][s-36]:zone==='Result'?'Crafting result':zone+' '+(s+1);
  const desc=label+' · '+(item?item.name+' × '+item.count:'Empty');
  b.dataset.slot=s;b.dataset.zone=zone;b.className=item?'slot full':'slot';b.title=desc;b.setAttribute('aria-label',desc);b.setAttribute('aria-pressed','false');b.dataset.key=item?(item.id+' '+item.name).toLowerCase():'';
  b.textContent=item?item.id.replace(/^minecraft:/,'').split('_').map(w=>w[0]).join('').slice(0,2).toUpperCase():'·';
  if(item&&item.count>1){let badge=document.createElement('span');badge.textContent=item.count;b.append(badge)}
  if(['storage','bar','gear'].includes(id))wireSlot(b,item);
  else b.onclick=()=>{cancelPick();$('detail').textContent=desc+' · View only'};
  root.append(b);
 }
}
function filter(){
 const q=$('search').value.trim().toLowerCase();let hits=0;
 for(const b of document.querySelectorAll('.slot')){
  const match=b.dataset.key&&b.dataset.key.includes(q);b.classList.toggle('dim',!!q&&!match);
  if(match)hits++;
 }
 $('count').textContent=q?hits+' matching slots':document.querySelectorAll('#storage .full,#bar .full,#gear .full').length+' / 41 occupied';
}
function resetBoxes(){
 boxId++;boxRequest++;$('boxes').open=false;$('list').replaceChildren();$('contents').replaceChildren()
}
let lastState='';
function cancelPick(){
 if(selected) $('moveMsg').textContent='Inventory updated. Choose the stack again.';
 release();
}
function clearView(){
 lastState='';cancelPick();$('stock').replaceChildren();
 $('pack').hidden=true;resetBoxes();$('player').textContent='';$('search').value='';$('stamp').textContent='';$('detail').textContent='';$('count').textContent='';
 for(const id of ['bar','storage','gear','craft','result'])$(id).replaceChildren()
}
function display(data,username,source){
 if(data.ok===false||typeof data.online!=='boolean')throw Error();
 const inv=parse(data.inventory??data.items,41),craft=parse(data.crafting??[],4);
 const result=parse(data.craftingResult?[{...data.craftingResult,slot:0}]:[],1);
 const signature=JSON.stringify([username,data.online,[...inv],[...craft],[...result]]);
 if(lastState===signature){
  $('stamp').textContent='Received '+new Date().toLocaleTimeString();
  $('status').textContent=source+' · '+(data.online?'Player online':'Player offline · saved snapshot');
  return
 }
 lastState=signature;cancelPick();
 $('pack').classList.toggle('online',data.online);
 $('stock').replaceChildren(new Option('Choose a stack',''));
 if(data.online)for(const [s,item] of inv)if(s<36)$('stock').add(new Option(item.name+' × '+item.count+' · slot '+(s+1),s));
 resetBoxes();grid('storage',range(9,27),inv,'Inventory slot');grid('bar',range(0,9),inv,'Hotbar');
 grid('gear',[36,37,38,39,40],inv,'Equipment');grid('craft',range(0,4),craft,'Crafting');grid('result',[0],result,'Result');
 $('player').textContent=username;$('stamp').textContent='Received '+new Date().toLocaleTimeString();
 $('detail').textContent='Choose a stack, then its destination. Or drag it directly.';
 $('status').textContent=source+' · '+(data.online?'Player online':'Player offline · saved snapshot');
 $('pack').hidden=false;filter();
}
async function read(path){
 const r=await fetch('/api/geaex/'+path,{cache:'no-store',credentials:'same-origin',redirect:'error',signal:AbortSignal.any([controller.signal,AbortSignal.timeout(10000)])});
 if(!r.ok)throw Error(String(r.status));const data=await r.json();if(!data||data.ok===false)throw Error();return data
}
function stop(){
 generation++;controller?.abort();stream?.close();stream=null;clearView();$('help').textContent='';
}
function fail(err){
 stop();$('status').textContent=['401','403'].includes(err.message)?'Sign in on the website to view your inventory.':'Inventory unavailable. Check your local Paper server.';
}
async function start(){
 stop();const g=generation;controller=new AbortController();$('status').textContent='Checking your website session…';
 
 try{
  const link=await read('link');if(g!==generation)return;
  $('link').hidden=link.linked!==false;if(link.linked===false){$('status').textContent='No Minecraft account linked.';$('help').textContent='Use the local connection instructions below.';return}
  if(link.linked!==true||!text(link.username))throw Error();
  const name=text(link.username);
  const data=await read('inventory');if(g!==generation)return;
  display(data,name,'Snapshot');
  if(!window.EventSource)return;
  const es=stream=new EventSource('/api/geaex/events');
  es.addEventListener('inventory',e=>{
   if(g!==generation)return;
   try{const payload=JSON.parse(e.data);if(payload.username&&payload.username!==name)throw Error();display(payload,name,'Live update')}catch(err){fail(err)}
  });
  es.onerror=()=>{if(g===generation){stop();$('status').textContent='Connection interrupted. Refresh to reconnect.'}};
 }catch(err){if(g===generation)fail(err)}
}
$('boxes').ontoggle=async()=>{
 if(!$('boxes').open)return;
 const ticket=++boxId;boxRequest++;$('contents').replaceChildren();$('list').textContent='Checking boxes…';
 try{
  const boxes=(await read('shulkers')).shulkers;
  if(ticket!==boxId)return;if(!Array.isArray(boxes))throw Error();
  $('list').textContent=boxes.length?'':'No accessible boxes.';
  for(const box of boxes){
   if(!/^(inv|ender|placed):[a-zA-Z0-9_-]+$/.test(text(box.ref)))continue;
   const b=document.createElement('button');b.textContent=text(box.name)||text(box.material)||'Box '+($('list').children.length+1);
   b.onclick=async()=>{
    const key=++boxRequest;$('contents').replaceChildren();
    try{
     const a=(await read('shulkers/'+encodeURIComponent(box.ref))).contents;
     if(key!==boxRequest)return;grid('contents',range(0,27),parse(a,27),'Box slot');filter();
    }catch(e){if(key===boxRequest)boxError(e)}
   };$('list').append(b)
  }
 }catch(e){if(ticket===boxId)boxError(e)}
};
function boxError(e){if(['401','403'].includes(e.message))return fail(e);$('list').textContent='Box unavailable. Reopen to retry.'}
$('refresh').onclick=start;$('search').oninput=filter;
window.addEventListener('pagehide',stop);window.addEventListener('pageshow',start);
document.addEventListener('visibilitychange',()=>{if(document.hidden){stop();$('status').textContent='Paused.'}else start()});
