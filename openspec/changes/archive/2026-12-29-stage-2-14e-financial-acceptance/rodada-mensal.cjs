// Offline comparison. Keep the original 14e artifacts intact.
const fs=require('node:fs'),assert=require('node:assert/strict')
const load=x=>JSON.parse(fs.readFileSync('build/'+x+'.json'))
const base=load('14-coverage-control/inv14-official'),current=load('inv14-official')
const {report,codes}=load('inv14-official-private')
const reconciliation=load('inv14-reconciliation'),agg=load('inv14-aggregate')
const summary=load('14-months-summary'),months=load('14-months')
const counts=list=>Object.fromEntries(Object.entries(Object.groupBy(list,x=>x)).map(([k,v])=>[k,v.length]))
assert.equal(summary.release,reconciliation.release)
assert.equal(report.Revision,reconciliation.readRevision)
assert.equal(current.matched.length,1259)
assert.deepEqual(current.matched,base.matched)
assert.equal(current.matched.filter(x=>x.status==='gross_match'&&x.net).length,980)
assert.equal(current.series.length,base.series.length)
const changes=[]
for(const [i,p] of current.series.entries()){
 const old=base.series[i]
 for(const key of ['id','month','scope','available'])assert.equal(p[key],old[key])
 if(p.gap!==old.gap)changes.push({...p,previous:old.gap})
}
const prices=changes.filter(x=>x.scope==='instrument')
assert.equal(prices.length,41)
assert.ok(prices.every(x=>x.id===codes.ROXO34&&x.previous==='missing_close'&&x.gap==='income_coverage'))
const investor=Object.fromEntries(agg.checks.map(x=>[x.id,x.cls]))
const missing=months.filter(x=>x.gap==='missing_close')
assert.equal(missing.filter(x=>x.spot).length,0)
const portfolio=current.series.filter(x=>x.scope==='portfolio')
assert.equal(portfolio.length,82)
assert.ok(report.Portfolio.Points.every(x=>x.ReturnPct===null&&x.CommonCdiPct===null&&x.CommonPortfolioPct===null))
const {readMs,commitMs,reloadMs,summaryBytes,separateBytes,snapshotBytes}=agg
const output={summary,reconciliation,matched:counts(current.matched.map(x=>x.status)),uncovered:agg.withdrawals.filter(x=>x.uncovered),
 missing:counts(missing.map(x=>investor[x.id])),changes:counts(changes.map(x=>x.scope)),portfolio:counts(portfolio.map(x=>x.gap)),
 costs:{readMs,commitMs,reloadMs,summaryBytes,separateBytes,snapshotBytes},publish:false}
const save=(file,x)=>fs.writeFileSync(__dirname+'/'+file+'.json',JSON.stringify(x,null,2)+'\n')
save('mensal-resumo',output)
save('mensal-alteracoes',changes)
fs.writeFileSync(__dirname+'/mensal-instrumentos.csv','id;month;state;issues;rights;documentEvents;spot;gap\n'+months.map(x=>[x.id,x.month,x.state,x.issues.join('|'),x.rights,x.documentEvents,x.spot,x.gap].join(';')).join('\n')+'\n')
console.log(output)
