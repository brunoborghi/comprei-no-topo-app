// Run in Flutter root. Never use reference BRL to infer USD or FX.
const fs=require('node:fs'),assert=require('node:assert/strict')
const events=[{symbol:'AAPL',record:'2020-11-09',payment:'2020-11-12',currency:'USD',gross:'0.205',source:'https://investor.apple.com/dividend-history/default.aspx'}]
const filings=[
 ['24000047','20240425','2024-06-10','2024-06-17','0.20'],
 ['24000076','20240723','2024-09-09','2024-09-16','0.20'],
 ['24000115','20241029','2024-12-09','2024-12-16','0.20'],
 ['25000010','20250204','2025-03-10','2025-03-17','0.20'],
 ['25000040','20250423','2025-06-09','2025-06-16','0.21'],
 ['25000056','20250723','2025-09-08','2025-09-15','0.21']
]
for(const [accession,filing,record,payment,gross] of filings)
 events.push({symbol:'GOOG',record,payment,currency:'USD',gross,source:'https://www.sec.gov/Archives/edgar/data/1652044/0001652044'+accession+'/goog-'+filing+'.htm'})
fs.writeFileSync(__dirname+'/p0e-externos-fontes.json',JSON.stringify(events,null,2)+'\n')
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
fs.writeFileSync(__dirname+'/p0e-exterior.json',JSON.stringify(rows,null,2)+'\n')
console.log(rows.filter(x=>x.source==='issuer'))
