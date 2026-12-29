# Tasks: Pipeline Oficial e Gratuito de Dados de Mercado (BCB PTAX + Proventos B3 + COTAHIST)

## 1. BCB PTAX (`SGS 1`) e Repositório Compartilhado de Fechamentos Mensais

- [x] 1.1 Adicionar `GetHistoricalMonthlyPtaxUsdBrlAsync(CancellationToken ct)` em `ITreasuryPriceProvider` e implementar em `TreasuryPriceService.cs` consumindo `https://api.bcb.gov.br/dados/serie/bcdata.sgs.1/dados` com cache de 12h e parser `ParseBcbMonthlyLastValueSeries`; verificar com teste unitário.
- [x] 1.2 Adicionar `GetCachedMonthlyClosesAsync` e `SaveCachedMonthlyClosesAsync` (coleção `market_monthly_closes/{ticker}`) em `ISharedMarketRepository` e `FirestoreSharedMarketRepository.cs`; verificar compilação e compatibilidade com fakes de teste.

## 2. Serviço Oficial B3 (`B3OfficialMarketDataService`: COTAHIST + Proventos Ações e FIIs)

- [x] 2.1 Criar `CompreiNoTopo.Infrastructure/Market/B3OfficialMarketDataService.cs` com parser streaming do layout posicional oficial **B3 COTAHIST** (`ParseCotahistStream` extraindo o fechamento do último pregão de cada mês `yyyy-MM` por ticker para Ações, FIIs, BDRs e ETFs); verificar com testes unitários usando linhas reais no formato posicional de 245 bytes da B3.
- [x] 2.2 Implementar no `B3OfficialMarketDataService` a coleta oficial gratuita de proventos B3 para **FIIs** (`fundsProxy/fundsCall/GetListedSupplementFunds`) e **Ações BR** (`listedCompaniesProxy/CompanyCall/GetListedCashDividends` / `GetListedSupplementCompany`) com parsers unit-testáveis para `cashDividends` e `stockDividends`; verificar com testes unitários cobrindo `HGRU11` (FII) e `PETR4`/`BBSE3` (Ações + JCP).

## 3. Integração no `MarketProxyService`, `ReconcilePortfolioUseCase` e Endpoint Admin Sync

- [x] 3.1 Registrar `B3OfficialMarketDataService` no DI (`ServiceCollectionExtensions.cs`) e integrá-lo no `MarketProxyService.cs` para: (a) mesclar proventos oficiais B3 em `GetCorporateEventsAsync` (persistidos em `market_corporate_events/{ticker}`); e (b) priorizar `market_monthly_closes/{ticker}` do Firestore em `GetMonthlyClosesBatchAsync` antes de recorrer ao Yahoo.
- [x] 3.2 Atualizar `ReconcilePortfolioUseCase` (`PortfolioUseCases.cs`) para usar `GetHistoricalMonthlyPtaxUsdBrlAsync` (BCB PTAX SGS 1) como fonte primária de `MonthlyUsdBrl` (com fallback para `USDBRL=X`) e aproveitar os caches Firestore de proventos e fechamentos mensais; verificar com `dotnet build` e `dotnet vstest` 100% verdes.
- [x] 3.3 Adicionar `POST /api/v1/admin/market/sync-official` em `AdminEndpoints.cs` (aceitando role `admin` ou header `X-Sync-Secret` para automação) e criar workflow agendado `.github/workflows/sync-official-market-data.yml` (21h BRT) no `comprei-no-topo-api`.

## 4. Contratos OpenSpec e Verificação

- [x] 4.1 Atualizar `openspec/contracts/openapi.yaml` e `openspec/contracts/firestore-contract.json` com `market_monthly_closes` e `POST /api/v1/admin/market/sync-official`.
- [ ] 4.2 Executar `dotnet build` + `dotnet vstest` (100% verde) em `comprei-no-topo-api` e validar sincronização oficial + reconciliação na carteira real (`HGRU11`, `VISC11`, `MCCI11`, `PETR4`, `BBSE3`, `UNIP6`, `GOOG`, `IRS`).
