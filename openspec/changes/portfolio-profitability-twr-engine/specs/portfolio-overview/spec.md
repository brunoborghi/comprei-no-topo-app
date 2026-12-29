# Spec Delta: portfolio-overview

## ADDED Requirements

### Requirement: Rentabilidade acumulada (TWR) e comparativo mensal Carteira vs CDI na Visão Geral
A tela `Visão Geral` MUST exibir a **Rentabilidade acumulada (TWR)** da carteira ao lado do **Resultado** sobre o custo, e apresentar a curva comparativa mensal **Carteira (TWR) vs CDI** com a série de retorno publicada pela API. `monthlyProfitability` MUST ser usada só quando a revisão não traz o relatório de retornos.

#### Scenario: Visualização da Rentabilidade TWR vs CDI na Visão Geral
- **GIVEN** um snapshot consolidado contendo `totalVariationPct`, `totalProfitabilityPct` e `monthlyProfitability`
- **WHEN** o usuário abre a `Visão Geral`
- **THEN** o card de retorno exibe tanto o Resultado quanto a Rentabilidade acumulada (TWR), e o gráfico de performance compara a curva TWR da carteira contra o CDI acumulado real do período
