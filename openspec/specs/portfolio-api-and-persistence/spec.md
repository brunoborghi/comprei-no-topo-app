# portfolio-api-and-persistence Specification

## Purpose

Define a arquitetura em camadas da API `.NET 10`, a persistência server-side da carteira do investidor no Firestore nomeado (`/api/v1/portfolio/*`), a segregação entre dados compartilhados de sistema/mercado e dados privados do investidor, e o controle de acesso RBAC (`investor` vs `admin`).

## Requirements

### Requirement: Endpoints versionados semanticamente com compatibilidade retroativa
A API `.NET 10` MUST expor suas rotas agrupadas semanticamente sob `/api/v1/` (`health`, `auth`, `oauth`, `market`, `intelligence`, `portfolio`, `ai`, `admin`) e MUST manter aliases retrocompatíveis `/api/*` para os endpoints legados de saúde, autenticação, mercado e IA durante a transição dos clientes.

#### Scenario: Consulta via rota semântica v1 e alias legado
- **GIVEN** um investidor autenticado com Bearer JWT válido
- **WHEN** o cliente consulta `GET /api/v1/health` ou `GET /api/health` e `GET /api/v1/market/quotes` ou `GET /api/market/quotes`
- **THEN** ambos os caminhos retornam `200 OK` com payload compatível com `openspec/contracts/openapi.yaml`

#### Scenario: Isolamento de rotas de domínio na documentação OpenAPI
- **GIVEN** a API `.NET 10` em execução
- **WHEN** o documento `/openapi/v1.json` ou o sandbox `/scalar` é acessado
- **THEN** as rotas aparecem organizadas por domínio semântico (`Sistema`, `Autenticação`, `Mercado`, `Inteligência`, `Carteira`, `IA`, `Administração`)

### Requirement: Persistência server-side da carteira no Firestore nomeado
A API `.NET 10` MUST persistir e consultar os dados privados da carteira (`/users/{uid}/*`) exclusivamente no banco Firestore nomeado definido em `openspec/contracts/firestore-contract.json`, impondo isolamento estrito por `uid` do token autenticado (`ownerId == uid`).

#### Scenario: Leitura do snapshot consolidado da carteira
- **GIVEN** um investidor autenticado com transações e ativos persistidos em `/users/{uid}`
- **WHEN** o cliente chama `GET /api/v1/portfolio`
- **THEN** a API retorna `200 OK` com ativos, transações, produtos customizados, alertas, overrides e metas pertencentes exclusivamente ao `uid` do token

#### Scenario: Registro de transação e reconsolidação de posição
- **GIVEN** um investidor autenticado enviando uma transação válida (Compra, Venda, Aporte, Retirada, Dividendo, Rendimento, JCP ou Taxa/Corretagem)
- **WHEN** o cliente chama `POST /api/v1/portfolio/transactions`
- **THEN** a API persiste a transação com `ownerId == uid`, reconsolida quantidade, preço médio e saldo investido do ativo correspondente e retorna `201 Created`

#### Scenario: Remoção de transação e reconsolidação
- **GIVEN** uma transação existente pertencente ao `uid` autenticado
- **WHEN** o cliente chama `DELETE /api/v1/portfolio/transactions/{id}`
- **THEN** a API remove a transação, reconsolida os ativos afetados e retorna `200 OK` com o resumo atualizado

#### Scenario: Atualização de metas de alocação por classe
- **GIVEN** um investidor autenticado enviando um mapa de metas percentuais por `AssetClass`
- **WHEN** o cliente chama `PUT /api/v1/portfolio/targets`
- **THEN** a API valida o intervalo numérico, persiste `classTargets` em `/users/{uid}` e retorna `200 OK`

### Requirement: Importação, exportação e limpeza segura da carteira via API
A API `.NET 10` MUST fornecer operações server-side para importar transações com deduplicação, exportar a carteira em formato canônico (JSON ou CSV) e zerar a carteira do investidor mediante confirmação explícita retornando backup prévio.

#### Scenario: Importação em lote com deduplicação
- **GIVEN** um lote de transações contendo itens novos e itens já existentes na carteira do investidor
- **WHEN** o cliente chama `POST /api/v1/portfolio/import`
- **THEN** a API descarta duplicatas determinísticas, persiste apenas as transações inéditas, reconsolida os ativos e retorna contagens de importados e ignorados

#### Scenario: Exportação canônica da carteira
- **GIVEN** um investidor autenticado com dados na carteira
- **WHEN** o cliente chama `GET /api/v1/portfolio/export?format=json` ou `format=csv`
- **THEN** a API retorna o snapshot completo da carteira no formato solicitado pronto para backup ou reimportação

#### Scenario: Limpeza segura da carteira com backup prévio
- **GIVEN** um investidor autenticado chamando `POST /api/v1/portfolio/reset` com `confirmPhrase: "ZERAR"`
- **WHEN** a requisição é processada
- **THEN** a API captura o snapshot completo de backup, remove todas as coleções da carteira do usuário (`assets`, `transactions`, `customProducts`, `corporateEventOverrides`) e retorna `200 OK` contendo o backup gerado e a contagem de registros removidos

#### Scenario: Recusa de limpeza sem frase de confirmação válida
- **GIVEN** uma chamada a `POST /api/v1/portfolio/reset` com `confirmPhrase` ausente ou diferente de `"ZERAR"`
- **WHEN** a requisição é validada
- **THEN** a API retorna `400 Bad Request` e nenhum dado da carteira é removido

### Requirement: Segregação entre dados compartilhados de sistema/mercado e dados privados do usuário
O sistema MUST armazenar dados públicos compartilhados de sistema e mercado nas coleções globais (`/system/config`, `/market/snapshots/{snapshotKey}`, `/market/catalog/{ticker}`, `/market/financials/{ticker}`), mantendo `/users/{uid}/*` estritamente restrito aos dados pessoais da carteira do investidor.

#### Scenario: Leitura de snapshots globais compartilhados por qualquer investidor autenticado
- **GIVEN** snapshots de mercado (`macro`, `treasury`, `investor_flow`) persistidos em `/market/snapshots/{snapshotKey}`
- **WHEN** qualquer investidor autenticado consulta `GET /api/v1/intelligence/macro`, `treasury` ou `investor-flow`
- **THEN** a API serve os dados compartilhados sem duplicar documentos dentro de `/users/{uid}`

#### Scenario: Bloqueio de escrita direta do cliente em coleções globais
- **GIVEN** as regras de segurança do Firestore para `/market/**` e `/system/**`
- **WHEN** um cliente autenticado tenta gravar diretamente nessas coleções via SDK cliente
- **THEN** a escrita é negada, permitindo alterações apenas por meio da API `.NET 10`

### Requirement: Controle de acesso RBAC para administração de dados de mercado
A API `.NET 10` MUST distinguir as roles `investor` e `admin`, expondo `roles` e `isAdmin` em `GET /api/v1/auth/me` e restringindo toda operação de inserção/atualização de dados compartilhados de mercado (`/api/v1/admin/*` e rota legada `POST /api/market/dumps/ingest`) exclusivamente a usuários com role `admin`.

#### Scenario: Investidor comum tenta ingerir dump ou atualizar dados compartilhados
- **GIVEN** um investidor autenticado cujo e-mail não consta em `ADMIN_EMAILS` nem possui claim `role: admin`
- **WHEN** ele chama `POST /api/v1/admin/market/dumps/ingest`, `POST /api/v1/admin/market/snapshots/refresh` ou `POST /api/market/dumps/ingest`
- **THEN** a API rejeita a requisição com `403 Forbidden`

#### Scenario: Administrador autenticado insere dados compartilhados de mercado
- **GIVEN** um usuário autenticado cujo e-mail consta em `ADMIN_EMAILS` (ou possui claim `role: admin`)
- **WHEN** ele consulta `GET /api/v1/auth/me` e executa `POST /api/v1/admin/market/dumps/ingest` ou `POST /api/v1/admin/market/snapshots/refresh`
- **THEN** `/api/v1/auth/me` retorna `isAdmin: true` com `roles` contendo `"admin"` e a operação administrativa persiste os dados compartilhados no escopo global `/market/*` com status `200 OK`
