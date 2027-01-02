'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const { catalogPage, POLICY } = require('./catalog_stage.cjs');

const html = fs.readFileSync('web/index.html', 'utf8');

test('a política de conteúdo só aceita a própria origem', () => {
  assert.doesNotMatch(POLICY, /https?:|\*/);
  assert.match(catalogPage(html), /http-equiv="Content-Security-Policy"/);
});

test('o que é do produto sai da página do catálogo', () => {
  const page = catalogPage(html);
  assert.doesNotMatch(page, /og:|twitter:|manifest|Preparando sua carteira/);
  assert.match(page, /<title>Catálogo · Comprei no Topo<\/title>/);
  assert.match(page, /name="robots" content="noindex"/);
});

test('falha quando index.html muda e a troca não acha o alvo', () => {
  assert.throws(() => catalogPage(html.replace(/<title>[^<]*<\/title>/, '')), /title/);
});
