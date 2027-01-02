'use strict';
// list <índice> <total>: arquivos de teste de um grupo, sem os de imagem.
// list golden: testes de imagem, que têm fila própria.
// check <relatórios...>: exige que todo arquivo de teste conste em algum relatório.
// timings <relatórios...>: grava em test-timings.json os segundos de cada arquivo.
// balance <total>: mostra a soma prevista de cada grupo.
const fs = require('node:fs');
const path = require('node:path');

const browserOnly = file => /^@TestOn\('(chrome|browser)'\)/m.test(fs.readFileSync(file, 'utf8'));
const testFiles = root => fs.readdirSync(root, { recursive: true })
  .map(name => path.join(root, name).split(path.sep).join('/'))
  .filter(name => name.endsWith('_test.dart') && !browserOnly(name))
  .sort();
const isGolden = file => file.startsWith('test/golden/');
const TIMINGS = path.join(__dirname, 'test-timings.json');

function median(values) {
  if (!values.length) return 1;
  const sorted = [...values].sort((a, b) => a - b);
  const mid = sorted.length >> 1;
  return sorted.length % 2 ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2;
}

// Do mais lento para o mais rápido, cada arquivo vai para o grupo com a menor
// soma. Arquivo sem tempo recebe a mediana. O desempate é pelo nome e pelo
// índice do grupo, para a divisão ser a mesma em toda máquina.
function groups(files, total, timings = {}) {
  const fallback = median(files.map(file => timings[file]).filter(Number.isFinite));
  const cost = file => (Number.isFinite(timings[file]) ? timings[file] : fallback);
  const order = [...files].sort((a, b) => cost(b) - cost(a) || (a < b ? -1 : a > b ? 1 : 0));
  const result = Array.from({ length: total }, () => ({ files: [], sum: 0 }));
  for (const file of order) {
    const target = result.reduce((best, group) => (group.sum < best.sum ? group : best));
    target.files.push(file);
    target.sum += cost(file);
  }
  // Cada grupo fica do mais lento para o mais rápido: um arquivo longo que
  // começa por último segura o grupo inteiro.
  return result;
}
const shard = (files, index, total, timings = {}) => groups(files, total, timings)[index].files;

const events = reports => reports.flatMap(report => report.trim().split(/\r?\n/).filter(Boolean).map(line => JSON.parse(line)));

// Segundos por arquivo: a soma dos testes, com a carga da suíte, que o
// relatório traz como um teste oculto.
function timingsFrom(reports) {
  const suites = new Map(), tests = new Map(), total = {};
  for (const event of events(reports)) {
    if (event.type === 'suite') suites.set(event.suite.id, event.suite.path.replaceAll('\\', '/'));
    else if (event.type === 'testStart') tests.set(event.test.id, { suite: event.test.suiteID, time: event.time });
    else if (event.type === 'testDone' && tests.has(event.testID)) {
      const { suite, time } = tests.get(event.testID);
      const name = suites.get(suite);
      if (name) total[name] = (total[name] ?? 0) + (event.time - time);
    }
  }
  const relative = name => name.slice(name.lastIndexOf('test/', name.lastIndexOf('/test/') + 1));
  return Object.fromEntries(Object.entries(total)
    .map(([name, ms]) => [name.startsWith('test/') ? name : relative(name), Math.round(ms / 100) / 10])
    .sort(([a], [b]) => (a < b ? -1 : 1)));
}
const readTimings = () => (fs.existsSync(TIMINGS) ? JSON.parse(fs.readFileSync(TIMINGS, 'utf8')) : {});

function missing(files, reports) {
  const seen = events(reports)
    .filter(event => event.type === 'suite')
    .map(event => event.suite.path.replaceAll('\\', '/'));
  return files.filter(file => !seen.some(name => name === file || name.endsWith('/' + file)));
}

module.exports = { testFiles, isGolden, shard, groups, missing, timingsFrom };
if (require.main === module) {
  const [mode, ...args] = process.argv.slice(2);
  const files = testFiles('test');
  if (mode === 'list' && args[0] === 'golden') {
    console.log(files.filter(isGolden).join('\n'));
  } else if (mode === 'list') {
    const [index, total] = args.map(Number);
    if (!(index >= 0 && index < total)) throw new Error('Grupo inválido');
    console.log(shard(files.filter(file => !isGolden(file)), index, total, readTimings()).join('\n'));
  } else if (mode === 'check' && args.length) {
    const absent = missing(files, args.map(file => fs.readFileSync(file, 'utf8')));
    if (absent.length) throw new Error('Arquivos de teste não executados:\n' + absent.join('\n'));
    console.log(files.length, 'arquivos de teste executados');
  } else if (mode === 'timings' && args.length) {
    const timings = timingsFrom(args.map(file => fs.readFileSync(file, 'utf8')));
    fs.writeFileSync(TIMINGS, JSON.stringify(timings, null, 2) + '\n');
    console.log(Object.keys(timings).length, 'arquivos com tempo');
  } else if (mode === 'balance') {
    const sums = groups(files.filter(file => !isGolden(file)), Number(args[0]) || 4, readTimings()).map(group => Math.round(group.sum));
    console.log(sums.join(' '), 'diferença', Math.round((Math.max(...sums) / Math.min(...sums) - 1) * 100) + '%');
  } else throw new Error('Use list <índice> <total>, list golden, check <relatórios...>, timings <relatórios...> ou balance <total>');
}
