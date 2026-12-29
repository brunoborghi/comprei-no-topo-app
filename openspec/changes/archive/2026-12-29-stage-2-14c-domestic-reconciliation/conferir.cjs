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
csv('build/rentabilidade-p0f.csv',points);
csv('build/direitos-p0f.csv',rights);
csv(__dirname+'/p0f-classes.csv',classes);
csv(__dirname+'/p0f-ativos.csv',instruments);
csv(__dirname+'/p0f-pontos.csv',series);
csv(__dirname+'/p0f-conferencia.csv',matched);
csv(__dirname+'/p0f-direitos.csv',rights.map(r=>({id:codes[r.Ticker],tipo:r.Type,origem:r.Source,competencia:r.RecordDate.slice(0,7),pagamento:r.PaymentDate?.slice(0,7),estado:r.Status})));
const counts=(rows,key)=>Object.fromEntries(Object.entries(Object.groupBy(rows,key)).map(([k,v])=>[k,v.length]))
const merge=JSON.parse(fs.readFileSync('build/merge14.json'))
const market='build/market14/'
const hash=file=>require('node:crypto').createHash('sha256').update(fs.readFileSync(market+file)).digest('hex')
const release=fs.readFileSync(market+'release14f.txt','utf8').trim()+'.json'
assert.equal(hash(release)+'.json',release)
const events=JSON.parse(fs.readFileSync(market+release))
assert.deepEqual(events.map(e=>e.Id),merge.map(e=>e.Id))
const files=[release,'galg429650.pdf','bb.pdf','bolsa.html',...['hist','avisos','novos','fatos'].flatMap(dir=>fs.readdirSync(market+dir).map(f=>dir+'/'+f)),...fs.readdirSync(market).filter(f=>/^20\d\d.data$/.test(f)),'petr','events14.json','names14.json',...fs.readdirSync(market).filter(f=>/^ipe_cia.*zip$|^009512IPE.*pdf$/.test(f)),...fs.readdirSync(market+'fnet14').map(f=>'fnet14/'+f)].sort()
const manifest=files.map(f=>[f,hash(f)])
fs.writeFileSync('build/fontes14f.json',JSON.stringify(manifest))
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
const previous=fs.readFileSync(__dirname+'/../2026-12-29-stage-2-14-portfolio-returns/p0e-conferencia.csv','utf8').trim().split(/\r?\n/).slice(1)
assert.equal(previous.length,matched.length)
const transitions=matched.map((r,i)=>{
 const [id,month,status]=previous[i].replaceAll('"','').split(';')
 assert.equal(id,r.id)
 assert.equal(month,r.month)
 return {id,month,previous:status,current:r.status}
})
csv(__dirname+'/p0f-transicoes.csv',transitions)
const coverage=series.filter(p=>p.scope==='instrument'&&instruments.some(x=>x.id===p.id&&x.official)).map(p=>{
 const book=rights.filter(r=>codes[r.Ticker]===p.id)
 const paid=book.filter(r=>r.Status==='paid'&&r.PaymentDate.startsWith(p.month)).length
 const pending=book.filter(r=>r.Status==='missing_payment'&&r.RecordDate.startsWith(p.month)).length
 return {id:p.id,month:p.month,paid,pending,evidence:pending?'pending_date':paid?'observed':'unknown',certified:false}
})
csv(__dirname+'/p0f-cobertura.csv',coverage)
const raw=read('recebidos')
assert.equal(raw.length,matched.length)
const external=raw.filter((row,i)=>{assert.equal(codes[row[0]],matched[i].id);return matched[i].status==='outside_source'})
data.external={payments:external.length,codes:new Set(external.map(row=>row[0])).size,brlOnly:external.filter(row=>row.slice(7).every(v=>v.startsWith('R$'))).length}
const aggregate=read('aggregate')
data.withdrawals={total:aggregate.withdrawals.length,missing:counts(aggregate.withdrawals.filter(x=>x.uncovered),x=>x.id)}
data.summaryBytes=aggregate.summaryBytes
data.separateBytes=aggregate.separateBytes
data.gaps=counts(matched.filter(x=>x.status==='no_dated_event'),x=>x.id)
const iso=s=>s.split('/').reverse().join('-')
const br=s=>Number(s.replace(/[^\d,.-]/g,'').replaceAll('.','').replace(',','.'))
const money=x=>Math.abs(x)<=0.0100001
const adj=JSON.parse(fs.readFileSync(market+'ajustes14f.json'))
const bbse={'2021-02-25':0.00131391045,'2022-02-23':0.01289391504,'2026-03-02':0.05684162552}
const groups=new Map()
const taxes=[],diffs=[]
for(const [i,x] of matched.entries()){
 const [ticker,,status,type,record,payment,qty,,gross,net]=raw[i]
 const d=iso(record),p=iso(payment)
 assert.equal(x.month,p.slice(0,7))
 const candidates=rights.filter(y=>y.Ticker===ticker&&y.RecordDate===d&&y.PaymentDate===p&&y.Status==='paid'&&(y.Type==='JCP')===(type==='JSCP'))
 if(x.status==='ambiguous'){
   const k=[ticker,d,p,type].join('/')
   if(!groups.has(k))groups.set(k,{id:x.id,month:x.month,rows:0,entries:candidates.length,expected:0,actual:candidates.reduce((s,y)=>s+y.GrossNative,0)})
   const g=groups.get(k);g.rows++;g.expected+=br(gross)
 }
 if(x.status==='taxable_pending'){
   const rate=ticker==='BBSE3'?bbse[p]:ticker==='PETR4'?adj.find(y=>y.record===d&&y.payment===p)?.adjustment:null
   taxes.push({id:x.id,month:x.month,documentedAdjustment:!!rate,conditionalGross:rate?money(br(qty)*Number(rate)-br(gross)):null,netBelowGross:br(net)<br(gross),withholdingVerified:false})
 }
 if(x.status==='gross_diff'){
   assert.equal(candidates.length,1)
   const y=candidates[0]
   diffs.push({id:x.id,month:x.month,source:y.Source,sameQuantity:y.Quantity===br(qty),absoluteDifference:Math.abs(y.GrossNative-br(gross)).toFixed(6)})
 }
}
const grouped=[...groups.values()].map(({expected,actual,...g})=>({...g,sameGross:money(expected-actual)}))
csv(__dirname+'/parcelas.csv',grouped)
csv(__dirname+'/tributaveis.csv',taxes)
csv(__dirname+'/divergencias.csv',diffs)
const triage=transitions.flatMap((x,i)=>{
 if(x.previous!=='no_dated_event')return []
 const [ticker,,,type,record,payment]=raw[i]
 const d=iso(record),p=iso(payment)
 const docs=events.filter(y=>y.Ticker===ticker && y.Jcp===(type==='JSCP'))
 const entitled=rights.filter(y=>y.Ticker===ticker && (y.Type==='JCP')===(type==='JSCP'))
 const reason=x.current==='gross_match'?'resolved':
   docs.some(y=>y.Record===d&&y.Pay===p)?'archive_exact_review_position':
   entitled.some(y=>y.RecordDate===d&&!y.PaymentDate)?'missing_pay_date':
   docs.some(y=>y.Record===d)?'archive_other_payment':
   docs.some(y=>y.Pay===p)?'archive_other_record':
   docs.length?'archive_other_dates':'no_archive_for_kind'
 return [{row:i+1,...x,reason}]
})
data.triage=counts(triage,x=>x.reason)
csv(__dirname+'/triagem.csv',triage)
data.diagnostics={groups:grouped.length,groupGross:grouped.filter(g=>g.sameGross).length,taxDocuments:taxes.filter(x=>x.documentedAdjustment).length,conditionalGross:taxes.filter(x=>x.conditionalGross).length,netBelowGross:taxes.filter(x=>x.netBelowGross).length}
assert.equal(transitions.filter(x=>x.previous==='no_dated_event').length,138)
assert.equal(matched.filter(x=>x.status==='amortization').length,1)
data.transitions=counts(transitions,r=>r.previous+' => '+r.current)
const baseline='c4922d319b72bf2bf853df513bc414dd9e106935767346433326473f6ca27d8f'
assert.equal(hash(baseline+'.json'),baseline)
const original=JSON.parse(fs.readFileSync(market+baseline+'.json'))
const byId=new Map(events.map(e=>[e.Id,e]))
assert.equal(byId.size,events.length)
const periods=new Set()
let revised=0
for(const old of original){
 const current=byId.get(old.Id)
 if(current?.Original && current.Revision===old.Revision+1){
   assert.deepEqual(current.Original,old)
   for(const key of ['Ticker','Record','Pay','Jcp'])assert.equal(current[key],old[key])
   periods.add(current.Pay.slice(0,7))
   revised++
 }else assert.deepEqual(current,old)
}
data.delta={added:events.length-original.length,revised,revisionMonths:[...periods].sort()}
const months=new Map()
for(const e of events.filter(e=>e.Source==='fundosnet'&&e.Pay<='2026-12-20')){
 assert.ok(e.Isin)
 if(!months.has(e.Isin))months.set(e.Isin,new Set())
 months.get(e.Isin).add(Number(e.Pay.slice(0,4))*12+Number(e.Pay.slice(5,7)))
}
let observed=0,span=0
for(const set of months.values()){
 observed+=set.size
 span+=Math.max(...set)-Math.min(...set)+1
}
data.fii={instruments:months.size,observed,span}
data.conflicts=merge.filter(x=>x.status==='conflict').map(x=>{
 const e=byId.get(x.Id)
 const paid=rights.filter(y=>y.Ticker===e.Ticker&&y.RecordDate===e.Record&&y.PaymentDate===e.Pay&&y.Status==='paid'&&y.Type==='JCP')
 return {document:x.Id,paid:paid.length}
})
assert.equal(data.transitions['gross_match => gross_match'],937)
data.coverage=counts(coverage,r=>r.evidence)
fs.writeFileSync(__dirname+'/p0f-resumo.json',JSON.stringify(data,null,2)+'\n')
console.log(data)
