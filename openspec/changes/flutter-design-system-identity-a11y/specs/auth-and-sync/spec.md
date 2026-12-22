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

#### Scenario: Regras aceitam os campos opcionais de acessibilidade
- **GIVEN** um `/users/{uid}` já existente, com ou sem `textScale`, `highContrast` e `reduceMotion`
- **WHEN** o cliente autenticado grava `textScale` em `{100, 115, 130, 150, 200}`, `highContrast` booleano ou `reduceMotion` booleano
- **THEN** as regras do Firestore nomeado aceitam a criação e a atualização desses campos
- **AND** documento antigo sem os campos continua válido na leitura

#### Scenario: Falha de nuvem preserva a preferência local
- **GIVEN** o usuário autenticado altera tamanho de texto, alto contraste ou reduzir movimento
- **WHEN** a gravação no Firestore falha
- **THEN** a preferência local permanece aplicada
- **AND** o app informa a falha sem reaplicar o perfil anterior da nuvem
