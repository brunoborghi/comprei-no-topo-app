'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { kebab, pageOf, imageUrl, storyUrl, declared, check, checkBuilt } = require('./ds_check.cjs');

const button = { name: 'CntA', folder: 'acoes', covers: ['CntPart'] };
const chart = { name: 'CntLine', folder: 'graficos', covers: [] };
const page = (story, middle) => [
  `# ${story.name}`, '', 'Para que serve. Com CntPart.', '',
  `![](${imageUrl(story, 'claro')}#only-light)`, `![](${imageUrl(story, 'escuro')}#only-dark)`, '',
  `[Abrir no catálogo](${storyUrl(story)})`, '',
  '## Anatomia', '', `## ${middle}`, '', '## Quando usar e quando não usar', '', '## Acessibilidade', '',
].join('\n');
const good = new Map([
  ['componentes/acoes/cnt-a.md', page(button, 'Variantes')],
  ['graficos/cnt-line.md', page(chart, 'Conjuntos de dados')],
  ['index.md', '# Design System\n'],
]);
const run = (changes = {}, options = {}) => check({
  stories: [button, chart], exempt: { CntTick: 'só relógio' }, known: new Set(['CntA', 'CntPart', 'CntLine']), missing: [],
  pages: new Map([...new Map([...good, ...Object.entries(changes)])].filter(([, text]) => text !== null)), ...options,
});
const edit = (from, to) => ({ 'componentes/acoes/cnt-a.md': good.get('componentes/acoes/cnt-a.md').replaceAll(from, to) });

test('nomes de página, de imagem e de história', () => {
  assert.equal(kebab('CntKpiCard'), 'cnt-kpi-card');
  assert.equal(kebab('showCntCalendar'), 'show-cnt-calendar');
  assert.equal(pageOf(button), 'componentes/acoes/cnt-a.md');
  assert.equal(pageOf(chart), 'graficos/cnt-line.md');
  assert.match(storyUrl(button), /catalogo\/#\/\?path=componentes%2Fa%C3%A7%C3%B5es%2Fcnta%2Festados$/);
  assert.match(storyUrl(chart), /path=gr%C3%A1ficos%2Fcntline%2Festados$/);
});

test('declarações: classe, função de camada, e comentário fica de fora', () => {
  assert.deepEqual(declared('class CntA extends X {}\nenum CntB { a }\n// class CntC {}\nFuture<T?> showCntD<T>({\n  showCntE();'),
    ['CntA', 'CntB', 'showCntD']);
});

test('documentação em ordem passa', () => assert.deepEqual(run(), []));

test('componente com história e sem página falha, salvo no inventário', () => {
  assert.match(run({ 'graficos/cnt-line.md': null })[0], /falta a página de CntLine/);
  assert.deepEqual(run({ 'graficos/cnt-line.md': null }, { missing: ['CntLine'] }), []);
});

test('o inventário não guarda componente que não existe', () => {
  assert.match(run({}, { missing: ['CntOld'] })[0], /CntOld não tem história/);
});

test('página sem componente, repetida ou de peça isenta falha', () => {
  assert.match(run({ 'componentes/dados/x.md': '# Outro\n' })[0], /não corresponde a uma história/);
  assert.match(run({ 'componentes/dados/cnt-a.md': page(button, 'Variantes') })[0], /a página de CntA é componentes\/acoes\/cnt-a\.md/);
  assert.match(run({ 'componentes/dados/cnt-tick.md': '# CntTick\n' }, { known: new Set(['CntA', 'CntPart', 'CntLine', 'CntTick']) })[0], /sem desenho próprio/);
});

test('identificador que não existe em lib falha', () => {
  assert.match(run({ 'index.md': 'Use `CntGone`.' })[0], /cita CntGone/);
});

test('seção obrigatória que falta', () => {
  assert.match(run(edit('## Acessibilidade', '## Outra'))[0], /falta a seção "## Acessibilidade"/);
});

test('título, imagem, história e parte da prancha que faltam', () => {
  assert.match(run(edit('# CntA', '# Botão'))[0], /o título precisa ser/);
  assert.match(run(edit('cnt-a-escuro', 'cnt-b-escuro'))[0], /falta .*cnt-a-escuro\.png/);
  assert.match(run(edit('cnta%2F', 'cntb%2F'))[0], /falta .*catalogo/);
  assert.match(run(edit('Com CntPart.', ''))[0], /não cita CntPart/);
});

test('marcador do plano antigo falha', () => {
  assert.match(run({ 'padroes/a.md': '### Página — Novo\n' })[0], /marcador do plano antigo/);
});

test('na montagem, imagem ou história que não existe falha', () => {
  const built = { files: new Set(['acoes/cnt-a-claro.png', 'acoes/cnt-a-escuro.png']), paths: ['componentes/ações/cnta/estados'] };
  const documents = [['docs/a.md', good.get('componentes/acoes/cnt-a.md')]];
  assert.deepEqual(checkBuilt({ documents, ...built }), []);
  assert.equal(checkBuilt({ documents, files: new Set(), paths: [] }).length, 3);
});
