# Spec Delta: dados-de-mercado-public-and-dumps

## ADDED Requirements

### Requirement: Tesouro sem valores ilustrativos
A aba de Tesouro SHALL mostrar só títulos vindos de fonte. Sem títulos, SHALL mostrar o estado vazio com o motivo informado pela API.

#### Scenario: Sem fonte
- **WHEN** a API devolve a lista de títulos vazia, com o motivo
- **THEN** a aba mostra o estado vazio com esse motivo
- **AND** nenhum título de referência é mostrado
- **AND** com a coleta desligada, a aba não oferece nova tentativa

#### Scenario: Reserva
- **WHEN** a API devolve títulos com origem `brapi`
- **THEN** os títulos aparecem com a data de referência, como os da fonte oficial
