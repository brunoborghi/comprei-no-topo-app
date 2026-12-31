'use strict';
const assert = require('node:assert/strict');
const { execFileSync, spawnSync } = require('node:child_process');
const test = require('node:test');

// Lê o índice do Git, sem varrer artefatos ou imprimir o conteúdo dos arquivos.
const privateFile = file => /(?:^|\/)(?:\.env(?:\.(?!example$)[^/]+)?|key\.properties|[^/]*service[-_]?account[^/]*\.json|[^/]*\.(?:pem|pfx|p12|jks|key|keystore|p8|mobileprovision))$/i.test(file);

test('distingue modelos públicos e credenciais locais', () => {
  for (const file of ['android/key.properties', '.env.production', 'release.JKS', 'a/service-account.json']) {
    assert.ok(privateFile(file));
  }
  assert.ok(!privateFile('.env.example'));
  assert.ok(!privateFile('src/key.cs'));
});

test('sem credencial local nem chave privada no índice', () => {
  const files = execFileSync('git', ['ls-files', '-z'], { encoding: 'utf8' }).split('\0');
  assert.equal(files.filter(privateFile).length, 0, 'Remova os arquivos privados do índice');
  const result = spawnSync('git', ['grep', '--cached', '-I', '-q', '-E', '-e',
    '-----BEGIN ([A-Z0-9]+ )*PRIVATE KEY-----', '--'], { stdio: 'ignore' });
  assert.equal(result.status, 1, result.status === 0
    ? 'Chave privada detectada. Remova e revogue a credencial afetada.'
    : 'Falha na verificação de chaves');
});

test('o inventário de design não aumenta com uma edição da própria referência', () => {
  const base = process.env.PR_BASE_SHA;
  if (!base) return; // Fora de um PR os verificadores comparam fonte e inventário.
  assert.match(base, /^[a-f0-9]{40}$/);
  for (const type of ['literals', 'material']) {
    const file = 'tool/design/' + type + '-baseline.json';
    const prior = JSON.parse(execFileSync('git', ['show', base + ':' + file], { encoding: 'utf8' }));
    const current = JSON.parse(require('node:fs').readFileSync(file, 'utf8'));
    const total = entries => Object.values(entries ?? {}).reduce((n, count) => n + count, 0);
    for (const [rule, entries] of Object.entries(current)) {
      assert.ok(total(entries) <= total(prior[rule]), 'Inventário ampliado: ' + rule);
    }
  }
});
