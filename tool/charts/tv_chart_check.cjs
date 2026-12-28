// Confere o comportamento de assets/charts/tv_chart.html num Chrome de verdade,
// dentro de um iframe.srcdoc, como na Web. Não usa dependência externa.
//   node tool/charts/tv_chart_check.cjs                 confere
//   node tool/charts/tv_chart_check.cjs --shots <pasta>  também grava imagens
// CHROME_PATH aponta outro executável. Pede Node 22, pelo WebSocket nativo.
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { pathToFileURL } = require('node:url');

const charts = path.join(__dirname, '..', '..', 'assets', 'charts');
const shotsAt = process.argv.indexOf('--shots');
const shots = shotsAt > 0 ? path.resolve(process.argv[shotsAt + 1]) : null;
const chrome = [
  process.env.CHROME_PATH,
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  '/usr/bin/google-chrome',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
].find((file) => file && fs.existsSync(file));

const dark = {
  mode: 'dark', background: '#19191E', text: '#91919B', grid: 'rgba(255,255,255,0.07)',
  border: 'rgba(255,255,255,0.12)', crosshair: 'rgba(255,255,255,0.22)', crosshairLabel: '#2A2A31',
  priceLabel: '#7B3AEC', priceLabelText: '#FFFFFF',
  up: '#4BDBA0', down: '#FF7686', volumeAlpha: 0.34, pin: '#FF7686',
  line: '#AF97FF', areaTop: 'rgba(175,151,255,0.2)', areaBottom: 'rgba(175,151,255,0)',
  indicators: {
    ema9: '#6EE4FF', ema21: '#F8C829', sma50: '#AF97FF', sma200: '#D789C6',
    bollinger: 'rgba(147,190,245,0.65)', bollingerSoft: 'rgba(147,190,245,0.45)',
    rsi: '#AF97FF', rsiUpper: 'rgba(255,118,134,0.45)', rsiLower: 'rgba(75,219,160,0.45)',
    macd: '#6EE4FF', macdSignal: '#F8C829', macdUp: 'rgba(75,219,160,0.55)', macdDown: 'rgba(255,118,134,0.55)',
  },
  drawing: { horizontal: '#F8C829', trend: '#6EE4FF' },
  fontFamily: 'IBM Plex Mono', fontSize: 11, reducedMotion: false, highContrast: false,
};
const light = {
  ...dark, mode: 'light', background: '#FFFFFF', text: '#6D6E77', grid: 'rgba(14,14,18,0.08)',
  border: 'rgba(14,14,18,0.14)', crosshair: 'rgba(14,14,18,0.26)', crosshairLabel: '#FFFFFF',
  priceLabel: '#6725CC', up: '#006D49', down: '#B3243E', line: '#5D25B8',
  areaTop: 'rgba(93,37,184,0.14)', areaBottom: 'rgba(93,37,184,0)',
};

const bars = [];
for (let i = 0, close = 30; i < 260; i++) {
  const open = close;
  close = open + Math.sin(i / 9) * 0.5 + Math.sin(i * 7.3) * 0.4;
  bars.push({
    time: 1750000000 - (1750000000 % 86400) + i * 86400, open, close,
    high: Math.max(open, close) + 0.3, low: Math.min(open, close) - 0.3,
    volume: 1e6 * (2 + Math.sin(i / 3)),
  });
}
const base = {
  seriesKey: 'VALE3|1y|1d', bars, chartStyle: 'candlestick', isIntraday: false, drawings: [],
  indicators: { volume: true, ema9: true, ema21: true, rsi: true },
};

async function connect(port) {
  for (let i = 0; i < 100; i++) {
    try {
      const pages = await (await fetch(`http://127.0.0.1:${port}/json/list`)).json();
      const page = pages.find((p) => p.type === 'page' && p.url.startsWith('file:'));
      if (page) return page.webSocketDebuggerUrl;
    } catch { /* o Chrome ainda não abriu a porta */ }
    await new Promise((r) => setTimeout(r, 100));
  }
  throw new Error('O Chrome não abriu a porta de depuração.');
}

async function main() {
  assert(chrome, 'Chrome não encontrado. Defina CHROME_PATH.');
  const work = fs.mkdtempSync(path.join(os.tmpdir(), 'tv-chart-'));
  const library = fs.readFileSync(path.join(charts, 'lightweight-charts.standalone.production.js'), 'utf8');
  const tag = '<script src="./lightweight-charts.standalone.production.js"></script>';
  const html = fs.readFileSync(path.join(charts, 'tv_chart.html'), 'utf8');
  assert(html.includes(tag), 'A marca que a Web troca pela biblioteca mudou.');
  const page = html.replace(tag, () => `<script>${library}</script>`);
  const json = JSON.stringify(page).replaceAll('<', '\\u003c');
  fs.writeFileSync(path.join(work, 'index.html'), `<!doctype html><meta charset="utf-8">
<style>body{margin:0}iframe{border:0;width:900px;height:540px;display:block}</style><iframe id="f"></iframe>
<script>
  window.messages = [];
  addEventListener('message', (e) => messages.push(e.data));
  f.srcdoc = ${json};
</script>`);

  const child = spawn(chrome, [
    '--headless=new', '--remote-debugging-port=0', `--user-data-dir=${path.join(work, 'profile')}`,
    '--no-first-run', '--window-size=900,700', '--force-device-scale-factor=1', '--hide-scrollbars',
    ...(process.env.CI ? ['--no-sandbox'] : []),
    pathToFileURL(path.join(work, 'index.html')).href,
  ], { stdio: 'ignore' });
  let socket;
  let failures = 0;
  try {
    const portFile = path.join(work, 'profile', 'DevToolsActivePort');
    for (let i = 0; i < 100 && !fs.existsSync(portFile); i++) await new Promise((r) => setTimeout(r, 100));
    socket = new WebSocket(await connect(fs.readFileSync(portFile, 'utf8').split('\n')[0]));
    await new Promise((resolve, reject) => { socket.onopen = resolve; socket.onerror = reject; });
    let id = 0;
    const waiting = new Map();
    const errors = [];
    socket.onmessage = ({ data }) => {
      const message = JSON.parse(data);
      if (message.method === 'Runtime.exceptionThrown') errors.push(message.params.exceptionDetails.exception?.description);
      waiting.get(message.id)?.(message);
      waiting.delete(message.id);
    };
    const call = (method, params = {}) => new Promise((resolve) => {
      waiting.set(++id, resolve);
      socket.send(JSON.stringify({ id, method, params }));
    });
    const run = async (expression) => {
      const { result } = await call('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
      if (result.exceptionDetails) throw new Error(result.exceptionDetails.exception?.description);
      return result.result.value;
    };
    const settle = () => run('new Promise((r) => setTimeout(r, 150))');
    const send = async (action, payload) => {
      await run(`f.contentWindow.postMessage(${JSON.stringify({ target: 'cnt_tv_chart', action, payload })}, '*')`);
      await settle();
    };
    const shot = async (name) => {
      if (!shots) return;
      fs.mkdirSync(shots, { recursive: true });
      const { result } = await call('Page.captureScreenshot', { format: 'png' });
      fs.writeFileSync(path.join(shots, `${name}.png`), Buffer.from(result.data, 'base64'));
    };
    const state = () => run(`(() => {
      const c = win.last; if (!c) return null;
      const range = c.timeScale().getVisibleLogicalRange();
      return {
        created: win.created, from: range.from, to: range.to, options: c.options(),
        body: getComputedStyle(win.document.body).backgroundColor,
        panes: c.panes().map((p) => p.getSeries().map((s) => ({ type: s.seriesType(), options: s.options(), points: s.data().length }))),
      };
    })()`);
    const check = async (name, body) => {
      try {
        await body();
        assert.deepEqual(errors.splice(0), []);
        console.log(`ok    ${name}`);
      } catch (error) {
        failures++;
        console.error(`FALHA ${name}\n${error.message}`);
      }
    };
    const near = (a, b, what) => assert(Math.abs(a - b) < 0.02, `${what}: ${a} em vez de ${b}`);
    const zoom = async () => {
      await run('win.last.timeScale().setVisibleLogicalRange({ from: 100, to: 160 })');
      await settle();
      return state();
    };

    await call('Runtime.enable');
    // A porta abre antes de a página terminar de navegar, e o primeiro comando pode se perder.
    for (let i = 0; ; i++) {
      const probe = call('Runtime.evaluate', { expression: `window.messages?.some((m) => m.type === 'ready') ?? false`, returnByValue: true });
      const { result } = await Promise.race([probe, new Promise((r) => setTimeout(r, 1000, {}))]);
      if (result?.result?.value) break;
      assert(i < 200, 'O gráfico não respondeu.');
      await new Promise((r) => setTimeout(r, 50));
    }
    // Conta quantas vezes a página cria o gráfico e guarda o último.
    await run(`window.win = f.contentWindow; win.created = 0; (() => {
      const real = win.LightweightCharts;
      win.LightweightCharts = { ...real, createChart: (...a) => { win.created++; return win.last = real.createChart(...a); } };
    })()`);

    await check('a fonte embutida está carregada antes do primeiro desenho', async () => {
      const faces = await run(`[...win.document.fonts].map((x) => [x.family.replace(/['"]/g, ''), x.status])`);
      assert.deepEqual(faces, [['IBM Plex Mono', 'loaded']]);
    });

    await check('a página não tem mais contador nem botão', async () => {
      assert.equal(await run(`win.document.querySelectorAll('button, #candle-timer').length`), 0);
    });

    await check('comando antes do primeiro desenho não falha', async () => {
      await send('applyTheme', dark);
      await send('setIndicators', { rsi: true });
      await send('resetScale');
      assert.equal(await state(), null);
    });

    await check('sem tema, usa as cores de antes', async () => {
      const { seriesKey, ...old } = base;
      await send('render', old);
      const s = await state();
      assert.equal(s.options.layout.background.color, '#12151C');
      assert.equal(s.options.layout.textColor, '#9BA3B4');
      assert.equal(s.options.grid.vertLines.visible, true);
      assert.equal(s.body, 'rgb(18, 21, 28)');
      const candle = s.panes[0].find((x) => x.type === 'Candlestick').options;
      assert.deepEqual([candle.upColor, candle.downColor, candle.priceLineVisible], ['#22C55E', '#EF4444', true]);
      assert.equal(s.panes.length, 2);
      await shot('sem-tema');
      await send('render', { ...old, theme: 'light' });
      const l = await state();
      assert.equal(l.options.layout.background.color, '#FFFFFF');
      assert.equal(l.created, s.created + 1, 'sem seriesKey, cada desenho recria');
    });

    await check('com tema, nenhuma cor da página sobra', async () => {
      await send('render', { ...base, theme: dark, chartStyle: 'candlestick', indicators: { volume: true, ema9: true, ema21: true, sma50: true, sma200: true, bollinger: true, rsi: true, macd: true },
        drawings: [{ kind: 'horizontal', price: 30, label: 'S/R 30,00' }, { kind: 'trendline', p1: { time: bars[20].time, price: 31 }, p2: { time: bars[90].time, price: 34 } }] });
      const s = await state();
      const old = ['#12151C', '#9BA3B4', '#22C55E', '#EF4444', '#8B5CF6', '#38BDF8', '#F59E0B', '#A78BFA', '#EC4899', '99, 102, 241', '34, 197, 94', '239, 68, 68', '167, 139, 250'];
      const all = JSON.stringify([s.options, s.panes]);
      for (const color of old) assert(!all.includes(color), `sobrou ${color}`);
      assert.equal(s.body, 'rgba(0, 0, 0, 0)');
      assert.equal(s.options.grid.vertLines.visible, false);
      assert.equal(s.panes.length, 3);
      await shot('escuro-completo');
    });

    await check('applyTheme troca as cores sem recriar e mantém o trecho', async () => {
      const before = await zoom();
      await send('applyTheme', { ...light, fontSize: 16 });
      const after = await state();
      assert.equal(after.created, before.created);
      near(after.from, before.from, 'início');
      near(after.to, before.to, 'fim');
      assert.equal(after.options.layout.background.color, '#FFFFFF');
      assert.equal(after.options.layout.fontSize, 16);
      assert.equal(after.panes[0].find((x) => x.type === 'Candlestick').options.upColor, light.up);
      assert.deepEqual(after.panes.map((p) => p.length), before.panes.map((p) => p.length));
      await shot('claro-completo-zoom');
    });

    await check('setIndicators liga e desliga sem recriar e mantém o trecho', async () => {
      await send('render', { ...base, theme: dark, indicators: { volume: true } });
      const before = await zoom();
      for (const [flags, panes] of [
        [{ volume: true, sma50: true }, 1],
        [{ volume: true, sma50: true, macd: true }, 2],
        [{ volume: true, sma50: true, macd: true, rsi: true }, 3],
        [{ macd: true, rsi: true }, 3],
        [{ rsi: true }, 2],
        [{}, 1],
      ]) {
        await send('setIndicators', flags);
        const after = await state();
        const name = JSON.stringify(flags);
        assert.equal(after.created, before.created, name);
        near(after.from, before.from, `início ${name}`);
        near(after.to, before.to, `fim ${name}`);
        assert.equal(after.panes.length, panes, name);
        if (flags.sma50) assert(after.panes[0].some((x) => x.options.color === dark.indicators.sma50));
        if (flags.rsi) assert.equal(after.panes[1][0].options.color, dark.indicators.rsi, 'o RSI vem antes do MACD');
      }
    });

    await check('informa onde está cada painel de indicador', async () => {
      const last = () => run(`messages.filter((m) => m.type === 'panes').at(-1)?.data`);
      const real = () => run(`(() => { const box = win.document.getElementById('chart').getBoundingClientRect();
        return win.last.panes().map((p) => { const r = p.getHTMLElement().getBoundingClientRect(); return [r.top - box.top, r.height]; }); })()`);
      await send('render', { ...base, theme: dark, indicators: { macd: true, rsi: true } });
      const both = await last(), drawn = await real();
      assert.deepEqual(both.map((p) => p.name), ['rsi', 'macd']);
      both.forEach((p, i) => {
        assert(Math.abs(p.top - drawn[i + 1][0]) <= 1, `topo de ${p.name}: ${p.top} em vez de ${drawn[i + 1][0]}`);
        assert(Math.abs(p.height - drawn[i + 1][1]) <= 1, `altura de ${p.name}: ${p.height} em vez de ${drawn[i + 1][1]}`);
      });
      const count = await run('messages.length');
      await send('applyTheme', dark);
      assert.equal(await run('messages.length'), count, 'sem mudança, não repete a mensagem');

      // O separador entre o preço e o RSI, arrastado 60 px para cima.
      const at = both[0].top - 1;
      const mouse = (type, y, buttons) => call('Input.dispatchMouseEvent', { type, x: 300, y, button: buttons || type === 'mouseReleased' ? 'left' : 'none', buttons, clickCount: 1 });
      await mouse('mouseMoved', at, 0);
      await mouse('mousePressed', at, 1);
      await mouse('mouseMoved', at - 30, 1);
      await mouse('mouseMoved', at - 60, 1);
      await mouse('mouseReleased', at - 60, 0);
      await settle();
      const dragged = await last(), moved = await real();
      assert(dragged[0].top < both[0].top - 30, `o arraste não chegou: ${dragged[0].top}`);
      assert(Math.abs(dragged[0].top - moved[1][0]) <= 1);

      await send('setIndicators', { macd: true });
      assert.deepEqual((await last()).map((p) => p.name), ['macd']);
      await send('setIndicators', {});
      assert.deepEqual(await last(), []);
    });

    await check('a mesma série atualiza as velas sem recriar', async () => {
      const before = await zoom();
      const last = bars.at(-1);
      const next = [...bars.slice(0, -1), { ...last, close: last.close + 1, high: last.high + 1 }, { ...last, time: last.time + 86400 }];
      await send('render', { ...base, bars: next, theme: dark, indicators: {} });
      const after = await state();
      assert.equal(after.created, before.created);
      near(after.from, before.from, 'início');
      near(after.to, before.to, 'fim');
      assert.equal(after.panes[0][0].points, next.length);
    });

    await check('trocar o tipo mantém o gráfico, os desenhos e o trecho', async () => {
      const drawings = [{ kind: 'horizontal', price: 30, label: '' }];
      await send('render', { ...base, theme: dark, drawings });
      const before = await zoom();
      for (const [chartStyle, type] of [['line', 'Line'], ['area', 'Area'], ['candlestick', 'Candlestick']]) {
        await send('render', { ...base, theme: dark, drawings, chartStyle });
        const after = await state();
        assert.equal(after.created, before.created);
        near(after.from, before.from, 'início');
        assert.equal(after.panes.length, before.panes.length);
        assert.equal(after.panes[0].length, before.panes[0].length);
        assert.equal(after.panes[0][0].type, type, 'a série do preço fica no fundo');
        await send('resetScale');
        await shot(`escuro-${chartStyle}`);
        await zoom();
      }
    });

    await check('resetScale mostra o período inteiro', async () => {
      await zoom();
      await send('resetScale');
      const s = await state();
      assert(s.from <= 0.5 && s.to >= bars.length - 1.5, `${s.from} a ${s.to}`);
    });

    await check('outra série recria e mostra o período inteiro', async () => {
      const before = await zoom();
      await send('render', { ...base, seriesKey: 'PETR4|1y|1d', theme: light });
      const after = await state();
      assert.equal(after.created, before.created + 1);
      assert(after.from <= 0.5 && after.to >= bars.length - 1.5);
      await shot('claro-velas');
    });

    await check('alto contraste esvazia a vela de baixa e movimento reduzido para a rolagem', async () => {
      await send('applyTheme', { ...dark, background: '#000000', highContrast: true, reducedMotion: true });
      const s = await state();
      const candle = s.panes[0].find((x) => x.type === 'Candlestick').options;
      assert.deepEqual([candle.downColor, candle.borderVisible, candle.borderDownColor], ['#000000', true, dark.down]);
      assert.equal(s.options.kineticScroll.touch, false);
      await zoom();
      await shot('alto-contraste');
    });

    // Um pixel do gráfico, por cor. Junta os canvas que a biblioteca empilha.
    const inkAt = (x, y, color, reach = 6) => run(`(() => {
      const shot = win.last.takeScreenshot(true, false), k = shot.width / win.document.getElementById('chart').clientWidth;
      const size = ${reach} * 2 * k;
      const px = shot.getContext('2d').getImageData((${x} - ${reach}) * k, (${y} - ${reach}) * k, size, size).data;
      const want = ${JSON.stringify(color)}.match(/[0-9a-f]{2}/gi).map((v) => parseInt(v, 16));
      let n = 0;
      for (let i = 0; i < px.length; i += 4) if (want.every((v, j) => Math.abs(v - px[i + j]) < 12)) n++;
      return n;
    })()`);
    // Onde a vela está, em pixels do gráfico.
    const barAt = (i) => run(`(() => { const c = win.last, s = c.panes()[0].getSeries()[0], b = s.data()[${i}];
      return { x: c.timeScale().timeToCoordinate(b.time), high: s.priceToCoordinate(b.high), low: s.priceToCoordinate(b.low), floor: c.panes()[0].getHeight() }; })()`);
    const PINK = '#FF7686', INK = '#EDEDF2', GREEN = '#4BDBA0';
    const markers = [
      { id: '0', time: bars[30].time, kind: 'purchase', color: PINK },
      { id: '1', time: bars[60].time, kind: 'purchase', color: INK },
      { id: '2', time: bars[90].time, kind: 'sale', color: INK },
      { id: '3', time: bars[120].time, kind: 'income', color: GREEN },
    ];
    const average = [{ price: bars[60].close, title: 'PM', color: INK, labelColor: '#2A2A31', labelText: INK }];
    const lineTitles = () => run(`win.last.panes()[0].getSeries()[0].priceLines().map((l) => l.options().title)`);

    await check('sem os campos novos, nenhum marcador nem nível', async () => {
      await send('render', { ...base, theme: dark, indicators: {} });
      assert.deepEqual(await lineTitles(), ['']);
      const sale = await barAt(90);
      assert.equal(await inkAt(sale.x, sale.high - 12, INK), 0);
    });

    await check('setMarkers desenha compras, vendas e proventos sem recriar', async () => {
      const before = await zoom();
      await send('resetScale');
      await send('setMarkers', markers);
      const after = await state();
      assert.equal(after.created, before.created);
      const [near, plain, sale, income] = await Promise.all([30, 60, 90, 120].map(barAt));
      assert(await inkAt(near.x, near.low + 12, PINK, 10) > 10, 'compra perto da máxima');
      assert(await inkAt(plain.x, plain.low + 12, INK, 10) > 10, 'compra comum');
      const ring = await inkAt(sale.x, sale.high - 12, INK), hole = await inkAt(sale.x, sale.high - 12, INK, 2);
      assert(ring > 8 && hole === 0, `venda vazada: ${ring} no anel, ${hole} no centro`);
      assert(await inkAt(income.x, income.floor - 6, GREEN, 4) > 4, 'provento na base');
      await shot('marcadores');
    });

    await check('setPriceLines desenha o preço médio e o retira', async () => {
      await send('setPriceLines', average);
      assert.deepEqual((await lineTitles()).sort(), ['', 'PM']);
      await shot('preco-medio');
      await send('setPriceLines', []);
      assert.deepEqual(await lineTitles(), ['']);
      await send('setPriceLines', average);
    });

    await check('marcadores e nível atravessam a troca de tipo e de tema', async () => {
      const full = { ...base, theme: dark, indicators: {}, markers, priceLines: average };
      for (const chartStyle of ['line', 'candlestick']) {
        await send('render', { ...full, chartStyle });
        assert.deepEqual((await lineTitles()).sort(), ['', 'PM'], chartStyle);
        const sale = await barAt(90);
        const top = chartStyle === 'line' ? await run(`win.last.panes()[0].getSeries()[0].priceToCoordinate(${bars[90].close})`) : sale.high;
        assert(await inkAt(sale.x, top - 12, INK) > 8, chartStyle);
      }
      await send('applyTheme', dark);
      assert.deepEqual((await lineTitles()).sort(), ['', 'PM']);
    });

    await check('o ponteiro sobre um marcador avisa o Flutter uma vez, com o lugar', async () => {
      const sent = () => run(`messages.filter((m) => m.type === 'marker').map((m) => m.data)`);
      const move = (x, y) => call('Input.dispatchMouseEvent', { type: 'mouseMoved', x, y, button: 'none' });
      const [near, sale, income] = await Promise.all([30, 90, 120].map(barAt));
      for (const [id, x, y] of [['0', near.x, near.low + 12], ['2', sale.x, sale.high - 12], ['3', income.x, income.floor - 6]]) {
        const count = (await sent()).length;
        await move(x, y);
        await settle();
        await move(x + 1, y);
        await settle();
        const now = await sent();
        assert.equal(now.length, count + 1, `marcador ${id}: ${now.length - count} avisos`);
        assert.equal(now.at(-1).id, id);
        assert(Math.abs(now.at(-1).x - x) < 1 && Math.abs(now.at(-1).y - y) < 2, JSON.stringify(now.at(-1)));
        await move(x, 4);
        await settle();
        assert.equal((await sent()).at(-1), null, 'sair do marcador também avisa');
      }
    });

    await check('sem marcadores de novo, nada sobra', async () => {
      await send('render', { ...base, theme: dark, indicators: {} });
      assert.deepEqual(await lineTitles(), ['']);
      const near = await barAt(30);
      assert.equal(await inkAt(near.x, near.low + 12, PINK, 4), 0);
    });

    await check('o eixo só usa seis casas em número pequeno', async () => {
      const axis = (value) => run(`win.last.options().localization.priceFormatter(${value})`);
      assert.equal(await axis(82.780502), '82,78');
      assert.equal(await axis(5.4231), '5,4231');
      assert.equal(await axis(2116456), '2.116.456');
    });

    await check('série sem velas limpa o gráfico e volta', async () => {
      await send('render', { ...base, bars: [], theme: dark });
      assert.equal(await run(`win.document.getElementById('chart').childElementCount`), 0);
      await send('render', { ...base, theme: dark });
      assert.equal((await state()).panes.length, 2);
    });
  } finally {
    if (socket) socket.close();
    const closed = new Promise((r) => child.once('exit', r));
    child.kill();
    await closed;
    // Os processos filhos do Chrome ainda podem estar gravando o perfil. A
    // pasta é temporária: não conseguir apagá-la não reprova a conferência.
    try {
      fs.rmSync(work, { recursive: true, force: true, maxRetries: 10, retryDelay: 200 });
    } catch (error) {
      console.warn(`Pasta temporária não removida: ${error.code || error.message}`);
    }
  }
  if (failures) process.exitCode = 1;
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
