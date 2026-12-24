'use strict';
const assert=require('node:assert/strict');
const origin='http://127.0.0.1:18747';
async function read(route){
 const response=await fetch(origin+'/api/geaex/'+route,{redirect:'error',signal:AbortSignal.timeout(8000)});
 assert.equal(response.status,200,route);
 const result=await response.json();assert.equal(result.ok,true,route);return result
}
(async()=>{
 const [config,seller,buyer,inventory,market,delivery]=await Promise.all(['market/config','market/me','buyer/summary','inventory','market/listings','buyer/deliveries'].map(read));
 assert(config.enabled&&config.economyAvailable&&seller.economyAvailable&&buyer.economyAvailable);
 assert.equal(config.feePercent,5);
 const items=(inventory.inventory??inventory.items).filter(Boolean);
 console.log({online:inventory.online,stacks:items.length,emeralds:items.filter(i=>/emerald$/i.test(i.id)).reduce((a,i)=>a+i.count,0),seller:seller.balance,buyer:buyer.balance,pendingSeller:seller.pendingDeliveries,pendingBuyer:buyer.pendingDeliveries,listings:market.listings.length});
 assert.equal(delivery.deliveries.length,buyer.pendingDeliveries);
 if(process.argv.includes('--sold')){
  const [sales,purchases]=await Promise.all(['market/me/history','buyer/history'].map(read));
  assert.equal(sales.history.length,1);assert.equal(purchases.history.length,1);
  const sale=sales.history[0],purchase=purchases.history[0],parcel=delivery.deliveries[0];
  assert.equal(sale.id,purchase.id);assert.equal(parcel.txId,sale.id);
  assert.deepEqual([sale.role,purchase.role,sale.state,sale.sellerPaid],['seller','buyer','PAID',true]);
  assert.deepEqual([sale.totalCents,sale.feeCents,sale.proceedsCents],[10000,500,9500]);
  assert.deepEqual([parcel.state,parcel.item.id,parcel.remaining],['PENDING','minecraft:emerald',1]);
  assert.equal(items.find(i=>i.id==='minecraft:emerald')?.count,11);
  assert.equal(buyer.balance,400);assert.equal(seller.balance,95);assert.equal(seller.pendingDeliveries,0);
  assert.equal(buyer.pendingDeliveries,1);assert.equal(market.listings.length,0);console.log("PASS sale, fee, payout, history and queued item")
 }
})().catch(e=>{console.error(e.message);process.exitCode=1});
