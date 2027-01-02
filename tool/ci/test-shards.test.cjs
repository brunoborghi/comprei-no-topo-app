'use strict';
const { execFileSync } = require('node:child_process');
const test = require('node:test');
const assert = require('node:assert/strict');
const { testFiles, isGolden, shard, groups, missing, timingsFrom, bundleSource } = require('./test-shards.cjs');

test('os testes de imagem ficam fora dos grupos', () => {
  const list = (...args) => execFileSync(process.execPath, ['tool/ci/test-shards.cjs', 'list', ...args], { encoding: 'utf8' })
    .trim().split('\n');
  const golden = list('golden');
  assert.ok(golden.length > 0 && golden.every(isGolden));
  const unit = [0, 1, 2, 3].flatMap(i => list(String(i), '4'));
  assert.ok(!unit.some(isGolden));
  assert.deepEqual([...unit, ...golden].sort(), testFiles('test'));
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
test('a divisão segue a duração e é a mesma a cada vez', () => {
  const files = ['test/a_test.dart', 'test/b_test.dart', 'test/c_test.dart', 'test/d_test.dart', 'test/e_test.dart'];
  const timings = { 'test/a_test.dart': 100, 'test/b_test.dart': 60, 'test/c_test.dart': 30, 'test/d_test.dart': 20, 'test/e_test.dart': 10 };
  const result = groups(files, 2, timings);
  assert.deepEqual(result.map(group => group.sum), [110, 110]);
  assert.deepEqual(result[0].files, ['test/a_test.dart', 'test/e_test.dart']);
  assert.deepEqual(groups([...files].reverse(), 2, timings), result);
  assert.deepEqual(result.flatMap(group => group.files).sort(), files);
  assert.deepEqual(result[1].files, ['test/b_test.dart', 'test/c_test.dart', 'test/d_test.dart']);
});
test('arquivo sem tempo recebe a mediana', () => {
  const timings = { 'test/a_test.dart': 10, 'test/b_test.dart': 30, 'test/c_test.dart': 50 };
  const result = groups([...Object.keys(timings), 'test/novo_test.dart'], 2, timings);
  assert.equal(result.reduce((sum, group) => sum + group.sum, 0), 120);
});
test('sem arquivo de tempos, todo arquivo pesa igual', () => {
  const files = ['test/a_test.dart', 'test/b_test.dart', 'test/c_test.dart', 'test/d_test.dart'];
  assert.deepEqual(groups(files, 2).map(group => group.files.length), [2, 2]);
  assert.deepEqual(shard(files, 0, 2), ['test/a_test.dart', 'test/c_test.dart']);
});
test('os tempos somam os testes e a carga de cada arquivo', () => {
  const line = event => JSON.stringify(event);
  const report = [
    line({ type: 'suite', suite: { id: 0, path: '/repo/test/a_test.dart' } }),
    line({ type: 'testStart', test: { id: 1, suiteID: 0, name: 'loading /repo/test/a_test.dart' }, time: 0 }),
    line({ type: 'testDone', testID: 1, hidden: true, time: 2000 }),
    line({ type: 'testStart', test: { id: 2, suiteID: 0, name: 'soma' }, time: 2000 }),
    line({ type: 'testDone', testID: 2, time: 2500 }),
    line({ type: 'suite', suite: { id: 3, path: 'test\\b\\b_test.dart' } }),
    line({ type: 'testStart', test: { id: 4, suiteID: 3, name: 'outro' }, time: 100 }),
    line({ type: 'testDone', testID: 4, time: 1350 }),
  ].join('\n');
  assert.deepEqual(timingsFrom([report]), { 'test/a_test.dart': 2.5, 'test/b/b_test.dart': 1.3 });
});
test('o arquivo agrupado importa cada teste e o chama num grupo com o caminho', () => {
  const source = bundleSource(['test/a_test.dart', 'test/b/c_test.dart']);
  assert.match(source, /import 'a_test.dart' as t0;\nimport 'b\/c_test.dart' as t1;/);
  assert.match(source, /group\('test\/a_test.dart', \(\) \{\n    tearDownAll\(GetIt.instance.reset\);\n    t0.main\(\);\n  \}\);/);
  assert.match(source, /group\('test\/b\/c_test.dart', \(\) \{/);
});
test('arquivo agrupado consta no relatório pelo grupo de primeiro nível', () => {
  const line = event => JSON.stringify(event);
  const report = [
    line({ type: 'suite', suite: { id: 0, path: '/repo/test/.bundle_0_test.dart' } }),
    line({ type: 'group', group: { id: 1, name: '', testCount: 3 } }),
    line({ type: 'group', group: { id: 2, name: 'test/a_test.dart', testCount: 2 } }),
    line({ type: 'group', group: { id: 3, name: 'test/a_test.dart interno', testCount: 1 } }),
    line({ type: 'group', group: { id: 4, name: 'test/vazio_test.dart', testCount: 0 } }),
    line({ type: 'suite', suite: { id: 5, path: '/repo/test/sozinho_test.dart' } }),
  ].join('\n');
  assert.deepEqual(missing(['test/a_test.dart', 'test/b_test.dart', 'test/vazio_test.dart', 'test/sozinho_test.dart'], [report]),
    ['test/b_test.dart', 'test/vazio_test.dart']);
});
test('no relatório agrupado, o tempo vai para o arquivo de cada grupo', () => {
  const line = event => JSON.stringify(event);
  const report = [
    line({ type: 'suite', suite: { id: 0, path: '/repo/test/.bundle_0_1_test.dart' } }),
    line({ type: 'testStart', test: { id: 1, suiteID: 0, groupIDs: [], name: 'loading /repo/test/.bundle_0_1_test.dart' }, time: 0 }),
    line({ type: 'testDone', testID: 1, hidden: true, time: 20000 }),
    line({ type: 'group', group: { id: 2, name: '', testCount: 3 } }),
    line({ type: 'group', group: { id: 3, name: 'test/a_test.dart', testCount: 2 } }),
    line({ type: 'group', group: { id: 4, name: 'test/a_test.dart interno', testCount: 1 } }),
    line({ type: 'group', group: { id: 5, name: 'test/b/b_test.dart', testCount: 1 } }),
    line({ type: 'testStart', test: { id: 6, suiteID: 0, groupIDs: [2, 3], name: 'test/a_test.dart soma' }, time: 20000 }),
    line({ type: 'testDone', testID: 6, time: 21000 }),
    line({ type: 'testStart', test: { id: 7, suiteID: 0, groupIDs: [2, 3, 4], name: 'test/a_test.dart interno caso' }, time: 21000 }),
    line({ type: 'testDone', testID: 7, time: 21500 }),
    line({ type: 'testStart', test: { id: 8, suiteID: 0, groupIDs: [2, 5], name: 'test/b/b_test.dart outro' }, time: 21500 }),
    line({ type: 'testDone', testID: 8, time: 23700 }),
  ].join('\n');
  assert.deepEqual(timingsFrom([report]), { 'test/a_test.dart': 1.5, 'test/b/b_test.dart': 2.2 });
});
