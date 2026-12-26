## ADDED Requirements

### Requirement: Abertura do mercado sem consulta administrativa

O carregamento inicial de inteligência de mercado MUST consultar apenas macro, Tesouro e fluxo de investidores, preservando o carregamento independente de cada seção.

#### Scenario: Mercado aberto no Flutter
- **WHEN** a página solicita a carga inicial
- **THEN** nenhuma requisição de status ou envio de arquivo é feita
- **AND** o servidor continua lendo séries e eventos anteriormente materializados
