# Spec Delta: portfolio-overview

## ADDED Requirements

### Requirement: Rentabilidade acumulada (TWR) e comparativo mensal Carteira vs CDI na Visão Geral
A tela `Visão Geral` MUST exibir a **Rentabilidade acumulada (TWR)** da carteira ao lado da **Variação** sobre o capital aplicado, e apresentar a curva comparativa mensal **Carteira (TWR) vs CDI** utilizando exclusivamente a série `monthlyProfitability` retornada pelo BFF.

#### Scenario: Visualização da Rentabilidade TWR vs CDI na Visão Geral
- **GIVEN** um snapshot consolidado contendo `totalVariationPct`, `totalProfitabilityPct` e `monthlyProfitability`
- **WHEN** o usuário abre a `Visão Geral`
- **THEN** o card de retorno exibe tanto a Variação quanto a Rentabilidade acumulada (TWR), e o gráfico de performance compara a curva TWR da carteira contra o CDI acumulado real do período
