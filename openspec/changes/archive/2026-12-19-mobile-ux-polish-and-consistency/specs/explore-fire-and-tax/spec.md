## MODIFIED Requirements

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

## ADDED Requirements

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
