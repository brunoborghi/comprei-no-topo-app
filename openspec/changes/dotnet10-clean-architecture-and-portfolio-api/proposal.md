# Proposal

## Why

O backend `.NET 10` (`comprei-no-topo-api`) ainda está organizado como um projeto único plano de 7 arquivos (~5.100 linhas, com `Program.cs` de 924 linhas), sem camadas de Clean Architecture, sem testes automatizados e sem endpoints de persistência da carteira. Além disso, dados compartilhados de mercado (`marketSnapshots` e dumps CVM) ainda não têm segregação formal em relação aos dados privados do investidor, e a ingestão de dumps precisa ser restrita a usuários com role `admin`.

## What Changes

- **Refatoração Clean Architecture `.NET 10` (`CompreiNoTopo.sln`)**:
  - Reorganizar `comprei-no-topo-api` em 5 projetos: `CompreiNoTopo.Domain`, `CompreiNoTopo.Application`, `CompreiNoTopo.Infrastructure`, `CompreiNoTopo.Api` e `CompreiNoTopo.Tests` (xUnit).
  - Modularizar as Minimal APIs em grupos semânticos sob `/api/v1/*` (`System`, `Auth`, `Market`, `Intelligence`, `Portfolio`, `Ai`, `Admin`), mantendo aliases retrocompatíveis `/api/*` durante a transição.
- **Persistência server-side da carteira no Firestore nomeado (`/api/v1/portfolio/*`)**:
  - Integrar `Google.Cloud.Firestore` na camada `Infrastructure` conectado ao banco nomeado `ai-studio-compreinotopo-d38a7977-39d6-49f9-a2bb-429b57ab36c8` (`manifest-camera-vlhpf`) via ADC (cross-project IAM sem chaves JSON).
  - Expor `GET /api/v1/portfolio`, `POST /api/v1/portfolio/transactions`, `DELETE /api/v1/portfolio/transactions/{id}`, `PUT /api/v1/portfolio/targets`, `POST /api/v1/portfolio/import`, `GET /api/v1/portfolio/export` e `POST /api/v1/portfolio/reset` (com confirmação explícita e retorno de backup antes da limpeza).
- **Segregação de dados compartilhados (Sistema/Mercado) vs privados (Carteira) + RBAC `admin`**:
  - Separar coleções globais compartilhadas (`/system/config`, `/market/snapshots/{snapshotKey}`, `/market/catalog/{ticker}`, `/market/financials/{ticker}`) das subcoleções privadas do investidor (`/users/{uid}/*`).
  - Introduzir policy `AdminInvestor` baseada em `ADMIN_EMAILS` (e preparada para Firebase Custom Claim `role: admin`), expor `roles` e `isAdmin` em `GET /api/v1/auth/me` e restringir ingestão de dumps e curadoria de mercado à área `/api/v1/admin/*` (protegendo também a rota legada `POST /api/market/dumps/ingest`).
- **Atualização de contratos OpenSpec**:
  - Evoluir `openspec/contracts/firestore-contract.json` (v1.3.0) com o escopo global `/market/*` e `/system/*` e atualizar `openspec/contracts/openapi.yaml` com as rotas `/api/v1/*`.

## Capabilities

### New Capabilities
- `portfolio-api-and-persistence`: Arquitetura em camadas `.NET 10`, persistência server-side da carteira no Firestore (`/api/v1/portfolio/*`), segregação entre dados compartilhados de mercado/sistema e dados privados do investidor, e controle de acesso RBAC (`investor` vs `admin`).

### Modified Capabilities
<!-- Os contratos existentes de autenticação/mercado mantêm aliases retrocompatíveis `/api/*`; os novos comportamentos normativos de persistência, segregação de escopo e RBAC ficam concentrados em `portfolio-api-and-persistence`. -->

## Impact

- **Repositório `comprei-no-topo-api`**: reestruturação completa para `CompreiNoTopo.sln` (`src/` + `tests/`), `Dockerfile` atualizado para multi-project build, workflows `ci-pr.yml` e `deploy-cloudrun.yml` rodando `dotnet test` + env var `ADMIN_EMAILS`.
- **Repositório `comprei-no-topo-app`**: atualização dos contratos `openspec/contracts/firestore-contract.json` e `openspec/contracts/openapi.yaml` (integração da UI Flutter fica para a Onda 2).
- **Infraestrutura GCP**: concessão de `roles/datastore.user` no projeto `manifest-camera-vlhpf` para a Service Account de runtime do Cloud Run (`comprei-no-topo-api`) e cadastro de `ADMIN_EMAILS` no GitHub/Cloud Run.
