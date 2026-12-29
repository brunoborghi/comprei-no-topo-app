# Delta: dados-de-mercado-public-and-dumps

## ADDED Requirements

### Requirement: Fonte de uso pessoal
A API SHALL usar dados da Alpaca só enquanto houver uma única conta autorizada, SHALL guardá-los em separado e MUST NOT enviá-los a ferramenta de IA.

#### Scenario: Segunda conta autorizada
- **GIVEN** a Alpaca ligada e uma segunda conta incluída na lista de acesso
- **WHEN** a API inicia
- **THEN** nenhuma leitura usa a Alpaca e o fechamento volta à fonte anterior

#### Scenario: Análise por IA
- **GIVEN** um ativo com fechamento da Alpaca
- **WHEN** o contexto da análise é montado
- **THEN** ele não contém preço vindo da Alpaca

### Requirement: Fechamento consolidado dos EUA
A API SHALL aceitar como fechamento da Alpaca só a barra diária consolidada e sem ajuste, e MUST NOT usar a IEX no lugar.

#### Scenario: Fechamento divergente em comparação
- **GIVEN** um fechamento guardado que difere em mais de US$ 0,01 da barra consolidada
- **WHEN** a comparação do pregão roda
- **THEN** o ativo é listado como divergente e o retorno não muda

#### Scenario: Consolidado recusado
- **GIVEN** uma conta sem acesso à barra consolidada
- **WHEN** a coleta roda
- **THEN** o dia fica sem dado da Alpaca e vale a fonte anterior

### Requirement: Cotação de uma só bolsa identificada
A API SHALL informar a bolsa quando a cotação vier de uma só, e MUST NOT usá-la para alerta ou fechamento.

#### Scenario: Falta no Yahoo
- **GIVEN** um papel dos EUA sem cotação no Yahoo e com negócio recente na IEX
- **WHEN** o cliente pede a cotação
- **THEN** ela vem com a bolsa IEX e a hora do negócio, sem elegibilidade para alerta

### Requirement: Fato da SEC com período e publicação
A API SHALL identificar formulário, unidade, período e data de publicação de cada fato da SEC, e MUST NOT somar trimestre com acumulado.

#### Scenario: Acumulado de nove meses
- **GIVEN** um 10-Q com o valor do trimestre e o acumulado de nove meses
- **WHEN** a API lê o relatório
- **THEN** os dois ficam identificados e só o do trimestre é tratado como trimestral

#### Scenario: Retificação posterior
- **GIVEN** uma retificação publicada depois da data da análise
- **WHEN** a análise daquela data é reproduzida
- **THEN** vale o fato publicado até a data
