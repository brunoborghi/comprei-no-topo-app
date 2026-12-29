// Sonda da brapi v2. Usa só papéis públicos, um por classe. Imprime veredito, nunca preço nem chave.
// Uso: BRAPI_TOKEN=... node brapi.mjs   (sem chave, testa só os papéis abertos)
const base = process.env.BRAPI_BASE ?? 'https://brapi.dev/api/v2';
const token = process.env.BRAPI_TOKEN;
let calls = 0;

async function get(path) {
  calls++;
  try {
    const res = await fetch(`${base}/${path}`, {
      headers: token ? { Authorization: `Bearer ${token}` } : {},
      signal: AbortSignal.timeout(20000),
    });
    const body = await res.json().catch(() => null);
    return { status: res.status, code: body?.code, body };
  } catch (error) {
    return { status: 0, code: error.name };
  }
}

const say = (name, verdict) => console.log(`${name.padEnd(34)} ${verdict}`);
const refused = (r) => `recusado (${r.status}${r.code ? ' ' + r.code : ''})`;
const day = (unix) =>
  new Date(unix * 1000).toLocaleDateString('sv-SE', { timeZone: 'America/Sao_Paulo' });

const today = new Date().toLocaleDateString('sv-SE', { timeZone: 'America/Sao_Paulo' });
const start = new Date(Date.now() - 45 * 864e5).toISOString().slice(0, 10);

const classes = token
  ? { acao: 'PETR4', unit: 'TAEE11', bdr: 'AAPL34', fii: 'HGLG11', etf: 'BOVA11' }
  : { acao: 'PETR4' };

for (const [kind, symbol] of Object.entries(classes)) {
  const h = await get(
    `stocks/historical?symbols=${symbol}&startDate=${start}&endDate=${today}&interval=1d&includeRaw=true`,
  );
  const rows = h.body?.results?.[0]?.data?.historicalDataPrice;
  if (!rows) say(`histórico ${kind}`, refused(h));
  else {
    const raw = rows.filter((r) => r.rawClose > 0).length;
    const open = rows.some((r) => day(r.date) === today) ? 'traz o dia corrente' : 'sem o dia corrente';
    say(`histórico ${kind}`, `${rows.length} barras, ${raw} com rawClose, ${open}`);
  }
  const q = await get(`stocks/quote?symbols=${symbol}`);
  const quote = q.body?.results?.[0];
  if (!quote) say(`cotação ${kind}`, refused(q));
  else {
    const age = Math.round((Date.now() - Date.parse(quote.data.regularMarketTime)) / 1000);
    say(`cotação ${kind}`, `ok, horário do provedor há ${age} s, trocado: ${quote.changed ? 'sim' : 'não'}`);
  }
}

const batch = await get('stocks/quote?symbols=PETR4,VALE3,ITUB4,MGLU3');
say('lote de quatro', batch.body?.results ? `${batch.body.results.length} respostas` : refused(batch));

const fii = await get('fii/dividends?symbols=HGLG11');
const paid = fii.body?.dividends;
say('proventos de FII', paid
  ? `${paid.length} eventos, ${paid.filter((d) => d.rawRate > 0).length} com rawRate, ${paid.filter((d) => d.exDate).length} com data ex`
  : refused(fii));

if (token) {
  const etf = await get('funds/dividends?symbols=BOVA11');
  say('proventos de ETF', etf.body?.dividends ? `${etf.body.dividends.length} eventos` : refused(etf));
  const old = await get('stocks/quote?symbols=ALSO3');
  const renamed = old.body?.results?.[0];
  say('ticker antigo', renamed ? `trocado sem erro: ${renamed.changed ? 'sim' : 'não'}` : refused(old));
}
console.log(`\n${calls} chamadas.`);
