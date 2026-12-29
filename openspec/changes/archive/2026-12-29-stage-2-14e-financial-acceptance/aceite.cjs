// Offline acceptance, independent of production balances.
const fs=require('node:fs'),assert=require('node:assert/strict')
function gate(points,{release,reconciled,proofs,blocked}){
 if(!release||release!==reconciled)return 'version'
 if(!points.length)return 'empty'
 let last
 for(const p of points){
  if(!/^\d{4}-(0[1-9]|1[0-2])$/.test(p.month))return 'month'
  const n=Number(p.month.slice(0,4))*12+Number(p.month.slice(5))
  if(last!==undefined&&n!==last+1)return 'discontinuous'
  if(p.scope!==points[0].scope||p.id!==points[0].id)return 'scope'
  if(blocked.has(p.id))return 'lot'
  if(p.available!==true||p.gap)return 'gap'
  if(!proofs.has(JSON.stringify([release,p.scope,p.id,p.month])))return 'unverified'
  last=n
 }
 return 'eligible'
}
module.exports=gate
if(require.main===module){
const load=name=>JSON.parse(fs.readFileSync('build/'+name+'.json'))
const save=(name,value)=>fs.writeFileSync(__dirname+'/'+name+'.json',JSON.stringify(value,null,2)+'\n')
const previous=__dirname+'/../2026-12-29-stage-2-14c-domestic-reconciliation/'
const read=name=>fs.readFileSync(previous+name+'.csv','utf8').trim().split(/\r?\n/).slice(1).map(x=>x.replaceAll('"','').split(';'))
const f=read('p0f-conferencia'),raw=load('inv14-recebidos'),{matched,series}=load('inv14-official')
const {report,codes}=load('inv14-official-private'),aggregate=load('inv14-aggregate')
const release=fs.readFileSync('build/market14/release14g.txt','utf8').trim()
const bytes=fs.readFileSync('build/market14/'+release+'.json')
assert.equal(require('node:crypto').createHash('sha256').update(bytes).digest('hex'),release)
const merge=load('merge14')
assert.deepEqual(JSON.parse(bytes).map(x=>x.Id),merge.map(x=>x.Id))
assert.deepEqual([raw.length,matched.length,f.length],[1259,1259,1259])
const count=list=>Object.fromEntries(Object.entries(Object.groupBy(list,x=>x)).map(([k,v])=>[k,v.length]))
const transitions=matched.map((x,i)=>{
 const [id,month,prior,net]=f[i]
 assert.equal(x.id,id);assert.equal(x.month,month);assert.equal(codes[raw[i][0]],id)
 assert.equal(raw[i][5].split('/').reverse().join('-').slice(0,7),month)
 if(x.status!==prior)assert.deepEqual([prior,x.status],['no_dated_event','gross_match'])
 else assert.equal(String(x.net),net)
 if(x.status==='gross_match')assert.equal(x.net,true)
 return {line:i+1,id,month,prior,current:x.status}
})
const uncovered=aggregate.withdrawals.filter(x=>x.uncovered)
const blocked=new Set(uncovered.map(x=>x.id))
assert.deepEqual([aggregate.withdrawals.length,uncovered.length,blocked.size],[595,4,3])
for(const id of blocked)assert.equal(aggregate.checks.find(x=>x.id===id).gap,'unmatched_withdrawal')
const revision=release+'/'+report.Revision
const reconciliation=load('inv14-reconciliation')
assert.equal(reconciliation.release,release)
assert.equal(reconciliation.readRevision,report.Revision)
const opts={release:revision,reconciled:reconciliation.release+'/'+reconciliation.rebuiltRevision,blocked,proofs:new Set()}
const windows=series.map(x=>({...x,decision:gate([x],opts),coverage:gate([x],{...opts,reconciled:revision})}))
assert.equal(windows.filter(x=>x.decision==='eligible').length,0)
const portfolio=series.filter(x=>x.scope==='portfolio')
assert.equal(portfolio.length,82);assert.equal(report.Portfolio.Points.length,82)
for(const [i,p] of portfolio.entries()){
 const actual=report.Portfolio.Points[i]
 assert.equal(p.month,new Date(Date.UTC(2020,i+2,1)).toISOString().slice(0,7))
 assert.equal(actual.Input.Month,p.month)
 assert.deepEqual([actual.ReturnPct,actual.CommonPortfolioPct,actual.CommonCdiPct],[null,null,null])
}
assert.equal(report.Portfolio.Windows.length,0)
const aliases=load('14d-private')
assert.equal(aliases.length,131)
const extra=require('./fontes.json')
const abroad=aliases.map(x=>{
 assert.equal(transitions[x.line-1].current,'outside_source')
 assert.equal(x.id,transitions[x.line-1].id)
 assert.equal(x.payment,raw[x.line-1][5].split('/').reverse().join('-'))
 const change=extra.aliases.find(y=>x.ticker===y.code&&x.payment<y.date)
 const issuer=extra.events.find(y=>x.ticker===y.code&&x.payment===y.payment)
 return {line:x.line,id:x.id,month:x.month,basis:issuer?'issuer':change?change.state:x.category,
  disputed:x.discrepancies,shared:x.repeatDate,financial:'missing_custody'}
})
const domestic=require('../2026-12-29-stage-2-14d-international-income/nacional.json')
const leads=domestic.filter(x=>x.priority<=2&&x.search==='both_dates').map(x=>transitions[x.line-1])
assert.equal(leads.length,39)
assert.equal(transitions.filter(x=>x.current!==x.prior).length,leads.filter(x=>x.current!==x.prior).length)
const {readMs,reloadMs,commitMs,summaryBytes,separateBytes,snapshotBytes}=aggregate
save('transicoes',transitions)
save('exterior',abroad)
save('pontos',windows)
save('candidatos',leads)
const summary={release,reconciliation,coverage:count(windows.map(x=>x.coverage)),revision:report.Revision,through:report.Through,
 counts:count(matched.map(x=>x.status)),candidates:count(leads.map(x=>x.current)),
 prioritiesRemaining:count(domestic.filter(x=>x.priority<=2&&transitions[x.line-1].current==='no_dated_event').map(x=>x.priority)),
 international:count(abroad.map(x=>x.basis)),uncovered,portfolio:count(portfolio.map(x=>x.gap)),
 decisions:count(windows.map(x=>x.decision)),available:count(series.filter(x=>x.available).map(x=>x.scope)),
 blockedAvailable:windows.filter(x=>x.available&&x.coverage==='lot').length,
 local:{readMs,reloadMs,commitMs,summaryBytes,separateBytes,snapshotBytes},publish:false}
save('resumo',summary)
console.log(summary)
}
