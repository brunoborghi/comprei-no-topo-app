# Spec Delta: portfolio-overview

## ADDED Requirements

### Requirement: Maiores altas e baixas com pelo menos cinco ativos
O card `Maiores Altas e Baixas da Carteira` MUST listar até 5 ativos em alta e até 5 em queda, ordenados pela variação diária. A variação exibida MUST ser a oscilação do pregão, nunca o lucro acumulado desde o preço médio. Com o pulse de cotações ativo, a ordem e os percentuais MUST atualizar sem ação manual.

#### Scenario: Carteira com mais de cinco altas e cinco quedas
- **GIVEN** uma carteira com pelo menos 6 ativos listados em alta e 6 em queda no dia
- **WHEN** a Visão Geral renderiza o card de maiores altas e baixas
- **THEN** cada coluna mostra 5 ativos, do maior percentual para o menor em valor absoluto dentro do lado correspondente

#### Scenario: Pulse reordena o ranking
- **GIVEN** o card visível com o pulse de cotações ativo
- **WHEN** a variação diária de um ativo listado muda o bastante para alterar o top 5
- **THEN** o ranking e os percentuais refletem a nova cotação sem o usuário puxar para atualizar
