const fs=require('node:fs'),assert=require('node:assert/strict')
const read=x=>JSON.parse(fs.readFileSync('build/'+x+'.json'))
const prior=read('before-j-private').report, current=read('inv14-official-private').report
const control=read('14-cost-control/inv14-official').matched
assert.equal(control.length,1259)
assert.deepEqual(read('inv14-official').matched,control)
function changes(scope){
 let added=0, retained=0, series=0,months=[]
 for(const item of current[scope]){
  let count=0
  const previous=prior[scope].find(x=>x.Key===item.Key)
  for(const p of item.Points){
   const old=previous.Points.find(x=>x.Input.Month===p.Input.Month)
   if(old?.ReturnPct!=null){assert.equal(p.ReturnPct,old.ReturnPct);retained++;continue}
   if(p.ReturnPct==null)continue
   assert.equal(p.Quality,'estimated')
   assert.equal(p.Input.Estimate,'distribution')
   assert.ok(p.Input.Income>0)
   added++;count++
   if(scope==='Classes')months.push(p.Input.Month)
  }
  if(count)series++
 }
 return {added,retained,series,months}
}
const result={...read('14-j-summary'),instruments:changes('Instruments'),classes:changes('Classes'),reconciliation:read('inv14-reconciliation'),portfolioAvailable:current.Portfolio.Points.filter(p=>p.ReturnPct!=null).length}
console.log(result.instruments,result.classes,result.reconciliation.estimatedClasses)
fs.writeFileSync(__dirname+'/mensal-j.json',JSON.stringify(result,null,2)+'\n')
