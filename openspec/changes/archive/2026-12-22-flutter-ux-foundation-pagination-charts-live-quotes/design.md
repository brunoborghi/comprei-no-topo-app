# Design: Fundação Flutter de Paginação, Gráficos e Cotações ao Vivo

## Context

See `proposal.md` for motivation. Today the Flutter app has no pager widget. Lists either dump the full collection or apply a silent `take`. Analytical charts live in `cnt_analytical_charts.dart` over `fl_chart`: wealth already fills an area, while return, Focus and sparklines stay stroke-only. Portfolio quotes load on login, on ticker-set change, on pull-to-refresh and on the header button. There is no interval on `PortfolioBloc`. Live Market already isolates a 15s/30s countdown.

## Goals / Non-Goals

**Goals:**
- One pagination API consumed later by Ativos, Raio-X, Extrato, Notícias, Calendário, Screener, FIIs and IR.
- One chart language for continuous series and bar tooltips.
- A quote pulse owned by the portfolio layer, reusable by Overview now and by Mercado chips later.

**Non-Goals:**
- Changing Meus Ativos layout, movers count, news page size, or IR screens in this change.
- Choosing a new market-data origin. The pulse keeps `GET /api/market/quotes`.
- Replacing TradingView Lightweight Charts.

## Decisions

### 1. Client-side windowing first, server page when the API already pages
- **Decision:** `CntPagedCollection` holds the filtered list. Desktop slices by page; mobile appends lots of 20. Server `page`/`limit` is used only when the source is already paged (catalog). News paging is deferred to the market change, which will extend the API.
- **Rationale:** Most giant lists today are already in memory (ledger, DARF, movements). Windowing them does not wait for API work.
- **Alternative considered:** Force every list through a new backend page contract. Rejected because IR, ledger and Raio-X do not have those endpoints.

### 2. Breakpoint 768px selects pager vs lazy load
- **Decision:** `>= 768px` shows `CntPager`. `< 768px` uses a sentinel at the list end. Tablet uses the pager, matching the user's "Web = pages, App = lazy" split by viewport rather than by OS.
- **Rationale:** Flutter Web on a phone should lazy-load; a tablet in landscape can page.
- **Alternative considered:** Detect `kIsWeb` vs mobile OS. Rejected because Flutter Web is also used on phones.

### 3. Chart fill belongs to the shared chart widgets
- **Decision:** Add `belowBarData` gradient to `CntBenchmarkReturnChart` and `CntFocusHistoryChart`. Keep bar charts as bars, but replace default tooltips with the same left-aligned editorial body. Sparklines get a faint fill.
- **Rationale:** The screenshot complaint is the Retorno % mode and Focus, which are stroke-only today.
- **Alternative considered:** Switch analytical charts to Syncfusion now. Rejected: the app already standardized on `fl_chart` for these series.

### 4. Quote pulse lives next to PortfolioBloc, isolated from chart rebuilds
- **Decision:** A lifecycle-aware ticker requests `PortfolioLiveQuotesRequested` every 15s while Overview is visible. Use the existing droppable transformer. Pause on `AppLifecycleState.paused/hidden` and on web `visibilitychange`. Do not rebuild TradingView from this pulse.
- **Rationale:** Overview already applies quotes through `_applyQuotesToSnapshot`. The missing piece is cadence.
- **Alternative considered:** Reuse Live Market's countdown widget as the only timer. Rejected because Overview must keep pulsing when the user is not on Mercado.

## Risks / Trade-offs

- **[Quote rate limits]** → Keep chunk size 25 and 15s cadence; pause in background. If the API returns 429, skip the tick and keep the last quotes.
- **[Pager inside nested scroll]** → Lists inside `SingleChildScrollView` stay shrink-wrapped; the pager sits under the current page slice, it does not introduce a second unbounded viewport.
- **[Later screens forget the primitive]** → Follow-up changes list `list-pagination` as a dependency in their tasks.
- **[Data origin still moving]** → Pulse and charts bind to current quote/history contracts. Empty or stale series keep the last good frame and an honest timestamp.

## Migration Plan

1. Land pager, lazy list, chart fills and quote pulse behind the current screens.
2. Apply the pulse on Overview first.
3. Follow-up changes swap each giant list onto the primitive.
4. Rollback is the previous Flutter revision; no Firestore schema change.

## Open Questions

None that block this foundation. Page size 20 and 15s cadence are the defaults agreed for capture.
