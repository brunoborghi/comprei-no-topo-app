// Sonda da Alpaca. Responde se a conta gratuita recebe o fechamento consolidado (SIP).
// Imprime veredito, nunca preço nem chave. Só leitura de dados de mercado; não toca em ordens.
// Uso: APCA_API_KEY_ID=... APCA_API_SECRET_KEY=... node alpaca.mjs
const base = process.env.ALPACA_BASE ?? 'https://data.alpaca.markets/v2/stocks';
const { APCA_API_KEY_ID: id, APCA_API_SECRET_KEY: secret } = process.env;
if (!id || !secret) {
  console.error('Defina APCA_API_KEY_ID e APCA_API_SECRET_KEY.');
  process.exit(2);
}

async function get(path, params) {
  try {
    const res = await fetch(`${base}/${path}?${new URLSearchParams(params)}`, {
      headers: { 'APCA-API-KEY-ID': id, 'APCA-API-SECRET-KEY': secret },
      signal: AbortSignal.timeout(20000),
    });
    return { status: res.status, limit: res.headers.get('x-ratelimit-limit'), body: await res.json().catch(() => null) };
  } catch (error) {
    return { status: 0, body: { message: error.name } };
  }
}

const say = (name, verdict) => console.log(`${name.padEnd(34)} ${verdict}`);
const refused = (r) => `recusado (${r.status}${r.body?.message ? ' ' + r.body.message : ''})`;

// 29/09/2023, AAPL: exemplo da documentação. O consolidado passa de 500 mil negócios; a IEX fica perto de 12 mil.
const sample = { symbols: 'AAPL', timeframe: '1Day', start: '2023-09-29', end: '2023-09-30', adjustment: 'raw' };
const sip = await get('bars', { ...sample, feed: 'sip' });
const bar = sip.body?.bars?.AAPL?.[0];
const consolidated = bar?.n > 400000;
say('fechamento SIP antigo', bar ? (consolidated ? 'liberado, consolidado' : 'liberado, mas não é o consolidado') : refused(sip));

const iex = await get('bars', { ...sample, feed: 'iex' });
say('fechamento IEX antigo', iex.body?.bars?.AAPL ? 'liberado' : refused(iex));

const now = Date.now();
const week = await get('bars', {
  symbols: 'AAPL,VTI,O', timeframe: '1Day', adjustment: 'raw', feed: 'sip',
  start: new Date(now - 10 * 864e5).toISOString(), end: new Date(now - 20 * 6e4).toISOString(),
});
say('SIP recente, três ativos', week.body?.bars
  ? `${Object.keys(week.body.bars).length} de 3 com barras`
  : refused(week));

const live = await get('AAPL/trades/latest', { feed: 'sip' });
say('SIP em tempo real', live.status === 200 ? 'liberado (inesperado no gratuito)' : live.status === 403 ? 'recusado, como esperado' : refused(live));
say('limite por minuto', sip.limit ?? 'não informado');
console.log(`\nServe para conferir fechamento: ${consolidated && week.body?.bars ? 'SIM' : 'NÃO'}`);
