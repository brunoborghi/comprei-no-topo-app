# Spec Delta: auth-and-sync

## ADDED Requirements

### Requirement: Preferências de acessibilidade no perfil
O perfil do usuário MUST persistir `textScale`, `highContrast` e `reduceMotion`, junto com `theme`, `density` e `startMasked`. Campos ausentes em documento antigo MUST hidratar com default: `textScale=100`, `highContrast=false`, `reduceMotion=false`. A gravação MUST ser imediata no dispositivo e, com sessão autenticada, MUST sincronizar no `/users/{uid}` do Firestore nomeado.

#### Scenario: Documento antigo abre com defaults
- **GIVEN** um `/users/{uid}` sem `textScale`, `highContrast` e `reduceMotion`
- **WHEN** a sessão autentica e hidrata o perfil
- **THEN** o app aplica texto `100`, alto contraste desligado e reduzir movimento desligado
- **AND** tema, densidade e `startMasked` existentes continuam valendo

#### Scenario: Preferência de texto sincroniza em outro dispositivo
- **GIVEN** o usuário autenticado altera o tamanho de texto para `150` no dispositivo A
- **WHEN** a mesma conta hidrata o perfil no dispositivo B
- **THEN** o dispositivo B aplica escala de texto `150`, respeitando ainda o máximo com a escala do sistema
