// Run from the Flutter root after replay and offline collection.
const fs=require('node:fs'), assert=require('node:assert/strict')
const local=name=>JSON.parse(fs.readFileSync('build/'+name+'.json'))
const base=__dirname+'/../2026-12-29-stage-2-14c-domestic-reconciliation/'
const csv=name=>fs.readFileSync(base+name+'.csv','utf8').trim().split(/\r?\n/).slice(1).map(x=>x.replaceAll('"','').split(';'))
const raw=local('inv14-recebidos'),{matched}=local('inv14-official'),{rights,codes}=local('inv14-official-private')
const f=csv('p0f-conferencia'),events=local('14d-public')
const old=require('../2026-12-29-stage-2-14-portfolio-returns/p0e-exterior.json')
const iso=s=>s.split('/').reverse().join('-')
const counts=a=>Object.fromEntries(Object.entries(Object.groupBy(a,x=>x)).map(([k,v])=>[k,v.length]))
const rows=[],domestic=[],detail=[],triage=new Map(csv('triagem').map(x=>[Number(x[0]),x.at(-1)]))
assert.equal(raw.length,1259)
assert.equal(matched.length,raw.length)
assert.equal(f.length,raw.length)
const keys=new Map()
for(const e of events){
 assert.match(e.gross,/^\d+(\.\d+)?$/)
 assert.ok(e.payment&&e.currency==='USD'&&e.source.startsWith('https://'))
}
for(const [i,x] of matched.entries()){
 const [ticker,,status,type,date,pay]=raw[i],p=iso(pay),d=iso(date)
 assert.deepEqual(f[i],[x.id,x.month,x.status,String(x.net)])
 assert.equal(x.id,codes[ticker])
 assert.equal(p.slice(0,7),x.month)
 if(x.status==='gross_match')continue
 const right=rights.filter(y=>y.Ticker===ticker&&y.RecordDate===d&&(y.Type==='JCP')===(type==='JSCP'))
 if(x.status!=='outside_source'){
  const reason=triage.get(i+1)
  const priority=x.status==='no_dated_event'?(right.some(y=>!y.PaymentDate)?1:2):
    {taxable_pending:4,ambiguous:5,gross_diff:6,amortization:7}[x.status]
  assert.ok(priority)
  if(priority<=2)assert.equal(priority===1,reason==='missing_pay_date')
  if(priority===7)assert.match(type,/Amortiza/)
  const paid=right.filter(y=>y.PaymentDate===p&&y.Status==='paid')
  domestic.push({line:i+1,id:x.id,month:x.month,priority,reason:reason||x.status,paid:paid.length,
   distinctKeys:new Set(paid.map(y=>JSON.stringify([y.EventId,y.Installment]))).size})
  continue
 }
 assert.ok(raw[i].slice(7).every(x=>x.startsWith('R$')))
 const prior=old[rows.length]
 assert.equal(prior.id,x.id)
 assert.equal(prior.month,x.month)
 const alias=({DOC:'PEAK',BFH:'ADS',BK:'BNY'})[ticker]
 const sources=events.filter(e=>e.payment===p&&(e.symbol===ticker||alias&&e.symbol===alias))
 const direct=sources.filter(e=>e.level==='issuer'&&e.symbol===ticker)
 const category=direct.length===1?'issuer':sources.some(e=>e.symbol!==ticker||e.level==='report_copy')?'identity_review':sources.length?'calendar':'missing'
 if(prior.source==='issuer')assert.equal(category,'issuer')
 const values=key=>new Set(sources.map(e=>e[key]).filter(Boolean))
 const fields=['ex','record','gross'].filter(key=>key==='gross'?new Set([...values(key)].map(Number)).size>1:values(key).size>1)
 const key=JSON.stringify([ticker,p])
 const row={line:i+1,id:x.id,month:x.month,prior:prior.source,category,
   exObserved:values('ex').size>0,recordObserved:values('record').size>0,
   discrepancies:fields,repeatDate:keys.has(key),custody:'missing'}
 if(keys.has(key)){
  rows[keys.get(key)].repeatDate=true
  detail[keys.get(key)].repeatDate=true
 }else keys.set(key,rows.length)
 rows.push(row)
 detail.push({...row,ticker,payment:p,exportDate:d,sources,position:null,grossNative:null,creditDate:null,
   withholding:null,fees:null,fx:null,fxSource:null,netBrlVerified:false})
}
assert.equal(rows.length,131)
assert.equal(new Set(rows.map(x=>x.id)).size,24)
assert.equal(rows.filter(x=>x.prior==='issuer').length,7)
const byCode=Object.entries(Object.groupBy(rows,x=>x.id)).map(([id,a])=>({id,total:a.length,...counts(a.map(x=>x.category))}))
const report={baseline:'F',sample:matched.length,classification:counts(matched.map(x=>x.status)),
 priorities:counts([...domestic.map(x=>x.priority),...rows.map(()=>3)]),international:counts(rows.map(x=>x.category)),
 ex:rows.filter(x=>x.exObserved).length,record:rows.filter(x=>x.recordObserved).length,
 disagreements:rows.filter(x=>x.discrepancies.length).length,repeated:rows.filter(x=>x.repeatDate).length,
 previousIssuer:7,financiallyVerifiedAbroad:rows.filter(x=>x.custody==='verified').length,transitions:counts(rows.map(x=>x.prior+' -> '+x.category))}
const market='build/market14/'
const corpus=['avisos','novos','fatos'].flatMap(dir=>fs.readdirSync(market+dir)
 .filter(file=>/^\d{6}IPE.*\.txt$/.test(file))
 .map(file=>({file,text:fs.readFileSync(market+dir+'/'+file,'utf8').normalize('NFD').replace(/\p{M}/gu,'').toLowerCase().replace(/\s+/g,' ')})))
function cited(text,date){
 const [day,m,y]=date.split('/')
 const month='janeiro fevereiro marco abril maio junho julho agosto setembro outubro novembro dezembro'.split(' ')[Number(m)-1]
 return [date,date.replaceAll('/','.'),day+' de '+month+' de '+y,Number(day)+' de '+month+' de '+y].some(s=>text.includes(s))
}
const leads=[]
for(const x of domestic){
 const [ticker,,,,record,pay]=raw[x.line-1]
 if(x.priority===7){
  const [doc]=local('market14/amort14').filter(a=>a.date===iso(record)&&a.payment===iso(pay))
  const xml=fs.readFileSync(market+'fnet14/'+doc.id+'.xml')
  assert.equal(require('node:crypto').createHash('sha256').update(xml).digest('hex'),doc.hash)
  for(const token of ['<CodNegociacao>'+ticker+'</CodNegociacao>','<Amortizacao tipo="Total">','<DataBase>'+doc.date+'</DataBase>','<DataPagamento>'+doc.payment+'</DataPagamento>'])assert.ok(xml.toString().includes(token))
  x.amortizationDocument=doc.id
  assert.equal(x.paid,0)
  continue
 }
 const path=market+'b3/'+ticker+'.json'
 const code=fs.existsSync(path)&&fs.statSync(path).size?JSON.parse(fs.readFileSync(path))[0]?.codeCVM:null
 const docs=code?corpus.filter(a=>a.file.startsWith(String(code).padStart(6,'0')+'IPE')):[]
 const files=[...new Set(docs.filter(a=>cited(a.text,record)&&cited(a.text,pay)).map(a=>a.file))]
 x.search=files.length?'both_dates':docs.length?'no_joint_dates':'no_cached_issuer'
 if(files.length)leads.push({ticker,record,pay,files})
}
fs.writeFileSync('build/14d-leads.json',JSON.stringify(leads))
report.scan=counts(domestic.filter(x=>x.priority<=2).map(x=>x.search))
report.corpus=corpus.length

assert.deepEqual(Object.values(report.priorities),[66,56,131,31,14,3,1])
assert.equal(report.financiallyVerifiedAbroad,0)
assert.equal(report.classification.gross_match,957)
assert.equal(matched.filter(x=>x.status==='gross_match'&&x.net).length,957)
const write=(path,obj)=>fs.writeFileSync(path+'.json',JSON.stringify(obj,null,2)+'\n')
write('build/14d-private',detail)
for(const [name,obj] of Object.entries({resumo:report,exterior:rows,codigos:byCode,nacional:domestic.sort((a,b)=>a.priority-b.priority)}))
 write(__dirname+'/'+name,obj)
console.log(report)
