#!/usr/bin/env node
// Confere `docs/design-system/` contra o código e o catálogo.
//
//   node tool/docs/ds_check.cjs                          roda na CI, sem compilar nada
//   node tool/docs/ds_check.cjs --built build/docs-img   na montagem do site: confere também
//                                                        cada imagem e cada endereço do catálogo
//   node tool/docs/ds_check.cjs --update                 tira do inventário o que já tem página
//
// A lista de componentes é a de `tool/design/catalog_check.cjs`. O inventário
// `ds-baseline.json` guarda as histórias ainda sem página, e só diminui.
'use strict';

const fs = require('fs');
const path = require('path');
const { catalog } = require('../design/catalog_check.cjs');

const ROOT = path.resolve(__dirname, '../..');
const DS = 'docs/design-system/';
const BASELINE = 'tool/docs/ds-baseline.json';
const SITE = 'https://brunoborghi.github.io/comprei-no-topo-app/';

// Páginas que não são de um componente com história.
const FREE = ['graficos/gramatica.md', 'graficos/tradingview.md'];

const SECTIONS = {
  componentes: ['Anatomia', 'Variantes', 'Quando usar e quando não usar', 'Acessibilidade'],
  graficos: ['Anatomia', 'Conjuntos de dados', 'Quando usar e quando não usar', 'Acessibilidade'],
};

// `CntKpiCard` → `cnt-kpi-card`. `tool/docs/capture.dart` dá o mesmo nome às imagens.
const kebab = (name) => name.replace(/[A-Z]/g, (c) => `-${c.toLowerCase()}`).replace(/^-/, '');
const pageOf = (story) => `${story.folder === 'graficos' ? '' : 'componentes/'}${story.folder}/${kebab(story.name)}.md`;
const imageUrl = (story, theme) => `${SITE}img/${story.folder}/${kebab(story.name)}-${theme}.png`;

// O Widgetbook monta o endereço com o nome de cada nível: minúsculas e hífen no
// lugar do espaço, com os acentos. `preview` mostraria só a história, sem os controles.
const slug = (name) => name.replace(/ /g, '-').toLowerCase();
const catalogUrl = (...levels) => `${SITE}catalogo/#/?path=${encodeURIComponent(levels.map(slug).join('/'))}`;
const LABELS = {
  acoes: 'Ações', entrada: 'Entrada', navegacao: 'Navegação', dados: 'Dados', superficie: 'Superfície',
  retorno: 'Retorno', camadas: 'Camadas', marca: 'Marca',
};
const storyUrl = (story) => (story.folder === 'graficos'
  ? catalogUrl('Gráficos', story.name, 'Estados')
  : catalogUrl('Componentes', LABELS[story.folder], story.name, 'Estados'));

// Nomes `Cnt*` declarados num arquivo Dart.
function declared(source) {
  const code = source.replace(/^\s*\/\/.*$/gm, '');
  return [
    ...[...code.matchAll(/\b(?:class|enum|mixin|typedef|extension(?: type)?)\s+(?:const\s+)?(Cnt\w+)/g)].map((m) => m[1]),
    ...[...code.matchAll(/^\S.*?\b(showCnt\w+)\s*[<(]/gm)].map((m) => m[1]),
  ];
}

// Títulos de segundo nível, fora dos blocos de código.
const sections = (text) => [...text.replace(/^```[^\n]*\n[\s\S]*?\n```$/gm, '').matchAll(/^## (.+?)\s*$/gm)].map((m) => m[1]);

// `pages`: caminho dentro de docs/design-system → texto. `missing`: o inventário.
function check({ stories, exempt = {}, pages, known, missing }) {
  const problems = [];
  const at = (file, text) => problems.push(`${DS}${file}: ${text}`);
  const byPage = new Map(stories.map((story) => [pageOf(story), story]));
  const names = new Set(stories.map((story) => story.name));
  for (const name of missing) {
    if (!names.has(name)) problems.push(`${BASELINE}: ${name} não tem história; retire do inventário`);
  }
  for (const [file, story] of byPage) {
    if (!pages.has(file) && !missing.includes(story.name)) at(file, `falta a página de ${story.name}`);
  }
  for (const [file, text] of pages) {
    for (const name of new Set([...text.matchAll(/\b(?:show)?Cnt[A-Z]\w*/g)].map((m) => m[0]))) {
      if (!known.has(name)) at(file, `cita ${name}, que não existe em lib/`);
    }
    if (/^#{1,6} .*— (Novo|Refino)\b/m.test(text)) at(file, 'traz marcador do plano antigo ("— Novo" ou "— Refino")');
    const kind = Object.keys(SECTIONS).find((folder) => file.startsWith(`${folder}/`));
    if (!kind || FREE.includes(file) || path.posix.basename(file) === 'index.md') continue;
    const story = byPage.get(file);
    if (!story) {
      const name = (text.match(/^# (\w+)/m) || [])[1];
      const own = stories.find((s) => s.name === name);
      at(file, own ? `a página de ${name} é ${pageOf(own)}` : name in exempt ? `${name} é peça sem desenho próprio, sem página` : 'não corresponde a uma história do catálogo');
      continue;
    }
    if (!new RegExp(`^# ${story.name}\\s*$`, 'm').test(text)) at(file, `o título precisa ser "# ${story.name}"`);
    const has = sections(text);
    for (const section of SECTIONS[kind]) if (!has.includes(section)) at(file, `falta a seção "## ${section}"`);
    for (const url of [imageUrl(story, 'claro'), imageUrl(story, 'escuro'), storyUrl(story)]) {
      if (!text.includes(url)) at(file, `falta ${url}`);
    }
    for (const part of story.covers) {
      if (!new RegExp(`\\b${part}\\b`).test(text)) at(file, `não cita ${part}, que aparece na mesma prancha`);
    }
  }
  return problems.sort();
}

// Na montagem do site: `files` são as imagens geradas e `paths`, os endereços do catálogo.
function checkBuilt({ documents, files, paths }) {
  const problems = [];
  const known = new Set(paths);
  for (const [file, text] of documents) {
    for (const [, url] of text.matchAll(/\]\(<?([^)\s>]+)/g)) {
      if (url.startsWith(`${SITE}img/`)) {
        const image = url.slice(SITE.length + 4).split('#')[0];
        if (!files.has(image)) problems.push(`${file}: a imagem ${image} não foi gerada`);
      } else if (url.startsWith(`${SITE}catalogo/`) && url.includes('path=')) {
        const story = decodeURIComponent(url.split('path=')[1].split('&')[0]);
        if (!known.has(story)) problems.push(`${file}: o catálogo não tem "${story}"`);
      }
    }
  }
  return problems.sort();
}

const walk = (dir, extension) => (!fs.existsSync(dir) ? [] : fs.readdirSync(dir, { recursive: true })
  .map((file) => file.split(path.sep).join('/')).filter((file) => file.endsWith(extension)));
const read = (...parts) => fs.readFileSync(path.join(ROOT, ...parts), 'utf8').replace(/\r\n/g, '\n');

function main() {
  const args = process.argv.slice(2);
  const all = catalog();
  const stories = all.stories.map((story) => ({ ...story, folder: all.folders[story.family] }));
  // `_modelo-componente.md` é o molde, com nomes de mentira.
  const pages = new Map(walk(path.join(ROOT, DS), '.md').filter((file) => !file.startsWith('_')).map((file) => [file, read(DS, file)]));
  const known = new Set(walk(path.join(ROOT, 'lib'), '.dart').flatMap((file) => declared(read('lib', file))));
  let missing = JSON.parse(read(BASELINE));
  const left = missing.filter((name) => !stories.some((s) => s.name === name && pages.has(pageOf(s))));
  if (args.includes('--update')) {
    missing = left;
    fs.writeFileSync(path.join(ROOT, BASELINE), `${JSON.stringify(missing, null, 2)}\n`);
  }
  const problems = check({ stories, exempt: all.exempt, pages, known, missing });
  const built = args.includes('--built') ? args[args.indexOf('--built') + 1] : null;
  if (built) {
    problems.push(...checkBuilt({
      documents: walk(path.join(ROOT, 'docs'), '.md').filter((file) => !file.startsWith('historico/') && !path.basename(file).startsWith('_modelo-')).map((file) => [`docs/${file}`, read('docs', file)]),
      files: new Set(walk(built, '.png')),
      paths: JSON.parse(fs.readFileSync(path.join(built, 'catalogo.json'), 'utf8')),
    }));
  }
  if (problems.length) {
    console.error(`${problems.join('\n')}\n\n${problems.length} problema(s) na documentação do Design System.`);
    process.exit(1);
  }
  console.log(`Design System: ${stories.length} histórias, ${stories.length - left.length} com página e ${left.length} no inventário.`);
}

module.exports = { SITE, kebab, pageOf, imageUrl, catalogUrl, storyUrl, declared, sections, check, checkBuilt };

if (require.main === module) main();
