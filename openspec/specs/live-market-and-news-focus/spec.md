# Capability: Mercado ao Vivo, Notícias Reais e Boletim Focus BCB

## Purpose
Fornece acompanhamento em tempo real de índices globais e gráficos Candlestick interativos (`mercado`) e uma central dedicada de notícias reais do mercado/carteira, Boletim Focus BCB com gráficos de tendência, calendário de eventos e Resumo Diário Inteligente com IA (`noticias`).

## Requirements

### Requirement: Mercado ao Vivo e Gráficos Candlestick
The `Mercado ao Vivo` workspace MUST fetch live OHLCV candles from `GET /api/market/candles`, symbol suggestions from `GET /api/market/search`, and index quotes from `GET /api/market/quotes`.

#### Scenario: Ergonomia mobile com gráfico acima da dobra
- GIVEN the user opens `Mercado ao Vivo` on a mobile viewport (`< 768px`)
- WHEN the quote header and chart controls render
- THEN controls above the chart MUST be consolidated into a compact layout (primary actions + scrollable timeframe bar, with secondary controls such as auto-refresh interval and drawing tools accessible via an overflow menu) so the interactive candlestick chart is visible without excessive vertical scrolling
- AND the candle countdown label MUST use proper Portuguese (`Vela diária`).

#### Scenario: Integridade dos índices e transição limpa ao trocar de símbolo
- GIVEN the user views the index ticker strip and switches the active chart symbol (e.g., from `PETR4` to `ITUB4`)
- WHEN `IFIX` is rendered in the ticker strip
- THEN it MUST display the real formatted index value (e.g., `3.318 pts`, never an erroneous value like `12`)
- AND while the new symbol's quote and candles are loading, the header MUST display a loading/skeleton state instead of showing the previous symbol's price under the new ticker name.

#### Scenario: Troca de símbolo, período e indicadores técnicos
- GIVEN the user searches and selects a symbol (e.g., `PETR4`, `NVDA`, `^BVSP`) and toggles timeframe (`1d`, `5d`, `1mo`, `6mo`, `1y`) or indicators (`SMA 20`, `EMA 9`, `RSI`, `Volume`)
- WHEN the chart loads the bars
- THEN the chart MUST render cleanly across Android, iOS, and Web without blocking vertical page scroll gestures on mobile.

### Requirement: Feed Real de Notícias, Boletim Focus e Calendário
The `Notícias e Focus` workspace MUST fetch real headlines via `GET /api/market/news?tickers=<portfolioTickers>` with deduplicated IDs and related tickers, display complete BCB Focus expectations (Selic, IPCA, PIB, Câmbio for 2026/2027 with 4-week trend charts), and filter the market calendar (Balanços, Copom, Fed, Datas-Com).

#### Scenario: Formatação limpa no Focus, Calendário e estado de carregamento de notícias
- GIVEN the user opens `Notícias e Focus`
- WHEN headlines are still loading
- THEN the tab badge MUST NOT display a misleading `0` count prior to the first response completion
- AND raw market index symbols in news chips (`^GSPC`, `^IXIC`, `^BVSP`, `NG=F`) MUST be mapped to human-readable labels (`S&P 500`, `Nasdaq`, `Ibovespa`, `Gás Natural`)
- AND BCB Focus currency values MUST format in `pt_BR` (`R$ 5,70`, never `5.70R$`) and calendar dates MUST format as `dd/MM/yyyy`.

#### Scenario: Filtragem de notícias somente da carteira
- GIVEN real news items are loaded
- WHEN the user toggles `Somente minha carteira`
- THEN only news whose `relatedTickers` intersect the user's owned tickers MUST remain visible.

### Requirement: Resumo Diário Inteligente com IA
The user MUST be able to trigger `POST /api/ai/market-briefing` passing portfolio tickers, allocation summary, top headlines, and Focus expectations, displaying sentiment, macro highlights, portfolio impact, watch items, and the exact model metadata (`model`, `usedFallback`, `cached`).

#### Scenario: Resposta rápida e tolerante a falhas
- GIVEN the user requests the daily market briefing
- WHEN the Cloud Run Express backend responds (primary model with 7s circuit breaker or fast fallback `gemini-3.5-flash-lite`)
- THEN the UI MUST render the structured briefing within a 25s client abort guard, or show a clear error message with a `Tentar novamente` action without hanging.
