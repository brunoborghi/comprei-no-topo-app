'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { findVerifiedRun } = require('./reuse-verification.cjs');

const run = (run_number, conclusion, status = 'completed', event = 'pull_request', head_sha = 'head') =>
  ({ run_number, conclusion, status, event, head_sha, html_url: 'run' });

function api(change = {}) {
  const data = {
    headTree: 'tree', mergeSha: 'merge', behind: 0,
    runs: [run(2, 'success')], ...change,
  };
  return async path => {
    if (path === 'commits/merge') return { commit: { tree: { sha: 'tree' } }, parents: [{ sha: 'main' }] };
    if (path === 'commits/head') return { commit: { tree: { sha: data.headTree } } };
    if (path === 'commits/merge/pulls') {
      return [{ number: 7, merged_at: 'x', merge_commit_sha: data.mergeSha, base: { ref: 'main' }, head: { sha: 'head' } }];
    }
    if (path === 'compare/main...head') return { behind_by: data.behind };
    if (path.startsWith('actions/workflows/ci-pr.yml/runs?head_sha=head&')) return { workflow_runs: data.runs };
    throw new Error('consulta inesperada: ' + path);
  };
}
const verified = async change => Boolean((await findVerifiedRun(api(change), 'merge')).url);

test('reaproveita somente o mesmo código com CI aprovada', async () => assert.equal(await verified(), true));
test('código diferente exige verificação', async () => assert.equal(await verified({ headTree: 'outra' }), false));
test('PR desatualizado exige verificação', async () => assert.equal(await verified({ behind: 1 }), false));
test('commit que não é o merge exige verificação', async () => assert.equal(await verified({ mergeSha: 'outro' }), false));
test('PR sem CI exige verificação', async () => assert.equal(await verified({ runs: [] }), false));
test('a última CI prevalece sobre um sucesso anterior', async () => {
  assert.equal(await verified({ runs: [run(1, 'success'), run(2, 'failure')] }), false);
  assert.equal(await verified({ runs: [run(1, 'success'), run(2, null, 'in_progress')] }), false);
});
test('a CI pedida à mão no ramo vale como a do PR', async () => {
  assert.equal(await verified({ runs: [run(3, 'success', 'completed', 'workflow_dispatch')] }), true);
  assert.equal(await verified({ runs: [run(1, 'success'), run(3, 'failure', 'completed', 'workflow_dispatch')] }), false);
});
test('CI de outro gatilho ou de outro commit não vale', async () => {
  assert.equal(await verified({ runs: [run(3, 'success', 'completed', 'push')] }), false);
  assert.equal(await verified({ runs: [run(3, 'success', 'completed', 'schedule')] }), false);
  assert.equal(await verified({ runs: [run(3, 'success', 'completed', 'pull_request', 'outro')] }), false);
});
test('execução à espera de aprovação não apaga a CI pedida à mão', async () => {
  const dispatched = run(3, 'success', 'completed', 'workflow_dispatch');
  assert.equal(await verified({ runs: [dispatched, run(4, 'action_required')] }), true);
  assert.equal(await verified({ runs: [run(4, 'action_required')] }), false);
});
