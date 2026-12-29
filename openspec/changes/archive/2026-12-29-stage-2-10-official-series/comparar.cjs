const fs = require('node:fs');
const assert = require('node:assert/strict');
const read = name => JSON.parse(fs.readFileSync(__dirname+'/'+name+'.json','utf8'));
const expected=['2025-04-17','2025-04-22','2025-04-23'];
const byId={};
for (const id of [11,1178]) {
  const bcb=read('bcb-'+id).map(x=>[x.data.split('/').reverse().join('-'),Number(x.valor)]);
  const finbr=read('finbr-'+id).map(x=>[x.data.slice(0,10),x[id]]);
  assert.deepEqual(bcb.map(x=>x[0]),expected);
  assert.deepEqual(finbr,bcb);
  byId[id]=Object.fromEntries(bcb);
}
for (const day of expected) {
  const daily=byId[11][day], annual=byId[1178][day];
  const converted=100*((1+daily/100)**252-1);
  const delta=converted-annual;
  console.log({day,daily,annual,converted,delta});
  assert.ok(Math.abs(delta)<0.005);
}
