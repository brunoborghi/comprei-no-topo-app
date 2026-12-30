## ADDED Requirements

### Requirement: Frase de abertura de Explorar
Buscar ativos e Fundos imobiliários MUST abrir com a contagem de ativos encontrados e a ordenação em uso. O Comparador MUST abrir com o ativo de maior Dividend Yield entre os comparados. Alertas de preço MUST abrir com a contagem de alertas ativos e disparados. Com a lista vazia, vale o estado vazio que a aba já tem.

#### Scenario: Busca com resultado
- **GIVEN** 9 ativos encontrados, ordenados por DY
- **WHEN** Buscar ativos é exibida
- **THEN** a frase informa 9 ativos e a ordenação por DY

#### Scenario: Filtro sem resultado
- **WHEN** nenhum ativo passa no filtro
- **THEN** a frase informa que não há ativo neste filtro

#### Scenario: Comparador vazio
- **WHEN** não há ativo na comparação
- **THEN** aparece o estado vazio atual, sem frase

### Requirement: Frase de abertura da Independência
Independência financeira MUST abrir com a frase que informa o ano de chegada à meta, no lugar do título "Prazo estimado". Com valores ocultos, o ano MUST sair da frase. A página MUST oferecer um caminho para a aba Renda da Travessia quando houver próximo degrau.

#### Scenario: Meta dentro do prazo
- **GIVEN** uma simulação que chega à meta em 2040
- **WHEN** a página é exibida
- **THEN** a frase informa a chegada em 2040

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** a página é exibida
- **THEN** a frase não informa o ano

### Requirement: Frase de abertura do Imposto de Renda
Imposto de Renda MUST abrir com uma frase que conta, no ano escolhido, os meses com DARF a pagar e os meses a conferir, sem valor em reais. Havendo mês com DARF a pagar, a página MUST oferecer um caminho até ele.

#### Scenario: Ano com pendência
- **GIVEN** 2025 com 1 mês com DARF a pagar e 1 a conferir
- **WHEN** a página é exibida
- **THEN** a frase informa os dois números e o ano

#### Scenario: Ano sem DARF
- **WHEN** nenhum mês do ano tem DARF a pagar
- **THEN** a frase informa que nenhum mês tem DARF a pagar
- **AND** o caminho não aparece
