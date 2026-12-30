## MODIFIED Requirements

### Requirement: Independência financeira começa pela resposta
Independência financeira MUST abrir com a frase da chegada à meta e, em seguida, o patrimônio alvo e a renda passiva estimada, antes do gráfico e das premissas. O patrimônio alvo MUST NOT ser apresentado como o patrimônio atual da pessoa. As premissas MUST permanecer visíveis junto da projeção.

#### Scenario: Meta alcançável no horizonte
- **WHEN** a projeção alcança a meta dentro do horizonte
- **THEN** a frase informa o ano da chegada
- **AND** os indicadores iniciais mostram o patrimônio alvo com o percentual alcançado

#### Scenario: Meta fora do horizonte
- **WHEN** a projeção não alcança a meta no prazo escolhido
- **THEN** a frase informa que a chegada fica depois do último ano projetado

## ADDED Requirements

### Requirement: Frase de abertura de Explorar
Buscar ativos MUST abrir com a contagem de ativos encontrados e a ordenação em uso. Fundos imobiliários MUST abrir com a contagem de fundos e a ordenação e, com filtro e o total conhecido, MUST dizer de quantos. Alertas de preço MUST abrir com a contagem de todos os alertas e a dos disparados. Com a lista vazia, vale o estado vazio que a aba já tem.

#### Scenario: Busca com resultado
- **GIVEN** 9 ativos encontrados, ordenados por DY
- **WHEN** Buscar ativos é exibida
- **THEN** a frase informa 9 ativos e a ordenação por DY

#### Scenario: Filtro sem resultado
- **WHEN** nenhum ativo passa no filtro
- **THEN** a frase informa que não há ativo neste filtro

#### Scenario: Fundos com filtro
- **GIVEN** 40 fundos, 3 deles no filtro, ordenados por DY
- **WHEN** Fundos imobiliários é exibida
- **THEN** a frase informa 3 de 40 fundos e a ordenação por DY

#### Scenario: Alertas
- **GIVEN** 5 alertas, 1 deles disparado
- **WHEN** Alertas de preço é exibida
- **THEN** a frase informa 5 alertas e 1 disparado

### Requirement: Frase de abertura do Comparador
O Comparador MUST abrir com o ativo de maior Dividend Yield entre os que têm o dado, e MUST dizer quantos são quando falta o de algum. Com menos de dois, MUST NOT haver frase.

#### Scenario: Todos com DY
- **GIVEN** quatro ativos comparados, todos com DY
- **WHEN** o Comparador é exibido
- **THEN** a frase informa o maior DY entre os 4 comparados

#### Scenario: Comparador com ativo sem DY
- **GIVEN** quatro ativos comparados, três deles com DY
- **WHEN** o Comparador é exibido
- **THEN** a frase informa o maior DY entre os 3 com DY

#### Scenario: Comparador vazio
- **WHEN** não há ativo na comparação
- **THEN** aparece o estado vazio atual, sem frase

### Requirement: Frase de abertura da Independência
Independência financeira MUST abrir com a frase que informa o ano de chegada à meta, no lugar de "Prazo estimado", que MUST NOT aparecer na página. Com valores ocultos, a frase MUST NOT aparecer. A página MUST oferecer um caminho para a aba Renda da Travessia quando houver próximo degrau.

#### Scenario: Meta dentro do prazo
- **GIVEN** uma simulação que chega à meta em 2040
- **WHEN** a página é exibida
- **THEN** a frase informa a chegada em 2040

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** a página é exibida
- **THEN** não há frase de abertura
- **AND** nenhum texto informa o ano

### Requirement: Frase de abertura do Imposto de Renda
Imposto de Renda MUST abrir com uma frase que conta, no ano escolhido, os meses com DARF a pagar e os meses a conferir, sem valor em reais. Havendo mês com DARF a pagar, a página MUST oferecer um caminho até ele, a menos que o mês já esteja à vista.

#### Scenario: Ano com pendência
- **GIVEN** 2025 com 1 mês com DARF a pagar e 1 a conferir
- **WHEN** a página é exibida
- **THEN** a frase informa os dois números e o ano

#### Scenario: Ano sem DARF
- **WHEN** nenhum mês do ano tem DARF a pagar
- **THEN** a frase informa que nenhum mês tem DARF a pagar
- **AND** o caminho não aparece

#### Scenario: Mês com DARF já à vista
- **GIVEN** dezembro com DARF a pagar e selecionado
- **WHEN** a página é exibida
- **THEN** o caminho até dezembro não aparece
