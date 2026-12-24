# Design: Profundidade de Carteira, Ativos e Proventos no Flutter

## Context

See `proposal.md`. Overview movers are capped at 3 in `PortfolioValuationService` and again in the card. `AssetsPage` uses a 370px master column beside `SecurityRaioXPane` from 980px. Dividends year state is an enum of 2026/2025. The class card projects `balanceBrl * dy12m` and ignores `distributionByClass`. Top payers are a `take(8)` list with no filters. Recording a listed buy updates the snapshot and may refresh quotes when the ticker set changes, but it does not orchestrate profile + events + reconcile as one hydration.

This change depends on the pagination primitive and quote pulse from `flutter-ux-foundation-pagination-charts-live-quotes`.

## Goals / Non-Goals

**Goals:**
- Full-width portfolio list and on-demand Raio-X.
- Honest dividend analysis over the consolidated series already in the snapshot.
- A single "new listed asset" hydration path after buy or import.

**Non-Goals:**
- Changing dividend identity, TWR, or market-data origin.
- Rebuilding Raio-X fundamentals.
- Tax or FIRE screens.

## Decisions

### 1. Movers read daily change, cap at 5, follow the pulse
- **Decision:** Rank by `dailyChangePct` with fallback to the live `priceChangePct` only when it is the quote delta. Raise both domain and UI caps to 5. The overview pulse already recomputes summary.
- **Rationale:** The card subtitle promises daily oscillation. Lifetime return produced the frozen, oversized percentages.
- **Alternative considered:** Keep 3 and only add live refresh. Rejected: the user asked for at least 5.

### 2. Full-width list, Raio-X in the existing right drawer
- **Decision:** From 768px, `AssetsPage` is a single column: filters, then list. Row tap calls `showCntRightDrawer` with `SecurityRaioXPane`. Below 768px keep the current drill-in page. Movements inside Raio-X use the pagination primitive.
- **Rationale:** The 460px drawer already exists and matches the ControlSheet pattern. The list gets the width the user asked for.
- **Alternative considered:** Navigate to `/ativos/:ticker` on desktop. Rejected for the first cut because the user asked for drawer or another page, and the drawer keeps list context.

### 3. Dividend year is data-driven
- **Decision:** Build the year list from consolidated monthly series / ledger dates. Default to the current year. Comparison mode takes year A and year B independently. Drop the 0.84 demo factor.
- **Rationale:** The BFF series already starts before 2025; the UI enum is the bottleneck.
- **Alternative considered:** Keep chips for 4 fixed years. Rejected because the user cannot compare arbitrary years.

### 4. Class card and top payers read received income
- **Decision:** Class breakdown uses `distributionByClass` for the selected year. Top payers read the same year's received ledger, then apply class/status filters and sort. Pagination applies after filter.
- **Rationale:** The empty "Nenhum provento projetado" happens when `dy12m` is null even though payments exist.
- **Alternative considered:** Hydrate DY and keep the projection card. Rejected: the rest of the workspace is a received-income product; projection can live on FIRE/overview.

### 5. New asset hydration is a portfolio-side pipeline
- **Decision:** After a successful listed buy/import of a new ticker: request quotes for that ticker, warm logo on first paint, fetch profile if DY/class/sector are missing, fetch events, then `PortfolioReconcileRequested`. Show a sync label until quotes or profile land.
- **Rationale:** FIRE magic number, calendar and dividends all fail closed when DY/events never arrive.
- **Alternative considered:** Wait for the next app launch refresh. Rejected: the user asked what happens when a new asset is added.

## Risks / Trade-offs

- **[DY still missing after profile]** → Magic number and projected KPIs show empty/partial, never a fake DY. Received class totals still work.
- **[Reconcile cost after every buy]** → Reconcile the affected ticker path if the API allows; otherwise full reconcile with the existing refreshing status.
- **[Drawer too narrow for Raio-X]** → Keep 460px for the first cut; "Raio-X completo" can expand later. Charts inside the drawer stay readable with stacked sections.
- **[Year series incomplete while data origin is undecided]** → Show only years present in the consolidated series. Do not invent 2022 bars.

## Migration Plan

1. Land foundation pagination and quote pulse.
2. Ship movers, assets layout, dividend analysis, hydration.
3. Validate on the real wallet: 5+5 movers, full-width list, class card with received income, year 2023 if present.
4. Rollback is the previous Flutter revision. Spec `Mestre-Detalhe` reverts with the change.

## Open Questions

None. Drawer vs dedicated desktop page was defaulted to drawer at capture time.
