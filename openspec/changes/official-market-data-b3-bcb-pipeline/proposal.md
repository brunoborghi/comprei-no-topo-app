# Proposal: Pipeline Oficial e Gratuito de Dados de Mercado (BCB PTAX + Proventos B3 + COTAHIST)

## Why

O motor de rentabilidade TWR do Comprei no Topo já alcançou precisão de ~99% para Renda Fixa, Previdência e Tesouro Direto usando fontes oficiais gratuitas (BCB SGS 12/433 e Tesouro Transparente CKAN), mas FIIs, Ações BR e Stocks EUA ainda divergem do Investidor10 por falta de dados históricos confiáveis: o plano gratuito da Brapi limita proventos/fundamentos a apenas 4 tickers de teste, e o Yahoo Finance omite grande parte dos rendimentos de FIIs B3 (`HGRU11`, `VISC11`, `MCCI11`), JCP de ações BR (`PETR4`, `BBSE3`, `UNIP6`) e falha em fechamentos históricos de vários papéis B3.

Para atingir paridade real com o Investidor10 com **custo mensal R\$ 0**, precisamos alimentar a camada compartilhada `/market/*` no Firestore com as **fontes primárias oficiais brasileiras** (BCB PTAX SGS 1, API pública de Proventos da B3 para Ações e FIIs, e arquivos oficiais B3 COTAHIST) sincronizadas assincronamente (1x/dia via endpoint administrativo / GitHub Actions), tornando o `POST /api/v1/portfolio/reconcile` instantâneo e 100% preciso.

## What Changes

- **Câmbio Histórico Oficial USD/BRL via BCB PTAX (`bcdata.sgs.1`):**
  - Substituir a dependência de `USDBRL=X` do Yahoo no TWR histórico de Stocks EUA pela série diária/mensal oficial da **PTAX do Banco Central (SGS 1)**, cacheada em memória e no Firestore (`/market/snapshots/ptax`).
- **Coletor Oficial de Proventos B3 (Ações BR + FIIs — custo R\$ 0):**
  - Integrar os endpoints públicos oficiais da B3 (`listedCompaniesProxy/CompanyCall/GetListedCashDividends` para Ações/BDRs e `fundsProxy/fundsCall/GetListedSupplementFunds` para FIIs) como fonte primária de dividendos, JCP e rendimentos mensais de FIIs no `MarketProxyService` / novo `B3OfficialMarketDataService`, persistindo em `market_corporate_events/{ticker}` no Firestore.
- **Coletor Oficial de Fechamentos Mensais B3 via COTAHIST (custo R\$ 0):**
  - Implementar parser streaming de arquivos oficiais **B3 COTAHIST (`COTAHIST_A{ANO}.ZIP` / `COTAHIST_D{DATA}.ZIP`)** para extrair o fechamento mensal oficial de todos os tickers B3 (Ações, FIIs, BDRs, ETFs) e persistir em `market_monthly_closes/{ticker}` no Firestore compartilhado.
- **Endpoint Administrativo de Sincronização + Job Diário Agendado (GitHub Actions):**
  - Expor `POST /api/v1/admin/market/sync-official` (protegido por RBAC `AdminInvestor` ou token de serviço/cron dedicado) para atualizar PTAX BCB, Proventos B3 e Fechamentos COTAHIST para os tickers informados (ou ativos da carteira), mais workflow agendado diário no GitHub Actions (21h BRT).
- **Consumo Instantâneo no `ReconcilePortfolioUseCase`:**
  - `ReconcilePortfolioUseCase` passa a ler proventos (`market_corporate_events/{ticker}`), fechamentos mensais (`market_monthly_closes/{ticker}`) e PTAX (`SGS 1`) diretamente do cache compartilhado Firestore, reduzindo drasticamente a latência e eliminando falhas/omissões do Yahoo para B3.

## Capabilities

### New Capabilities

*(Nenhuma nova capability top-level; estende a capability existente de API de carteira e dados compartilhados de mercado.)*

### Modified Capabilities

- `portfolio-api-and-persistence`: Adiciona ingestão oficial e gratuita de BCB PTAX (`SGS 1`), Proventos B3 (Ações e FIIs), Fechamentos Mensais B3 COTAHIST no Firestore compartilhado (`/market/*`) e endpoint administrativo `POST /api/v1/admin/market/sync-official` consumido pelo `ReconcilePortfolioUseCase`.

## Impact

- **Backend `.NET 10` (`comprei-no-topo-api`):**
  - `CompreiNoTopo.Infrastructure/Market/B3OfficialMarketDataService.cs` (novo serviço: parser streaming B3 COTAHIST + cliente público B3 de proventos de Ações e FIIs).
  - `CompreiNoTopo.Infrastructure/Market/TreasuryPriceService.cs` (adicionar `GetHistoricalMonthlyPtaxUsdBrlAsync` via BCB `bcdata.sgs.1`).
  - `CompreiNoTopo.Infrastructure/Persistence/Firestore/FirestoreSharedMarketRepository.cs` (persistência/leitura de `market_monthly_closes/{ticker}`).
  - `CompreiNoTopo.Infrastructure/Market/MarketProxyService.cs` (priorizar `B3OfficialMarketDataService` para proventos e fechamentos B3 antes de cair no Yahoo/Brapi).
  - `CompreiNoTopo.Application/UseCases/Portfolio/PortfolioUseCases.cs` (usar PTAX BCB + cache Firestore de proventos e fechamentos no `ReconcilePortfolioUseCase`).
  - `CompreiNoTopo.Api/Endpoints/AdminEndpoints.cs` (`POST /api/v1/admin/market/sync-official`).
  - `.github/workflows/sync-official-market-data.yml` (job diário 21h BRT chamando o sync oficial).
- **Contratos OpenSpec (`comprei-no-topo-app`):**
  - `openspec/contracts/openapi.yaml` e `openspec/contracts/firestore-contract.json` (coleção `market_monthly_closes` e endpoint `/api/v1/admin/market/sync-official`).
