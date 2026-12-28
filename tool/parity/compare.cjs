// Compares the management returns of our API with a reference, per asset and per class.
// No data lives here: both inputs are local files kept in tool/parity/input, ignored by Git.
//
//   node tool/parity/compare.cjs <ours.json> <reference.json>
//
// ours.json       any saved response of our API that carries returns.managementScope and the assets.
// reference.json  { "portfolio": 12.3, "classes": { "FIIs": 10.1 }, "assets": { "ABCD11": 8.2 } }
//                 Accumulated percentages. Any of the three keys may be missing.
const fs=require('node:fs');

// Accepted distance, in percentage points of the accumulated rate.
const ASSET_TOLERANCE={'FIIs':4,'Ações BR':5,'Renda Fixa':2,'Previdência / Outros':2,'Tesouro':2};
const CLASS_TOLERANCE=5,PORTFOLIO_TOLERANCE=3;
// The reference publishes these in dollars and we publish in reais.
const OTHER_CURRENCY=new Set(['Stocks EUA']);

function find(node,test,depth=0){
  if(node===null||typeof node!=='object'||depth>8) return undefined;
  if(test(node)) return node;
  for(const value of Array.isArray(node)?node:Object.values(node)){
    const hit=find(value,test,depth+1);
    if(hit!==undefined) return hit;
  }
  return undefined;
}

const number=v=>typeof v==='number'&&Number.isFinite(v)?v:null;
const upper=v=>String(v??'').trim().toUpperCase();

function ours(response){
  const scope=find(response,n=>!Array.isArray(n)&&Array.isArray(n.months)&&n.managementOnly===true);
  if(!scope) throw new Error('O arquivo da API não tem managementScope.');
  const list=find(response,n=>Array.isArray(n)&&n.length>0&&n.every(a=>a&&typeof a.ticker==='string'&&typeof a.assetClass==='string'))??[];
  const classOf=new Map(list.map(a=>[upper(a.ticker),a.assetClass]));
  // The number the app shows for the whole portfolio: daily series first, RDB included.
  const primary=find(response,n=>!Array.isArray(n)&&n.primaryManagement)?.primaryManagement;
  const last=[...scope.months].reverse().find(m=>number(m.linkedPct)!==null);
  return {
    portfolio:number(primary?.linkedPct)!==null?{pct:primary.linkedPct,quality:primary.quality??null,scope:primary.scope}
      :last?{pct:number(last.linkedPct),quality:last.linkedQuality??null,scope:scope.scope}:null,
    assets:(scope.instruments??[]).map(i=>({...i,key:upper(i.key),assetClass:classOf.get(upper(i.key))??null})),
    classes:scope.classes??[],
  };
}

function row(scope,key,group,mine,reference,tolerance){
  const pct=number(mine?.linkedPct??mine?.pct),ref=number(reference);
  const base={scope,key,group,ours:pct,reference:ref,diff:null,tolerance,
    quality:mine?.linkedQuality??mine?.quality??null,
    estimates:Object.keys(mine?.estimates??{}).sort(),blocker:mine?.blocker??null};
  if(ref===null) return {...base,status:'sem referência'};
  if(!mine) return {...base,status:'ausente na API'};
  if(pct===null) return {...base,status:'sem taxa'};
  if(OTHER_CURRENCY.has(group)) return {...base,status:'moeda diferente'};
  const diff=Math.round((pct-ref)*100)/100;
  if(tolerance===null) return {...base,diff,status:'sem tolerância'};
  return {...base,diff,status:Math.abs(diff)<=tolerance?'dentro':'fora'};
}

function compare(response,reference){
  const mine=ours(response),rows=[];
  if(reference.portfolio!==undefined)
    rows.push(row('carteira',mine.portfolio?.scope??'—','Carteira',mine.portfolio,reference.portfolio,PORTFOLIO_TOLERANCE));
  const classes=new Map(mine.classes.map(c=>[c.key,c]));
  for(const key of [...new Set([...classes.keys(),...Object.keys(reference.classes??{})])].sort())
    rows.push(row('classe',key,key,classes.get(key),reference.classes?.[key],CLASS_TOLERANCE));
  const wanted=new Map(Object.entries(reference.assets??{}).map(([k,v])=>[upper(k),v]));
  const assets=new Map(mine.assets.map(a=>[a.key,a]));
  for(const key of [...new Set([...assets.keys(),...wanted.keys()])].sort()){
    const asset=assets.get(key),group=asset?.assetClass??'?';
    rows.push(row('ativo',key,group,asset,wanted.get(key),ASSET_TOLERANCE[group]??null));
  }
  return rows;
}

// Counts by group and status. This is what may be written to a committed document.
function summary(rows){
  const out={};
  for(const r of rows){
    const group=r.scope==='ativo'?r.group:r.scope==='classe'?'Classe':'Carteira';
    (out[group]??={})[r.status]=(out[group][r.status]??0)+1;
  }
  return out;
}

function print(rows){
  const cell=v=>v===null||v===undefined?'—':typeof v==='number'?v.toFixed(2):String(v);
  for(const r of rows)
    console.log([r.scope,r.key,r.group,cell(r.ours),cell(r.reference),cell(r.diff),cell(r.tolerance),r.status,
      r.quality??'—',r.estimates.join('+')||'—',r.blocker??'—'].join('\t'));
  console.log('\nResumo');
  for(const [group,counts] of Object.entries(summary(rows)))
    console.log(`${group}\t${Object.entries(counts).map(([s,n])=>`${s}: ${n}`).join(', ')}`);
}

module.exports={compare,summary};

if(require.main===module){
  const [a,b]=process.argv.slice(2);
  if(!a||!b){
    console.error('Uso: node tool/parity/compare.cjs <ours.json> <reference.json>');
    process.exit(2);
  }
  const read=p=>JSON.parse(fs.readFileSync(p,'utf8'));
  const rows=compare(read(a),read(b));
  console.log(['escopo','chave','grupo','nosso','referência','diferença','tolerância','situação','qualidade','estimativas','bloqueio'].join('\t'));
  print(rows);
  process.exitCode=rows.some(r=>r.status==='fora')?1:0;
}
