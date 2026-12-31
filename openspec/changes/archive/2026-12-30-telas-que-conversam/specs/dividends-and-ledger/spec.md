## ADDED Requirements

### Requirement: Frase de abertura de Proventos
Proventos MUST abrir com uma frase que informa em quantos meses do ano houve renda e a variação contra o mesmo período do ano anterior, acima do total recebido. Ela MUST dizer "todos os meses" só com três meses ou mais contados no ano. A frase MUST NOT citar valor em reais.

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

#### Scenario: Começo do ano
- **GIVEN** janeiro de 2027 com renda
- **WHEN** Proventos é exibida
- **THEN** a frase informa renda em 1 mês de 2027, e não em todos os meses

#### Scenario: Ano sem renda de quem já recebeu
- **GIVEN** proventos recebidos em 2026 e nenhum em 2027
- **WHEN** Proventos é exibida em 2027
- **THEN** a frase informa que não houve provento em 2027 até agora

#### Scenario: Carteira que nunca recebeu
- **WHEN** a carteira não tem provento recebido em ano nenhum
- **THEN** a frase é a do tom escolhido para a trilha sem provento

### Requirement: Caminhos de Proventos
Proventos MUST oferecer como caminhos, quando houver dado, a classe que mais paga quando ela passa de 50% da renda do ano, com destino no bloco de proventos por classe. A data do próximo pagamento MUST aparecer no indicador A receber e MUST NOT se repetir como caminho. O cartão do próximo degrau da renda MUST continuar como está.

#### Scenario: Próximo pagamento
- **GIVEN** um pagamento previsto para 05/01/2027
- **WHEN** Proventos é exibida
- **THEN** o indicador A receber mostra a data
- **AND** não há caminho com ela

#### Scenario: Classe que mais paga
- **GIVEN** FIIs com 58% da renda do ano
- **WHEN** Proventos é exibida
- **THEN** há um caminho com a classe e 58%, que leva ao bloco por classe

### Requirement: Frase de abertura do Extrato
O Extrato MUST abrir com uma frase que conta as movimentações e as divide por tipo, tirada dos totais do resumo. O que falta receber MUST aparecer como parte própria. A seção A receber fica na mesma tela, e por isso o Extrato MUST NOT ter caminho até ela. Um tipo com zero MUST NOT aparecer. Com filtro ativo, a frase MUST dizer que a contagem é do filtro.

#### Scenario: Sem filtro
- **GIVEN** 102 movimentações, com 8 compras, 91 proventos, 1 aporte e 2 pagamentos a receber
- **WHEN** o Extrato é exibido
- **THEN** a frase informa os cinco números, e as partes somam o total
- **AND** retiradas e vendas, que são zero, não aparecem

#### Scenario: Com filtro
- **GIVEN** um filtro que deixa 12 movimentações
- **WHEN** o Extrato é exibido
- **THEN** a frase informa 12 movimentações neste filtro

### Requirement: Soma da frase do Extrato
As partes da frase de abertura do Extrato MUST somar o total. Bonificação, desdobramento, grupamento, amortização e taxa MUST aparecer juntos, no fim, como "outras". Uma movimentação MUST NOT contar em duas partes. Sem nenhum outro tipo na lista, a frase MUST trazer só o total.

#### Scenario: Tipos sem nome na frase
- **GIVEN** 105 movimentações, com 8 compras, 91 proventos, 1 aporte, 2 pagamentos a receber, 2 desdobramentos e 1 taxa
- **WHEN** o Extrato é exibido
- **THEN** a frase termina com "e 3 outras", e as partes somam 105

#### Scenario: Só tipos sem nome
- **GIVEN** 3 desdobramentos e nenhuma outra movimentação
- **WHEN** o Extrato é exibido
- **THEN** a frase informa 3 movimentações, sem partes
