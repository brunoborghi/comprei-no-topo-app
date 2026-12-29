## ADDED Requirements

### Requirement: Resumo de proventos em ordem de uso
Proventos MUST apresentar primeiro o total recebido no ano e depois o valor a receber. O gráfico mensal MUST destacar o total do ano até a pessoa escolher um mês. Estimativas ausentes MUST NOT ocupar espaço no resumo.

#### Scenario: Mês corrente sem pagamento
- **GIVEN** um ano com proventos e o mês corrente sem pagamento
- **WHEN** a tela abre
- **THEN** o gráfico destaca o total do ano, não `R$ 0,00`

### Requirement: Comparação anual equivalente
A variação entre anos MUST comparar o mesmo intervalo dos dois anos e MUST informar esse intervalo. Se o ano corrente fizer parte da comparação, os dois anos MUST terminar no mesmo dia e mês. Sem base equivalente, a tela MUST mostrar `Sem comparação` com o motivo.

#### Scenario: Ano corrente em andamento
- **GIVEN** a data de hoje é 10 de março de 2026
- **WHEN** a pessoa compara 2026 com 2025
- **THEN** o percentual considera 1º de janeiro a 10 de março nos dois anos

#### Scenario: Dois anos encerrados
- **WHEN** a pessoa compara 2024 com 2023
- **THEN** o percentual considera de janeiro a dezembro nos dois anos

#### Scenario: Carteira mais nova que o período
- **GIVEN** a primeira movimentação ocorreu em novembro de 2025
- **WHEN** a pessoa compara 2026 com 2025
- **THEN** a tela mostra `Sem comparação` e informa quando a carteira começou

#### Scenario: Ano anterior sem proventos ou dados parciais
- **WHEN** o total anterior é zero ou os dados de proventos estão parciais
- **THEN** nenhum percentual aparece e a tela informa o motivo

### Requirement: Previstos separados de realizados
O Extrato MUST separar pagamentos previstos de movimentações realizadas e MUST omitir do resumo os totais sem movimentação no período.

#### Scenario: Pagamento futuro
- **GIVEN** um rendimento previsto para janeiro
- **WHEN** a pessoa abre o Extrato em dezembro
- **THEN** o rendimento aparece no grupo de previstos, com contagem e soma próprias

#### Scenario: Período sem aportes
- **WHEN** o período não tem aportes nem retiradas
- **THEN** o resumo não destaca `R$ 0,00` de aportes
