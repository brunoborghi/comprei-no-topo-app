// Execute from the Flutter root after the local replay.
const fs = require('node:fs');
const assert = require('node:assert/strict');
const read = name => JSON.parse(fs.readFileSync('build/inv14-'+name+'.json','utf8'));
const {series,instruments,matched} = read('official');
const {report,rights,codes} = read('official-private');
function csv(file,rows){
 const keys=Object.keys(rows[0]);
 function cell(value){
   let s=String(value??'');
   if(/^[=+@-]/.test(s)&&!Number.isFinite(Number(s)))s="'"+s;
   return '"'+s.replaceAll('"','""')+'"';
 }
 fs.writeFileSync(file,[keys.join(';'),...rows.map(r=>keys.map(k=>cell(r[k])).join(';'))].join('\n')+'\n');
}
assert.equal(matched.length,1259);
assert.equal(instruments.length,99);
assert.equal(report.Portfolio.Points.length,82);
const classes=report.Classes.map(c=>({classe:c.Key,meses:c.Points.length,
 saldos:c.Points.filter(p=>p.Input.Balance!=null).length,
 retornos:c.Points.filter(p=>p.ReturnPct!=null).length,
 janelas:c.Windows.length}));
const all=[report.Portfolio,...report.Classes,...report.Instruments];
const points=all.flatMap(c=>c.Points.map(p=>({escopo:c.Scope,chave:c.Key,mes:p.Input.Month,
 saldo:p.Input.Balance,capital:p.Input.Capital,fluxo:p.Input.Flow,renda:p.Input.Income,
 resultado:p.ResultBrl,retornoPct:p.ReturnPct,encadeadoPct:p.LinkedPct,cdiPct:p.Input.CdiPct,motivo:p.Gap})));
assert.equal(points.length,series.length);
csv('build/rentabilidade-oficial.csv',points);
csv('build/direitos-b3.csv',rights);
csv(__dirname+'/oficial-classes.csv',classes);
csv(__dirname+'/oficial-ativos.csv',instruments);
csv(__dirname+'/oficial-pontos.csv',series);
csv(__dirname+'/oficial-conferencia.csv',matched);
csv(__dirname+'/oficial-direitos.csv',rights.map(r=>({id:codes[r.Ticker],tipo:r.Type,origem:r.Source,competencia:r.RecordDate.slice(0,7),pagamento:r.PaymentDate?.slice(0,7),estado:r.Status})));
console.log(classes);
