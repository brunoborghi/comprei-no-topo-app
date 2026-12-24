# Design: Explorar, FIRE e Imposto de Renda como produto

## Context

See `proposal.md`. `ExploreCubit` already calls `GET /api/market/catalog` with page/limit, but the FIIs tab and the comparator pool still read `ExploreCatalogService.catalog`, a synthetic constant list. `compareTickers` defaults to `ITUB4` and `BBAS3`. FIRE magic number keeps only `dy12m > 2`. `TaxReportPage` stores `_selectedYear` locally and never passes it to `TaxReportCubit`, which computes the whole history.

This change consumes pagination from `flutter-ux-foundation-pagination-charts-live-quotes`. New-asset hydration from the portfolio change improves DY and dividend history used by FIRE.

## Goals / Non-Goals

**Goals:**
- One catalog source for Screener, FIIs and Comparator.
- Honest magic number from real income history.
- IR as a year-scoped simulation with visible premises and pagination.

**Non-Goals:**
- New tax engine rules beyond year filtering and presentation.
- New catalog origin. Catalog paging already exists (`page`/`limit`, max 60).
- Tax filing, DARF payment, or legal advice.

## Decisions

### 1. Drop the synthetic catalog from product surfaces
- **Decision:** Screener, FIIs and Comparator resolve securities through `ExploreCubit` + catalog/profile. `ExploreCatalogService.catalog` may remain as a test fixture, never as the production list. FIIs request catalog `market=fiis`. Screener maps catalog page to the pagination primitive; lot 20, even if the API default is 40.
- **Rationale:** The API already pages. The hardcoded 30 names were the product bug.
- **Alternative considered:** Keep the synthetic list as offline fallback. Rejected: it silently disagrees with live prices.

### 2. Comparator starts empty
- **Decision:** Default `compareTickers` to `[]`. Persist the user's selection as today. Empty state invites adding 1 to 4 tickers from search/screener.
- **Rationale:** Preselecting banks made the comparator look like a demo.
- **Alternative considered:** Preselect portfolio top holdings. Rejected: the user asked for an empty start.

### 3. Magic number uses history, then DY
- **Decision:** Eligible listed assets are those with received dividend history or a positive DY. Monthly income per unit prefers trailing received amount / 12 when history exists, else `price * dy / 12`. Remove the `dy12m > 2` gate. Missing both history and DY excludes the asset.
- **Rationale:** Hydration can lag; received history is already in the dividends snapshot.
- **Alternative considered:** Keep DY>2 and only hydrate faster. Rejected: FIIs and recent buys were disappearing.

### 4. Tax year is an input to the use case
- **Decision:** `ComputeTaxReportUseCase` receives the selected year. Year chips come from years present in transactions, plus the current year. Premises card lists R$ 20k exemption, rates and loss compensation. DARF rows and Bens e Direitos paginate. Copy states this is a simulation.
- **Rationale:** The cubit currently ignores the year UI.
- **Alternative considered:** Filter only in the widget. Rejected: totals and exemption meter would stay wrong.

## Risks / Trade-offs

- **[Catalog missing FII fields]** → Show the fields present; vacancy/cap rate stay empty rather than synthetic.
- **[Dividend history incomplete]** → Magic number uses what exists and labels the source (histórico vs DY).
- **[Year chips vs incomplete imports]** → Offer only years with transactions; do not invent 2025 rows.
- **[IR misread as advice]** → Persistent premise banner on the IR workspace.

## Migration Plan

1. Land pagination foundation.
2. Switch Explore to catalog + empty comparator.
3. Fix magic number eligibility.
4. Filter IR by year, add premises, paginate, widen layout.
5. Rollback is the previous Flutter revision.

## Open Questions

None. Defaults confirmed: catalog-backed screener/FIIs, empty comparator, magic number without rigid DY>2 when history exists, IR as simulation with visible premises.
