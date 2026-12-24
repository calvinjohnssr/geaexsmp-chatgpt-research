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
let selected;
el('pick').onclick=async()=>{
 const slot=document.querySelector('#pack .slot[aria-pressed=true]');
 const msg=el('moveMsg'),btn=el('pick');
 if(!slot||!['Inventory slot','Equipment','Hotbar'].includes(slot.dataset.zone)){msg.textContent='Select a player slot first.';return}
 const index=Number(slot.dataset.slot);
 if(!selected){
  if(!slot.classList.contains('full')){msg.textContent='Choose a stack.';return}
  selected={index,label:slot.title,ref:slot};btn.textContent='Confirm destination';msg.textContent='Select another slot, then confirm.';return
 }
 const previous=selected;selected=null;btn.textContent='Move selected stack';
 if(!previous.ref.isConnected||index===previous.index){msg.textContent='Selection changed or cancelled. Select again.';return}
 if(!confirm('Local world only. Move '+previous.label+' to '+slot.title+'?')){msg.textContent='Cancelled.';return}
 btn.disabled=true;
 try{await plugin('inventory/move',{from:previous.index,to:index});msg.textContent='Local move saved.';await start()}
 catch(e){msg.textContent=e.message}finally{btn.disabled=false}
};
const views={'Auction House':['market/listings?type=AUCTION','listings'],Shops:['market/shops','shops'],'My listings':['market/me/listings','listings'],History:['market/me/history','history'],Deliveries:['market/me/deliveries','deliveries'],Kits:['kits','kits']};
let seq=0;
async function loadMarket(name){
 const id=++seq,out=el('feed');out.textContent='Checking local plugin…';
 try{
  const [route,field]=views[name],data=await plugin(route);if(seq!==id)return;
  const items=data[field];out.textContent=name+' · '+(items?.length??0);
  for(const item of items||[]){const row=document.createElement('p');row.textContent=[item.name||item.item?.name||item.item?.id||item.kind,item.description,item.quantity&&'× '+item.quantity,item.price&&'$'+item.price,item.state].filter(Boolean).join(' · ');out.append(row)}
 }catch(e){if(id===seq)out.textContent=e.message}
}
for(const name of Object.keys(views)){const b=document.createElement('button');b.textContent=name;b.onclick=()=>loadMarket(name);el('choices').append(b)}
plugin('market/config').then(c=>el('economy').textContent='Sales fee '+c.feePercent+'% · '+(c.economyAvailable?'Economy detected':'No economy provider connected')).catch(()=>el('economy').textContent='Local market unavailable');
loadMarket('Auction House');
