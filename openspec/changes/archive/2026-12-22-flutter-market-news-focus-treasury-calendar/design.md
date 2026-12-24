# Design: Mercado ao Vivo, Notícias, Focus, Tesouro, Fluxo B3 e Calendário

## Context

See `proposal.md`. Live Market already lists up to 10 portfolio tickers as name-only chips and a fixed 5-index strip. News stops at `Take(28)`, searches only 3 portfolio tickers and caches the truncated list. Focus and calendar are constants in `LiveMarketRepositoryImpl`. Tesouro and Fluxo B3 share one tab. This change consumes the pagination primitive and quote pulse from `flutter-ux-foundation-pagination-charts-live-quotes`.

The parallel data-origin track may change Yahoo/B3/BCB sources. This change binds to the current authenticated `/api/market/*` contracts and only extends news paging plus a calendar endpoint.

## Goals / Non-Goals

**Goals:**
- Portfolio chips that show class, price and daily change, filterable by class.
- A persisted, animated macro strip.
- Paged news beyond 28 items, live Focus, split Tesouro/Fluxo, real calendar with portfolio filter.

**Non-Goals:**
- Choosing a new market-data origin.
- Replacing TradingView Lightweight Charts.
- Rebuilding dumps ingest or financials Raio-X.

## Decisions

### 1. Portfolio chips reuse live quotes, not a second market stack
- **Decision:** Class filter and quote/change on each chip read `PortfolioBloc.liveQuotes` (or the same `GET /api/market/quotes` batch). Selecting a chip opens that symbol on the existing chart. Show every listed ticker of the selected class; paginate the chip row if it exceeds the lot.
- **Rationale:** The pulse already exists after wave 1. Duplicating a Live Market quote loop would fight rate limits.
- **Alternative considered:** Fetch quotes only inside `LiveMarketBloc`. Rejected because Overview and Mercado would diverge.

### 2. Macro strip is a local preference over a known reference catalog
- **Decision:** Persist selected symbols in `shared_preferences`. Default remains IBOV, S&P 500, Dólar, IFIX, BTC. The picker offers indices, FX, commodities and other reference symbols already supported by quotes. A direction flash runs only on the strip widget (`ValueNotifier` / isolated rebuild), never on the TradingView iframe.
- **Rationale:** Customization is a UI preference. Animation must respect the 60 FPS isolation already used by the candle countdown.
- **Alternative considered:** Store the strip on Firestore. Rejected for the first cut: it is device UI chrome.

### 3. News paging happens after server-side merge, with backward-compatible JSON
- **Decision:** Keep fetching/merging/caching the full deduplicated feed server-side, raise the ticker query budget to the quote-safe cap, remove `Take(28)`, then slice `page`/`limit` in the response. Keep `items`, `cached`, `fetchedAt` and add `page`, `limit`, `total`. Flutter uses the pagination primitive; `Somente minha carteira` filters before paging.
- **Rationale:** Current clients that only read `items` keep working. The 28 cap was a presentation limit, not a source limit.
- **Alternative considered:** Page at the RSS fetch layer. Rejected: dedup and recency sort need the merged set.

### 4. Focus and Fluxo read the live snapshot; Tesouro stays its own tab
- **Decision:** `NewsFocusBloc` loads Focus from `GET /api/market/macro` (`focus`, `updatedAt`, `source`). Hardcoded `getFocusIndicators()` is removed from the happy path. Tabs become `Notícias`, `Focus`, `Tesouro`, `Fluxo B3`, `Calendário`. Each of Focus, Tesouro and Fluxo shows cache age and an Atualizar action that revalidates within the existing server TTL.
- **Rationale:** The macro payload already parses Focus. The UI was the leftover constant.
- **Alternative considered:** Keep one combined Tesouro & Fluxo tab. Rejected: the user asked to split them.

### 5. Calendar is an authenticated aggregation, not four local constants
- **Decision:** Add `GET /api/market/calendar` that merges corporate events (`GET /api/market/events` sources) for the requested tickers with macro events (Copom, FOMC, known Datas-Com/Balanços available to the server). Flutter drops `getMarketCalendar()` constants. Portfolio filter keeps tickers in the wallet plus macro events with no ticker. Empty source yields an honest empty state.
- **Rationale:** There is no calendar endpoint today. Events already exist for listed tickers.
- **Alternative considered:** Keep composing the calendar only on the client. Rejected: pagination and auth belong on the API, and the four constants were the original bug.

## Risks / Trade-offs

- **[News origin still moving]** → Page whatever the current merge returns. Do not invent headlines. If the feed is short, `total` reflects the real count.
- **[Calendar sources incomplete]** → Show only events the API can prove. Never fall back to the four demo rows.
- **[Chip row with a large wallet]** → Class filter first, then pagination primitive.
- **[Focus payload sparse]** → Render the horizons present. Do not refill 12,25 / 4,55 / 2,10 / 5,70.
- **[Quote flash rebuilds the chart]** → Isolate the strip; TradingView stays behind the existing Overlay Guard.

## Migration Plan

1. Land foundation pagination and quote pulse.
2. Ship API news paging + calendar endpoint and OpenAPI aliases.
3. Ship Flutter Live Market chips/strip, then Notícias/Focus/Tesouro/Fluxo/Calendário.
4. Rollback is the previous API + Flutter revision. News clients that ignore new fields keep working during rollout.

## Open Questions

None. Defaults confirmed at capture: tab label `Notícias`, server paging, live `macro.focus`, Tesouro/Fluxo split, real calendar with portfolio filter.
