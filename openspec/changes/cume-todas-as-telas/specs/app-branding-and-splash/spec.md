## ADDED Requirements

### Requirement: Boas-vindas com o movimento do sistema
As boas-vindas MUST usar as durações e as curvas de `CntMotion`. A pessoa MUST poder pular as boas-vindas pelo teclado. Com movimento reduzido, as boas-vindas MUST aparecer prontas.

#### Scenario: Pular pelo teclado
- **WHEN** as boas-vindas estão na tela e a pessoa pressiona Esc, Enter ou Espaço
- **THEN** as boas-vindas fecham e o foco vai para a primeira ação da tela

#### Scenario: Movimento reduzido
- **WHEN** as boas-vindas aparecem com movimento reduzido ligado
- **THEN** o conteúdo aparece pronto, sem animação
