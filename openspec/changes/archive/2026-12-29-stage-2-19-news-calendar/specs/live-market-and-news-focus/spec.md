## ADDED Requirements

### Requirement: Cobertura das notícias e agenda de eventos
O feed e o calendário SHALL identificar cobertura por fonte e manter publicação, data do evento e coleta independentes.

#### Scenario: Uma notícia se repete em dois lotes ou um evento aparece sem data
- **WHEN** uma notícia se repete em dois lotes ou um evento aparece sem data
- **THEN** há um item por identidade, ausência explícita e acesso ao detalhe sem perder o filtro

#### Scenario: Todas as fontes de uma janela falham
- **WHEN** todas as fontes de uma janela falham
- **THEN** a API informa indisponibilidade e a tela oferece recuperação em vez de afirmar que não há eventos

#### Scenario: Separação de horários
- **WHEN** a manchete foi coletada hoje sem data editorial nem URL de origem
- **THEN** o horário de coleta não é exibido como publicação e não é oferecido link vazio
