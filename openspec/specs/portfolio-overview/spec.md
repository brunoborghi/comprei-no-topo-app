# Capability: Visão Geral Executiva da Carteira

## Purpose
Fornece o painel executivo completo (`visao-geral`) consolidando patrimônio, rentabilidade, dividend yield, score fundamentalista, saúde de risco, maiores altas e baixas do dia, resumo de mercado, progresso FIRE, próximos proventos e alertas disparados.

## Requirements

### Requirement: Faixa de 4 KPIs Executivos
The Overview screen MUST display a 4-KPI summary band:
1. **Patrimônio Total (BRL)** (masked when privacy is active) + valor investido.
2. **Lucro / Variação Acumulada** (BRL e percentual).
3. **Dividend Yield Médio 12m (DY / Renda Projetada)**.
4. **Score Fundamentalista Ponderado (0–100)**.

#### Scenario: Grade 2x2 no mobile para reduzir rolagem
- GIVEN the user opens the Overview screen on a mobile viewport (`< 768px`)
- WHEN the 4-KPI summary band renders
- THEN the 4 KPI cards MUST be arranged in a responsive `2x2` grid with legible typography and zero text truncation or overflow
- AND the wealth evolution chart MUST become reachable with minimal vertical scrolling.

#### Scenario: Recálculo dinâmico com cotações ao vivo
- GIVEN live quotes are fetched from `GET /api/market/quotes`
- WHEN a listed asset price changes
- THEN the Overview screen MUST recalculate balance, percentage change, weight, and all 4 KPIs while preserving custom-curve assets (`Previdência / Outros`) untouched by exchange quotes.

### Requirement: Blocos Analíticos de Profundidade
The Overview screen MUST display wealth evolution (with non-overlapping mobile X-axis labels), allocation vs class targets (distinguishing `Na meta` vs `Acima da meta`), daily movers & top positions, portfolio health (Volatility, Sharpe, Beta unified with `Risco e Metas`), market pulse & news (`pt_BR`), and FIRE progress unified with `Simulador FIRE` and `Proventos`.

#### Scenario: Consistência de Beta e Meta FIRE com demais telas
- GIVEN the user views `Saúde e Risco da Carteira` and `Progresso FIRE` on the Overview screen
- WHEN the user navigates to `Risco e Metas` or `Simulador FIRE` without changing portfolio data or preferences
- THEN the portfolio Beta vs IBOV and the FIRE target income/patrimony/progress MUST match identically across all screens.

#### Scenario: Edição de metas de alocação com persistência
- GIVEN the user adjusts target percentages across the 6 asset classes
- WHEN the sum of targets differs from `100%`
- THEN `Salvar metas` MUST remain disabled with an explicit inline explanation (and quick `Normalizar para 100%` action)
- AND WHEN the user saves valid targets summing `100%`, the targets MUST persist locally and sync to `/users/{uid}` in Firestore if signed in.

### Requirement: Responsive Mobile KPI Cards Without Truncated Currency Values
KPI cards displayed in 2x2 grids on mobile viewports SHALL scale or adapt primary monetary values and concise titles so financial totals are never truncated with ellipses.

#### Scenario: Viewing 2x2 KPI grids on a narrow mobile screen
- **WHEN** the user opens Overview or FIRE Simulator on a mobile viewport (`< 420px` width)
- **THEN** primary currency and metric values remain completely readable without ellipsis truncation and card headers fit cleanly

### Requirement: Full-Width Focus BCB Banner on Mobile Overview
The Boletim Focus BCB summary banner inside the Market Pulse section SHALL stretch to the full available width on mobile viewports, aligned with the market index grid above it.

#### Scenario: Viewing Market Pulse on mobile Overview
- **WHEN** the user scrolls to "Pulso de Mercado & Focus BCB" on mobile
- **THEN** the Boletim Focus BCB banner spans the full card width rather than shrinking and centering inside the container
