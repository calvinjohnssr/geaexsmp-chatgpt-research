'use strict';
// Usable from a standalone browser script or Node. No requests, disk reads or persistence.
const LabMapMath = (() => {
 const int = Number.isSafeInteger;
 function valid(d, now = Date.now()) {
  return !!d && int(d.time) && Math.abs(now-d.time) <= 12000 &&
    int(d.x) && int(d.z) && Array.isArray(d.spawn) && d.spawn.length===2 && d.spawn.every(int) &&
    Array.isArray(d.pixels) && d.pixels.length===6400 && d.pixels.every(v=>int(v)&&v>=0&&v<=0xffffff) &&
    Array.isArray(d.players) && d.players.length<=3 && d.players.every(p=>
      !!p && Object.keys(p).sort().join(',')==='edition,x,z' &&
      ['Java','Bedrock'].includes(p.edition) && int(p.x) && int(p.z));
 }
 function view(d,zoom,pin) {
  if (![1,2,4].includes(zoom))throw RangeError('Invalid map zoom');
  const span=80/zoom;
  const [x,z]=pin||[d.x+40,d.z+40];
  const origin=(base,center)=>Math.min(base+80-span,Math.max(base,center-span/2));
  return {offsetX:origin(d.x,x),offsetZ:origin(d.z,z),scale:640/span};
 }
 function point(offset,scale,fraction){
  if(!(scale>0) || !Number.isFinite(fraction))throw RangeError('Invalid map click');
  return offset+Math.min(640/scale-1,Math.max(0,Math.floor(fraction*640/scale)));
 }
 return Object.freeze({valid,view,point});
})();
if(typeof module==='object')module.exports=LabMapMath;
