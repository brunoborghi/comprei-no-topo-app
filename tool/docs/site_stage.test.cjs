'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { siteSlug, anchorMap, rewrite, localImages } = require('./site_stage.cjs');

const source = { repo: 'dono/repo', docs: 'docs' };
const pages = { 'docs/guias/a.md': '# A\n\n## Verificação local\n\n## Passos\n\n## Passos\n', 'docs/index.md': '# Início\n' };
const inSite = (p) => p in pages || p === 'docs/img/x.svg';
const isDir = (p) => p === 'lib/core';
const anchorsOf = (p) => anchorMap(pages[p]);
const run = (text, file = 'docs/index.md') => rewrite(text, file, source, inSite, isDir, anchorsOf);

test('o identificador do site tira os acentos e junta os hífens', () => {
  assert.equal(siteSlug('Adoção e reversão por titular'), 'adocao-e-reversao-por-titular');
  assert.equal(siteSlug('Web - Android'), 'web-android');
});

test('título repetido: o GitHub usa -1 e o site usa _1', () => {
  assert.deepEqual([...anchorMap(pages['docs/guias/a.md'])], [
    ['a', 'a'], ['verificação-local', 'verificacao-local'], ['passos', 'passos'], ['passos-1', 'passos_1'],
  ]);
});

test('link entre páginas do site fica relativo, com a âncora do site', () => {
  assert.equal(run('[a](guias/a.md#verificação-local) [b](guias/a.md#passos-1) [c](guias/a.md)'),
    '[a](guias/a.md#verificacao-local) [b](guias/a.md#passos_1) [c](guias/a.md)');
});

test('âncora da própria página também é trocada', () => {
  assert.equal(run('[a](#verificação-local)', 'docs/guias/a.md'), '[a](#verificacao-local)');
});

test('link para fora do site vira link do GitHub', () => {
  assert.equal(run('[x](../lib/main.dart) [y](../lib/core) [z](historico/e10.md#aceite)'),
    '[x](https://github.com/dono/repo/blob/main/lib/main.dart) [y](https://github.com/dono/repo/tree/main/lib/core) [z](https://github.com/dono/repo/blob/main/docs/historico/e10.md#aceite)');
});

test('link externo, imagem do site e código ficam como estão', () => {
  const text = '[a](https://example.com) ![i](img/x.svg) `[b](../lib/x.dart)`\n\n```md\n[c](../lib/y.dart)\n```\n';
  assert.equal(run(text), text);
});

test('imagem pelo endereço do site vira arquivo local, e o catálogo fica', () => {
  const site = 'https://brunoborghi.github.io/comprei-no-topo-app/';
  assert.equal(localImages(`![a](${site}img/acoes/a.png#only-light) [b](${site}catalogo/#/?path=x)`, 'design-system/componentes/a.md'),
    `![a](../../img/acoes/a.png#only-light) [b](${site}catalogo/#/?path=x)`);
  assert.equal(localImages(`![a](${site}img/a.png)`, 'index.md'), '![a](img/a.png)');
});
