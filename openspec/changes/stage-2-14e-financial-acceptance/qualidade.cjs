// Execute na raiz Flutter após o replay local. Só grava totais anônimos.
const assert = require('node:assert/strict')
const fs = require('node:fs')
const path = require('node:path')
const read = file => JSON.parse(fs.readFileSync(path.join('build', file), 'utf8'))
const { matched } = read('inv14-official.json')
const report = read('inv14-official-private.json').report
const count = (items, key) => Object.fromEntries(
  Object.entries(Object.groupBy(items, key)).map(([k, rows]) => [k, rows.length]))
assert.equal(matched.length, 1259)
assert.deepEqual(matched, read('14-cost-control/inv14-official.json').matched)
const instruments = report.Instruments.flatMap(s => s.Points)
const classes = report.Classes.flatMap(s => s.Points)
const portfolio = report.Portfolio.Points
const fx = instruments.flatMap(p => p.Input.FxEvidence?.split(';') ?? [])
const prior = fx.filter(row => {
  const [trade, day, rate] = row.split('|')
  assert.ok(day <= trade && Number(rate) > 0)
  return day < trade
})
assert.equal(fx.length, 87)
assert.deepEqual(prior, ['2026-05-01|2026-04-30|4.9886'])
const stats = points => {
  for (const p of points) {
    assert.equal(p.Quality, p.ReturnPct == null ? 'unavailable' : p.Input.Estimate ? 'estimated' : 'verified')
    assert.equal(p.LinkedQuality, p.LinkedPct == null ? 'unavailable' : p.LinkedEstimate ? 'estimated' : 'verified')
  }
  return {monthly: count(points, p=>p.Quality), linked: count(points,p=>p.LinkedQuality)}
}
const summary = {
  payments: count(matched, x => x.status), compatible: matched.filter(x => x.status === 'gross_match' && x.net).length,
  unchanged: true, sameDay: fx.length - prior.length, priorDay: prior.length,
  portfolio: stats(portfolio), classes: stats(classes), instruments: stats(instruments),
  gaps: count(portfolio, p=>p.Gap ?? 'available')
}
fs.writeFileSync(path.join(__dirname, 'qualidade.json'), JSON.stringify(summary, null, 2)+'\n')
