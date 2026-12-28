## ADDED Requirements

### Requirement: Compras marcadas por alfinetes
O gráfico de valor de uma posição e o gráfico de velas do ativo MUST marcar cada compra do titular na data em que ocorreu. A compra MUST ser classificada como "perto da máxima" quando o preço pago está no terço superior da faixa entre a mínima e a máxima das 52 semanas anteriores à data da compra.

#### Scenario: Compra perto da máxima
- **GIVEN** uma compra cujo preço está no terço superior da faixa de 52 semanas anterior
- **WHEN** o gráfico é exibido
- **THEN** o alfinete dessa compra usa o tom reservado ao alfinete
- **AND** a leitura de compras a inclui na contagem "perto da máxima"

#### Scenario: Compra anterior ao histórico de preços
- **GIVEN** uma compra em data anterior à primeira vela disponível
- **WHEN** a leitura de compras é calculada
- **THEN** a compra fica fora da contagem
- **AND** a leitura informa quantas compras foram avaliadas

#### Scenario: Muitas compras no período
- **GIVEN** mais de 24 compras no período visível
- **WHEN** o gráfico é exibido
- **THEN** alfinetes vizinhos são agrupados em um só, com a contagem

### Requirement: Raio-X em duas lentes
O Raio-X de ações, fundos imobiliários, BDRs, ETFs e ações do exterior MUST oferecer as lentes Preço e Negócio. A lente MUST mudar a ordem dos blocos e a aba inicial, e MUST NOT ocultar dados.

#### Scenario: Lente Negócio em ação
- **WHEN** o Raio-X de uma ação abre com a lente Negócio
- **THEN** a ordem é: quanto custa, preço-teto, quanto paga, o negócio em dez anos, qualidade
- **AND** o gráfico de preço continua disponível em outra aba

#### Scenario: Ativo sem lente
- **WHEN** o Raio-X é de renda fixa, Tesouro ou cripto
- **THEN** o seletor de lente não aparece

### Requirement: Origem do indicador
Cada bloco de fundamentos do Raio-X MUST informar a data da coleta e, quando conhecida, a fonte. Indicador indisponível MUST mostrar travessão e o motivo, nunca zero.

#### Scenario: Indicador indisponível
- **GIVEN** um indicador que a fonte não informa
- **WHEN** o bloco é exibido
- **THEN** o valor aparece como travessão, com o motivo
- **AND** o bloco continua dizendo de quando são os dados

### Requirement: Número mágico de fundo imobiliário
O Raio-X de fundo imobiliário MUST mostrar quantas cotas fazem o rendimento mensal comprar uma cota: 1.200 dividido pelo rendimento em 12 meses, em porcento, arredondado para cima, o que equivale ao preço da cota dividido pelo provento mensal médio. Com valores ocultos, a quantidade que falta e a proporção já alcançada MUST ficar cobertas.

#### Scenario: Menos de 12 meses de proventos
- **GIVEN** um fundo com menos de 12 meses de proventos conhecidos
- **WHEN** o bloco é exibido
- **THEN** o número não é calculado
- **AND** o bloco informa quantos meses faltam
