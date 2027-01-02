'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { classify, gate } = require('./changed.cjs');

const all = { code: true, android: true };
const docs = { code: false, android: false };

test('só documentação dispensa a suíte de código', () => {
  assert.deepEqual(classify(['docs/guias/esteira.md', 'openspec/changes/x/tasks.md', 'openspec/specs/a/spec.md',
    'README.md', 'AGENTS.md', '.agents/rules/05-testing-and-quality.md', 'openspec/project.md',
    '.github/pull_request_template.md', 'docs/design-system/marca/simbolo.svg']), docs);
});
test('documentação com código roda a suíte', () => {
  assert.deepEqual(classify(['docs/guias/esteira.md', 'lib/main.dart']), { code: true, android: false });
});
test('contrato, ferramenta e teste contam como código', () => {
  for (const file of ['openspec/contracts/openapi.yaml', 'tool/ci/changed.cjs', 'test/a_test.dart', 'assets/fonts/a.ttf',
    'analysis_options.yaml', 'web/index.html', 'lib/docs/leia.md', 'openspec/config.yaml']) {
    assert.equal(classify([file]).code, true, file);
  }
});
test('workflow alterado roda tudo', () => assert.deepEqual(classify(['.github/workflows/ci-pr.yml']), all));
test('o módulo Android e o que ele consome rodam os testes Kotlin', () => {
  for (const file of ['android/app/build.gradle.kts', 'pubspec.lock', 'pubspec.yaml', 'lib/app/home_widget_sync.dart',
    'tool/design/widget_tokens.cjs', 'tool/analytics/generate.cjs']) {
    assert.deepEqual(classify([file]), all, file);
  }
  assert.equal(classify(['lib/app/app.dart']).android, false);
});
test('arquivo que saiu de docs para lib conta pelo nome novo e pelo antigo', () => {
  assert.equal(classify(['lib/guia.md', 'docs/guia.md']).code, true);
});
test('lista vazia ou ausente roda tudo', () => {
  assert.deepEqual(classify([]), all);
  assert.deepEqual(classify(null), all);
});

const needs = results => Object.fromEntries(Object.entries(results).map(([job, result]) => [job, { result }]));
const ran = { changes: 'success', static: 'success', unit: 'success', golden: 'success', integration: 'success', android: 'success' };

test('com código e Android, todo job precisa ter passado', () => {
  assert.deepEqual(gate(needs(ran), all), []);
  assert.equal(gate(needs({ ...ran, unit: 'failure' }), all).length, 1);
});
test('job necessário pulado falha', () => {
  assert.deepEqual(gate(needs({ ...ran, unit: 'skipped' }), all), ['unit: skipped, esperado success']);
  assert.equal(gate(needs({ ...ran, android: 'skipped' }), all).length, 1);
});
test('só documentação aceita os jobs de código pulados', () => {
  const skipped = { ...ran, unit: 'skipped', golden: 'skipped', integration: 'skipped', android: 'skipped' };
  assert.deepEqual(gate(needs(skipped), docs), []);
  assert.equal(gate(needs({ ...skipped, static: 'skipped' }), docs).length, 1);
  assert.equal(gate(needs({ ...skipped, changes: 'failure' }), docs).length, 1);
});
test('código sem Android aceita só o job Android pulado', () => {
  assert.deepEqual(gate(needs({ ...ran, android: 'skipped' }), { code: true, android: false }), []);
});
test('job dispensado que rodou também é apontado', () => {
  assert.equal(gate(needs(ran), { code: true, android: false }).length, 1);
});
