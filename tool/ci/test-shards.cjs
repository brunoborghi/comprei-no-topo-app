'use strict';
// list <índice> <total>: arquivos de teste de um grupo, sem os de imagem.
// list golden ou chrome: filas específicas de imagem e navegador.
// check <relatórios...>: exige que todo arquivo de teste conste em algum relatório.
const fs = require('node:fs');
const path = require('node:path');

const browserOnly = file => /^@TestOn\(\s*['"](?:chrome|browser)['"]\s*\)/m.test(fs.readFileSync(file, 'utf8'));
const testFiles = (root, browser = false) => fs.readdirSync(root, { recursive: true })
  .map(name => path.join(root, name).split(path.sep).join('/'))
  .filter(name => name.endsWith('_test.dart') && browserOnly(name) === browser)
  .sort();
const isGolden = file => file.startsWith('test/golden/');

// Os pesos só afetam a ordem. A descoberta no disco decide o que executar.
// Começar pelos mais lentos evita deixar uma única suíte longa no fim da fila.
function shard(files, index, total, weights = require('./slow-tests.json')) {
  if (!Number.isInteger(index) || !Number.isInteger(total) || index < 0 || index >= total) {
    throw new Error('Grupo inválido');
  }
  const groups = Array.from({ length: total }, () => ({ files: [], cost: 0 }));
  const cost = file => weights[file] ?? 4;
  for (const file of [...files].sort((a, b) => cost(b) - cost(a))) {
    const group = groups.reduce((a, b) => a.cost <= b.cost ? a : b);
    group.files.push(file);
    group.cost += cost(file);
  }
  return groups[index].files;
}

function missing(files, reports) {
  const seen = reports.flatMap(report => report.trim().split(/\r?\n/).map(line => JSON.parse(line)))
    .filter(event => event.type === 'suite')
    .map(event => event.suite.path.replaceAll('\\', '/'));
  return files.filter(file => !seen.some(name => name === file || name.endsWith('/' + file)));
}

module.exports = { testFiles, isGolden, shard, missing };
if (require.main === module) {
  const [mode, ...args] = process.argv.slice(2);
  const files = testFiles('test', args[0] === 'chrome' || mode === 'check-chrome');
  if (mode === 'list' && args[0] === 'chrome') {
    if (!files.length) throw new Error('Nenhum teste de navegador');
    console.log(files.join('\n'));
  } else if (mode === 'list' && args[0] === 'golden') {
    console.log(files.filter(isGolden).join('\n'));
  } else if (mode === 'list') {
    const [index, total] = args.map(Number);
    console.log(shard(files.filter(file => !isGolden(file)), index, total).join('\n'));
  } else if (['check', 'check-chrome'].includes(mode) && args.length) {
    const absent = missing(files, args.map(file => fs.readFileSync(file, 'utf8')));
    if (absent.length) throw new Error('Arquivos de teste não executados:\n' + absent.join('\n'));
    console.log(files.length, 'arquivos de teste executados');
  } else throw new Error('Use list <índice> <total>, list golden, list chrome, check ou check-chrome');
}
