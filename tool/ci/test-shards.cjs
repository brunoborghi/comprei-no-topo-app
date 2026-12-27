'use strict';
// list <índice> <total>: arquivos de teste de um grupo.
// check <relatórios...>: exige que todo arquivo de teste conste em algum relatório.
const fs = require('node:fs');
const path = require('node:path');

const browserOnly = file => /^@TestOn\('(chrome|browser)'\)/m.test(fs.readFileSync(file, 'utf8'));
const testFiles = root => fs.readdirSync(root, { recursive: true })
  .map(name => path.join(root, name).split(path.sep).join('/'))
  .filter(name => name.endsWith('_test.dart') && !browserOnly(name))
  .sort();
const shard = (files, index, total) => files.filter((_, i) => i % total === index);

function missing(files, reports) {
  const seen = reports.flatMap(report => report.trim().split(/\r?\n/).map(line => JSON.parse(line)))
    .filter(event => event.type === 'suite')
    .map(event => event.suite.path.replaceAll('\\', '/'));
  return files.filter(file => !seen.some(name => name === file || name.endsWith('/' + file)));
}

module.exports = { testFiles, shard, missing };
if (require.main === module) {
  const [mode, ...args] = process.argv.slice(2);
  const files = testFiles('test');
  if (mode === 'list') {
    const [index, total] = args.map(Number);
    if (!(index >= 0 && index < total)) throw new Error('Grupo inválido');
    console.log(shard(files, index, total).join('\n'));
  } else if (mode === 'check' && args.length) {
    const absent = missing(files, args.map(file => fs.readFileSync(file, 'utf8')));
    if (absent.length) throw new Error('Arquivos de teste não executados:\n' + absent.join('\n'));
    console.log(files.length, 'arquivos de teste executados');
  } else throw new Error('Use list <índice> <total> ou check <relatórios...>');
}
