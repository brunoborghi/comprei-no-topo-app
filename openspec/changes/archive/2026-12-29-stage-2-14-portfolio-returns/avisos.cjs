const fs=require('node:fs'),{execFileSync}=require('node:child_process')
process.chdir('build/market14')
const root='https://fnet.bmfbovespa.com.br/fnet/publico/'
fs.mkdirSync('fnet14',{recursive:true})
function get(name,url){
 const path='fnet14/'+name
 if(!fs.existsSync(path)){
  const data=execFileSync('curl.exe',['-fsS','--max-time','30',url],{maxBuffer:20000000})
  fs.writeFileSync(path,data)
  Atomics.wait(new Int32Array(new SharedArrayBuffer(4)),0,0,220)
 }
 return fs.readFileSync(path,'utf8')
}
const names=new Set(['FII CSHG URB','FII MALL','FII RBR PROP','FII GUARDIAN','FII HEDGE UR','FII MALL LOG'])
for(const file of fs.readdirSync('b3')){
 const raw=fs.readFileSync('b3/'+file,'utf8')
 if(raw.trim() && JSON.parse(raw)?.fund) names.add(JSON.parse(raw).fund.trim())
}
fs.writeFileSync('names14.json',JSON.stringify([...names].sort()))
const docs=new Map()
for(let s=0,total=1;s<total;s+=100){
 if(process.argv.includes('--partial')&&!fs.existsSync('fnet14/'+s+'.json'))break
 const page=JSON.parse(get(s+'.json',root+'pesquisarGerenciadorDocumentosDados?d=1&s='+s+'&l=100&tipoFundo=1&idCategoriaDocumento=14&idTipoDocumento=41&dataInicial=01%2F01%2F2020&dataFinal=20%2F12%2F2026'))
 if(s && page.recordsTotal!==total)throw Error('Índice alterado')
 total=page.recordsTotal
 if(page.data.length!==Math.min(100,total-s)) throw Error('Página incompleta')
 for(const x of page.data)if(names.has(x.nomePregao?.trim()) && x.situacaoDocumento==='A' && x.status==='AC') docs.set(x.id,x)
}
console.log(docs.size)
const exec=require('node:util').promisify(require('node:child_process').execFile)
const ids=docs.keys()
async function worker(){
 for(const id of ids){
  const file='fnet14/'+id+'.xml'
  if(fs.existsSync(file))continue
  try{
   const {stdout}=await exec('curl.exe',['-fsS','--max-time','15',root+'downloadDocumento?id='+id],{encoding:'buffer'})
   if(stdout.includes('DadosEconomicoFinanceiros'))fs.writeFileSync(file,stdout)
   else console.warn(id,'formato')
  }catch{console.warn(id,'indisponível')}
  await new Promise(resolve=>setTimeout(resolve,400))
 }
}
Promise.all([worker(),worker(),worker()])
