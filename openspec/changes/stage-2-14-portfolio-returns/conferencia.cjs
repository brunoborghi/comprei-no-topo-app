// Execute from the Flutter root after the local replay.
const fs = require('node:fs');
const assert = require('node:assert/strict');
const read = name => JSON.parse(fs.readFileSync('build/inv14-'+name+'.json','utf8'));
const {series,instruments,matched} = read('official');
const {report,rights,codes} = read('official-private');
function csv(file,rows){
 const keys=Object.keys(rows[0]);
 function cell(value){
   let s=String(value??'');
   if(/^[=+@-]/.test(s)&&!Number.isFinite(Number(s)))s="'"+s;
   return '"'+s.replaceAll('"','""')+'"';
 }
 fs.writeFileSync(file,[keys.join(';'),...rows.map(r=>keys.map(k=>cell(r[k])).join(';'))].join('\n')+'\n');
}
assert.equal(matched.length,1259);
assert.equal(instruments.length,99);
assert.equal(report.Portfolio.Points.length,82);
const classes=report.Classes.map(c=>({classe:c.Key,meses:c.Points.length,
 saldos:c.Points.filter(p=>p.Input.Balance!=null).length,
 retornos:c.Points.filter(p=>p.ReturnPct!=null).length,
 janelas:c.Windows.length}));
const all=[report.Portfolio,...report.Classes,...report.Instruments];
const points=all.flatMap(c=>c.Points.map(p=>({escopo:c.Scope,chave:c.Key,mes:p.Input.Month,
 saldo:p.Input.Balance,capital:p.Input.Capital,fluxo:p.Input.Flow,renda:p.Input.Income,
 resultado:p.ResultBrl,retornoPct:p.ReturnPct,encadeadoPct:p.LinkedPct,cdiPct:p.Input.CdiPct,motivo:p.Gap})));
assert.equal(points.length,series.length);
csv('build/rentabilidade-historico.csv',points);
csv('build/direitos-historico.csv',rights);
csv(__dirname+'/historico-classes.csv',classes);
csv(__dirname+'/historico-ativos.csv',instruments);
csv(__dirname+'/historico-pontos.csv',series);
csv(__dirname+'/historico-conferencia.csv',matched);
csv(__dirname+'/historico-direitos.csv',rights.map(r=>({id:codes[r.Ticker],tipo:r.Type,origem:r.Source,competencia:r.RecordDate.slice(0,7),pagamento:r.PaymentDate?.slice(0,7),estado:r.Status})));
const counts=(rows,key)=>Object.fromEntries(Object.entries(Object.groupBy(rows,key)).map(([k,v])=>[k,v.length]))
const merge=JSON.parse(fs.readFileSync('build/merge14.json'))
const market='build/market14/'
const hash=file=>require('node:crypto').createHash('sha256').update(fs.readFileSync(market+file)).digest('hex')
const events=JSON.parse(fs.readFileSync(market+'events14.json'))
assert.deepEqual(events.map(e=>e.Id),merge.map(e=>e.Id))
const files=['petr','events14.json','names14.json',...fs.readdirSync(market).filter(f=>/^ipe_cia.*zip$|^009512IPE.*pdf$/.test(f)),...fs.readdirSync(market+'fnet14').map(f=>'fnet14/'+f)].sort()
const manifest=files.map(f=>[f,hash(f)])
fs.writeFileSync('build/fontes14.json',JSON.stringify(manifest))
const data={
 snapshot:require('node:crypto').createHash('sha256').update(JSON.stringify(manifest)).digest('hex'),
 files:files.length,events:hash('events14.json'),input:JSON.parse(fs.readFileSync(market+'stats14.json')),
 merge:counts(merge,x=>x.Source+'_'+x.status),
 comparison:counts(matched,x=>x.status),
 sameNet:matched.filter(x=>x.status==='gross_match'&&x.net).length,
 rights:counts(rights,x=>x.Source+'_'+x.Status),
 paidInstruments:instruments.filter(x=>x.payments).length,
 totalEvents:instruments.reduce((a,x)=>a+x.events,0),
 available:counts(series.filter(x=>x.available),x=>x.scope)
}
fs.writeFileSync(__dirname+'/historico-resumo.json',JSON.stringify(data,null,2)+'\n')
console.log(data)
