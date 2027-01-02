'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { quantile, family, summarize } = require('./measure.cjs');

const at = second => new Date(Date.UTC(2027, 0, 1, 0, 0, second)).toISOString();
const run = (id, conclusion, took, branch = 'a') => ({
  id, status: 'completed', conclusion, head_branch: branch, run_started_at: at(0), updated_at: at(took),
});
const job = (name, created, started, completed, conclusion = 'success') => ({
  name, conclusion, created_at: at(created), started_at: at(started), completed_at: at(completed),
});

test('quantil usa o valor observado mais próximo', () => {
  assert.equal(quantile([], 0.5), null);
  assert.equal(quantile([30, 10, 20], 0.5), 20);
  assert.equal(quantile([1, 2, 3, 4, 5, 6, 7, 8, 9, 10], 0.9), 9);
  assert.equal(quantile([5, 1], 1), 5);
});

test('grupos do mesmo job compartilham o nome', () => {
  assert.equal(family('Unit & Widget Tests (2)'), 'Unit & Widget Tests');
  assert.equal(family('Integrations (Workload 1)'), 'Integrations');
  assert.equal(family('Reference Images'), 'Reference Images');
});

test('resume conclusões, espera, duração e desbalanceamento', () => {
  const runs = [run(1, 'success', 600), run(2, 'failure', 300, 'b'), run(3, 'success', 400), { id: 4, status: 'in_progress', head_branch: 'a' }];
  const summary = summarize(runs, {
    1: [job('Unit (0)', 0, 10, 110), job('Unit (1)', 0, 50, 250), job('Static', 0, 5, 35)],
    2: [job('Unit (0)', 0, 0, 100, 'failure'), job('Android', 0, 0, 0, 'skipped')],
  });
  assert.deepEqual(summary.conclusions, { success: { count: 2, meanSeconds: 500 }, failure: { count: 1, meanSeconds: 300 } });
  assert.equal(summary.successSeconds.max, 600);
  assert.deepEqual(summary.runsPerBranch, { p50: 1, p90: 3, max: 3 });
  assert.equal(summary.waitSeconds.max, 50);
  assert.deepEqual(summary.jobSeconds.Unit, { p50: 100, p90: 200, max: 200 });
  assert.deepEqual(summary.groupImbalance, { Unit: 1 });
  assert.deepEqual(summary.failedJobs, { 'Unit (0)': 1 });
  assert.equal(summary.jobSeconds.Android, undefined);
});
