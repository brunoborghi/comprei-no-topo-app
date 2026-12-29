// Executar a partir do repositório Flutter. O relatório nominal permanece em build.
const fs = require('node:fs');
const assert = require('node:assert/strict');
const a = './', d = __dirname + '/';
const read = path => fs.readFileSync(path, 'utf8');
const save = (path, data) => fs.writeFileSync(path, data);
{let z=JSON.parse(read(a+'build/inv14-aggregate.json')),rows=JSON.parse(read(a+'build/inv14-private.json'))
assert.equal(z.monthly.length, 82);
assert.equal(z.checks.reduce((sum,x)=>sum+x.lines,0), 1682);
assert.equal(z.checks.filter(x=>x.open).length, 39);
assert.deepEqual(rows.map(x=>x.row), z.checks);
function csv(path,arr){const keys=Object.keys(arr[0]);save(path,[keys.join(';'),...arr.map(o=>keys.map(k=>{let q=String(o[k]??'');if(/^[=+@-]/.test(q)&&!Number.isFinite(Number(q)))q="'"+q;return '"'+q.replaceAll('"','""')+'"'}).join(';'))].join('\n')+'\n')}
assert.equal(z.assets,39);
assert.equal(z.checks.filter(x=>x.quantity==='same').length,33);
if (z.rights && z.withdrawals) {
  assert.ok([196,1265].includes(z.rights.length));
  if(z.rights.length===1265)csv(d+'mensal-p0.csv',z.incomeChecks);
  assert.equal(z.withdrawals.length,595);
  const detail=JSON.parse(read(a+'build/inv14-p0-private.json'));
  const events=detail.filter(x=>x.record);
  const sales=detail.filter(x=>x.externalId);
  assert.equal(events.length,z.rights.length);
  assert.equal(sales.length,z.withdrawals.length);
  csv(a+'build/proventos-p0-privado.csv',events);
  csv(a+'build/resgates-p0-privado.csv',sales);
  csv(d+'proventos-por-ativo-p0.csv',z.rights);
  csv(d+'resgates-p0.csv',z.withdrawals);
  csv(d+'posicoes-p0.csv',z.checks.filter(x=>x.open||x.engine).map(({id,cls,open,engine,quantity,balance,comparison,points,quotes,valued,rates,gap})=>({id,cls,open,engine,quantity,balance,comparison,points,quotes,valued,rates,gap})));
} else {
csv(d+'proventos-revisao.csv',z.incomeChecks)
csv(d+'carteira-revisao.csv',z.monthly)
csv(d+'cobertura-revisao.csv',z.checks.flatMap(x=>x.observations.map(o=>({id:x.id,classe:x.cls,...o,saldo:!x.missing.includes(o.month)}))))
csv(d+'posicoes-revisao.csv',z.checks.filter(x=>x.open||x.engine).map(({id,cls,open,engine,quantity,balance,comparison,points,quotes,valued,rates,gap})=>({id,cls,open,engine,quantity,balance,comparison,points,quotes,valued,rates,gap})))
}
csv(a+'build/homologacao14-privada.csv',rows.map(({key,row:x,...vals})=>({id:x.id,ticker:key,classe:x.cls,...vals,deltaBRL:vals.exportBrl&&vals.engineBrl!=null?(vals.engineBrl-Number(vals.exportBrl)).toFixed(4):'',quantidade:x.quantity,saldo:x.balance,retorno:x.comparison,lacuna:x.gap})))
for(let cls of new Set(z.checks.map(x=>x.cls))){let group=z.checks.filter(x=>x.cls===cls);console.log(cls,group.length,...['lines','points','quotes','valued','rates'].map(k=>group.reduce((a,x)=>a+x[k],0)))}
console.log(z.monthly.filter(m=>!m.cdi||m.balance));}