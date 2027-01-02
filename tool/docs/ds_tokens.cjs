#!/usr/bin/env node
// Gera as tabelas e as amostras de cor do Design System a partir do contrato visual.
//
//   node tool/docs/ds_tokens.cjs            compara e falha se o gerado divergir
//   node tool/docs/ds_tokens.cjs --update   grava
//
// Uma página por grupo de `openspec/contracts/design-tokens.json` e um SVG por
// cor, em `docs/design-system/fundamentos/_gerado/`. A amostra é arquivo porque
// o GitHub remove estilo embutido do Markdown. Grupo novo no contrato falha aqui
// até ganhar um título em GROUPS.
'use strict';

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '../..');
const SOURCE = 'openspec/contracts/design-tokens.json';
const OUT = 'docs/design-system/fundamentos/_gerado';

// Título da página e o que a unidade dos valores é. `version` não é grupo.
const GROUPS = {
  identity: ['Identidade', ''],
  palette: ['Paleta', 'Os passos de cada rampa, do mais próximo do fundo ao mais contrastado.'],
  color: ['Cor por papel', ''],
  scope: ['Cor da Travessia', 'Só na página Travessia. Em alto contraste valem as cores do tema.'],
  data: ['Cor de dado', ''],
  aurora: ['Céu da entrada', 'O mesmo fundo nos dois temas.'],
  typography: ['Tipografia', 'Corpo em px: o primeiro vale a partir de 768 px de largura, e o segundo, abaixo. A entreletra é em `em`.'],
  space: ['Espaço', 'Em px.'],
  radius: ['Raio', 'Em px.'],
  stroke: ['Traço', 'Em px.'],
  size: ['Medidas', 'Em px, salvo `drawerFraction`, que é parte da janela.'],
  arrange: ['Modo Organizar', 'Em px, salvo `edgeSpeed`, em px por segundo.'],
  breakpoint: ['Larguras de mudança', 'A largura mínima de cada faixa, em px.'],
  elevation: ['Elevação', 'Sombra: deslocamento x e y, desfoque, expansão e cor.'],
  motion: ['Movimento', 'Duração em milissegundos. Curva pelos quatro pontos de uma cúbica.'],
  opacity: ['Opacidade', 'De 0 a 1.'],
  chart: ['Gráfico', ''],
  density: ['Densidade', 'Em px.'],
};

// Chaves que viram coluna, na ordem em que aparecem.
const COLUMNS = {
  dark: 'Escuro', light: 'Claro', darkHighContrast: 'Escuro, alto contraste', lightHighContrast: 'Claro, alto contraste',
  journeyDark: 'Escuro', journeyLight: 'Claro', stage: 'Palco',
  comfortable: 'Confortável', compact: 'Compacta',
};
const FIELDS = {
  family: 'Família', size: 'Corpo', sizeCompact: 'Corpo no celular', weight: 'Peso', lineHeight: 'Entrelinha',
  letterSpacing: 'Entreletra', variations: 'Eixos', at: 'Posição', top: 'Alto', horizon: 'Horizonte',
};

const plain = (v) => v !== null && typeof v === 'object' && !Array.isArray(v);
const color = (v) => typeof v === 'string' && /^(#[0-9a-f]{6}|rgba\([\d., ]+\))$/i.test(v);

// `#AF97FF` → rgb e opacidade.
function parse(value) {
  if (value[0] === '#') return [...[1, 3, 5].map((i) => parseInt(value.slice(i, i + 2), 16)), 1];
  return value.slice(5, -1).split(',').map(Number);
}

function swatchName(value) {
  const [r, g, b, a] = parse(value);
  const hex = [r, g, b].map((n) => n.toString(16).padStart(2, '0')).join('');
  return a === 1 ? `${hex}.svg` : `${hex}-${String(Math.round(a * 1000) / 10).replace('.', '_')}.svg`;
}

// Cor com transparência aparece sobre os dois fundos: metade escura, metade clara.
function swatch(value, grounds) {
  const [r, g, b, a] = parse(value);
  const hex = `#${[r, g, b].map((n) => n.toString(16).padStart(2, '0')).join('')}`;
  const under = a === 1 ? '' : `<path fill="${grounds[0]}" d="M0 0h20v20H0z"/><path fill="${grounds[1]}" d="M20 0h20v20H20z"/>`;
  const alpha = a === 1 ? '' : ` fill-opacity="${a}"`;
  return `<svg xmlns="http://www.w3.org/2000/svg" width="40" height="20" viewBox="0 0 40 20">${under}`
    + `<path fill="${hex}"${alpha} d="M0 0h40v20H0z"/><path fill="none" stroke="#808080" stroke-opacity=".5" d="M.5.5h39v19H.5z"/></svg>\n`;
}

const number = (v) => String(v).replace('.', ',').replace('-', '−');

function cell(value, used) {
  if (value === undefined) return '';
  if (color(value)) {
    used.add(value);
    return `![](amostras/${swatchName(value)}) \`${value}\``;
  }
  if (typeof value === 'number') return number(value);
  if (Array.isArray(value)) {
    if (!value.length) return 'nenhuma';
    if (value.every(plain)) return value.map((item) => Object.values(item).map((v) => cell(v, used)).join(' ')).join('<br>');
    return value.map((item) => cell(item, used)).join(value.every((v) => typeof v === 'number') ? '; ' : ' ');
  }
  if (plain(value)) return Object.entries(value).map(([k, v]) => `${k} ${cell(v, used)}`).join(', ');
  return String(value);
}

function table(head, rows) {
  const line = (cells) => `| ${cells.join(' | ')} |`;
  return [line(head), line(head.map(() => '---')), ...rows.map(line)].join('\n');
}

const keysOf = (items) => [...new Set(items.flatMap((item) => Object.keys(item)))];
const indexed = (list) => Object.fromEntries(list.map((v, i) => [i + 1, v]));
const code = (key) => `\`${key}\``;

// Um objeto vira uma tabela quando os filhos são colunas conhecidas ou valores;
// o resto vira seção, um nível abaixo.
function render(node, level, used) {
  const out = [];
  const entries = Object.entries(node);
  const columns = entries.filter(([k, v]) => k in COLUMNS && v !== null && typeof v === 'object');
  const others = entries.filter((e) => !columns.includes(e));
  if (columns.length) {
    const sides = columns.map(([, v]) => (Array.isArray(v) ? indexed(v) : v));
    out.push(table(
      [Array.isArray(columns[0][1]) ? 'Passo' : 'Token', ...columns.map(([k]) => COLUMNS[k])],
      keysOf(sides).map((key) => [code(key), ...sides.map((side) => cell(side[key], used))]),
    ));
  }
  // Fichas iguais: uma linha por item e uma coluna por campo.
  const items = others.map(([, v]) => v);
  if (items.length > 1 && items.every((v) => plain(v) && Object.keys(v).every((k) => k in FIELDS))) {
    const fields = keysOf(items);
    out.push(table(['Token', ...fields.map((f) => FIELDS[f])],
      others.map(([k, v]) => [code(k), ...fields.map((f) => cell(v[f], used))])));
    return out.join('\n\n');
  }
  const section = ([, v]) => (plain(v) && !Object.values(v).every((x) => typeof x === 'number' && v.opsz !== undefined))
    || (Array.isArray(v) && v.length > 0 && (v.every(plain) || v.every(color)));
  const leaves = others.filter((e) => !section(e));
  if (leaves.length) out.push(table(['Token', 'Valor'], leaves.map(([k, v]) => [code(k), cell(v, used)])));
  for (const [k, v] of others.filter(section)) {
    out.push(`${'#'.repeat(level)} ${k}`, render(Array.isArray(v) ? indexed(v) : v, level + 1, used));
  }
  return out.join('\n\n');
}

// Nome do arquivo → conteúdo.
function generate(tokens) {
  const files = new Map();
  const used = new Set();
  for (const [group, value] of Object.entries(tokens)) {
    if (group === 'version') continue;
    if (!GROUPS[group]) throw new Error(`Grupo "${group}" sem título em GROUPS de tool/docs/ds_tokens.cjs`);
    const [title, note] = GROUPS[group];
    files.set(`${group}.md`, [
      `# ${title}`,
      `Os valores de \`${group}\` no contrato visual ${tokens.version}. Página gerada de [design-tokens.json](../../../../${SOURCE}) por \`tool/docs/ds_tokens.cjs\`: não edite.`,
      ...(note ? [note] : []),
      render(value, 2, used),
    ].join('\n\n') + '\n');
  }
  const grounds = [tokens.color.dark.canvas, tokens.color.light.canvas];
  for (const value of used) files.set(`amostras/${swatchName(value)}`, swatch(value, grounds));
  return files;
}

function compare(files, existing) {
  const problems = [];
  for (const [name, text] of files) {
    if (!existing.has(name)) problems.push(`${OUT}/${name}: falta`);
    else if (existing.get(name).replace(/\r\n/g, '\n') !== text) problems.push(`${OUT}/${name}: diverge do contrato`);
  }
  for (const name of existing.keys()) if (!files.has(name)) problems.push(`${OUT}/${name}: sobra`);
  return problems.sort();
}

function main() {
  const files = generate(JSON.parse(fs.readFileSync(path.join(ROOT, SOURCE), 'utf8')));
  const out = path.join(ROOT, OUT);
  if (process.argv.includes('--update')) {
    fs.rmSync(out, { recursive: true, force: true });
    for (const [name, text] of files) {
      const to = path.join(out, name);
      fs.mkdirSync(path.dirname(to), { recursive: true });
      fs.writeFileSync(to, text);
    }
    console.log(`Design System: ${files.size} arquivos gravados em ${OUT}.`);
    return;
  }
  const existing = new Map(!fs.existsSync(out) ? [] : fs.readdirSync(out, { recursive: true, withFileTypes: true })
    .filter((e) => e.isFile())
    .map((e) => path.join(e.parentPath, e.name))
    .map((file) => [path.relative(out, file).split(path.sep).join('/'), fs.readFileSync(file, 'utf8')]));
  const problems = compare(files, existing);
  if (problems.length) {
    console.error(`${problems.join('\n')}\n\nRode: node tool/docs/ds_tokens.cjs --update`);
    process.exit(1);
  }
  console.log(`Design System: ${files.size} arquivos gerados iguais ao contrato.`);
}

module.exports = { generate, compare, swatchName, swatch };

if (require.main === module) main();
