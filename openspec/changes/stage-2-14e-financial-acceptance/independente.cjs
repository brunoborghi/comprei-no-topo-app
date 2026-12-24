// Run in Flutter root after the isolated comparison. No writes to engine or ledger.
const fs=require('node:fs'),assert=require('node:assert/strict')
const load=name=>JSON.parse(fs.readFileSync('build/'+name+'.json'))
const baseline=name=>load('14-independent-control/'+name)
const old=baseline('inv14-official'),run=load('inv14-official'),agg=load('inv14-aggregate')
const source=load('14-independent'),rec=load('inv14-reconciliation')
const {codes,report}=load('inv14-official-private')
const index=Object.fromEntries(Object.entries(codes).map(([k,v])=>[v,k]))
const count=list=>Object.fromEntries(Object.entries(Object.groupBy(list,x=>x)).map(([k,v])=>[k,v.length]))
const save=(name,value)=>fs.writeFileSync(__dirname+'/independente-'+name+'.json',JSON.stringify(value,null,2)+'\n')
assert.equal(rec.release,source.release)
assert.equal(report.Revision,rec.readRevision)
assert.equal(old.matched.length,1259)
assert.deepEqual(old.matched,run.matched)
assert.equal(run.matched.filter(x=>x.status==='gross_match'&&x.net).length,980)
assert.equal(run.series.length,old.series.length)
assert.deepEqual(agg.withdrawals,baseline('inv14-aggregate').withdrawals)
const funds=baseline('14-months').filter(x=>x.documentEvents&&x.state==='observed').map(x=>{
 const key=index[x.id]+'/'+x.month
 assert.ok(source.months[key])
 return {id:x.id,month:x.month,external:source.months[key],issues:source.issues[key]||[],splitBasis:source.split.includes(key)}
})
assert.equal(funds.length,810)
const changes=[]
run.series.forEach((p,i)=>{
 const a=old.series[i]
 for(const k of ['scope','id','month','available'])assert.equal(a[k],p[k])
 if(a.gap===p.gap)return
 assert.equal(a.gap,'missing_close')
 assert.equal(p.gap,'missing_cost')
 if(p.scope==='instrument')assert.ok(source.usd[index[p.id]]?.[p.month])
 changes.push({...p,previous:a.gap})
})
assert.equal(report.Portfolio.Points.length,82)
assert.ok(report.Portfolio.Points.every(p=>p.ReturnPct===null&&p.CommonPortfolioPct===null&&p.CommonCdiPct===null))
for(const [name,v] of Object.entries(source.manifest)){
 assert.equal(require('node:crypto').createHash('sha256').update(fs.readFileSync('build/public14/'+name)).digest('hex'),v.sha256)
}
const stats={rec,reference:count(run.matched.map(x=>x.status)),funds:count(funds.map(x=>x.external)),
 splitBasis:funds.filter(x=>x.splitBasis).length,discrepancies:count(funds.flatMap(x=>x.issues)),candidates:Object.values(source.usd).flatMap(Object.keys).length,
 changes:count(changes.map(x=>x.scope)),portfolio:count(run.series.filter(x=>x.scope==='portfolio').map(x=>x.gap)),
 missing:run.series.filter(x=>x.scope==='instrument'&&x.gap==='missing_close').length,
 withdrawals:agg.withdrawals.filter(x=>x.uncovered).length,
 local:Object.fromEntries(['readMs','commitMs','reloadMs','snapshotBytes','summaryBytes','separateBytes'].map(k=>[k,agg[k]])),
 publish:false}
save('resumo',stats)
save('fiis',funds)
save('mudancas',changes)
save('fontes',source.manifest)
console.log(stats)
