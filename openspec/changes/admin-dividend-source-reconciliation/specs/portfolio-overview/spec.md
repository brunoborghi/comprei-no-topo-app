# Spec Delta: portfolio-overview

## ADDED Requirements

### Requirement: Evolução Patrimonial sem o botão Recalcular
O card `Evolução Patrimonial` da Visão Geral MUST exibir a série consolidada e os controles de `Patrimônio` / `Retorno %` e, quando houver desvio, `Rebalancear`. O botão `Recalcular` MUST NOT aparecer nesse card, inclusive no mobile quando `Rebalancear` estiver visível.

#### Scenario: Desktop mostra o gráfico sem Recalcular
- **GIVEN** a Visão Geral em viewport `>= 768px` com histórico consolidado
- **WHEN** o card `Evolução Patrimonial` renderiza
- **THEN** o cabeçalho mostra `Rebalancear` se houver desvio e as abas `Patrimônio` / `Retorno %`, sem o botão `Recalcular`

#### Scenario: Mobile com desvio não esconde o recálculo atrás do gráfico
- **GIVEN** a Visão Geral em viewport `< 768px` com desvio de alocação
- **WHEN** o card `Evolução Patrimonial` renderiza
- **THEN** o card pode mostrar `Rebalancear` e as abas do gráfico, e o recálculo da carteira permanece disponível no menu do usuário
