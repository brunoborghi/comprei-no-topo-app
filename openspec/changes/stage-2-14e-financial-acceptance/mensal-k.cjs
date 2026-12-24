const fs=require('node:fs'),assert=require('node:assert/strict')
const read=x=>JSON.parse(fs.readFileSync('build/'+x+'.json'))
const old=read('before-k-private').report, current=read('inv14-official-private').report
const control=read('14-cost-control/inv14-official').matched
assert.equal(control.length,1259)
assert.deepEqual(read('inv14-official').matched,control)
const summary=read('14-k-summary')
const review=Object.values(read('14-k-review'))
for(const [state,n] of [['conflict',145],['one_calendar',176]])assert.equal(review.filter(x=>x.state===state).length,n)
const delta={}
for(const scope of ['Instruments','Classes']){
 let retained=0,added=0
 for(const series of old[scope]){
  const next=current[scope].find(x=>x.Key===series.Key)
  for(const p of series.Points){
   const point=next.Points.find(x=>x.Input.Month===p.Input.Month)
   if(p.ReturnPct!=null){
    assert.equal(point.ReturnPct,p.ReturnPct)
    retained++
   }else if(point.ReturnPct!=null){
    assert.equal(point.Input.Estimate,'equity_income')
    assert.equal(point.Quality,'estimated')
    added++
   }
  }
 }
 delta[scope]={retained,added}
}
const output={...summary,delta,http:read('14-http'),unchangedPayments:control.length}
console.log(delta)
fs.writeFileSync(__dirname+'/mensal-k.json',JSON.stringify(output,null,2)+'\n')
