# Spec Delta: auth-and-sync

## ADDED Requirements

### Requirement: Organização das telas no perfil
O perfil do titular MUST guardar a organização das telas no campo `layout`, conforme `openspec/contracts/firestore-contract.json`. Ao entrar na conta, o valor do perfil MUST sobrepor a cópia do aparelho. Cada gravação MUST alterar só a superfície e a forma de tela organizadas, sem sobrescrever as demais. Um `layout` de versão desconhecida, ou com identificador que o app não conhece, MUST ser tratado como ausente naquele ponto e MUST NOT ser apagado pelo app.

#### Scenario: Entrada na conta
- **GIVEN** um perfil com organização gravada e um aparelho sem cópia
- **WHEN** a pessoa entra na conta
- **THEN** as telas abrem com a organização do perfil

#### Scenario: Gravações de aparelhos diferentes
- **GIVEN** a pessoa organizou a Visão geral no celular e, depois, Proventos no desktop
- **WHEN** os dois aparelhos sincronizam
- **THEN** o perfil guarda as duas organizações

#### Scenario: Versão desconhecida
- **GIVEN** um perfil com `layout` de versão que o app não conhece
- **WHEN** o app é aberto
- **THEN** as telas usam o padrão
- **AND** o campo do perfil continua como estava
