'use strict';
const fs = require('node:fs');
const assert = require('node:assert/strict');
const [unit,integration] = process.argv.slice(2);
for(const [file,minimum] of [[unit,1],[integration,5]]){
  const events = fs.readFileSync(file,'utf8').trim().split(/\r?\n/).map(line=>JSON.parse(line));
  const done = events.at(-1);
  assert.ok(done.type==='done' && done.success, file+' não terminou com sucesso');
  const results = events.filter(e=>e.type==='testDone' && !e.hidden);
  assert.ok(results.length>=minimum, file+' sem os testes obrigatórios');
  for(const r of results) assert.ok(!r.skipped && r.result==='success', file+' teste '+r.testID+' ausente ou com falha');
  console.log(file,results.length,'aprovados');
}
