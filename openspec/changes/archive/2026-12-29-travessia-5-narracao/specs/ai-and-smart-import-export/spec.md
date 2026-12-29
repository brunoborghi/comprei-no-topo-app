## ADDED Requirements

### Requirement: Boletim com a nota da Travessia
O cartão do boletim de mercado MUST mostrar a seção "Sua travessia" quando a resposta trouxer uma nota válida, e MUST omitir a seção quando não houver nota. A ausência ou a invalidez da nota MUST NOT ser tratada como falha do boletim.

#### Scenario: Boletim com nota válida
- **GIVEN** uma resposta do boletim com uma nota válida
- **WHEN** o cartão é exibido
- **THEN** a seção "Sua travessia" aparece depois do impacto na carteira

#### Scenario: Boletim sem nota
- **GIVEN** uma resposta do boletim sem nota
- **WHEN** o cartão é exibido
- **THEN** o cartão aparece como hoje, sem a seção
