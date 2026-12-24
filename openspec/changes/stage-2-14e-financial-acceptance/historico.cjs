const fs=require('node:fs'), assert=require('node:assert/strict')
const read=name=>JSON.parse(fs.readFileSync('build/'+name+'.json'))
const old=read('14-before-history-private').report, now=read('inv14-official-private').report
const payments=read('inv14-official').matched
assert.equal(payments.length,1259)
assert.deepEqual(payments,read('14-cost-control/inv14-official').matched)
const count=(a,f)=>Object.fromEntries(Object.entries(Object.groupBy(a,f)).map(([k,v])=>[k,v.length]))
const info=read('14-history')
const missing=(r,m)=>r.Instruments.flatMap(s=>s.Points.filter(p=>p.Gap==='missing_close'&&(!m||p.Input.Month===m)).map(p=>s.Key+'/'+p.Input.Month))
const before=missing(old), after=missing(now)
const recovered=before.filter(k=>!after.includes(k))
assert.ok(after.every(k=>before.includes(k)))
for(const item of recovered){
 const [s,m]=item.split('/')
 assert.ok(info.added[s][m])
}
const months=old.Portfolio.Points.filter(p=>p.Gap==='missing_close').map(p=>{
 const m=p.Input.Month
 return {m,before:missing(old,m).length,after:missing(now,m).length,gap:now.Portfolio.Points.find(x=>x.Input.Month===m).Gap}
})
const result={before:before.length,after:after.length,recovered:count(recovered,k=>k.split('/')[1]),months,portfolio:count(now.Portfolio.Points,p=>p.Gap||'available'),payments:count(payments,x=>x.status)}
console.log(result)
fs.writeFileSync(__dirname+'/historico.json',JSON.stringify({result,...info},null,2)+'\n')
