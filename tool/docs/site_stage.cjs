#!/usr/bin/env node
// Prepara a pasta que o gerador do site lê.
//
//   node tool/docs/site_stage.cjs --out build/docs-site [--api ../comprei-no-topo-api] [--img build/docs-img]
//
// Monta em `<out>` o projeto do gerador: a configuração de `docs/site/` e, em
// `<out>/docs`, as páginas. `docs/` do app vai para a raiz e, se informado,
// `docs/` da API vai para `desenvolvimento/api/`. Fica de fora o que não é página do site: `docs/site/`,
// `docs/historico/` e o modelo de página do Design System. No caminho, ajusta os links de cada página:
//   - o que aponta para fora do site (código, `openspec/`, histórico) vira link do GitHub;
//   - a âncora troca o identificador do GitHub pelo do gerador, que tira os acentos;
//   - com `--img`, a imagem citada pelo endereço do site vira arquivo ao lado das páginas. O modo
//     estrito passa a exigir que ela exista, e o site local mostra a imagem recém-gerada.
'use strict';

const fs = require('fs');
const path = require('path');
const { slug, headings, external } = require('./links_check.cjs');

const SKIP = ['site/', 'historico/', 'design-system/_modelo-'];
const { SITE } = require('./ds_check.cjs');

// O identificador que o gerador dá a um título (Python-Markdown, extensão `toc`).
function siteSlug(heading) {
  return heading
    .replace(/!?\[([^\]]*)\]\([^)]*\)/g, '$1')
    .replace(/[`*~]/g, '')
    .normalize('NFKD')
    .replace(/[^\x00-\x7f]/g, '')
    .replace(/[^\w\s-]/g, '')
    .trim()
    .toLowerCase()
    .replace(/[-\s]+/g, '-');
}

// De cada âncora do GitHub para a âncora do site, na mesma página.
function anchorMap(text) {
  const map = new Map();
  const seenHub = new Map();
  const seenSite = new Set();
  for (const heading of headings(text)) {
    const hubBase = slug(heading);
    const n = seenHub.get(hubBase) || 0;
    seenHub.set(hubBase, n + 1);
    const hub = n ? `${hubBase}-${n}` : hubBase;
    const siteBase = siteSlug(heading);
    let site = siteBase;
    for (let i = 1; seenSite.has(site); i += 1) site = `${siteBase}_${i}`;
    seenSite.add(site);
    map.set(hub, site);
  }
  return map;
}

// `source`: { repo, docs } — `docs` é a pasta de documentação dentro do repositório.
// `inSite(p)`: o caminho do repositório vira página ou arquivo do site?
// `isDir(p)`: é pasta? `anchorsOf(p)`: o mapa de âncoras da página de destino.
function rewrite(text, file, source, inSite, isDir, anchorsOf) {
  const blocks = [];
  const masked = text.replace(/\r\n/g, '\n').replace(/^(```|~~~)[^\n]*\n[\s\S]*?\n\1[^\n]*$/gm, (block) => {
    blocks.push(block);
    return `\u0000${blocks.length - 1}\u0000`;
  });
  const out = masked.replace(/(`[^`\n]*`)|(!?\[[^\]]*\]\(\s*)<?([^)\s>]+)>?((?:\s+"[^"]*")?\s*\))/g, (all, code, open, href, close) => {
    if (code || external(href) || href.startsWith('/')) return all;
    const cut = href.indexOf('#');
    const rawPath = cut < 0 ? href : href.slice(0, cut);
    const hash = cut < 0 ? null : decodeURIComponent(href.slice(cut + 1));
    const target = rawPath
      ? path.posix.normalize(path.posix.join(path.posix.dirname(file), decodeURIComponent(rawPath)))
      : file;
    if (!inSite(target)) {
      const kind = isDir(target) ? 'tree' : 'blob';
      const tail = hash ? `#${encodeURIComponent(hash)}` : '';
      return `${open}https://github.com/${source.repo}/${kind}/main/${encodeURI(target)}${tail}${close}`;
    }
    if (!hash || !target.endsWith('.md')) return all;
    const site = anchorsOf(target).get(hash.toLowerCase());
    return site ? `${open}${rawPath}#${site}${close}` : all;
  });
  return out.replace(/\u0000(\d+)\u0000/g, (_, i) => blocks[Number(i)]);
}

// `https://…/img/a.png` numa página de `<pages>` vira o caminho relativo até `<pages>/img/a.png`.
function localImages(text, file) {
  const up = '../'.repeat(file.split('/').length - 1);
  return text.replaceAll(`](${SITE}img/`, `](${up}img/`);
}

function walk(dir, out = []) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full, out);
    else out.push(full);
  }
  return out;
}

function stage(root, source, dest) {
  const docs = path.join(root, source.docs);
  const toRepo = (abs) => path.relative(root, abs).split(path.sep).join('/');
  const staged = (p) => p.startsWith(`${source.docs}/`) && !SKIP.some((s) => p.startsWith(`${source.docs}/${s}`));
  const cache = new Map();
  const anchorsOf = (p) => {
    if (!cache.has(p)) cache.set(p, anchorMap(fs.readFileSync(path.join(root, p), 'utf8')));
    return cache.get(p);
  };
  const isDir = (p) => fs.existsSync(path.join(root, p)) && fs.statSync(path.join(root, p)).isDirectory();
  const inSite = (p) => staged(p) && fs.existsSync(path.join(root, p));
  let pages = 0;
  for (const abs of walk(docs)) {
    const repoPath = toRepo(abs);
    if (!staged(repoPath)) continue;
    const to = path.join(dest, path.relative(docs, abs));
    fs.mkdirSync(path.dirname(to), { recursive: true });
    if (abs.endsWith('.md')) {
      fs.writeFileSync(to, rewrite(fs.readFileSync(abs, 'utf8'), repoPath, source, inSite, isDir, anchorsOf));
      pages += 1;
    } else {
      fs.copyFileSync(abs, to);
    }
  }
  return pages;
}

function main() {
  const args = process.argv.slice(2);
  const value = (name) => (args.includes(name) ? args[args.indexOf(name) + 1] : null);
  const out = value('--out');
  if (!out) {
    console.error('Uso: node tool/docs/site_stage.cjs --out <pasta> [--api <checkout da API>] [--img <imagens geradas>]');
    process.exit(2);
  }
  fs.rmSync(out, { recursive: true, force: true });
  const pages = path.join(out, 'docs');
  const app = stage('.', { repo: 'brunoborghi/comprei-no-topo-app', docs: 'docs' }, pages);
  fs.copyFileSync(path.join('docs', 'site', 'zensical.toml'), path.join(out, 'zensical.toml'));
  console.log(`App: ${app} páginas.`);
  const img = value('--img');
  if (img) {
    for (const abs of walk(pages)) {
      if (!abs.endsWith('.md')) continue;
      const file = path.relative(pages, abs).split(path.sep).join('/');
      fs.writeFileSync(abs, localImages(fs.readFileSync(abs, 'utf8'), file));
    }
    fs.cpSync(img, path.join(pages, 'img'), { recursive: true, filter: (file) => !file.endsWith('.json') });
  }
  const api = value('--api');
  if (api) {
    const n = stage(api, { repo: 'brunoborghi/comprei-no-topo-api', docs: 'docs' }, path.join(pages, 'desenvolvimento', 'api'));
    console.log(`API: ${n} páginas.`);
  }
}

module.exports = { siteSlug, anchorMap, rewrite, localImages };

if (require.main === module) main();
