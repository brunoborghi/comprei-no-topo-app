// Run in Flutter root. Never use reference BRL to infer USD or FX.
const fs=require('node:fs'),assert=require('node:assert/strict')
const events=[{symbol:'AAPL',record:'2020-11-09',payment:'2020-11-12',currency:'USD',gross:'0.205',source:'https://investor.apple.com/dividend-history/default.aspx'}]
const read=name=>JSON.parse(fs.readFileSync('build/inv14-'+name+'.json'))
const raw=read('recebidos'), {matched}=read('official'),{codes}=read('official-private')
const iso=s=>s.split('/').reverse().join('-')
const rows=[]
assert.equal(raw.length,1259)
matched.forEach((m,i)=>{
 if(m.status!=='outside_source')return
 const r=raw[i]
 assert.equal(codes[r[0]],m.id)
 const candidates=events.filter(x=>x.symbol===r[0]&&x.payment===iso(r[5]))
 const candidate=candidates.length===1?candidates[0]:null
 rows.push({id:m.id,month:m.month,source:candidate?'issuer':'missing',date:candidate?(candidate.record===iso(r[4])?'same':'check_date_type'):'unknown',nativeGrossVerified:false,fxVerified:false,withholdingVerified:false})
})
assert.equal(rows.length,131)
fs.writeFileSync(__dirname+'/p0d-exterior.json',JSON.stringify(rows,null,2)+'\n')
console.log(rows.filter(x=>x.source==='issuer'))
