'use strict';
// Independent assertions for a single one-emerald test. No account names, network access or credentials.
const assert=require('node:assert/strict');
function check(s) {
 assert(['queued','delivered'].includes(s.phase));
 const queued=s.phase==='queued';
 assert.equal(s.orders,1);
 assert.equal(s.buyerHistory,1);
 assert.equal(s.sellerHistory,1);
 assert.equal(s.sameOrder,true);
 assert.equal(s.listings,0);
 assert.equal(s.sellerItems,2);
 assert.equal(s.buyerItems,queued?0:1);
 assert.equal(s.pending,queued?1:0);
 assert.equal(s.sellerItems+s.buyerItems+s.pending,3);
 assert.equal(s.sellerBalance,95);
 assert.equal(s.buyerBalance,100);
 assert.equal(s.fee,5);
 assert.equal(s.sellerBalance+s.buyerBalance+s.fee,200);
 assert.equal(s.paid,true);
 assert.equal(s.deliveryState,queued?'PENDING':'DELIVERED');
 return true;
}
module.exports=check;
if(require.main===module) {
 const queued={phase:'queued',orders:1,buyerHistory:1,sellerHistory:1,sameOrder:true,listings:0,sellerItems:2,buyerItems:0,pending:1,sellerBalance:95,buyerBalance:100,fee:5,paid:true,deliveryState:'PENDING'};
 const delivered={...queued,phase:'delivered',buyerItems:1,pending:0,deliveryState:'DELIVERED'};
 assert(check(queued));assert(check(delivered));
 for(const variation of [{buyerBalance:0},{orders:2},{pending:1},{buyerItems:2},{sellerBalance:0},{sameOrder:false},{deliveryState:'PENDING'}]) {
   assert.throws(()=>check({...delivered,...variation}));
 }
 console.log('PASS 2 synthetic receipts and 7 failure cases');
}
