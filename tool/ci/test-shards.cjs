'use strict';
// list <índice> <total>: arquivos de teste de um grupo, sem os de imagem.
// list golden: testes de imagem, que têm fila própria.
// check <relatórios...>: exige que todo arquivo de teste conste em algum relatório.
// timings <relatórios...>: grava em test-timings.json os segundos de cada arquivo.
// balance <total>: mostra a soma prevista de cada grupo.
// bundle <índice> <total> [partes]: grava test/.bundle_<índice>_<parte>_test.dart,
//   que importam os arquivos do grupo, e lista o que passar ao flutter test.
const fs = require('node:fs');
const path = require('node:path');

const browserOnly = file => /^@TestOn\('(chrome|browser)'\)/m.test(fs.readFileSync(file, 'utf8'));
const testFiles = root => fs.readdirSync(root, { recursive: true })
  .map(name => path.join(root, name).split(path.sep).join('/'))
  .filter(name => name.endsWith('_test.dart') && !path.basename(name).startsWith('.bundle_') && !browserOnly(name))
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

// Segundos por arquivo: a soma dos testes. No relatório agrupado, o arquivo é
// o grupo de primeiro nível, que leva o caminho dele, e a carga do arquivo
// gerado não conta. Rodando sozinho, conta a carga da suíte, que o relatório
// traz como um teste oculto.
const isBundle = name => path.basename(name).startsWith('.bundle_');
function timingsFrom(reports) {
  const suites = new Map(), names = new Map(), tests = new Map(), total = {};
  const relative = name => (name.startsWith('test/') ? name : name.slice(name.lastIndexOf('test/', name.lastIndexOf('/test/') + 1)));
  for (const event of events(reports)) {
    if (event.type === 'suite') suites.set(event.suite.id, event.suite.path.replaceAll('\\', '/'));
    else if (event.type === 'group') names.set(event.group.id, event.group.name);
    else if (event.type === 'testStart') {
      const suite = suites.get(event.test.suiteID);
      const file = suite && isBundle(suite) ? names.get((event.test.groupIDs ?? [])[1]) : suite && relative(suite);
      tests.set(event.test.id, { file, time: event.time });
    } else if (event.type === 'testDone' && tests.has(event.testID)) {
      const { file, time } = tests.get(event.testID);
      if (file) total[file] = (total[file] ?? 0) + (event.time - time);
    }
  }
  return Object.fromEntries(Object.entries(total)
    .map(([name, ms]) => [name, Math.round(ms / 100) / 10])
    .sort(([a], [b]) => (a < b ? -1 : 1)));
}
const readTimings = () => (fs.existsSync(TIMINGS) ? JSON.parse(fs.readFileSync(TIMINGS, 'utf8')) : {});

// Arquivos que rodam sozinhos: uma linha por arquivo, com o motivo depois de #.
const UNBUNDLED = path.join(__dirname, 'unbundled.txt');
const unbundled = () => (fs.existsSync(UNBUNDLED) ? fs.readFileSync(UNBUNDLED, 'utf8').split(/\r?\n/)
  .map(line => line.split('#')[0].trim()).filter(Boolean) : []);

// Um arquivo de entrada para o grupo: compila uma vez, em vez de uma por arquivo.
function bundleSource(files) {
  const imports = files.map((file, i) => `import '${file.slice('test/'.length)}' as t${i};`);
  // Cada arquivo rodava num processo só dele. Agrupado, o que ele registra
  // no GetIt é apagado ao fim, para não chegar ao arquivo seguinte.
  const calls = files.map((file, i) => `  group('${file}', () {\n    tearDownAll(GetIt.instance.reset);\n    t${i}.main();\n  });`);
  return ['// Gerado por tool/ci/test-shards.cjs bundle. Não versionar.', "import 'package:flutter_test/flutter_test.dart';", "import 'package:get_it/get_it.dart';", '',
    ...imports, '', 'void main() {', ...calls, '}', ''].join('\n');
}


// Um arquivo consta no relatório como suíte, quando roda sozinho, ou como o
// grupo de primeiro nível que leva o caminho dele, quando roda agrupado.
function missing(files, reports) {
  const all = events(reports);
  const seen = all.filter(event => event.type === 'suite').map(event => event.suite.path.replaceAll('\\', '/'))
    .concat(all.filter(event => event.type === 'group' && event.group.testCount > 0).map(event => event.group.name));
  return files.filter(file => !seen.some(name => name === file || name.endsWith('/' + file)));
}

module.exports = { testFiles, isGolden, shard, groups, missing, timingsFrom, bundleSource };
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
  } else if (mode === 'bundle') {
    const [index, total, parts = 4] = args.map(Number);
    if (!(index >= 0 && index < total && parts >= 1)) throw new Error('Grupo inválido');
    const alone = new Set(unbundled()), timings = readTimings();
    const group = shard(files.filter(file => !isGolden(file)), index, total, timings);
    // Uma parte por processo de teste: os arquivos agrupados rodam em fila
    // dentro de cada parte, e as partes rodam ao mesmo tempo.
    const targets = groups(group.filter(file => !alone.has(file)), parts, timings).filter(part => part.files.length)
      .map((part, i) => {
        const target = `test/.bundle_${index}_${i}_test.dart`;
        fs.writeFileSync(target, bundleSource(part.files));
        return target;
      });
    console.log([...targets, ...group.filter(file => alone.has(file))].join('\n'));
  } else if (mode === 'timings' && args.length) {
    const timings = timingsFrom(args.map(file => fs.readFileSync(file, 'utf8')));
    fs.writeFileSync(TIMINGS, JSON.stringify(timings, null, 2) + '\n');
    console.log(Object.keys(timings).length, 'arquivos com tempo');
  } else if (mode === 'balance') {
    const sums = groups(files.filter(file => !isGolden(file)), Number(args[0]) || 4, readTimings()).map(group => Math.round(group.sum));
    console.log(sums.join(' '), 'diferença', Math.round((Math.max(...sums) / Math.min(...sums) - 1) * 100) + '%');
  } else throw new Error('Use list <índice> <total>, list golden, check <relatórios...>, timings <relatórios...> ou balance <total>');
}
