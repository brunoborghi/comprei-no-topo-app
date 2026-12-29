# Delta: dados-de-mercado-public-and-dumps

## ADDED Requirements

### Requirement: Conferência de fechamentos dos EUA
A API SHALL poder conferir os fechamentos em dólar com uma segunda fonte e SHALL guardar só o resultado da comparação. MUST NOT guardar, exibir ou enviar a ferramenta de IA o preço da fonte de conferência.

#### Scenario: Fechamento divergente
- **GIVEN** um fechamento guardado que difere em mais de US$ 0,01 da barra consolidada
- **WHEN** a conferência do pregão roda
- **THEN** o ativo é listado como divergente, sem o preço da segunda fonte
- **AND** o fechamento guardado não muda

#### Scenario: Consolidado recusado
- **GIVEN** uma conta sem acesso à barra consolidada
- **WHEN** a conferência roda
- **THEN** o resultado é indisponível e a API não usa a IEX no lugar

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
