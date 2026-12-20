# Tasks

## 1. Contratos OpenSpec (Firestore v1.3.0 & OpenAPI v1)

- [x] 1.1 Atualizar `openspec/contracts/firestore-contract.json` (v1.3.0) adicionando o escopo global compartilhado (`/system/config`, `/market/snapshots/{snapshotKey}`, `/market/catalog/{ticker}`, `/market/financials/{ticker}`) separado de `/users/{userId}/*`; validar JSON válido
- [x] 1.2 Atualizar `openspec/contracts/openapi.yaml` documentando as rotas versionadas `/api/v1/*` (incluindo `/api/v1/portfolio/*` e `/api/v1/admin/*`) e os campos `roles` / `isAdmin` em `/api/v1/auth/me`; validar sintaxe YAML

## 2. Solução Clean Architecture `.NET 10` (`Domain` + `Application` + `Tests`)

- [x] 2.1 Criar branch `feat/dotnet10-clean-arch-portfolio-api` em `comprei-no-topo-api`, estruturar `CompreiNoTopo.sln` com os projetos `src/CompreiNoTopo.Domain`, `src/CompreiNoTopo.Application`, `src/CompreiNoTopo.Infrastructure`, `src/CompreiNoTopo.Api` e `tests/CompreiNoTopo.Tests`, e verificar todas as referências entre projetos (sem violações de dependência)
- [x] 2.2 Implementar em `CompreiNoTopo.Domain` as entidades de carteira e mercado compartilhado (`PortfolioAsset`, `PortfolioTransaction`, `CustomProduct`, `PriceAlert`, `CorporateEventOverride`, `PortfolioSnapshot`, `SharedMarketSnapshot`), enums e `PortfolioConsolidationEngine` (cálculo de PM, saldos, deduplicação determinística e sanitização de DocId); adicionar testes xUnit correspondentes em `CompreiNoTopo.Tests`
- [x] 2.3 Implementar em `CompreiNoTopo.Application` as interfaces (`IPortfolioRepository`, `ISharedMarketRepository`, serviços de mercado/IA/auth), DTOs segregados por domínio e os UseCases de Carteira (`GetPortfolio`, `AddTransaction`, `DeleteTransaction`, `UpdateClassTargets`, `ImportPortfolio`, `ExportPortfolio`, `ResetPortfolio` com validação de `confirmPhrase == "ZERAR"`) e Admin (`IngestMarketDump`, `RefreshMarketSnapshots`, `GetAdminSystemStatus`); adicionar testes xUnit em `CompreiNoTopo.Tests` cobrindo UseCases com repositórios fake

## 3. Camada `Infrastructure` (Firestore Nomeado + Serviços Existentes)

- [x] 3.1 Implementar `FirestoreDbFactory` (`Google.Cloud.Firestore` com `ProjectId = manifest-camera-vlhpf` e `DatabaseId` nomeado via `FIRESTORE_DATABASE_ID`), `FirestorePortfolioRepository` (isolamento estrito `ownerId == uid`) e `FirestoreSharedMarketRepository` (`/market/*` e `/system/*`), com degradação limpa (`503`) quando ADC não estiver disponível localmente
- [x] 3.2 Migrar os serviços existentes (`MarketProxyService`, `DadosDeMercadoService`, `NewsAndLogoService`, `GeminiAiService`, `OAuthPkceService` com suporte a `ADMIN_EMAILS` / `IsAdminEmail` e `GetRolesForUser`) para `CompreiNoTopo.Infrastructure`, preservando 100% do comportamento e adicionando testes xUnit para RBAC (`investor` vs `admin`)

## 4. Camada `Api` (Minimal APIs Modularizadas + RBAC + Infra/CI)

- [x] 4.1 Refatorar `CompreiNoTopo.Api` com `Program.cs` enxuto, `Extensions/` (`AuthExtensions` incluindo policy `AdminInvestor`, `CorsExtensions`, `OpenApiExtensions`, `RateLimitExtensions`) e `Endpoints/` (`SystemEndpoints`, `AuthEndpoints`, `MarketEndpoints`, `IntelligenceEndpoints`, `PortfolioEndpoints`, `AiEndpoints`, `AdminEndpoints`) sob `/api/v1/*` com aliases retrocompatíveis `/api/*` e `POST /api/market/dumps/ingest` protegido por `AdminInvestor`
- [x] 4.2 Atualizar `Dockerfile` (multi-stage build com `CompreiNoTopo.sln`), `.github/workflows/deploy-cloudrun.yml` (incluir `ADMIN_EMAILS` e `FIRESTORE_DATABASE_ID`), `.github/workflows/ci-pr.yml` e `README.md` (documentando `gcloud` cross-project IAM `roles/datastore.user` em `manifest-camera-vlhpf` e regras `firestore.rules` para `/market/**` e `/system/**`); validar sintaxe YAML

## 5. Verificação Integrada & Pull Request

- [x] 5.1 Executar `flutter analyze --no-pub` e `flutter test --no-pub` em `comprei-no-topo-app` (garantindo zero regressão nos contratos), revisar `git status` nos dois repositórios e abrir Pull Request em `comprei-no-topo-api` validando `CI (.NET 10 Build & Test)` verde (`dotnet build` + `dotnet test`)

## Workflow follow-up

- Conceder `roles/datastore.user` no projeto `manifest-camera-vlhpf` para a Service Account de runtime do Cloud Run e cadastrar `ADMIN_EMAILS` nos Secrets/Variables de `comprei-no-topo-api`.
- Fazer merge do PR após `CI (.NET 10 Build & Test)` ficar verde e arquivar a change (`openspec-archive-change dotnet10-clean-architecture-and-portfolio-api`).
