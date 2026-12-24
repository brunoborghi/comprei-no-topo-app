# Spec Delta: explore-fire-and-tax

## MODIFIED Requirements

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
- **GIVEN** o catálogo autenticado devolve mais de 20 ativos para o filtro atual
- **WHEN** o usuário abre o Buscador no desktop
- **THEN** a primeira página mostra 20 itens e o pager permite avançar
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
- **GIVEN** o ano selecionado tem mais de 20 linhas de DARF ou de Bens e Direitos no desktop
- **WHEN** a tela renderiza
- **THEN** as premissas (isenção de R$ 20 mil, alíquotas e compensação de prejuízo) ficam visíveis
- **AND** a primeira página mostra 20 linhas com pager
- **AND** a UI deixa claro que o número é simulação, não parecer fiscal

## ADDED Requirements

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
