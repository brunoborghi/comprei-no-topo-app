const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const previous = '../2026-12-29-stage-2-23-acceptance/';
const read = name => fs.readFileSync(path.join(__dirname,name),'utf8').replaceAll('\r','');
const rows = name => read(name).split('\n').filter(line => /^\| \[(UX \d|\d\d[a-e]?) · /.test(line));
const inventory = rows('pendencias.md');
const inherited = rows(previous+'matriz.md');
const integrated = read(previous+'tasks.md').split('\n').filter(line => /^- \[ \] /.test(line))
  .map(line => line.replace(/^- \[ \] (\S+) (.*)$/, '| [23 · $1](../2026-12-29-stage-2-23-acceptance/tasks.md) | $2 |'));
assert.deepEqual([...inventory].sort(), [...inherited,...integrated].sort(), 'Reconciliar o inventário com as fontes');
const {versao} = require(previous+'oraculo.json');
const evaluate = require(previous+'aceite.cjs');
const variants = read(previous+'plataformas.csv').trim().split('\n').slice(1).map(row => {
  const [version,plataforma,profile,width,height,theme] = row.split(';');
  assert.equal(version,versao);
  return {plataforma,variante:[profile,width,theme].join(' / ')};
});
assert.equal(new Set(variants.map(v=>JSON.stringify(v))).size,72);
variants.push({plataforma:'API',variante:'integração'});
const domains = read(previous+'dominios.txt').trim().split('\n').map(row=>row.split('|')[0]);
const scopes = domains.flatMap(produto => variants.map(v=>({produto,versao,...v})));
const key = s => JSON.stringify([s.produto,s.versao,s.plataforma,s.variante]);
const expected = new Set(scopes.map(key));
const proofs = new Map();
if(process.argv[2]){
  for(const proof of JSON.parse(fs.readFileSync(process.argv[2],'utf8'))){
    assert.ok(expected.has(key(proof)), 'Escopo desconhecido');
    assert.ok(!proofs.has(key(proof)), 'Prova duplicada');
    proofs.set(key(proof),proof);
  }
}
const results = scopes.map(scope=>evaluate(scope,proofs.get(key(scope))));
if(process.argv[3]) fs.writeFileSync(process.argv[3],JSON.stringify(results,null,2),{flag:'wx'});
console.log({origens:inventory.length,escopos:results.length,provas:proofs.size,
  ...Object.fromEntries(['Impedido','Bloqueado','Executado','Aprovado'].map(s=>[s,results.filter(r=>r.estado===s).length]))});
if(results.some(r=>r.estado!=='Aprovado')) process.exitCode=1;
