'use strict';
const el=id=>document.getElementById(id);
async function plugin(route,data){
 const result=await fetch('/api/geaex/'+route,data?{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)}:{cache:'no-store'});
 const r=await result.json();if(!result.ok||r.ok===false)throw Error(r.error||'Link the local player first.');return r
}
el('redeem').onclick=async()=>{
 const code=el('code').value.trim();el('code').value='';el('redeem').disabled=true;
 try{el('resultLink').textContent='';await plugin('link',{code});await start();loadMarket('Auction House')}
 catch(e){el('resultLink').textContent=e.message}finally{el('redeem').disabled=false}
};
let selected,busy=false;
function release(){
 selected?.setAttribute('aria-pressed','false');selected=null;
 el('pack').classList.remove('picking');
 document.querySelectorAll('.target').forEach(b=>b.classList.remove('target'));
 el('detail').textContent='Choose a stack, then its destination. Or drag it directly.'
}
function choose(b){
 release();selected=b;b.setAttribute('aria-pressed','true');
 el('pack').classList.add('picking');el('moveMsg').textContent='';
 el('detail').textContent=b.title+' → Choose a slot · Esc to cancel'
}
document.addEventListener('keydown',e=>{if(e.key==='Escape')release()});
async function move(to){
 if(busy||!selected?.isConnected||!to.isConnected)return;
 const from=selected;release();if(from===to)return;
 await send('inventory/move',{from:+from.dataset.slot,to:+to.dataset.slot},'Moved to '+to.title.split(' · ')[0],true)
}
function wireSlot(b,item){
 if(item){
  const key=item.id.replace(/^minecraft:/,'').toLowerCase();
  if(/^[a-z0-9_]+$/.test(key)){
   const icon=document.createElement('img');icon.alt='';icon.draggable=false;
   icon.onload=()=>{if(b.firstChild)b.firstChild.replaceWith(icon)};
   icon.src='/art/'+key+'.png'
  }
 }
 if(!el('pack').classList.contains('online')){b.onclick=()=>el('detail').textContent=b.title+' · Offline';return}
 b.onclick=()=>{
  if(busy)return;
  if(selected)return move(b);
  if(item)choose(b);else el('detail').textContent=b.title+' · Choose an item first.'
 };
 b.classList.add('movable');
 if(!item)return;
 let drag=null,ignore=false;
 const click=b.onclick;
 b.onclick=e=>{if(!ignore||!e.detail)click()};
 function finish(){
  if(drag?.active)release();
  drag=null;b.classList.remove('dragging')
 }
 b.onpointerdown=e=>{
  if(busy||!e.isPrimary||e.button!==0)return;
  ignore=false;drag={x:e.clientX,y:e.clientY,id:e.pointerId};
  b.setPointerCapture(e.pointerId)
 };
 const target=e=>document.elementFromPoint(e.clientX,e.clientY)?.closest('.movable');
 b.onpointermove=e=>{
  if(!drag||drag.id!==e.pointerId)return;
  if(!drag.active){
   if(Math.hypot(e.clientX-drag.x,e.clientY-drag.y)<6)return;
   choose(b);drag.active=ignore=true;b.classList.add('dragging')
  }
  drag.over?.classList.remove('target');drag.over=target(e);drag.over?.classList.add('target')
 };
 b.onpointerup=e=>{
  if(drag?.id!==e.pointerId)return;
  const dest=target(e);
  if(drag.active&&selected===b&&dest)move(dest);
  finish()
 };
 b.onlostpointercapture=b.onpointercancel=finish;
}
async function send(route,data,label,moving=false){
 if(busy)return;
 busy=true;release();const out=el(moving?'moveMsg':'receipt');out.textContent='Saving…';
 try{await plugin(route,data);out.textContent=label}
 catch(e){out.textContent=e.message}
 finally{
  await start();if(!moving)await loadMarket('Auction House');busy=false
 }
}
el('sell').onclick=()=>{
 if(!el('stock').value)return el('receipt').textContent='Select a stack first.';
 send('market/sell',{slot:+el('stock').value,quantity:+el('qty').value,price:+el('price').value},'Listing created.')
};
el('claim').onclick=()=>send('market/claim',{},'Claim processed.');
const views={'Auction House':['market/listings?type=AUCTION','listings'],Shops:['market/shops','shops'],Sell:['market/me/listings','listings'],'My Shop':['market/me/shop','shop'],'Sales & Purchases':['market/me/history','history'],Deliveries:['market/me/deliveries','deliveries'],Kits:['kits','kits']};
document.querySelectorAll('header details').forEach(menu=>menu.ontoggle=()=>{
 if(menu.open)for(const other of document.querySelectorAll('header details'))if(menu!==other)other.open=false
});
document.addEventListener('click',e=>{
 const tab=e.target.closest('[data-tab]');
 if(tab){loadMarket(tab.dataset.tab);el('trade').scrollIntoView()}
 for(const m of document.querySelectorAll('header details'))if(tab||!m.contains(e.target))m.open=false
});
let seq=0;
async function loadMarket(name){
 const id=++seq,out=el('feed');out.textContent='Checking local plugin…';
 try{
  const [route,field]=views[name],data=await plugin(route);if(seq!==id)return;
  for(const b of el('choices').children)b.setAttribute('aria-pressed',String(name===b.textContent));
  const [seller,buyer]=await Promise.all([plugin('market/me'),plugin('buyer/summary').catch(()=>null)]);
  if(seq!==id)return;
  el('wallet').textContent='You $'+seller.balance+' · '+seller.pendingDeliveries+' pending'+(buyer?'   /   Test buyer $'+buyer.balance+' · '+buyer.pendingDeliveries+' pending':'');
  el('sale').hidden=name!=='Sell';el('claim').hidden=name!=='Deliveries';
  const items=field==='shop'?(data.shop?[data.shop]:[]):data[field];out.textContent=name==='My Shop'&&!items.length?'No local shop yet.':(name==='Sell'?'My listings':name)+' · '+(items?.length??0);
  for(const item of items||[]){const row=document.createElement('p');row.textContent=[item.name||item.item?.name||item.item?.id||item.kind,item.description,item.quantity&&'× '+item.quantity,item.price&&'$'+item.price,item.status||item.state,item.role,item.total&&'Total '+item.total,item.fee&&'Fee '+item.fee,item.proceeds&&'Net '+item.proceeds,item.deliveryState&&'Delivery '+item.deliveryState].filter(Boolean).join(' · ');out.append(row);
   if(field==='listings'&&item.id&&item.quantity>0){
    for(const [op,label] of [['cancel','Cancel listing'],['buy','Buy as test NPC']]){
     const btn=document.createElement('button');btn.textContent=label;btn.onclick=()=>send('market/'+op+'/'+item.id,{quantity:item.quantity||1,requestId:crypto.randomUUID()},op==='buy'?'Purchase processed.':'Listing cancelled.');row.append(btn)
    }
   }}
 }catch(e){if(id===seq)out.textContent=e.message}
}
for(const name of Object.keys(views)){const b=document.createElement('button');b.textContent=name;b.onclick=()=>loadMarket(name);el('choices').append(b)}
plugin('market/config').then(c=>el('economy').textContent='Sales fee '+c.feePercent+'% · '+(c.economyAvailable?'Economy detected':'No economy provider connected')).catch(()=>el('economy').textContent='Local market unavailable');
loadMarket('Auction House');
