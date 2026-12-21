# Spec Delta: portfolio-api-and-persistence

## ADDED Requirements

### Requirement: Separação de Variação (`variationPct`) e Rentabilidade TWR (`profitabilityPct`) por ativo
A API `.NET 10` MUST calcular e expor em cada `PortfolioAsset` tanto a **Variação** (`variationPct`, retorno simples sobre o custo dos lotes remanescentes) quanto a **Rentabilidade acumulada** (`profitabilityPct`, calculada via Método da Cota / TWR para Renda Fixa, Previdência com curva e Tesouro Direto, e Total Return Modified Dietz + proventos para Renda Variável e Cripto), acompanhados de `totalDividendsBrl` e `profitabilityMethod`.

#### Scenario: RDB pós-fixado com aportes e resgates frequentes ao longo de anos
- **GIVEN** um ativo de `Renda Fixa` (`RDB-NU-CLT`, `100% CDI`) com aportes e resgates ao longo de 4 anos e série diária do BCB SGS 12 disponível
- **WHEN** o motor consolida a posição
- **THEN** `variationPct` reflete o retorno sobre o custo dos lotes remanescentes (ex.: ~`+3%`), enquanto `profitabilityPct` reflete a rentabilidade acumulada da cota diária TWR em todos os dias úteis com saldo `> 0` (ex.: ~`+67%`), sem ser distorcida pelos aportes ou resgates

#### Scenario: Ativo de Renda Variável com proventos recebidos e vendas parciais
- **GIVEN** uma posição de `Ações BR` ou `FIIs` com compras, vendas parciais e transações de `Dividendo`/`Rendimento`/`JCP`
- **WHEN** o motor consolida a posição
- **THEN** `variationPct` reflete `(balanceBrl - investedBrl) / investedBrl * 100` e `profitabilityPct` inclui os proventos recebidos e o resultado realizado via Total Return (Modified Dietz), com `totalDividendsBrl` preenchido

#### Scenario: Título do Tesouro Direto com série histórica de PU (CKAN)
- **GIVEN** uma posição de `TESOURO-IPCA45` com histórico de compras e a série histórica de PU do Tesouro Transparente disponível
- **WHEN** o motor consolida a posição
- **THEN** `profitabilityPct` é calculado pelo Método da Cota (TWR) sobre os subperíodos entre movimentações usando os PUs históricos correspondentes

### Requirement: Rentabilidade consolidada por classe (`classSummaries`) e série mensal Carteira TWR vs CDI
A API `.NET 10` MUST materializar em `PortfolioConsolidatedSummary` os campos `totalVariationPct`, `totalProfitabilityPct`, `classSummaries` (agregando `balanceBrl`, `investedBrl`, `weightPct`, `variationPct` e `profitabilityPct` por `AssetClass`) e `monthlyProfitability` (série mensal desde a 1ª movimentação com `portfolioTwrPct` e `cdiTwrPct` acumulados).

#### Scenario: Resumo consolidado com classes de Renda Fixa e Renda Variável
- **GIVEN** uma carteira contendo ativos em `Renda Fixa`, `Ações BR` e `FIIs` desde 2021
- **WHEN** a API materializa `consolidated/summary`
- **THEN** `classSummaries` contém uma entrada por classe com `variationPct` e `profitabilityPct` distintos, e `monthlyProfitability` contém pontos mensais comparando a rentabilidade TWR acumulada da carteira com o CDI histórico acumulado no mesmo período
