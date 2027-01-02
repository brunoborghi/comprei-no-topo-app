'use strict';
// Todo `Cnt*` público de `lib/core/widgets`, `lib/app` e `lib/widgetbook` tem história e imagem de
// referência (`padroes.md` 9 da mudança `ds-cume`). Imagem sem história também
// falha.
//
//   node tool/design/catalog_check.cjs
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const root = path.resolve(__dirname, '../..');
const themes = ['claro', 'escuro'];
const sources = ['lib/core/widgets', 'lib/app', 'lib/widgetbook'];

// Peças sem desenho próprio. Cada uma precisa de um motivo.
const exempt = {
  CntArrangeHost: 'guarda o rascunho; o desenho é o de CntArrangeBar e CntArrangeBlocks',
  CntArrangeInert: 'só desliga toque, foco e leitura',
  CntArrangeLive: 'marca sem desenho',
  CntGrab: 'só reconhece o arraste; o desenho é o de CntArrangeHandle',
  CntBonePulse: 'só distribui a opacidade dos esqueletos',
  CntEntrance: 'só anima a entrada do que recebe',
  CntLoadingHost: 'reserva o trilho; o desenho é o de CntTopProgress',
  CntLoadingLoop: 'relógio das animações de carga',
  CntModalEscape: 'atalho de teclado',
  CntRefreshMark: 'sinal de carga sem tamanho',
  CntTapTarget: 'área de toque; quem usa desenha o controle',
  CntSearchRegion: 'mantém a rolagem durante a busca',
  CntTermText: 'conteúdo de texto do balão de CntTermHelp',
  CntWebRefresh: 'gesto de atualizar',
  showCntTermHelp: 'conteúdo de texto em showCntRightDrawer',
  showCntTermsHelp: 'conteúdo de texto em showCntRightDrawer',
};

const clean = source => source.replaceAll('\r\n', '\n').replace(/^\s*\/\/.*$/gm, '');

/// Componentes e funções que abrem camadas, declarados num arquivo. A herança
/// separa o que se desenha de dados, enums e estilos.
function components(source) {
  const code = clean(source);
  return [
    ...[...code.matchAll(/^class (Cnt\w+)(?:<[^{]*?>)?\s+extends\s+(?:\w*Widget|SnackBar)\b/gm)].map(m => m[1]),
    ...[...code.matchAll(/^Future<.*>\s+(showCnt\w+)\s*[<(]/gm)].map(m => m[1]),
  ];
}

/// Histórias declaradas: nome, família e as partes que aparecem junto.
function stories(source) {
  return clean(source).split(/\bCatalogStory\(/).slice(1).map(text => {
    const head = text.match(/^\s*'(\w+)',\s*StoryFamily\.(\w+)/);
    if (!head) return null;
    const covers = text.match(/\bcovers:\s*(?:const\s*)?\[([^\]]*)\]/);
    return {
      name: head[1],
      family: head[2],
      covers: covers ? [...covers[1].matchAll(/'(\w+)'/g)].map(m => m[1]) : [],
    };
  }).filter(Boolean);
}

/// `enum StoryFamily`: nome → pasta.
const families = source => Object.fromEntries(
  [...source.matchAll(/^ {2}(\w+)\('[^']+', '(\w+)'\)/gm)].map(m => [m[1], m[2]]));
const snake = name => name.replace(/[A-Z]/g, c => '_' + c.toLowerCase()).replace(/^_/, '');

function problems({components, stories, folders, images, exempt}) {
  const found = [];
  const covered = new Set(stories.flatMap(story => [story.name, ...story.covers]));
  const known = new Set(components);
  for (const name of components) {
    if (exempt[name] && covered.has(name)) found.push(`${name}: tem história, retire da lista de exceções`);
    if (!exempt[name] && !covered.has(name)) found.push(`${name}: sem história em lib/widgetbook/stories`);
  }
  for (const name of [...covered, ...Object.keys(exempt)]) {
    if (!known.has(name)) found.push(`${name}: não existe em ${sources.join(', ')}`);
  }
  const expected = stories.flatMap(story => themes.map(theme => {
    const name = snake(story.name);
    return `${folders[story.family]}/${name}/${name}_${theme}.png`;
  }));
  const files = new Set(images);
  for (const file of expected) if (!files.has(file)) found.push(`test/golden/${file}: falta a imagem de referência`);
  const wanted = new Set(expected);
  for (const file of images) if (!wanted.has(file)) found.push(`test/golden/${file}: imagem sem história`);
  return found.sort();
}

// O verificador confere a si mesmo antes de ler o app.
assert.deepEqual(components(`class CntA extends StatelessWidget {}
class CntB<T extends Object> extends StatefulWidget {}
class CntC extends MultiChildRenderObjectWidget {}
class CntData {}
class _CntD extends StatelessWidget {}
// class CntE extends StatelessWidget {}
Future<T?> showCntF<T>({`), ['CntA', 'CntB', 'CntC', 'showCntF']);
assert.deepEqual(stories(`CatalogStory(
    'CntA',
    StoryFamily.data,
    'Regra.', (_) => [], covers: ['CntB', 'CntC'],
  ), CatalogStory('CntD', StoryFamily.data, '', (_) => [])`), [
  {name: 'CntA', family: 'data', covers: ['CntB', 'CntC']},
  {name: 'CntD', family: 'data', covers: []},
]);
assert.deepEqual(families("  data('Dados', 'dados'),"), {data: 'dados'});
assert.equal(snake('CntKpiCard'), 'cnt_kpi_card');
assert.equal(snake('showCntCalendar'), 'show_cnt_calendar');
assert.deepEqual(problems({
  components: ['CntA', 'CntB', 'CntC'],
  stories: [{name: 'CntA', family: 'data', covers: []}],
  folders: {data: 'dados'},
  images: ['dados/cnt_a/cnt_a_claro.png', 'dados/cnt_x/claro.png'],
  exempt: {CntC: 'motivo', CntZ: 'motivo'},
}), [
  'CntB: sem história em lib/widgetbook/stories',
  'CntZ: não existe em lib/core/widgets, lib/app, lib/widgetbook',
  'test/golden/dados/cnt_a/cnt_a_escuro.png: falta a imagem de referência',
  'test/golden/dados/cnt_x/claro.png: imagem sem história',
]);

const read = (folder, extension) => fs.readdirSync(path.join(root, folder), {recursive: true})
  .map(file => file.replaceAll('\\', '/')).filter(file => file.endsWith(extension));
const source = (folder, file) => fs.readFileSync(path.join(root, folder, file), 'utf8');

/// O catálogo lido do código. `tool/docs/ds_check.cjs` usa a mesma lista para
/// exigir a página de cada componente.
function catalog() {
  return {
    components: sources.flatMap(folder => read(folder, '.dart').flatMap(file => components(source(folder, file)))),
    stories: read('lib/widgetbook/stories', '.dart')
      .filter(file => /^arrange_|_stories\.dart$/.test(file)).flatMap(file => stories(source('lib/widgetbook/stories', file))),
    folders: families(source('lib/widgetbook/stories', 'story.dart')),
    exempt,
  };
}

function main() {
  const all = catalog();
  const found = problems({
    ...all,
    // `failures` é a saída local de um teste que falhou.
    images: read('test/golden', '.png').filter(file => !file.startsWith('failures/')),
  });
  if (found.length) {
    console.error('Catálogo incompleto:\n' + found.join('\n'));
    process.exitCode = 1;
  } else {
    console.log(`${all.components.length} componentes: ${all.stories.length} histórias, ${all.stories.length * themes.length} imagens, ${Object.keys(exempt).length} exceções`);
  }
}

module.exports = {catalog};
if (require.main === module) main();
