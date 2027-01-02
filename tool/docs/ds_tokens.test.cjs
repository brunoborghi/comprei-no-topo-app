'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const { generate, compare, swatchName, swatch } = require('./ds_tokens.cjs');

const color = { dark: { canvas: '#0E0E12', hover: 'rgba(255, 255, 255, 0.05)' }, light: { canvas: '#F5F5F8', hover: 'rgba(26, 26, 33, 0.04)' } };
const run = (groups) => generate({ version: '1.0.0', color, ...groups });

test('cor vira linha com amostra, uma coluna por tema', () => {
  const files = run({});
  assert.match(files.get('color.md'), /\| Token \| Escuro \| Claro \|/);
  assert.match(files.get('color.md'), /\| `canvas` \| !\[\]\(amostras\/0e0e12\.svg\) `#0E0E12` \| !\[\]\(amostras\/f5f5f8\.svg\) `#F5F5F8` \|/);
  assert.equal([...files.keys()].filter((name) => name.endsWith('.svg')).length, 4);
});

test('amostra com transparência mostra os dois fundos e tem nome próprio', () => {
  assert.equal(swatchName('rgba(255, 255, 255, 0.05)'), 'ffffff-5.svg');
  assert.match(swatch('rgba(255, 255, 255, 0.05)', ['#0E0E12', '#F5F5F8']), /#0E0E12.*#F5F5F8.*fill-opacity="0.05"/);
  assert.doesNotMatch(swatch('#FFFFFF', ['#0E0E12', '#F5F5F8']), /fill-opacity/);
});

test('rampa, medida, densidade e ficha', () => {
  const files = run({
    palette: { violet: { dark: ['#171225'], light: ['#FAF9FE'] } },
    opacity: { disabled: 0.4 },
    density: { comfortable: { listGap: 12 }, compact: { listGap: 8 } },
    typography: { body: { size: 15, lineHeight: 1.45 }, label: { size: 13, lineHeight: 1.35 } },
  });
  assert.match(files.get('palette.md'), /## violet\n\n\| Passo \| Escuro \| Claro \|\n.*\n\| `1` \|/);
  assert.match(files.get('opacity.md'), /\| `disabled` \| 0,4 \|/);
  assert.match(files.get('density.md'), /\| `listGap` \| 12 \| 8 \|/);
  assert.match(files.get('typography.md'), /\| `body` \| 15 \| 1,45 \|/);
});

test('grupo novo no contrato exige título', () => {
  assert.throws(() => run({ novidade: { a: 1 } }), /novidade/);
});

test('todo valor do contrato aparece nas páginas', () => {
  const tokens = JSON.parse(fs.readFileSync('openspec/contracts/design-tokens.json', 'utf8'));
  const files = generate(tokens);
  const leaves = (v) => (v && typeof v === 'object' ? Object.values(v).flatMap(leaves) : [v]);
  for (const group of Object.keys(tokens).filter((key) => key !== 'version')) {
    const text = files.get(`${group}.md`);
    for (const value of leaves(tokens[group])) {
      const shown = typeof value === 'number' ? String(value).replace('.', ',').replace('-', '−') : String(value);
      assert.ok(text.includes(shown), `${group}: ${shown}`);
    }
  }
});

test('comparação acha o que falta, diverge e sobra', () => {
  const files = new Map([['a.md', 'x\n'], ['b.md', 'y\n'], ['c.md', 'z\n']]);
  assert.deepEqual(compare(files, new Map([['a.md', 'x\r\n'], ['b.md', 'outro\n'], ['d.md', '']])).map((p) => p.split(': ')[1]),
    ['diverge do contrato', 'falta', 'sobra']);
});
