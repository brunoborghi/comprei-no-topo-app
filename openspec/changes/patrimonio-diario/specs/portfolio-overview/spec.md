# Delta: portfolio-overview

## ADDED Requirements

### Requirement: Gráfico de patrimônio por dia
A Visão geral SHALL mostrar o patrimônio por dia nos períodos de 1 mês, 3 meses e 12 meses, com o alfinete no maior patrimônio do período.

#### Scenario: Pico no meio do mês
- **GIVEN** uma série em que o maior saldo do período cai num dia que não é fim de mês
- **WHEN** o investidor abre o período de 3 meses
- **THEN** o alfinete e o nível tracejado ficam nesse dia, com valor e data

#### Scenario: Série indisponível
- **GIVEN** uma carteira sem série diária
- **WHEN** o investidor abre a Visão geral
- **THEN** o gráfico mensal aparece como hoje, sem aviso de erro

#### Scenario: Valores ocultos
- **GIVEN** "Valores ocultos" ligado
- **WHEN** o gráfico e os indicadores são exibidos
- **THEN** saldos ficam mascarados e os percentuais continuam visíveis

### Requirement: Indicadores de pico e queda
O app SHALL exibir maior patrimônio, distância do pico e queda máxima quando a API os publicar, e SHALL omitir o cartão quando o campo faltar.

#### Scenario: Queda estimada
- **GIVEN** uma queda máxima com `estimated` ou `partial` verdadeiro
- **WHEN** o cartão é exibido
- **THEN** ele leva o selo de estimativa
