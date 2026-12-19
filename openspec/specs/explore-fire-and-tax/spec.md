# Capability: Explorar Ativos, Simulador FIRE e Imposto de Renda

## Purpose
Agrupa as ferramentas de descoberta e planejamento de longo prazo: Buscador fundamentalista (Screener), painel especializado de FIIs, Comparador lado a lado (até 4 ativos), Alertas de Preço persistidos, Simulador FIRE interativo e apuração mensal/anual de IR e DARF.

## Requirements

### Requirement: Explorar Ativos (4 Sub-abas)
The `Explorar Ativos` workspace MUST organize 4 dedicated views:
1. **Buscador (Screener)**: filtros por classe, P/L máximo, P/VP máximo, DY mínimo, ROE mínimo e busca.
2. **FIIs**: tabela/cartões com tipo (Tijolo/Papel/Híbrido/FOF), P/VP, vacância física, cap rate, último rendimento e liquidez diária.
3. **Comparador**: comparação lado a lado de 1 a 4 ativos (persistido em `compareTickers`) por valuation, rentabilidade, eficiência e dividendos.
4. **Alertas de Preço**: regras `below_price`, `above_price`, `below_bazin`, `below_graham` e `pvp_below` persistidas em `/users/{uid}/priceAlerts/{alertId}`, com avaliação em tempo real contra cotações ao vivo.

#### Scenario: Disparo de alerta de preço
- GIVEN an active alert exists for `ITUB4` with `below_price` at `38.00` and the live quote is `36.80`
- WHEN alerts are evaluated
- THEN the alert MUST be flagged as triggered and counted in the shell alert badge.

### Requirement: Ergonomia Mobile em Explorar (Screener, FIIs, Comparador e Alertas)
The `Explorar Ativos` tabs MUST present compact, scannable layouts on mobile (`< 768px`) with explicit empty states and clear action hierarchy.

#### Scenario: Screener e Radar de FIIs no mobile
- GIVEN the user browses `Buscador (Screener)` or `Fundos Imobiliários` on mobile (`< 768px`)
- WHEN asset rows render
- THEN the `Comparar` / `No Comparador` action MUST sit compactly without doubling row height unnecessarily and MUST clearly distinguish the active (`No Comparador`) state from the inactive (`Comparar`) state
- AND WHEN a filter combination (e.g., FII category `Híbrido`) returns zero items, the screen MUST display an explicit empty state message with an action to clear filters rather than a blank card.

#### Scenario: Comparador Lado a Lado e Alertas de Preço no mobile
- GIVEN the user opens `Comparador` or `Alertas de Preço` on mobile (`< 768px`)
- WHEN comparing assets side by side
- THEN metric names and compared asset values MUST remain readable together without clipping values or trophy badges
- AND on `Alertas de Preço`, form fields MUST use consistent full-width mobile alignment with plain Portuguese labels (e.g., `Preço cair para ou abaixo de` instead of raw `(<=)`).

### Requirement: Simulador FIRE (Independência Financeira)
The `Simulador FIRE` workspace MUST calculate projected wealth trajectory over time given current portfolio balance, monthly contribution, expected real annual return, safe withdrawal rate (SWR, default 4%), and target monthly passive income, comparing Conservative, Base, and Optimistic scenarios, sharing the exact same default/persisted FIRE target with the Overview and Dividends screens.

#### Scenario: Atualização instantânea via sliders
- GIVEN the user adjusts monthly contribution or target passive income
- WHEN the projection recalculates
- THEN the FIRE number (`(monthlyIncome * 12) / (swr / 100)`), estimated years to FIRE, and milestone chart MUST update in real time without network calls.

#### Scenario: Feedback visível e ergonomia no mobile
- GIVEN the user adjusts simulation parameters on mobile (`< 768px`)
- WHEN interacting with scenario tabs and sliders
- THEN the mobile layout MUST keep key summary feedback visible or easily reachable while adjusting parameters, using design-system segmented controls without Material ripple artifacts.

### Requirement: Apuração de Imposto de Renda e DARF
The `Imposto de Renda` workspace MUST aggregate sales by month and asset class (applying the R$ 20.000/month swing-trade exemption for Brazilian stocks, 15% swing-trade / 20% FIIs capital gain rules, and accumulated loss compensation) and produce the annual `Bens e Direitos` summary grouped by asset and average cost.

#### Scenario: Isenção de R$ 20 mil em vendas de Ações BR
- GIVEN total `Ações BR` sales in a month are `<= R$ 20.000,00` with positive realized profit
- WHEN the Domain `ComputeTaxReportUseCase` runs
- THEN DARF due for that month on Brazilian stocks MUST be `R$ 0,00` (`Isento`).
