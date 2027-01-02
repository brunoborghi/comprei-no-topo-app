---
name: charts-and-screen-parity
description: Regras obrigatórias para o gráfico de mercado (TradingView Lightweight Charts v5 local em Android/iOS/Web), os gráficos analíticos em fl_chart e a conferência de cada tela no Flutter.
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
  - **Android / iOS:** `webview_flutter` carregando `assets/charts/tv_chart.html` + `JavaScriptChannel('CntChartBridge')` + `runJavaScript('window.cntChartCommand("render", $json)')`.
  - **Flutter Web:** `HtmlElementView` (`HTMLIFrameElement` via `package:web` + `dart:ui_web`) com **`iframe.srcdoc`** contendo `tv_chart.html` com `lightweight-charts.standalone.production.js` injetado inline via `rootBundle.loadString` (elimina 100% bugs de `base-href` e caminhos `assets/assets/`) + comunicação `postMessage`.
- Isso entrega **100% de fidelidade** ao `LiveMarketView.tsx`: Candlestick/Line/Area, Volume overlay, EMA 9/21, SMA 50/200, Bollinger (20,2), sub-painéis RSI (14) e MACD (12,26,9), crosshair OHLCV e desenhos interativos.

---

## 2. Gráficos analíticos: `fl_chart`

Os gráficos analíticos vivem em `lib/core/widgets/`, sobre `CntChartFrame`, `CntPlotLayout`, o `fl_chart` e pintores próprios. Telas usam os componentes, não o pacote. Não acrescentar outra biblioteca de gráficos.

| Tela / Gráfico | Componente |
| :--- | :--- |
| Visão Geral e Raio-X, evolução do valor e topo | `CntSummitChart` |
| Visão Geral, rentabilidade e índices | `CntBenchmarkReturnChart` |
| Visão Geral, alocação | `CntAllocationDonutChart` |
| Proventos, mensal e anual | `CntStackedDividendsChart`, `CntAnnualDividendsChart` |
| Meus Ativos, comparativo mensal e fundamentos | `CntMonthlyComparisonBarChart`, `CntFundamentalsBarChart` |
| Visão Técnica: rentabilidade mensal, por período, risco × retorno, atribuição de resultado, distribuição de retornos | `CntReturnsTable`, `CntPeriodReturns`, `CntRiskReturnScatter`, `CntContribution`, `CntDistribution` |
| Visão Fundamentos: proventos por ação, resultados em 10 anos, Magic Number | `CntDividendLadder`, `CntSmallMultiples`, `CntMagicNumber` |
| Notícias e Focus, histórico e curva | `CntFocusHistoryChart`, `CntYieldCurveChart` |
| Simulador FIRE, projeção | `CntFireProjectionChart` |
| Entrada e boas-vindas, ilustração da marca | `CntPinChart`, que não recebe dado do usuário e não muda de desenho |

**Estilo comum:**
- Sem moldura em volta do desenho. Grade só horizontal, eixos sem linha nem marcas, texto em `axis`.
- Cores de `context.cnt` e `context.cntChart`. Classe e índice têm cor fixa. No máximo quatro séries coloridas; as demais usam `textSecondary` com traço próprio.
- O traço distingue a série quando a cor não basta. Texto sobre cor cheia usa `CntChartTheme.inkOn`.
- Sem animação a cada mudança de filtro ou de controle (`Duration.zero`), com `RepaintBoundary` em volta.
- Leitura por mouse, toque e teclado, com resumo para o leitor de tela. Com valores ocultos, dinheiro e quantidade somem também do tooltip e da semântica; percentuais ficam.

Cada gráfico tem uma página em [docs/design-system/](../../docs/design-system/index.md). O que ainda não tem página está no [texto anterior](../../docs/historico/design-system/graficos.md): confira no código antes de usar.

---

## 3. Conferir a tela antes de mudar

O protótipo React foi retirado do escopo e não é fonte. Antes de editar uma tela em `lib/features/<feature>/presentation/`:

1. Leia a página atual e seus testes, a `openspec/specs/<capability>/spec.md` e `openspec/flutter-overrides.md`.
2. Abra o estado no catálogo Widgetbook.
3. Liste seções, KPIs, filtros, gráficos e ações que já existem. Ao terminar, confira que nada foi omitido sem decisão registrada.
