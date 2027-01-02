'use strict';
// Mede a CI de um repositório pela API do GitHub, para comparar antes e depois.
// Uso: node tool/ci/measure.cjs [--repo dono/nome] [--workflow ci-pr.yml] [--limit 100] [--jobs 30] [--json]
// --limit: execuções lidas. --jobs: quantas delas, das mais recentes concluídas, têm os jobs lidos.
const { execFileSync } = require('node:child_process');

const seconds = (from, to) => (Date.parse(to) - Date.parse(from)) / 1000;
function quantile(values, q) {
  if (!values.length) return null;
  const sorted = [...values].sort((a, b) => a - b);
  return sorted[Math.min(sorted.length - 1, Math.ceil(q * sorted.length) - 1)];
}
const spread = values => ({ p50: quantile(values, 0.5), p90: quantile(values, 0.9), max: quantile(values, 1) });
// "Unit & Widget Tests (2)" e "Integrations (Workload 1)" contam como o mesmo job.
const family = name => name.replace(/\s*\([^)]*\)$/, '');

function summarize(runs, jobsByRun) {
  const done = runs.filter(run => run.status === 'completed');
  const byConclusion = {};
  for (const run of done) {
    const entry = byConclusion[run.conclusion] ??= { count: 0, total: 0 };
    entry.count += 1;
    entry.total += seconds(run.run_started_at, run.updated_at);
  }
  const conclusions = Object.fromEntries(Object.entries(byConclusion)
    .map(([name, { count, total }]) => [name, { count, meanSeconds: Math.round(total / count) }]));

  const perBranch = {};
  for (const run of runs) perBranch[run.head_branch] = (perBranch[run.head_branch] ?? 0) + 1;

  const waits = [], durations = {}, failures = {}, imbalance = [];
  for (const jobs of Object.values(jobsByRun)) {
    const groups = {};
    for (const job of jobs) {
      if (!job.started_at || !job.completed_at || job.conclusion === 'skipped') continue;
      waits.push(Math.max(0, seconds(job.created_at, job.started_at)));
      const took = seconds(job.started_at, job.completed_at);
      (durations[family(job.name)] ??= []).push(took);
      if (job.conclusion === 'failure') failures[job.name] = (failures[job.name] ?? 0) + 1;
      if (job.conclusion === 'success' && family(job.name) !== job.name) (groups[family(job.name)] ??= []).push(took);
    }
    // Diferença entre o grupo mais lento e o mais rápido da mesma execução.
    for (const [name, took] of Object.entries(groups)) {
      if (took.length > 1) imbalance.push({ name, ratio: Math.max(...took) / Math.min(...took) - 1 });
    }
  }
  const imbalanceByJob = {};
  for (const { name, ratio } of imbalance) (imbalanceByJob[name] ??= []).push(ratio);

  return {
    runs: runs.length,
    conclusions,
    successSeconds: spread(done.filter(run => run.conclusion === 'success')
      .map(run => seconds(run.run_started_at, run.updated_at))),
    runsPerBranch: spread(Object.values(perBranch)),
    jobsSampled: Object.keys(jobsByRun).length,
    waitSeconds: spread(waits),
    jobSeconds: Object.fromEntries(Object.entries(durations).map(([name, values]) => [name, spread(values)])),
    groupImbalance: Object.fromEntries(Object.entries(imbalanceByJob)
      .map(([name, values]) => [name, Number(quantile(values, 0.5).toFixed(2))])),
    failedJobs: failures,
  };
}

function format(repo, workflow, s) {
  const n = value => (value === null ? '-' : String(Math.round(value)));
  const row = (label, v) => `${label}: mediana ${n(v.p50)}, p90 ${n(v.p90)}, máximo ${n(v.max)}`;
  const lines = [`${repo} · ${workflow} · ${s.runs} execuções`, ''];
  lines.push('Conclusão (quantidade, duração média em s):');
  for (const [name, { count, meanSeconds }] of Object.entries(s.conclusions)) lines.push(`  ${name}: ${count}, ${meanSeconds}`);
  lines.push('', row('Execução aprovada, do início ao fim (s)', s.successSeconds));
  lines.push(row('Execuções por ramo', s.runsPerBranch));
  lines.push('', `Jobs lidos de ${s.jobsSampled} execuções`);
  lines.push(row('Espera por máquina (s)', s.waitSeconds));
  lines.push('Duração por job (s):');
  for (const [name, v] of Object.entries(s.jobSeconds)) lines.push('  ' + row(name, v));
  lines.push('Diferença entre o grupo mais lento e o mais rápido (mediana):');
  for (const [name, ratio] of Object.entries(s.groupImbalance)) lines.push(`  ${name}: ${Math.round(ratio * 100)}%`);
  lines.push('Jobs com falha:');
  const failed = Object.entries(s.failedJobs).sort((a, b) => b[1] - a[1]);
  for (const [name, count] of failed) lines.push(`  ${name}: ${count}`);
  if (!failed.length) lines.push('  nenhum');
  return lines.join('\n');
}

function main() {
  const args = process.argv.slice(2);
  const option = (name, fallback) => (args.includes(name) ? args[args.indexOf(name) + 1] : fallback);
  const gh = path => JSON.parse(execFileSync('gh', ['api', path], { encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 }));
  const repo = option('--repo', null) ?? gh('repos/{owner}/{repo}').full_name;
  const workflow = option('--workflow', 'ci-pr.yml');
  const limit = Number(option('--limit', 100)), sample = Number(option('--jobs', 30));

  const runs = [];
  for (let page = 1; runs.length < limit; page += 1) {
    const { workflow_runs: batch } = gh(
      `repos/${repo}/actions/workflows/${workflow}/runs?event=pull_request&per_page=100&page=${page}`);
    runs.push(...batch);
    if (batch.length < 100) break;
  }
  runs.length = Math.min(runs.length, limit);
  const jobsByRun = {};
  for (const run of runs.filter(r => r.status === 'completed' && r.conclusion !== 'cancelled').slice(0, sample)) {
    jobsByRun[run.id] = gh(`repos/${repo}/actions/runs/${run.id}/jobs?per_page=100`).jobs;
  }
  const summary = summarize(runs, jobsByRun);
  console.log(args.includes('--json') ? JSON.stringify({ repo, workflow, ...summary }, null, 2) : format(repo, workflow, summary));
}

module.exports = { quantile, family, summarize };
if (require.main === module) main();
