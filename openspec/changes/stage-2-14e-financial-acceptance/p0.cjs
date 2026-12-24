const fs=require('node:fs'),assert=require('node:assert/strict'),crypto=require('node:crypto')
const read=f=>JSON.parse(fs.readFileSync('build/'+f+'.json'))
const a=read('inv14-official').matched, rows=read('inv14-recebidos'),codes=read('inv14-official-private').codes
assert.deepEqual(a,read('14-cost-control/inv14-official').matched)
assert.equal(rows.length,1259)
const events=read('market14/'+read('14-isin').release)
const date=s=>s.split('/').reverse().join('-')
const counts={}
for(const [i,r] of rows.entries()){
 assert.equal(codes[r[0]],a[i].id)
 if(a[i].status!=='no_dated_event'||r[1]==='FIIs')continue
 const same=events.filter(e=>e.Ticker===r[0])
 const base=same.filter(e=>e.Record===date(r[4]))
 const k=base.some(e=>e.Pay===date(r[5]))?'bothDates':base.length?'recordOnly':same.some(e=>e.Pay===date(r[5]))?'paymentOnly':same.length?'neither':'noTicker'
 counts[k]=(counts[k]||0)+1
}
const intl=read('14d-private')
assert.equal(intl.length,131)
const by=f=>Object.fromEntries(Object.entries(Object.groupBy(intl,f)).map(([k,v])=>[k,v.length]))
const xml=fs.readFileSync('build/market14/fnet14/1057210.xml')
assert.equal(crypto.createHash('sha256').update(xml).digest('hex'),events.find(e=>e.Id==='fnet-1057210').Hash)
const blocks=xml.toString().match(/<Provento>[\s\S]*?<\/Provento>/g)
const fields=['CodISIN','CodNegociacao','DataBase','DataPagamento','ValorProvento']
const receipt=blocks.map(b=>fields.map(k=>b.split('<'+k+'>')[1]?.split('<')[0])).filter(f=>f[1]==='IRIM15')
assert.deepEqual(receipt,[['BRIRIMR05M15','IRIM15','2025-12-09','2025-12-16','0.317676156']])
const result={counts,receipt,international:by(x=>x.category),custody:by(x=>x.custody),sources:by(x=>new Set(x.sources.map(s=>new URL(s.source).hostname)).size)}
console.log(result)
fs.writeFileSync(__dirname+'/p0.json',JSON.stringify(result,null,2)+'\n')
