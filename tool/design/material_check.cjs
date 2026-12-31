'use strict';
// Controles do Material usados direto nas telas, na moldura (`lib/app`) e no
// catálogo (`lib/widgetbook`), que têm um equivalente do design system
// (`componentes.md` da mudança `ds-cume`). O inventário por arquivo só pode
// diminuir.
//
//   node tool/design/material_check.cjs            confere
//   node tool/design/material_check.cjs --update   grava o inventário menor
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '../..');
const baseline = path.join(__dirname, 'material-baseline.json');

const controls = [
  'FilledButton', 'OutlinedButton', 'TextButton', 'IconButton', 'TextField',
  'TextFormField', 'PopupMenuButton', 'ExpansionTile', 'LinearProgressIndicator',
  'Divider', 'showDialog', 'showModalBottomSheet', 'Tooltip', 'ListTile',
];

/// Página empilhada: fora de `CntPageRoute`, a transição ignora o movimento
/// reduzido do app. Vale em todo o `lib`, e não só nas telas.
const routes = ['MaterialPageRoute'];

/// Seletor de data: fora de `showCntCalendar`, o movimento e as medidas não são
/// do sistema. Vale em todo o `lib`.
const calendars = ['DatePickerDialog', 'showDatePicker', 'CalendarDatePicker', 'showDateRangePicker'];
const everywhere = [...routes, ...calendars];

/// Apaga comentários e textos: nome citado não é uso.
const clean = source => source.replace(
  /'''[\s\S]*?'''|"""[\s\S]*?"""|'(?:\\.|[^'\\\n])*'|"(?:\\.|[^"\\\n])*"|\/\/.*|\/\*[\s\S]*?\*\//g, ' ');

/// Chamadas, com construtor nomeado e tipo entre `<>`. `styleFrom` e as classes
/// de tema não criam controle.
const uses = (code, name) => (code.match(new RegExp(
  `(?<![\\w$])${name}(?:<(?:[^<>()]|<[^<>()]*>)*>)?(?:\\.(?!styleFrom\\b)\\w+)?\\(`, 'g')) || []).length;

function scan(files, names = controls) {
  const found = Object.fromEntries(names.map(name => [name, {}]));
  for (const [file, source] of files) {
    const code = clean(source);
    for (const name of names) {
      const total = uses(code, name);
      if (total) found[name][file] = total;
    }
  }
  return found;
}
const sum = entry => Object.values(entry || {}).reduce((a, b) => a + b, 0);

/// Diferenças entre o inventário e o código, nos dois sentidos.
function compare(found, known) {
  const added = [], removed = [];
  for (const name of [...controls, ...everywhere]) {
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
const example = code => Object.fromEntries(Object.entries(scan([['a.dart', code]]))
  .filter(([, files]) => sum(files)).map(([name, files]) => [name, sum(files)]));
assert.deepEqual(example('FilledButton(a); FilledButton.icon(b); FilledButton.styleFrom()'), {FilledButton: 2});
assert.deepEqual(example("// TextButton(\nfinal a = 'Divider('; /* Tooltip( */"), {});
assert.deepEqual(example('CntIconButton(a); SwitchListTile(b); VerticalDivider(); MyTextField(c)'), {});
assert.deepEqual(example('PopupMenuButton<Map<String, int>>(a); showDialog<void>(b); showDialog(c)'), {PopupMenuButton: 1, showDialog: 2});
assert.deepEqual(example('DividerThemeData(); TextButtonTheme(); TextButton? button;'), {});
assert.deepEqual(scan([['a.dart', 'push(MaterialPageRoute<void>(b)); class R<T> extends MaterialPageRoute<T> {}']], routes),
  {MaterialPageRoute: {'a.dart': 1}});
assert.deepEqual(scan([['a.dart', 'showDatePicker(context: c); showDateRangePicker<void>(c); CalendarDatePicker(d); DatePickerDialog(e); DatePickerThemeData()']], calendars),
  {DatePickerDialog: {'a.dart': 1}, showDatePicker: {'a.dart': 1}, CalendarDatePicker: {'a.dart': 1}, showDateRangePicker: {'a.dart': 1}});
assert.deepEqual(compare({Divider: {a: 2, b: 1}}, {Divider: {a: 1, c: 1}}),
  {added: ['Divider | a: 1 → 2', 'Divider | b: 0 → 1'], removed: ['Divider | c: 1 → 0']});

const read = folders => folders.flatMap(folder => fs.readdirSync(path.join(root, folder), {recursive: true})
    .map(file => `${folder}/${file.replaceAll('\\', '/')}`))
  .filter(file => file.endsWith('.dart') && !/\.(?:g|freezed|config)\.dart$/.test(file))
  .sort().map(file => [file, fs.readFileSync(path.join(root, file), 'utf8')]);
const found = {...scan(read(['lib/app', 'lib/features', 'lib/widgetbook'])), ...scan(read(['lib']), everywhere)};
const known = fs.existsSync(baseline) ? JSON.parse(fs.readFileSync(baseline, 'utf8')) : {};
const {added, removed} = compare(found, known);

if (process.argv.includes('--update')) {
  // Mover código entre arquivos é permitido. Aumentar o total de um controle, não.
  for (const name of [...controls, ...everywhere]) {
    if (known[name] && sum(found[name]) > sum(known[name])) {
      console.error(`${name}: o total subiria de ${sum(known[name])} para ${sum(found[name])}.\n` +
        added.filter(line => line.startsWith(name + ' ')).join('\n'));
      process.exit(1);
    }
  }
  fs.writeFileSync(baseline, JSON.stringify(found, null, 2) + '\n');
} else if (added.length || removed.length) {
  if (added.length) console.error('Controle do Material numa tela. Use o componente Cnt equivalente:\n' + added.join('\n'));
  if (removed.length) console.error('O inventário diminuiu. Rode node tool/design/material_check.cjs --update:\n' + removed.join('\n'));
  process.exit(1);
}
console.log('Controles do Material nas telas, na moldura e no catálogo: ' + [...controls, ...everywhere].map(name => `${name} ${sum(found[name])}`).join(', '));
