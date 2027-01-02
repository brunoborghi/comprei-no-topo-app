#!/usr/bin/env node
// Prepara o catálogo (Widgetbook) para sair junto com o site.
//
//   flutter build web -t widgetbook/main.dart --base-href /comprei-no-topo-app/catalogo/ --no-web-resources-cdn -o build/catalogo
//   node tool/docs/catalog_stage.cjs --from build/catalogo --out build/docs-site/site/catalogo
//
// O build usa `web/index.html`, que é o do produto. Aqui a página ganha o título
// do catálogo, sai dos buscadores e recebe uma política de conteúdo que só
// aceita a própria origem. Com ela, o navegador recusa qualquer chamada à API,
// ao Firebase, ao Google Analytics ou ao login, mesmo que uma história tente.
'use strict';

const fs = require('fs');
const path = require('path');

const POLICY = [
  "default-src 'self'",
  "script-src 'self' 'unsafe-inline' 'wasm-unsafe-eval'",
  "style-src 'self' 'unsafe-inline'",
  "img-src 'self' data: blob:",
  "font-src 'self' data:",
  "connect-src 'self' data: blob:",
  "worker-src 'self' blob:",
  "frame-src 'self' data: blob:",
  "object-src 'none'",
].join('; ');

// Só do produto: notificações, instalação e imagem de compartilhar.
const DROP = ['firebase-messaging-sw.js', 'manifest.json', 'share.png'];

// Troca que não acha o alvo falha: `web/index.html` mudou e este arquivo não.
function swap(html, pattern, to) {
  if (!pattern.test(html)) throw new Error(`catalog_stage: ${pattern} não está em index.html`);
  return html.replace(pattern, to);
}

function catalogPage(html) {
  let out = html.replace(/\r\n/g, '\n')
    .replace(/^\s*<meta (?:property="og:|name="twitter:)[^>]*>\n/gm, '')
    .replace(/^\s*<!-- Gerada pelo CI: .*-->\n/gm, '');
  out = swap(out, /<meta charset="UTF-8">/, `<meta charset="UTF-8">\n  <meta http-equiv="Content-Security-Policy" content="${POLICY}">\n  <meta name="robots" content="noindex">`);
  out = swap(out, /(<meta name="description" content=")[^"]*/, '$1Catálogo de componentes do Comprei no Topo, com dados de exemplo.');
  out = swap(out, /<title>[^<]*<\/title>/, '<title>Catálogo · Comprei no Topo</title>');
  out = swap(out, /^\s*<link rel="manifest"[^>]*>\n/m, '');
  out = swap(out, /Preparando sua carteira\.\.\./, 'Abrindo o catálogo...');
  return out;
}

function main() {
  const args = process.argv.slice(2);
  const value = (name) => (args.includes(name) ? args[args.indexOf(name) + 1] : null);
  const from = value('--from');
  const out = value('--out');
  if (!from || !out) {
    console.error('Uso: node tool/docs/catalog_stage.cjs --from <build do catálogo> --out <pasta>');
    process.exit(2);
  }
  fs.cpSync(from, out, { recursive: true, filter: (file) => !DROP.includes(path.relative(from, file)) });
  const page = path.join(out, 'index.html');
  fs.writeFileSync(page, catalogPage(fs.readFileSync(page, 'utf8')));
  console.log(`Catálogo em ${out}.`);
}

module.exports = { catalogPage, POLICY };

if (require.main === module) main();
