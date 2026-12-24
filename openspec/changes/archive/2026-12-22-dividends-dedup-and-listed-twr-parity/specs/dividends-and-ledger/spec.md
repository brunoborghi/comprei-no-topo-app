# Spec Delta: dividends-and-ledger

## ADDED Requirements

### Requirement: Recebido do ano exclui proventos anunciados e duplicatas
O workspace `Proventos e Extrato` MUST calcular `Recebido` do ano-calendário, a média mensal derivada e o heatmap apenas com proventos `Pago` da série consolidada. Lançamentos `A Receber` MUST aparecer em `Anunciado` e MUST NOT entrar no total recebido. O mesmo rendimento mensal de FII MUST aparecer uma única vez na célula do heatmap.

#### Scenario: Heatmap de FII sem rendimento duplicado
- **GIVEN** a carteira real em 2026 com posição de `HGRU11` e rendimento mensal oficial de junho a dezembro igual a `R$ 361,00`
- **WHEN** o usuário abre o `Mapa Anual (Heatmap)` no ano 2026
- **THEN** cada célula mensal de `HGRU11` nesse intervalo mostra o valor de um único pagamento, e não o dobro

#### Scenario: Anunciado de dezembro separado do recebido
- **GIVEN** proventos de `PETR4` e `BTLG11` com pagamento posterior à data atual e status `A Receber`
- **WHEN** o usuário visualiza os cards de `Proventos e Extrato` no ano corrente
- **THEN** esses valores somam em `Anunciado`, o card `Recebido` do ano não os inclui e o heatmap não os trata como renda já paga

#### Scenario: Total recebido de 2026 após reconciliação
- **GIVEN** a carteira real reconciliada com a série canônica de proventos de 2026
- **WHEN** o usuário abre `Proventos e Extrato` com o filtro `Líquido` e o ano `2026`
- **THEN** o KPI `Recebido em 2026` fica na mesma ordem de grandeza dos pagamentos líquidos já efetuados, sem o excesso causado por FII duplicado ou por provento ainda não pago
