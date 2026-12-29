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
csv('build/rentabilidade-p0e.csv',points);
csv('build/direitos-p0e.csv',rights);
csv(__dirname+'/p0e-classes.csv',classes);
csv(__dirname+'/p0e-ativos.csv',instruments);
csv(__dirname+'/p0e-pontos.csv',series);
csv(__dirname+'/p0e-conferencia.csv',matched);
csv(__dirname+'/p0e-direitos.csv',rights.map(r=>({id:codes[r.Ticker],tipo:r.Type,origem:r.Source,competencia:r.RecordDate.slice(0,7),pagamento:r.PaymentDate?.slice(0,7),estado:r.Status})));
const counts=(rows,key)=>Object.fromEntries(Object.entries(Object.groupBy(rows,key)).map(([k,v])=>[k,v.length]))
const merge=JSON.parse(fs.readFileSync('build/merge14.json'))
const market='build/market14/'
const hash=file=>require('node:crypto').createHash('sha256').update(fs.readFileSync(market+file)).digest('hex')
const release=fs.readFileSync(market+'release14e.txt','utf8').trim()+'.json'
assert.equal(hash(release)+'.json',release)
const events=JSON.parse(fs.readFileSync(market+release))
assert.deepEqual(events.map(e=>e.Id),merge.map(e=>e.Id))
const files=[release,'bb.pdf','bolsa.html',...['hist','avisos','novos','fatos'].flatMap(dir=>fs.readdirSync(market+dir).map(f=>dir+'/'+f)),...fs.readdirSync(market).filter(f=>/^20\d\d.data$/.test(f)),'petr','events14.json','names14.json',...fs.readdirSync(market).filter(f=>/^ipe_cia.*zip$|^009512IPE.*pdf$/.test(f)),...fs.readdirSync(market+'fnet14').map(f=>'fnet14/'+f)].sort()
const manifest=files.map(f=>[f,hash(f)])
fs.writeFileSync('build/fontes14e.json',JSON.stringify(manifest))
const data={
 snapshot:require('node:crypto').createHash('sha256').update(JSON.stringify(manifest)).digest('hex'),
 files:files.length,events:hash(release),input:JSON.parse(fs.readFileSync(market+'stats14.json')),
 merge:counts(merge,x=>x.Source+'_'+x.status),
 comparison:counts(matched,x=>x.status),
 sameNet:matched.filter(x=>x.status==='gross_match'&&x.net).length,
 rights:counts(rights,x=>x.Source+'_'+x.Status),
 paidInstruments:instruments.filter(x=>x.payments).length,
 totalEvents:instruments.reduce((a,x)=>a+x.events,0),
 available:counts(series.filter(x=>x.available),x=>x.scope)
}
const previous=fs.readFileSync(__dirname+'/p0d-conferencia.csv','utf8').trim().split(/\r?\n/).slice(1)
assert.equal(previous.length,matched.length)
const transitions=matched.map((r,i)=>{
 const [id,month,status]=previous[i].replaceAll('"','').split(';')
 assert.equal(id,r.id)
 assert.equal(month,r.month)
 return {id,month,previous:status,current:r.status}
})
csv(__dirname+'/p0e-transicoes.csv',transitions)
const coverage=series.filter(p=>p.scope==='instrument'&&instruments.some(x=>x.id===p.id&&x.official)).map(p=>{
 const book=rights.filter(r=>codes[r.Ticker]===p.id)
 const paid=book.filter(r=>r.Status==='paid'&&r.PaymentDate.startsWith(p.month)).length
 const pending=book.filter(r=>r.Status==='missing_payment'&&r.RecordDate.startsWith(p.month)).length
 return {id:p.id,month:p.month,paid,pending,evidence:pending?'pending_date':paid?'observed':'unknown',certified:false}
})
csv(__dirname+'/p0e-cobertura.csv',coverage)
const raw=read('recebidos')
assert.equal(raw.length,matched.length)
const external=raw.filter((row,i)=>{assert.equal(codes[row[0]],matched[i].id);return matched[i].status==='outside_source'})
data.external={payments:external.length,codes:new Set(external.map(row=>row[0])).size,brlOnly:external.filter(row=>row.slice(7).every(v=>v.startsWith('R$'))).length}
const aggregate=read('aggregate')
data.withdrawals={total:aggregate.withdrawals.length,missing:counts(aggregate.withdrawals.filter(x=>x.uncovered),x=>x.id)}
data.summaryBytes=aggregate.summaryBytes
data.separateBytes=aggregate.separateBytes
data.gaps=counts(matched.filter(x=>x.status==='no_dated_event'),x=>x.id)
data.transitions=counts(transitions,r=>r.previous+' => '+r.current)
data.coverage=counts(coverage,r=>r.evidence)
fs.writeFileSync(__dirname+'/p0e-resumo.json',JSON.stringify(data,null,2)+'\n')
console.log(data)
