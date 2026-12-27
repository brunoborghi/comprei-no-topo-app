'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { testFiles, shard, missing } = require('./test-shards.cjs');

test('os grupos cobrem cada arquivo uma única vez', () => {
  const files = testFiles('test');
  assert.ok(files.length > 0);
  assert.deepEqual([0, 1, 2, 3].flatMap(i => shard(files, i, 4)).sort(), files);
});
test('um arquivo sem relatório é apontado', () => {
  const report = JSON.stringify({ type: 'suite', suite: { path: '/repo/test/a_test.dart' } });
  assert.deepEqual(missing(['test/a_test.dart', 'test/b_test.dart'], [report]), ['test/b_test.dart']);
});
