---
name: charts-and-screen-parity
description: Regras obrigatórias para gráficos TradingView Lightweight Charts v5 (local offline em Android/iOS/Web), fl_chart para gráficos analíticos (paridade Recharts) e paridade tela-a-tela consultando openspec/_web_ref/src/.
---

# Regra 06 — Gráficos Institucionais & Paridade Tela-a-Tela

## 1. Gráfico de Mercado ao Vivo: TradingView Lightweight Charts v5 REAL

**PROIBIDO:**
- Desenhar candlestick manual com `CustomPainter` ou `fl_chart` na tela `Mercado ao Vivo`.
- Carregar TradingView de CDN externo (`unpkg.com`, `s3.tradingview.com`) ou iframe remoto que quebra por CORS/CSP/offline.

**OBRIGATÓRIO:**
- Declare no `pubspec.yaml`:
  ```yaml
  flutter:
    assets:
      - assets/charts/tv_chart.html
      - assets/charts/lightweight-charts.standalone.production.js
  ```
- Use o bundle local sincronizado automaticamente em `assets/charts/` (TradingView Lightweight Charts v5.4.0, Apache-2.0) seguindo `openspec/antigravity/reference/cnt_tradingview_chart.dart`:
  - **Android / iOS:** `webview_flutter` carregando `assets/charts/tv_chart.html` + `JavaScriptChannel('CntChartBridge')` + `runJavaScript('window.renderCntChart($json)')`.
  - **Flutter Web:** `HtmlElementView` (`HTMLIFrameElement` via `package:web` + `dart:ui_web`) com **`iframe.srcdoc`** contendo `tv_chart.html` com `lightweight-charts.standalone.production.js` injetado inline via `rootBundle.loadString` (elimina 100% bugs de `base-href` e caminhos `assets/assets/`) + comunicação `postMessage`.
- Isso entrega **100% de fidelidade** ao `LiveMarketView.tsx`: Candlestick/Line/Area, Volume overlay, EMA 9/21, SMA 50/200, Bollinger (20,2), sub-painéis RSI (14) e MACD (12,26,9), crosshair OHLCV e desenhos interativos.

---

## 2. Gráficos Analíticos: `fl_chart` (Paridade com Recharts)

Use **`fl_chart`** encapsulado em `lib/core/widgets/cnt_analytical_charts.dart` para todos os gráficos analíticos (com `duration: Duration.zero` em gráficos reativos e sempre envolvido em `RepaintBoundary`):

| Tela / Gráfico | Web (Recharts) | Flutter (`fl_chart`) |
| :--- | :--- | :--- |
| Visão Geral — Evolução Patrimonial | `AreaChart` roxo `#A78BFA` + gradiente `#8B5CF6` + linha tracejada aplicada | `LineChart` com `LineChartBarData` + `BarAreaData` gradiente + linha tracejada `dashArray: [5, 5]` + `LineTouchData` |
| Visão Geral — Comparativo Benchmarks | `LineChart` multi-série (`CDI`, `IPCA`, `IBOV`, `IFIX`, `S&P 500`) | `LineChart` multi-série usando `CntColors.benchmark*` |
| Visão Geral — Alocação Donut | SVG donut fino `16px` + hover `20px` + texto central | `PieChart` com `centerSpaceRadius` + `PieTouchData` + `Stack` central |
| Proventos — Mensal Empilhado & Anual | `BarChart` empilhado clicável por classe/ano | `BarChart` com `BarChartGroupData` / `BarChartRodStackItem` + `BarTouchData` |
| Meus Ativos — Receita/Lucro & Proventos | `BarChart` no Raio-X do ativo | `BarChart` com barras arredondadas no topo (`BorderRadius.vertical(top: Radius.circular(6))`) |
| Notícias & Focus BCB — Histórico Selic/IPCA | `LineChart` multi-indicador | `LineChart` multi-série + `LineTouchData` |
| Simulador FIRE — Projeção Patrimonial | `AreaChart` composto cenários | `LineChart` com `BarAreaData` + `LineTouchData` e `duration: Duration.zero` |

**Estilização obrigatória em TODOS os gráficos `fl_chart`:**
- `FlBorderData(show: false)` (nunca moldura fechada)
- Eixo X sem linha de eixo, sem ticks, sem grade vertical
- Eixo Y sem linha de eixo, sem ticks, grade horizontal tracejada `[3, 4]` com `cnt.borderSubtle`
- Tooltip via `LineTouchTooltipData` / `BarTouchTooltipData` com fundo `cnt.elevated`, borda `1px cnt.borderStrong`, texto `12px IBM Plex Sans` com `FontFeature.tabularFigures()`

---

## 3. Regra Anti-Cegueira: Ler `openspec/_web_ref/src/` Antes de Codar Qualquer Tela

**NUNCA** implemente ou refatore uma tela adivinhando o layout apenas a partir do texto da spec.
Antes de editar qualquer tela em `lib/features/<feature>/presentation/`, **LEIA o componente React correspondente em `openspec/_web_ref/src/`** e garanta paridade estrutural de todas as seções, KPIs, filtros, gráficos e modais:

| Rota Flutter | Arquivo React de Referência (`openspec/_web_ref/src/`) |
| :--- | :--- |
| Shell, Sidebar, Header, BottomBar | `components/Shell.tsx` + `components/DesignSystem.tsx` + `components/FluidOverlays.tsx` |
| `visao-geral` (Visão Geral) | `views/PulsoView.tsx` + `components/OverviewWidgets.tsx` |
| `ativos` (Meus Ativos) | `views/AtivosView.tsx` + `components/CustomProductsModal.tsx` |
| `proventos` (Proventos e Extrato) | `views/FluxoRendaView.tsx` |
| `risco` (Risco e Metas / Cerrado) | `views/RiskCerradoView.tsx` |
| `mercado` (Mercado ao Vivo) | `views/LiveMarketView.tsx` + `utils/technicalIndicators.ts` |
| `noticias` (Notícias e Focus BCB) | `views/NoticiasFocusView.tsx` |
| `explorar` (Explorar Ativos) | `views/ExplorarView.tsx` + `views/ScreenerView.tsx` + `views/FiiRadarView.tsx` + `views/ComparatorView.tsx` + `views/AlertsView.tsx` |
| `fire` (Simulador FIRE) | `views/FireSimulatorView.tsx` |
| `ir` (Imposto de Renda) | `views/TaxIrView.tsx` |
| Importação / Exportação IA | `components/ImportExportModal.tsx` + `utils/portfolioImportExport.ts` |

Ao finalizar cada tela, faça um checklist mental/explícito conferindo que **nenhuma seção principal do arquivo React de referência foi omitida ou simplificada**.
