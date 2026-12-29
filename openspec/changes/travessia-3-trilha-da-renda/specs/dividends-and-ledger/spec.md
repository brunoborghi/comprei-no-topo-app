## ADDED Requirements

### Requirement: Próximo degrau da renda em Proventos
A página de Proventos MUST mostrar o próximo degrau da trilha da renda, com o rótulo e o progresso em percentual, quando houver um. O cartão MUST levar à aba Renda da Travessia e MUST NOT aparecer quando não há próximo degrau.

#### Scenario: Degrau em andamento
- **GIVEN** o próximo degrau "Mercado" em 25%
- **WHEN** a página de Proventos é exibida
- **THEN** o cartão mostra "Mercado" e 25%

#### Scenario: Todos os degraus cobertos
- **WHEN** todos os degraus estão cobertos
- **THEN** o cartão não aparece
