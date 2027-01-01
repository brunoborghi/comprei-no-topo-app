'use strict';
const { execFileSync } = require('node:child_process');
const test = require('node:test');
const assert = require('node:assert/strict');
const { testFiles, isGolden, shard, missing } = require('./test-shards.cjs');

test('os testes de imagem ficam fora dos grupos', () => {
  const list = (...args) => execFileSync(process.execPath, ['tool/ci/test-shards.cjs', 'list', ...args], { encoding: 'utf8' })
    .trim().split('\n');
  const golden = list('golden');
  assert.ok(golden.length > 0 && golden.every(isGolden));
  const unit = [0, 1, 2, 3, 4, 5].flatMap(i => list(String(i), '6'));
  assert.ok(!unit.some(isGolden));
  assert.deepEqual([...unit, ...golden].sort(), testFiles('test'));
});
test('inicia pelos arquivos caros, mantém balanceamento e inclui novos arquivos', () => {
  const weights = { a: 12, b: 5, c: 6, d: 3 };
  const files = ['b', 'c', 'd', 'a', 'novo'];
  const groups = [0, 1].map(i => shard(files, i, 2, weights));
  assert.deepEqual(groups, [['a', 'd'], ['c', 'b', 'novo']]);
  assert.deepEqual(groups.flat().sort(), files.sort());
  assert.throws(() => shard(files, 2, 2));
});
test('o inventário do Chrome acompanha os arquivos de navegador', () => {
  const browser = testFiles('test', true);
  assert.ok(browser.includes('test/file_drop_web_test.dart'));
  assert.ok(browser.includes('test/tradingview_web_lifecycle_test.dart'));
  assert.ok(browser.includes('test/web_slow_reply_test.dart'));
  const vm = new Set(testFiles('test'));
  assert.ok(browser.every(file => !vm.has(file)));
});
test('os grupos cobrem cada arquivo uma única vez', () => {
  const files = testFiles('test');
  assert.ok(files.length > 0);
  assert.deepEqual([0, 1, 2, 3].flatMap(i => shard(files, i, 4)).sort(), files);
});
test('um arquivo sem relatório é apontado', () => {
  const report = JSON.stringify({ type: 'suite', suite: { path: '/repo/test/a_test.dart' } });
  assert.deepEqual(missing(['test/a_test.dart', 'test/b_test.dart'], [report]), ['test/b_test.dart']);
});
