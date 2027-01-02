'use strict';
// Valores escritos à mão fora do tema (`padroes.md` 9 da mudança `ds-cume`).
// O inventário por arquivo só pode diminuir.
//
//   node tool/design/literals_check.cjs            confere
//   node tool/design/literals_check.cjs --update   grava o inventário menor
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '../..');
const baseline = path.join(__dirname, 'literals-baseline.json');

// CntSpace, em cnt_tokens.dart. Zero é sempre permitido.
const space = new Set([0, 2, 4, 6, 8, 12, 16, 20, 24, 32, 40, 48, 64]);

// Valores que não são do design system: arquivo → regra → motivo.
const exempt = {
  'lib/core/analytics/data/web_tag_web.dart': {
    duration: 'espera pela configuração do SDK na fila da tag; não é movimento de tela',
  },
  'lib/core/network/dio_client.dart': {
    duration: 'espera entre tentativas da rede, em `delayMs`; não é movimento de tela',
  },
  'lib/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart': {
    duration: 'espera antes de consultar o buscador da API; não é movimento de tela',
  },
  'lib/features/explore_fire_tax/presentation/pages/tax_document.dart': {
    edgeInsets: 'PDF em papel A4, medido em pontos',
    fontSize: 'PDF em papel A4, medido em pontos',
    radius: 'PDF em papel A4, medido em pontos',
  },
  'lib/features/market_news/presentation/widgets/quote_freshness.dart': {
    duration: 'folga de 1 ms para o relógio passar do prazo; não é movimento de tela',
  },
};

/// Apaga comentários e mantém os textos entre aspas.
function clean(source) {
  return source.replace(
    /'''[\s\S]*?'''|"""[\s\S]*?"""|'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*"|\/\/.*|\/\*[\s\S]*?\*\//g,
    text => text.startsWith('/') ? ' ' : text);
}

/// Argumentos de cada chamada, separados no primeiro nível.
function calls(code, name) {
  const found = [];
  for (const match of code.matchAll(name)) {
    const args = [];
    let depth = 1, start = match.index + match[0].length, at = start;
    for (; at < code.length && depth; at++) {
      const char = code[at];
      if ('([{'.includes(char)) depth++;
      else if (')]}'.includes(char)) depth--;
      if (!depth || (depth === 1 && char === ',')) {
        args.push(code.slice(start, at).trim());
        start = at + 1;
      }
    }
    found.push(args.filter(Boolean));
  }
  return found;
}

/// Números escritos num argumento. Fatores e limites de comparação não são
/// medidas: em `largura < 600 ? 12 : 16` contam só 12 e 16.
const numbers = text => [...text.matchAll(/(?<![\w.])(?<![<>=*/]\s*)(?:\d+(?:\.\d+)?|\.\d+)(?![\w.])(?!\s*[*/])/g)]
  .map(match => Number(match[0]));
const offScale = text => numbers(text).some(value => !space.has(value));
const named = (args, names) => args.filter(arg => names.test(arg)).map(arg => arg.slice(arg.indexOf(':') + 1));
const count = pattern => code => (code.match(pattern) || []).length;

const rules = {
  fontSize: count(/\bfontSize:/g),
  radius: count(/Radius\.circular\(/g),
  duration: count(/\bDuration\(\s*milliseconds:/g),
  color: count(/\bColor\(\s*0x/g),
  alpha: count(/\bwithValues\(\s*alpha:/g),
  edgeInsets: code => calls(code, /\bEdgeInsets(?:Directional)?\.\w+\(/g)
    .filter(args => args.some(offScale)).length,
  sizedBox: code => calls(code, /\bSizedBox(?:\.\w+)?\(/g)
    .filter(args => named(args, /^(?:width|height|dimension):/).some(offScale)).length,
  iconSize: code => calls(code, /\bIcon\(/g)
    .filter(args => named(args, /^size:/).some(arg => numbers(arg).length)).length,
  // Variação usa ícone desenhado (`CntDelta`): a fonte de display não tem setas.
  arrow: count(/[▲▼]|\\u(?:25B2|25BC)/gi),
  // O sinal negativo é U+2212. O hífen produzido por NumberFormat não aparece
  // no código: quem corrige é CntFormat, e por isso a taxa montada com
  // toStringAsFixed também conta.
  hyphenMinus: count(/[?:]\s*(['"])-\1|['" (]-\s?(?:\$|R\\?\$|US\\?\$|\d+(?:[.,]\d+)?\s?%)|toStringAsFixed\([^)]*\)(?:\.replace\w+\([^)]*\))*\}\s?(?:%|p\.p\.)/g),
};

function scan(files, skip = exempt) {
  const found = {};
  for (const [name, rule] of Object.entries(rules)) {
    found[name] = {};
    for (const [file, source] of files) {
      const total = rule(clean(source));
      if (total && !skip[file]?.[name]) found[name][file] = total;
    }
  }
  return found;
}
const sum = entry => Object.values(entry || {}).reduce((a, b) => a + b, 0);

/// Diferenças entre o inventário e o código, nos dois sentidos.
function compare(found, known) {
  const added = [], removed = [];
  for (const name of Object.keys(rules)) {
    const now = found[name] || {}, before = known[name] || {};
    for (const file of new Set([...Object.keys(now), ...Object.keys(before)])) {
      const a = now[file] || 0, b = before[file] || 0;
      if (a > b) added.push(`${name} | ${file}: ${b} → ${a}`);
      if (a < b) removed.push(`${name} | ${file}: ${b} → ${a}`);
    }
  }
  return {added: added.sort(), removed: removed.sort()};
}

// O verificador confere a si mesmo antes de ler o app.
const example = code => Object.fromEntries(
  Object.entries(scan([['a.dart', code]])).filter(([, files]) => sum(files)).map(([name, files]) => [name, sum(files)]));
assert.deepEqual(example("Text('a', style: TextStyle(fontSize: 13)); // fontSize: 9"), {fontSize: 1});
assert.deepEqual(example("/* Color(0xFF000000) */ const url = 'https://a.b'; final c = Color(0xFF000000);"), {color: 1});
assert.deepEqual(example('BorderRadius.circular(8); const Radius.circular(9);'), {radius: 2});
assert.deepEqual(example('Duration(milliseconds: 90); Duration(seconds: 1);'), {duration: 1});
assert.deepEqual(example('c.primary.withValues(alpha: .2)'), {alpha: 1});
assert.deepEqual(example('EdgeInsets.all(16); EdgeInsets.all(CntSpace.x0_5); EdgeInsets.only(left: 2, top: 10)'), {edgeInsets: 1});
assert.deepEqual(example('EdgeInsets.all(width < 600 ? 12 : 16)'), {});
assert.deepEqual(example('EdgeInsets.all(width < 600 ? 12 : 14)'), {edgeInsets: 1});
assert.deepEqual(example('SizedBox(height: 8, child: Box(height: 13)); SizedBox(width: 10); SizedBox.square(dimension: 18)'), {sizedBox: 2});
assert.deepEqual(example('Icon(LucideIcons.x, size: 16); Icon(LucideIcons.x, size: CntSize.iconSm); Icon(a)'), {iconSize: 1});
assert.deepEqual(example("Text('▲ 2%')"), {arrow: 1});
assert.deepEqual(example("final sign = v < 0 ? '-' : '';"), {hyphenMinus: 1});
assert.deepEqual(example("return '-$value%';"), {hyphenMinus: 1});
assert.deepEqual(example("Text('Queda -10%')"), {hyphenMinus: 1});
assert.deepEqual(example("'${v.toStringAsFixed(2).replaceAll('.', ',')}%'"), {hyphenMinus: 1});
assert.deepEqual(example("'${CntFormat.percent(v)} de ${v.toStringAsFixed(2)} cotas'"), {});
assert.deepEqual(example("date.split('-'); s.endsWith('-USD'); Text('−2%')"), {});
assert.deepEqual(compare({color: {a: 2, b: 1}}, {color: {a: 1, c: 1}}),
  {added: ['color | a: 1 → 2', 'color | b: 0 → 1'], removed: ['color | c: 1 → 0']});

assert.deepEqual(scan([['a.dart', 'Color(0x1); EdgeInsets.all(3)']], {'a.dart': {color: 'motivo'}}).color, {});
assert.equal(scan([['a.dart', 'Color(0x1); EdgeInsets.all(3)']], {'a.dart': {color: 'motivo'}}).edgeInsets['a.dart'], 1);

const files = fs.readdirSync(path.join(root, 'lib'), {recursive: true})
  .map(file => 'lib/' + file.replaceAll('\\', '/'))
  .filter(file => file.endsWith('.dart') && !file.startsWith('lib/core/theme/') && !/\.(?:g|freezed|config)\.dart$/.test(file))
  .sort().map(file => [file, fs.readFileSync(path.join(root, file), 'utf8')]);
const found = scan(files);
// Exceção que não é mais usada sai da lista.
const all = scan(files, {});
const idle = Object.entries(exempt).flatMap(([file, names]) => Object.keys(names)
  .filter(name => !all[name]?.[file]).map(name => `${name} | ${file}`));
if (idle.length) {
  console.error('Exceção sem uso. Retire-a de literals_check.cjs:\n' + idle.join('\n'));
  process.exit(1);
}
const known = fs.existsSync(baseline) ? JSON.parse(fs.readFileSync(baseline, 'utf8')) : {};
const {added, removed} = compare(found, known);

if (process.argv.includes('--update')) {
  // Mover código entre arquivos é permitido. Aumentar o total de uma regra, não.
  for (const name of Object.keys(rules)) {
    if (known[name] && sum(found[name]) > sum(known[name])) {
      console.error(`${name}: o total subiria de ${sum(known[name])} para ${sum(found[name])}.\n` +
        added.filter(line => line.startsWith(name + ' ')).join('\n'));
      process.exit(1);
    }
  }
  fs.writeFileSync(baseline, JSON.stringify(found, null, 2) + '\n');
} else if (added.length || removed.length) {
  if (added.length) console.error('Valores novos fora do tema. Use os tokens de lib/core/theme:\n' + added.join('\n'));
  if (removed.length) console.error('O inventário diminuiu. Rode node tool/design/literals_check.cjs --update:\n' + removed.join('\n'));
  process.exit(1);
}
console.log('Literais fora do tema: ' + Object.keys(rules).map(name => `${name} ${sum(found[name])}`).join(', '));
