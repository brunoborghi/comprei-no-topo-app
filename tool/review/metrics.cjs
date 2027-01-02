'use strict';
// Medidas simples de tamanho do código em lib/ (revisao-geral, onda 0).
//   node tool/review/metrics.cjs          tabelas em Markdown
//   node tool/review/metrics.cjs --json   os mesmos números em JSON
// Só mede: nunca falha por causa de um número. Arquivos gerados ficam de fora.
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '../..');
const TOP = 40;

// Troca comentários e textos por espaços e mantém as quebras de linha. O código
// dentro de ${...} continua à vista. Os comentários saem à parte.
function mask(source) {
  const out = source.split('');
  const comments = [];
  const blank = (from, to) => { for (let k = from; k < to; k++) if (out[k] !== '\n') out[k] = ' '; };
  // Lê código até o fim ou até a chave que fecha uma interpolação.
  function code(i, nested) {
    let depth = 0;
    while (i < source.length) {
      const two = source.slice(i, i + 2);
      if (two === '//') {
        let end = source.indexOf('\n', i);
        if (end < 0) end = source.length;
        comments.push(source.slice(i, end));
        blank(i, end);
        i = end;
      } else if (two === '/*') {
        // Em Dart, comentários de bloco se aninham.
        let level = 1, end = i + 2;
        while (end < source.length && level) {
          const pair = source.slice(end, end + 2);
          if (pair === '/*') { level++; end += 2; } else if (pair === '*/') { level--; end += 2; } else end++;
        }
        comments.push(source.slice(i, end));
        blank(i, end);
        i = end;
      } else if (source[i] === "'" || source[i] === '"') {
        i = text(i, source[i - 1] === 'r' && !/\w/.test(source[i - 2] ?? ' '));
      } else {
        if (source[i] === '{') depth++;
        else if (source[i] === '}' && nested && depth-- === 0) return i;
        i++;
      }
    }
    return i;
  }
  function text(i, raw) {
    const quote = source.startsWith(source[i].repeat(3), i) ? source[i].repeat(3) : source[i];
    let from = i;
    i += quote.length;
    while (i < source.length && !source.startsWith(quote, i)) {
      if (!raw && source[i] === '\\') i += 2;
      else if (!raw && source.startsWith('${', i)) {
        blank(from, i + 2);
        i = code(i + 2, true);
        from = i++;
      } else i++;
    }
    i = Math.min(i + quote.length, source.length);
    blank(from, i);
    return i;
  }
  code(0, false);
  return { code: out.join(''), comments };
}

const PAIRS = { '(': ')', '[': ']', '{': '}' };
function closing(code, open) {
  let depth = 0;
  for (let i = open; i < code.length; i++) {
    if (PAIRS[code[i]]) depth++;
    else if (')]}'.includes(code[i]) && --depth === 0) return i;
  }
  return code.length - 1;
}

// Fim de um corpo `=> expressão`: o primeiro `;`, `,` ou fechamento no mesmo nível.
function arrowEnd(code, from) {
  let i = from;
  while (i < code.length && !';,)]}'.includes(code[i])) i = PAIRS[code[i]] ? closing(code, i) + 1 : i + 1;
  return i;
}

const CONTROL = new Set(['if', 'for', 'while', 'switch', 'catch', 'assert', 'return', 'await', 'when', 'super', 'this', 'Function']);
// Funções, métodos, construtores e getters com nome. Uma função declarada dentro
// de outra conta também sozinha. Função anônima conta só dentro de quem a contém.
function functions(source) {
  const { code } = mask(source);
  const found = [];
  const add = (name, start, end) => {
    const line = code.slice(0, start).split('\n').length;
    found.push({ name, line, lines: code.slice(start, end + 1).split('\n').length });
  };
  const body = at => {
    const match = /^\s*(?:async\*?|sync\*)?\s*(\{|=>)/.exec(code.slice(at, at + 4000));
    if (!match) return null;
    const start = at + match[0].length;
    return match[1] === '{' ? { brace: true, end: closing(code, start - 1) } : { brace: false, end: arrowEnd(code, start) };
  };
  for (const match of code.matchAll(/\bget\s+(\w+)(?=\s*(?:async\*?|sync\*)?\s*(?:\{|=>))/g)) {
    const found = body(match.index + match[0].length);
    if (found) add(match[1], match.index, found.end);
  }
  for (const match of code.matchAll(/([\w$]+(?:\.[\w$]+)?)\s*(?:<[^<>(){};]*(?:<[^<>(){};]*>[^<>(){};]*)*>)?\s*\(/g)) {
    const name = match[1];
    if (CONTROL.has(name)) continue;
    const before = code.slice(Math.max(0, match.index - 200), match.index).trimEnd();
    const word = /[\w$]+$/.exec(before)?.[0];
    let after = closing(code, match.index + match[0].length - 1) + 1;
    // Lista de inicialização de um construtor: o corpo é a chave solta depois dela.
    if (/^\s*:/.test(code.slice(after, after + 200)) && /^[A-Z_]/.test(name) && (!word || word === 'const') && /(?:^|[;{}]|\bconst)$/.test(before)) {
      let i = after, previous = '';
      while (i < code.length && code[i] !== ';') {
        if (code[i] === '{' && /[\w)\]}]/.test(previous)) break;
        if (PAIRS[code[i]]) { i = closing(code, i); previous = code[i]; } else if (/\S/.test(code[i])) previous = code[i];
        i++;
      }
      after = i;
    }
    const block = body(after);
    if (!block) continue;
    // `=>` também aparece em braço de switch: ali o nome não vem depois de um tipo.
    const typed = word ? !['const', 'case', 'when', 'return', 'await', 'new', 'is', 'as', 'in', 'else'].includes(word) : /[>?\])]$/.test(before);
    if (block.brace ? /[=.,(:&|]$/.test(before) || ['extension', 'type', 'when', 'await', 'in'].includes(word) : !typed) continue;
    add(name, match.index, block.end);
  }
  return found;
}

function measure(files) {
  const sizes = [], all = [];
  const totals = { files: files.length, lines: 0, ignore: 0, ignoreForFile: 0, dynamic: 0, todo: 0 };
  for (const [file, source] of files) {
    const lines = source.split('\n').length - (source.endsWith('\n') ? 1 : 0);
    const { code, comments } = mask(source);
    totals.lines += lines;
    sizes.push({ file, lines });
    for (const comment of comments) {
      if (/^\/\/\s*ignore:/.test(comment)) totals.ignore++;
      if (/^\/\/\s*ignore_for_file:/.test(comment)) totals.ignoreForFile++;
      if (/\b(?:TODO|FIXME|HACK)\b/.test(comment)) totals.todo++;
    }
    totals.dynamic += (code.match(/\bdynamic\b/g) ?? []).length;
    for (const item of functions(source)) all.push({ file, ...item });
  }
  const order = (a, b) => b.lines - a.lines || (a.file < b.file ? -1 : a.file > b.file ? 1 : 0);
  totals.functions = all.length;
  totals.filesOver500 = sizes.filter(item => item.lines > 500).length;
  totals.functionsOver60 = all.filter(item => item.lines > 60).length;
  return { totals, files: sizes.sort(order).slice(0, TOP), functions: all.sort(order).slice(0, TOP) };
}

const sample = [
  "import 'a.dart'; // ignore: x",
  'class A<T> extends B {',
  '  A(this.a, {super.key}) : b = {1}, super() {',
  '    run();',
  '  }',
  "  Map<String, List<int>> go<K>(int x) async {",
  "    final s = '} ${f({1: '}'})} {';",
  '    if (x > 0) { return y((v) { return v; }); }',
  '  }',
  '  int get size =>',
  '      switch (a) { Foo(:final x) => x, _ => 1 };',
  '  Widget build(C c) => Row(',
  '    children: [dynamic],',
  '  );',
  '} // TODO: y',
].join('\n');
assert.deepEqual(functions(sample).map(f => [f.name, f.line, f.lines]).sort((a, b) => a[1] - b[1]),
  [['A', 3, 3], ['go', 6, 4], ['size', 10, 2], ['build', 12, 3]]);
assert.deepEqual(measure([['a.dart', sample]]).totals,
  { files: 1, lines: 15, ignore: 1, ignoreForFile: 0, dynamic: 1, todo: 1, functions: 4, filesOver500: 0, functionsOver60: 0 });

function sources(dir) {
  return fs.readdirSync(path.join(root, dir), { recursive: true })
    .map(name => `${dir}/${name.replaceAll('\\', '/')}`)
    .filter(name => name.endsWith('.dart') && !/\.(?:g|config|freezed)\.dart$/.test(name))
    .sort()
    .map(file => [file, fs.readFileSync(path.join(root, file), 'utf8').replaceAll('\r\n', '\n')]);
}

module.exports = { mask, functions, measure };
if (require.main === module) {
  const result = measure(sources('lib'));
  if (process.argv.includes('--json')) console.log(JSON.stringify(result, null, 2));
  else {
    const t = result.totals;
    console.log(['| Medida em `lib/`, sem arquivos gerados | Total |', '|---|---:|',
      `| Arquivos | ${t.files} |`, `| Linhas | ${t.lines} |`, `| Arquivos com mais de 500 linhas | ${t.filesOver500} |`,
      `| Funções com nome | ${t.functions} |`, `| Funções com mais de 60 linhas | ${t.functionsOver60} |`,
      `| \`// ignore:\` | ${t.ignore} |`, `| \`// ignore_for_file:\` | ${t.ignoreForFile} |`,
      `| \`dynamic\` no código | ${t.dynamic} |`, `| \`TODO\`, \`FIXME\` ou \`HACK\` | ${t.todo} |`,
      '', `### Os ${TOP} maiores arquivos`, '', '| Linhas | Arquivo |', '|---:|---|',
      ...result.files.map(item => `| ${item.lines} | \`${item.file}\` |`),
      '', `### As ${TOP} funções mais longas`, '', '| Linhas | Função | Onde |', '|---:|---|---|',
      ...result.functions.map(item => `| ${item.lines} | \`${item.name}\` | \`${item.file}:${item.line}\` |`)].join('\n'));
  }
}
