// Offline snapshots in Flutter build/. No portfolio or comparator input.
const fs=require('node:fs'),crypto=require('node:crypto'),assert=require('node:assert/strict')
const events=[],manifest=[]
const sec='https://www.sec.gov/Archives/edgar/data/'
const primary=require('../2026-12-29-stage-2-14-portfolio-returns/p0e-externos-fontes.json')
assert.equal(primary.length,7)
for(const x of primary)events.push({...x,ex:null,level:'issuer'})
function add(symbol,record,payment,gross,path,ex=null){
 events.push({symbol,record,payment,gross,ex,currency:'USD',source:sec+path,level:'issuer'})
}
add('BPYU','2020-11-30','2020-12-31','0.3325','1545772/000110465920122332/tm2035300d1_ex99-1.htm')
add('ADS','2020-11-13','2020-12-18','0.21','1101215/000110121520000181/exhibit_99-1.htm')
add('ADS','2021-02-12','2021-03-18','0.21','1101215/000110121521000009/exhibit_99-1.htm')
add('GOOG','2025-12-08','2025-12-15','0.21','1652044/000165204425000087/googexhibit991q32025.htm')
add('GOOG','2026-03-09','2026-03-16','0.21','1652044/000165204426000012/googexhibit991q42025.htm')
for(const [r,p] of [['02-22','03-26'],['06-14','06-26'],['09-16','09-26'],['12-16','12-27'],
 ['03-14','03-26'],['06-16','06-26'],['09-22','09-29'],['12-15','12-23']].entries()){
 const y=r<4?'2024-':'2025-'
 add('META',y+p[0],y+p[1],r<4?'0.50':'0.525','1326801/000162828026025534/meta-12312025x10kars.htm')
}
for(const [ex,record,payment,gross,source] of [
 ['03-22','03-23','03-25','0.3448','https://stockscan.io/stocks/SLYV/dividend-history'],
 ['06-21','06-22','06-24','0.298406','https://www.gurufocus.com/etf/SLYV/dividend'],
 ['09-20','09-21','09-23','0.2577','https://stockscan.io/stocks/SLYV/dividend-history']])
 events.push({symbol:'SLYV',record:'2021-'+record,payment:'2021-'+payment,ex:'2021-'+ex,gross,source,level:'calendar',currency:'USD'})
for(const [symbol,record,payment,gross,source] of require('./avisos.json'))
 events.push({symbol,record,payment,gross,source,ex:null,level:symbol==='DOC'?'report_copy':'issuer',currency:'USD'})
const iso=x=>new Date(x+' 00:00 UTC').toISOString().slice(0,10)
for(const symbol of 'GOOG SIRI VNOM IRS HPQ META BABA WFC BK MU VST SLYV BTI BFH DOC JPM CIO BPYU BLK JNJ IRCP SBUX SCHW AAPL ADS PEAK BNY'.split(' ')){
 for(const stock of [true,false]){
  if(stock&&['IRCP','BPYU','DOC','PEAK','ADS','BNY'].includes(symbol))continue
  if(!stock&&['BK','BPYU','SLYV','IRS','DOC'].includes(symbol))continue
  const host=stock?'stockanalysis.com':'dividendhistory.org'
  const source=stock?'https://'+host+'/'+(symbol==='SLYV'?'etf':'stocks')+'/'+symbol.toLowerCase()+'/dividend/':'https://'+host+'/payout/'+symbol+'/'
  const file='14d-'+(symbol==='BNY'?'alt-':'')+symbol+'-'+host
  const html=fs.readFileSync('build/'+file,'utf8')
  const title=html.match(/<title[^>]*>([^<]+)/)[1]
  assert.ok(title.includes(symbol==='BK'?'BNY':symbol),title)
  const start=events.length
  for(const tr of html.match(/<tr[\s\S]*?<\/tr>/g)||[]){
   const cells=[...tr.matchAll(/<td\b[^>]*>([\s\S]*?)<\/td>/g)].map(m=>m[1].replace(/<[^>]*>/g,'').trim())
   const [a,b,c,d]=cells
   if(stock?!/^[A-Z][a-z]{2} \d+, \d{4}$/.test(a):!/^\d{4}-\d\d-\d\d$/.test(a))continue
   if(!/^\$[\d.]+$/.test(stock?b:c)||!(stock?d:b)?.match(/\d{4}/))continue
   const payment=stock?iso(d):b
   if(payment<'2020-01-01'||payment>'2026-12-20')continue
   events.push({symbol:stock&&symbol==='BK'?'BNY':symbol,ex:stock?iso(a):a,record:stock&&c!=='-'?iso(c):null,
    payment,gross:(stock?b:c).slice(1),currency:'USD',level:'calendar',source})
  }
  manifest.push({file,source,title,count:events.length-start,sha256:crypto.createHash('sha256').update(html).digest('hex')})
 }
}
fs.writeFileSync('build/14d-public.json',JSON.stringify(events))
fs.writeFileSync(__dirname+'/manifesto.json',JSON.stringify(manifest,null,2)+'\n')
console.log(events.length,manifest.filter(x=>!x.count).map(x=>x.file))
