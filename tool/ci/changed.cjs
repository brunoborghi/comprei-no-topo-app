'use strict';
// Decide o que a CI precisa rodar a partir dos arquivos alterados no PR.
//   (sem argumento)  grava as saídas `code` e `android` em GITHUB_OUTPUT
//   gate             confere se cada job rodou ou foi dispensado como devia
// Na dúvida, roda tudo: fora de um PR, lista vazia ou erro na consulta.
const fs = require('node:fs');
const { execFileSync } = require('node:child_process');

// Só documentação: nenhum teste nem build lê estes arquivos.
// openspec/contracts, tool e os workflows ficam fora de propósito.
const DOCS = [
  /^docs\//, /^openspec\/changes\//, /^openspec\/specs\//, /^openspec\/antigravity\//, /^openspec\/[^/]+\.md$/,
  /^\.agents\//, /^[^/]+\.md$/, /^\.github\/pull_request_template\.md$/,
];
// O módulo Android e o que ele consome.
const ANDROID = [
  /^android\//, /^pubspec\.(yaml|lock)$/, /^lib\/app\/home_widget_sync\.dart$/, /^tool\/design\/widget_tokens\.cjs$/,
  /^tool\/ci\/central-mirror\.init\.gradle\.kts$/, /^tool\/analytics\//, /^\.github\/workflows\//,
];
const ALL = { code: true, android: true };
const matches = (rules, file) => rules.some(rule => rule.test(file));

function classify(files) {
  if (!Array.isArray(files) || !files.length) return ALL;
  return {
    code: files.some(file => !matches(DOCS, file)),
    android: files.some(file => matches(ANDROID, file)),
  };
}

// Cada job de trabalho precisa ter rodado com sucesso, ou ter sido pulado
// exatamente quando o classificador o dispensou.
const NEEDS_CODE = ['unit', 'golden', 'integration'];
function gate(needs, { code, android }) {
  const problems = [];
  for (const [job, { result }] of Object.entries(needs)) {
    const required = NEEDS_CODE.includes(job) ? code : job === 'android' ? android : true;
    const expected = required ? 'success' : 'skipped';
    if (result !== expected) problems.push(`${job}: ${result}, esperado ${expected}`);
  }
  return problems;
}

// No PR, o checkout é o commit de merge de teste: o primeiro pai é a main e o
// segundo, a ponta do PR. A diferença para o primeiro pai é o que o PR altera.
// Sem renomeações, para o nome antigo e o novo de um arquivo contarem.
function changedFiles() {
  if (process.env.GITHUB_EVENT_NAME !== 'pull_request') return null;
  const git = (...args) => execFileSync('git', args, { encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 }).trim();
  if (git('rev-list', '--parents', '-n', '1', 'HEAD').split(' ').length !== 3) return null;
  return git('diff', '--name-only', '--no-renames', '-z', 'HEAD^1', 'HEAD').split('\0').filter(Boolean);
}

module.exports = { classify, gate };
if (require.main === module) {
  if (process.argv[2] === 'gate') {
    const flags = { code: process.env.CODE === 'true', android: process.env.ANDROID === 'true' };
    const problems = gate(JSON.parse(process.env.NEEDS), flags);
    console.log('code', flags.code, 'android', flags.android);
    if (problems.length) {
      console.error(problems.join('\n'));
      process.exit(1);
    }
  } else {
    let result = ALL;
    try { result = classify(changedFiles()); } catch (error) { console.log(`::notice::Suíte completa: ${error.message}`); }
    console.log('code', result.code, 'android', result.android);
    fs.appendFileSync(process.env.GITHUB_OUTPUT, `code=${result.code}\nandroid=${result.android}\n`);
  }
}
