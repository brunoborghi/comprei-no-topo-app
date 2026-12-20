# Design

## Context

Veja `proposal.md` para a motivação. Atualmente `comprei-no-topo-api` possui 7 arquivos `.cs` (~5.100 linhas) em um único projeto plano, sem testes unitários e sem persistência de carteira (que hoje só ocorre diretamente do Flutter para o Firestore). Além disso, `marketSnapshots` estava sob `/users/{uid}/marketSnapshots` e `POST /api/market/dumps/ingest` aceitava qualquer usuário allowlisted.

## Goals / Non-Goals

**Goals:**
- Estruturar `comprei-no-topo-api` como solução Clean Architecture `.NET 10` (`CompreiNoTopo.sln`) com fronteiras estritas de dependência e testes unitários xUnit executados no CI.
- Modularizar Minimal APIs em `/api/v1/*` com aliases retrocompatíveis `/api/*` para zero quebra no app Flutter em produção.
- Implementar persistência server-side da carteira (`/api/v1/portfolio/*`) e dos dados compartilhados (`/market/*`, `/system/*`) usando `Google.Cloud.Firestore` conectado ao banco nomeado `ai-studio-compreinotopo-d38a7977-39d6-49f9-a2bb-429b57ab36c8` (`manifest-camera-vlhpf`) via ADC.
- Introduzir RBAC (`investor` vs `admin`) protegendo `/api/v1/admin/*` e `POST /api/market/dumps/ingest`.
- Atualizar `openspec/contracts/firestore-contract.json` (v1.3.0) e `openspec/contracts/openapi.yaml`.

**Non-Goals:**
- Refatorar as telas ou o `PortfolioRemoteDataSource` do Flutter nesta onda (isso pertence à Onda 2 e Onda 3).
- Migrar o banco para PostgreSQL / Cloud SQL (decisão fechada pela Opção A: Firestore nomeado).
- Alterar regras de UI/design tokens no Flutter (sem impacto visual direto nesta onda; o suporte multiplataforma `<768px`, `768px–1199px` e `>=1200px` nos temas Dark/Light permanece intacto graças aos aliases `/api/*`).

## Decisions

### 1. Solução Clean Architecture em 5 projetos (`CompreiNoTopo.sln`)
- **Decisão**:
  - `src/CompreiNoTopo.Domain`: entidades puras (`PortfolioAsset`, `PortfolioTransaction`, `CustomProduct`, `PriceAlert`, `CorporateEventOverride`, `PortfolioSnapshot`, `MarketSnapshot`), enums alinhados 1:1 ao `firestore-contract.json`, e `PortfolioConsolidationEngine` (cálculo determinístico de preço médio, quantidade, custo investido, deduplicação de transações e sanitização de DocId). Zero pacotes NuGet externos.
  - `src/CompreiNoTopo.Application`: interfaces (`IPortfolioRepository`, `ISharedMarketRepository`, `IMarketProxyService`, `IDadosDeMercadoService`, `IGeminiAiService`, `INewsAndLogoService`, `IOAuthPkceService`), DTOs segregados por domínio e UseCases de Carteira (`GetPortfolioUseCase`, `AddTransactionUseCase`, `DeleteTransactionUseCase`, `UpdateClassTargetsUseCase`, `ImportPortfolioUseCase`, `ExportPortfolioUseCase`, `ResetPortfolioUseCase`) e Admin (`IngestMarketDumpUseCase`, `RefreshMarketSnapshotsUseCase`, `GetAdminSystemStatusUseCase`).
  - `src/CompreiNoTopo.Infrastructure`: `FirestoreDbFactory` + `FirestorePortfolioRepository` + `FirestoreSharedMarketRepository` (`Google.Cloud.Firestore`), além da migração limpa dos serviços existentes (`MarketProxyService`, `DadosDeMercadoService`, `NewsAndLogoService`, `GeminiAiService`, `OAuthPkceService`).
  - `src/CompreiNoTopo.Api`: `Program.cs` enxuto (~120 linhas), `Extensions/` (`AuthExtensions`, `CorsExtensions`, `OpenApiExtensions`, `RateLimitExtensions`) e `Endpoints/` (`SystemEndpoints`, `AuthEndpoints`, `MarketEndpoints`, `IntelligenceEndpoints`, `PortfolioEndpoints`, `AiEndpoints`, `AdminEndpoints`).
  - `tests/CompreiNoTopo.Tests`: suíte xUnit cobrindo `PortfolioConsolidationEngine` (PM, venda parcial/total, deduplicação, sanitização DocId), UseCases de Portfolio (`Reset` com/sem frase `"ZERAR"`, `Import` com duplicatas, `Export` JSON/CSV) e política RBAC (`IsAdminEmail` / `AdminInvestor`).
- **Alternativa considerada**: Manter projeto único com pastas. Rejeitada porque não impõe fronteiras de dependência em tempo de compilação nem facilita evolução orgânica.

### 2. Minimal APIs modularizadas + compatibilidade retroativa
- **Decisão**: Mapear cada módulo em `Endpoints/*Endpoints.cs` sob `/api/v1/*` e registrar aliases leves sob `/api/*` apontando para os mesmos handlers (evitando duplicação de lógica). A rota legada `POST /api/market/dumps/ingest` aponta para o handler de Admin exigindo `AdminInvestor`.
- **Alternativa considerada**: Controllers MVC (`[ApiController]`). Descartada por decisão do usuário (Minimal APIs são mais leves no `.NET 10` e preservam OpenAPI 3.1 + Scalar nativos).

### 3. Persistência Firestore Cross-Project via ADC (`Google.Cloud.Firestore`)
- **Decisão**: Usar `FirestoreDbBuilder { ProjectId = firebaseProjectId, DatabaseId = firestoreDatabaseId }.BuildAsync()` (com `DatabaseId` configurável via `FIRESTORE_DATABASE_ID`, default `ai-studio-compreinotopo-d38a7977-39d6-49f9-a2bb-429b57ab36c8`, e `ProjectId` via `FIREBASE_PROJECT_ID`, default `manifest-camera-vlhpf`).
  - Em Cloud Run (`comprei-no-topo-api`), a autenticação ocorre via Application Default Credentials (ADC) da Service Account de runtime, após conceder `roles/datastore.user` no projeto `manifest-camera-vlhpf`.
  - Quando a API roda localmente sem ADC configurado, o startup não quebra: operações de carteira retornam `503 Service Unavailable` com mensagem clara orientando `gcloud auth application-default login`.
- **Segregação de coleções**:
  - **Compartilhado**: `/system/config`, `/market/snapshots/{snapshotKey}`, `/market/catalog/{ticker}`, `/market/financials/{ticker}`.
  - **Privado**: `/users/{uid}` + subcoleções `assets`, `transactions`, `customProducts`, `priceAlerts`, `corporateEventOverrides` (sempre validando `ownerId == uid`).

### 4. RBAC `investor` vs `admin`
- **Decisão**: Ler `ADMIN_EMAILS` (CSV case-insensitive, default vazio — sem escalonamento acidental). O método `OAuthPkceService.IsAdminEmail(email)` + verificação opcional de claim `role == "admin"` alimenta a policy `AdminInvestor` (que também exige `AllowlistedInvestor`). `GET /api/v1/auth/me` (e `/api/auth/me`) passa a incluir `"roles": [...]` e `"isAdmin": true|false`.

## Risks / Trade-offs

- **[Permissão IAM cross-project ausente em produção]** → Documentar o comando exato `gcloud projects add-iam-policy-binding manifest-camera-vlhpf --member="serviceAccount:213953763714-compute@developer.gserviceaccount.com" --role="roles/datastore.user"` no `README.md` da API e validar `GET /api/v1/portfolio` após o deploy.
- **[SDK `.NET 10` ausente na máquina Windows local]** → Toda validação de compilação e execução dos testes xUnit (`dotnet build` + `dotnet test`) será validada diretamente pelo workflow `CI (.NET 10 Build & Test)` no Pull Request antes do merge na `main`!
- **[Dockerfile quebrando com múltiplos `.csproj`]** → Atualizar `Dockerfile` para copiar `CompreiNoTopo.sln` e todos os `.csproj` de `src/` antes do `dotnet restore`, mantendo a imagem final `aspnet:10.0-noble-chiseled`.

## Migration Plan

1. Trabalhar na branch `feat/dotnet10-clean-arch-portfolio-api` em `comprei-no-topo-api` e `feat/onda1-contracts-v1-3` em `comprei-no-topo-app`.
2. Estruturar `CompreiNoTopo.sln`, migrar serviços existentes, implementar Domain/Application/Infrastructure/Endpoints de Portfolio + Admin + Shared Market e escrever testes xUnit.
3. Atualizar `Dockerfile`, `deploy-cloudrun.yml` (incluir `ADMIN_EMAILS` e `FIRESTORE_DATABASE_ID`) e `README.md` (comando IAM cross-project).
4. Atualizar `openspec/contracts/firestore-contract.json` (v1.3.0) e `openspec/contracts/openapi.yaml`.
5. Abrir Pull Requests contra `main`, aguardar `CI (.NET 10 Build & Test)` e `CI (Flutter Analyze & Test)` ficarem verdes e fazer merge.
6. Conceder `roles/datastore.user` no projeto `manifest-camera-vlhpf` e cadastrar `ADMIN_EMAILS` no GitHub (`comprei-no-topo-api`).
7. **Rollback**: reverter revisão no Cloud Run ou reverter o PR na `main`.
