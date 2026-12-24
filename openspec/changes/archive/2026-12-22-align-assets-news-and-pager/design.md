# Design: Experiência mapeada na inspeção do Comprei no Topo

## Context

See `proposal.md` for motivation. The inspection found three families of failure: numbers that look official without a source, personal values that survive privacy, and layout that loses a stable edge. Several gaps already have a main-spec requirement and only need the client to comply. Others contradict an older spec, especially guest mode, illustrative login return, and the mobile tab `Explorar`.

Open changes that stay outside this design: `portfolio-profitability-twr-engine` owns the proof of class `Rent.` against the real wallet; `official-market-data-b3-bcb-pipeline` owns new official feeds. This change consumes profile, financials and macro already contracted.

## Goals / Non-Goals

**Goals:**
- Remove fabricated fundamentals, score and login performance.
- Mask personal portfolio figures without hiding public market metrics.
- Put income on the mobile thumb, make empty states actionable, and restore list alignment.
- Align leftover copy, type, touch targets and catalog states with the current identity.

**Non-Goals:**
- Rebuilding TWR or inventing a translation service for English headlines.
- Changing Firestore rules or creating a new market pipeline.

## Decisions

### 1. Missing fundamental is an em dash
- **Decision:** Raio-X reads quote, `GET /api/market/profile/{ticker}` and financials. Any missing field renders `—`. Graham and Bazin run only with real LPA, VPA and DPS. Score uses only available fundamentals.
- **Rationale:** BBAS3 live matched the local fallbacks, not Investidor10.
- **Alternative considered:** Keep seeded multiples until the official pipeline lands. Rejected because the screen already presents them as current valuation.

### 2. Privacy keeps public market metrics visible
- **Decision:** Mask personal money, quantities, weights, position `Rent.`, received-income YoY, FIRE percent, heatmap amounts, tax cost and contribution inputs. Keep price, day change, public DY, P/L, P/VP, indexes and Focus visible.
- **Rationale:** The current privacy spec already separates personal balances from public market metrics. The inspection leaks were personal figures outside that list.
- **Alternative considered:** Mask every percentage, including public DY. Rejected because it would contradict the standing public-metric rule.

### 3. Mobile bar swaps Explorar for Proventos
- **Decision:** Below `768px`, primary tabs become `Início`, `Ativos`, `Proventos`, `Mercado`. `Explorar` moves into `Mais` with Risco, Notícias, FIRE and IR.
- **Rationale:** The inspection priority was income on the thumb. Four primary tabs stay.
- **Alternative considered:** Add a fifth primary tab. Rejected because the shell contract is four destinations plus `Mais`.

### 4. Login tells the truth and fits the first viewport
- **Decision:** Remove the illustrative `12M` return. Keep product highlights only as copy, without a fake curve result. Show Google without scroll. Use graphite/paper tokens and split the layout from `768px`.
- **Rationale:** The showcase number trains distrust before the first session.
- **Alternative considered:** Keep the curve and only hide the percentage. Rejected because the curve itself was the fabricated proof.

### 5. Alignment stays a layout contract
- **Decision:** Asset row gives leftover width to the ticker and groups sparkline with values on the right. Paged items stretch and left-align. Pager buttons keep intrinsic width. News headlines come before the AI briefing.
- **Rationale:** These were confirmed on the authenticated session.
- **Alternative considered:** Fix only the news `Column`. Rejected because the pager and the asset row fail the same reading.

### 6. Market opens on the wallet, chart first on mobile
- **Decision:** Default symbol is the largest listed weight, otherwise a reference index. Mobile collapses secondary chrome so the candlestick is visible.
- **Rationale:** The authenticated desktop opened `PETR4` beside the whole wallet; the phone stacked chrome above the chart.
- **Alternative considered:** Always open the last viewed symbol. Rejected as the default because a first visit has no last symbol; last viewed can still win when the route already carries it.

## Risks / Trade-offs

- [Profile without fundamentals] → Raio-X gets emptier and more honest; CVM empty state stays when the dump is missing.
- [Explorar moves to Mais] → Discovery stays one extra tap on mobile; income becomes primary.
- [English-only headline] → The item stays in the source language; chrome and labels remain `pt_BR`.
- [Class Rent. still disagrees with Investidor10] → This change does not retune TWR; the open profitability change keeps that proof.

## Migration Plan

Client Flutter plus web viewport. No data migration. Rollback is revert the app change. Spec archive later updates guest mode, login showcase and the mobile tab contract.

## Assumptions

- Public DY remains visible under privacy.
- `Proventos` replaces `Explorar` on the mobile bar.
- Headline translation is out of scope when the payload has no Portuguese title.
