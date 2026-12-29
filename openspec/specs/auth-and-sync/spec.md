# Capability: Autenticação Google e Sincronização Cloud Firestore

## Purpose
Garante persistência a custo zero (Firebase Spark) com suporte offline-first e sincronização 1:1 entre o protótipo Web e o app Flutter (Android, iOS e Web) usando o mesmo projeto Firebase e banco Firestore nomeado.

## Requirements

### Requirement: Modo Visitante Local e Upgrade Transparente para Nuvem
The system MUST require Google sign-in before portfolio reads, Firestore access, or `/api/*` calls. There MUST be no guest mode. After authentication, allowlist and `GET /api/auth/me` continue to gate the workspace. Local data from an earlier session MAY migrate on the first successful login.

#### Scenario: Primeiro login com migração atômica
- GIVEN a user has local portfolio data and signs in with Google for the first time
- WHEN no document exists at `/users/{uid}` in the named Firestore database
- THEN the app MUST atomically migrate profile preferences, `assets`, `transactions`, `customProducts`, and `priceAlerts` in a batched write (`WriteBatch`)
- AND stamp every document with `ownerId: uid`, `createdAt`, and `updatedAt`.

#### Scenario: Login em novo dispositivo (Web <-> Flutter)
- GIVEN a user signs in with a Google account that already has `/users/{uid}` populated
- WHEN the auth state resolves
- THEN the app MUST hydrate profile, `assets`, `transactions`, `customProducts`, and `priceAlerts` using bounded reads (`where('ownerId', isEqualTo: uid)` + `limit`)
- AND recalculate portfolio weights deterministically.

#### Scenario: Visitante não entra na carteira
- **GIVEN** nenhuma sessão autenticada
- **WHEN** o app resolve o estado inicial
- **THEN** a pessoa permanece no login gate
- **AND** a interface não oferece modo visitante

### Requirement: Banco Firestore Nomeado Compartilhado
The Flutter client MUST initialize `FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '<firestoreDatabaseId>')` using the exact `databaseId` defined in `openspec/contracts/firestore-contract.json` rather than `(default)`.

#### Scenario: Isolamento de segurança por usuário
- GIVEN Firestore security rules require `request.auth.uid == userId` and `resource.data.ownerId == request.auth.uid`
- WHEN any CRUD operation executes
- THEN every document write MUST include `ownerId == currentUser.uid`, sanitized string lengths, and valid enum values matching `openspec/contracts/firestore-contract.json`.

### Requirement: Controle de Cota e Fallback de Erros
The system MUST prefer bounded reads and batched writes to stay comfortably inside Firebase Spark free-tier limits and MUST surface human-readable PT-BR error feedback if authentication or sync fails.

#### Scenario: Cancelamento de login ou erro de permissão
- GIVEN the user cancels Google Sign-In or encounters a Firestore permission error
- WHEN the exception is caught in the Data layer
- THEN the Domain/BLoC layer MUST emit a recoverable failure state without crashing or erasing local portfolio data.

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

### Requirement: Backup verificável, reset e restauração
Um reset SHALL exigir cópia íntegra, recuperável e vinculada à revisão e ao proprietário antes de excluir o primeiro documento.

#### Scenario: Há falha após o lote 400 de 850 documentos ou perda de resposta após conclusão
- **WHEN** há falha após o lote 400 de 850 documentos ou perda de resposta após conclusão
- **THEN** uma consulta recupera o estado e o backup validado permite concluir ou restaurar sem apagar outra carteira

#### Scenario: O manifesto está incompleto, vencido, pertence a outra conta ou diverge da revisão
- **WHEN** o manifesto está incompleto, vencido, pertence a outra conta ou diverge da revisão
- **THEN** nenhuma exclusão é iniciada e a interface explica o impedimento

#### Scenario: Backup maior do que o limite de leitura
- **WHEN** existem 5001 movimentos e o manifesto registra apenas 5000
- **THEN** o servidor rejeita o reset antes do primeiro delete e mantém alertas e perfil conforme o escopo acordado

### Requirement: Metas, notas, alertas e estado de sincronização
A sincronização SHALL preservar autoria e versão por carteira, aceitar somente alocação válida após arredondar e sinalizar conflitos e falhas parciais.

#### Scenario: Duas sessões editam o mesmo mapa e uma salva com revisão antiga
- **WHEN** duas sessões editam o mesmo mapa e uma salva com revisão antiga
- **THEN** a segunda recebe conflito com versão atual sem perda silenciosa e a soma inválida não é persistida

#### Scenario: Há login válido e o serviço de preferências falha
- **WHEN** há login válido e o serviço de preferências falha
- **THEN** a interface distingue acesso, leitura da carteira e última sincronização sem expor nota de outro proprietário

#### Scenario: Arredondamento e confirmação
- **WHEN** uma alocação passa antes de arredondar mas falha com a precisão homologada
- **THEN** servidor e cliente rejeitam o mesmo caso e preservam o mapa confirmado anterior
