# Capability: Explorar Ativos, Simulador FIRE e Imposto de Renda

## Purpose
Agrupa as ferramentas de descoberta e planejamento de longo prazo: Buscador fundamentalista (Screener), painel especializado de FIIs, Comparador lado a lado (até 4 ativos), Alertas de Preço persistidos, Simulador FIRE interativo e apuração mensal/anual de IR e DARF.

## Requirements

### Requirement: Explorar Ativos (4 Sub-abas)
The `Explorar Ativos` workspace MUST organize 4 dedicated views, all backed by the authenticated market catalog rather than a synthetic local list:
1. **Buscador (Screener)**: filtros por classe, P/L máximo, P/VP máximo, DY mínimo, ROE mínimo e busca, com paginação de plataforma.
2. **FIIs**: tabela/cartões com tipo (Tijolo/Papel/Híbrido/FOF), P/VP, vacância física, cap rate, último rendimento e liquidez diária, a partir dos FIIs do catálogo, também paginados.
3. **Comparador**: comparação lado a lado de 1 a 4 ativos (persistido em `compareTickers`) por valuation, rentabilidade, eficiência e dividendos. O comparador MUST iniciar vazio até o usuário escolher ativos.
4. **Alertas de Preço**: regras `below_price`, `above_price`, `below_bazin`, `below_graham` e `pvp_below` persistidas em `/users/{uid}/priceAlerts/{alertId}`, com avaliação em tempo real contra cotações ao vivo.

#### Scenario: Disparo de alerta de preço
- GIVEN an active alert exists for `ITUB4` with `below_price` at `38.00` and the live quote is `36.80`
- WHEN alerts are evaluated
- THEN the alert MUST be flagged as triggered and counted in the shell alert badge.

#### Scenario: Screener paginado a partir do catálogo
- **GIVEN** o catálogo autenticado devolve mais de 10 ativos para o filtro atual
- **WHEN** o usuário abre o Buscador no desktop
- **THEN** a primeira página mostra 10 itens e o pager permite avançar
- **AND** os múltiplos exibidos vêm do catálogo/perfil, não de uma lista sintética local

#### Scenario: Comparador começa vazio
- **GIVEN** o usuário ainda não escolheu ativos para comparar
- **WHEN** ele abre o Comparador
- **THEN** a mesa de comparação está vazia, sem `ITUB4` e `BBAS3` pré-selecionados
- **AND** a UI orienta a adicionar de 1 a 4 ativos

#### Scenario: FIIs do catálogo, não de lista fixa
- **GIVEN** o catálogo contém FIIs além de um conjunto demo
- **WHEN** o usuário abre a aba FIIs
- **THEN** a lista reflete o catálogo paginado
- **AND** filtrar um tipo sem resultado mostra empty state com ação para limpar filtros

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
The `Imposto de Renda` workspace MUST aggregate sales by month and asset class (applying the R$ 20.000/month swing-trade exemption for Brazilian stocks, 15% swing-trade / 20% FIIs capital gain rules, and accumulated loss compensation) and produce the annual `Bens e Direitos` summary grouped by asset and average cost. The selected year MUST filter DARF, isenção e Bens e Direitos. The screen MUST expose the calculation premises, paginate long tables and use the available content width. The product MUST present the result as cálculo/simulação com premissas visíveis, not as tax advice.

#### Scenario: Isenção de R$ 20 mil em vendas de Ações BR
- GIVEN total `Ações BR` sales in a month are `<= R$ 20.000,00` with positive realized profit
- WHEN the Domain `ComputeTaxReportUseCase` runs
- THEN DARF due for that month on Brazilian stocks MUST be `R$ 0,00` (`Isento`).

#### Scenario: Trocar o ano recalcula a apuração
- **GIVEN** a carteira tem vendas em 2025 e 2026
- **WHEN** o usuário seleciona 2025
- **THEN** DARF, isenção e Bens e Direitos passam a refletir só 2025
- **AND** o total anual deixa de misturar os dois anos

#### Scenario: Premissas e paginação no IR
- **GIVEN** o ano selecionado tem mais de 10 linhas de DARF ou de Bens e Direitos no desktop
- **WHEN** a tela renderiza
- **THEN** as premissas (isenção de R$ 20 mil, alíquotas e compensação de prejuízo) ficam visíveis
- **AND** a primeira página mostra 10 linhas com pager
- **AND** a UI deixa claro que o número é simulação, não parecer fiscal

### Requirement: Número Mágico a partir do histórico real de proventos
O card `Número Mágico` MUST incluir ativos listados com histórico de proventos ou DY disponível. O corte rígido `DY > 2` MUST NOT excluir um pagador que já tenha histórico. Se não houver DY nem histórico, o ativo MUST ficar de fora e a UI MUST mostrar empty state honesto, sem inventar rendimento.

#### Scenario: Pagador com histórico e DY ausente
- **GIVEN** um FII da carteira já recebeu proventos e `dy12m` está nulo
- **WHEN** o Simulador FIRE renderiza o Número Mágico
- **THEN** o ativo aparece no grid com o cálculo baseado no histórico disponível

#### Scenario: Sem pagadores elegíveis
- **GIVEN** a carteira não tem ativo listado com DY nem histórico de proventos
- **WHEN** o Número Mágico renderiza
- **THEN** o empty state explica que faltam pagadores elegíveis, sem cards zerados

### Requirement: Explorar distingue carga de filtro vazio
Enquanto o catálogo de Explorar ainda carrega e a lista está vazia, a tela MUST mostrar skeleton ou o estado de carregamento do design system. A mensagem de filtro sem resultado MUST aparecer só depois da resposta.

#### Scenario: Carga inicial do Buscador
- **GIVEN** o usuário abre Explorar e o catálogo ainda não respondeu
- **WHEN** a lista ainda está vazia
- **THEN** a UI mostra carregamento
- **AND** não mostra `Nenhum ativo atende a esses critérios.`

### Requirement: Filtros do screener e colunas de FII da spec
O Buscador MUST oferecer P/L máximo, P/VP máximo, DY mínimo, ROE mínimo e busca, com o slider editorial do design system. A aba FIIs MUST mostrar tipo, P/VP, vacância, cap rate, último rendimento e liquidez diária quando o catálogo trouxer o campo. Campo ausente MUST aparecer como `—`.

#### Scenario: Filtro de ROE no Buscador
- **GIVEN** o catálogo com ações de ROE diferentes
- **WHEN** o usuário define ROE mínimo
- **THEN** só permanecem os ativos que atendem o corte
- **AND** o controle não é um `Slider` Material genérico

### Requirement: FIRE e IR mascaram valores pessoais e usam a identidade
Com privacidade ativa, sliders e valores em reais do Simulador FIRE MUST mascarar aporte, renda-alvo e patrimônio. A página de Imposto de Renda MUST usar a tipografia da identidade e MUST mascarar custo de Bens e Direitos e DARF. As duas telas MUST oferecer volta para Visão Geral, Ativos ou Proventos.

#### Scenario: FIRE com privacidade
- **GIVEN** privacidade ativa no Simulador FIRE
- **WHEN** os sliders de aporte e renda-alvo renderizam
- **THEN** os valores em reais não aparecem em claro

#### Scenario: IR com custo mascarado
- **GIVEN** privacidade ativa e Bens e Direitos com custo
- **WHEN** a lista renderiza
- **THEN** o custo não aparece em claro
- **AND** a página usa a escala tipográfica da identidade
