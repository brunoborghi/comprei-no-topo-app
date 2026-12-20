# Spec Delta

## ADDED Requirements

### Requirement: Rentabilidade de Renda Fixa por curva contratada e PU de mercado secundário do Tesouro Direto
A API `.NET 10` MUST persistir e hidratar `yieldCurve` nas transações e ativos do Firestore, calcular a rentabilidade composta diária (base `252` dias úteis/ano) para ativos de `Renda Fixa` conforme a curva cadastrada (`pct_cdi`, `ipca_plus`, `cdi_plus`, `prefixado`), e aplicar o preço unitário (PU) de mercado secundário para títulos do `Tesouro`.

#### Scenario: Caixinha Nubank com curva `120% CDI`
- **GIVEN** um ativo de `Renda Fixa` (`RDB-NU-TURBOUV`) com `yieldCurve = { curveType: "pct_cdi", rateValue: 120 }` e aportes realizados em datas anteriores
- **WHEN** o motor consolida a carteira
- **THEN** o `yieldCurve` permanece persistido no Firestore e o `balanceBrl` reflete o principal ajustado pela rentabilidade composta acumulada de `120%` do CDI de referência no período (maior que o `investedBrl`)

#### Scenario: Título do Tesouro Direto com PU de mercado secundário
- **GIVEN** uma posição consolidada de `TESOURO-IPCA45` com quantidade `11.87` títulos
- **WHEN** o motor consolida ou reconcilia a carteira com a taxa/PU do mercado secundário disponível
- **THEN** `currentPrice` é atualizado com o PU de mercado secundário vigente e `balanceBrl` reflete `quantidade × PU`

### Requirement: Consolidação fiel de Previdência Privada e ativos sem cotação em bolsa
O motor de consolidação MUST NOT congelar o preço atual de ativos de `Previdência / Outros` no valor unitário do primeiro aporte histórico. Na ausência de saldo manual informado, `balanceBrl` MUST ser igual ao capital líquido aplicado (`investedBrl`), e quando o investidor informar o saldo atual via `PUT /api/v1/portfolio/assets/{ticker}/valuation`, esse valor MUST ser preservado nas consolidações subsequentes.

#### Scenario: 76 aportes mensais de Previdência Privada (`PREV-IFM-B3`)
- **GIVEN** 76 aportes mensais de `PREV-IFM-B3` (2020–2026) com `quantidade = 1` por aporte e soma total de `R$ 63.007,54`
- **WHEN** o motor consolida a posição sem saldo manual prévio
- **THEN** `investedBrl` é `R$ 63.007,54` e `balanceBrl` é `R$ 63.007,54` (jamais `76 × valor_do_primeiro_aporte`)

#### Scenario: Atualização manual de saldo atual da Previdência Privada
- **GIVEN** a posição consolidada `PREV-IFM-B3` com `investedBrl = R$ 63.007,54`
- **WHEN** o investidor atualiza o saldo atual para `R$ 82.058,66` via `PUT /api/v1/portfolio/assets/PREV-IFM-B3/valuation`
- **THEN** o ativo passa a refletir `balanceBrl = R$ 82.058,66` e mantém o valor atualizado após novas leituras e consolidações

### Requirement: Posição consolidada materializada e série histórica mensal real desde a 1ª movimentação
A API `.NET 10` MUST materializar o resumo consolidado da carteira (incluindo a curva mensal de patrimônio e capital aplicado desde o mês da primeira movimentação cadastrada até o mês atual) sempre que uma movimentação for adicionada, importada, excluída ou reconciliada (`POST /api/v1/portfolio/reconcile`), e o aplicativo Flutter MUST renderizar o gráfico de Evolução Patrimonial usando essa série real com seletores de horizonte até `Tudo`.

#### Scenario: Carteira com movimentações desde 2020
- **GIVEN** um histórico de movimentações iniciando em `2020-04-01` até `2026-12-18`
- **WHEN** a API consolida e materializa o resumo em `users/{uid}/consolidated/summary` e o usuário abre a Visão Geral no Flutter
- **THEN** a série histórica contém pontos mensais reais a partir de `2020-04` (não limitada a 2024) e o seletor `Tudo` exibe integralmente a evolução de 2020 até o mês atual
