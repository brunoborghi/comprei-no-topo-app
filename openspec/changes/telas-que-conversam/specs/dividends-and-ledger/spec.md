## ADDED Requirements

### Requirement: Frase de abertura de Proventos
Proventos MUST abrir com uma frase que informa em quantos meses do ano houve renda e a variação contra o mesmo período do ano anterior, acima do total recebido. A frase MUST NOT citar valor em reais.

#### Scenario: Renda em todos os meses
- **GIVEN** renda nos doze meses de 2026 e 23,5% a mais que em 2025
- **WHEN** Proventos é exibida
- **THEN** a frase informa renda em todos os meses e 23,5% acima de 2025

#### Scenario: Meses sem pagamento
- **GIVEN** renda em 9 dos 12 meses
- **WHEN** Proventos é exibida
- **THEN** a frase informa 9 de 12 meses

#### Scenario: Sem ano anterior comparável
- **WHEN** não há período equivalente no ano anterior
- **THEN** a frase traz só a contagem de meses

#### Scenario: Ano sem renda
- **WHEN** o ano não tem provento
- **THEN** a frase é a do tom escolhido para a trilha sem provento

### Requirement: Caminhos de Proventos
Proventos MUST oferecer como caminhos, quando houver dado, a data do próximo pagamento, com destino nos pagamentos a receber, e a classe que mais paga quando ela passa de 50% da renda do ano, com destino no bloco de proventos por classe. O cartão do próximo degrau da renda MUST continuar como está.

#### Scenario: Próximo pagamento
- **GIVEN** um pagamento previsto para 05/01/2027
- **WHEN** Proventos é exibida
- **THEN** há um caminho com a data, que leva aos pagamentos a receber

### Requirement: Frase de abertura do Extrato
O Extrato MUST abrir com uma frase que conta as movimentações e as divide por tipo, tirada dos totais do resumo. Um tipo com zero MUST NOT aparecer. Com filtro ativo, a frase MUST dizer que a contagem é do filtro.

#### Scenario: Sem filtro
- **GIVEN** 102 movimentações, com 8 compras, 91 proventos e 1 aporte
- **WHEN** o Extrato é exibido
- **THEN** a frase informa os quatro números
- **AND** retiradas e vendas, que são zero, não aparecem

#### Scenario: Com filtro
- **GIVEN** um filtro que deixa 12 movimentações
- **WHEN** o Extrato é exibido
- **THEN** a frase informa 12 movimentações neste filtro
