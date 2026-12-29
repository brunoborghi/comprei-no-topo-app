# Delta: risk-and-cerrado

## ADDED Requirements

### Requirement: Exposição por empresa através dos ETFs
Risco e Metas SHALL poder somar por empresa a posição direta e a parcela contida nos ETFs, mostrando os caminhos, a parte não identificada e a data mais antiga usada.

#### Scenario: Empresa por dois caminhos
- **GIVEN** 30% da carteira em VTI, com 7,14515% em NVIDIA, e 10% em NVDA
- **WHEN** o investidor escolhe "Por dentro dos ETFs"
- **THEN** a NVIDIA aparece com 12,14%, em dois caminhos

#### Scenario: Composição ausente
- **GIVEN** um ETF sem relatório disponível
- **WHEN** a exposição é calculada
- **THEN** o ETF fica como posição direta e a cobertura diminui

#### Scenario: Metas preservadas
- **GIVEN** qualquer visão escolhida
- **WHEN** metas e rebalanceamento são exibidos
- **THEN** os valores são os da visão direta

### Requirement: Carteira privada na consulta de composição
A API SHALL pedir a fornecedores só a composição pública de cada fundo e MUST NOT enviar peso, valor, quantidade ou titular.

#### Scenario: Consulta ao fornecedor
- **GIVEN** uma carteira com três ETFs
- **WHEN** a API busca as composições
- **THEN** cada chamada leva só o código do fundo e parâmetros públicos
