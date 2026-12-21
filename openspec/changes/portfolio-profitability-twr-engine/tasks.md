# Tasks: Motor de Rentabilidade (TWR / Método da Cota) vs Variação

## 1. Backend .NET 10 — Contratos de Domínio e TWR Diário em Renda Fixa/Previdência

- [x] 1.1 Adicionar `VariationPct`, `ProfitabilityPct`, `TotalDividendsBrl` e `ProfitabilityMethod` em `PortfolioAsset`, e adicionar `TotalVariationPct`, `TotalProfitabilityPct`, `ClassSummaries` (`AssetClassPerformanceSummary`) e `MonthlyProfitability` (`MonthlyProfitabilityPoint`) em `PortfolioConsolidatedSummary` (`CompreiNoTopo.Domain/Entities/PortfolioEntities.cs`); verificar compilação do domínio.
- [x] 1.2 Evoluir `FixedIncomeYieldEngine.ComputeDetailedAccrual` para calcular e retornar `TwrProfitabilityPct` (Método da Cota diário `Q_t` sobre a série BCB SGS 12/433 em todos os dias úteis com saldo `> 0`, imune a aportes e resgates); verificar com testes unitários cobrindo `RDB-NU-CLT` com múltiplos aportes/resgates mostrando `VariationPct ~3%` e `TwrProfitabilityPct ~67%`.

## 2. Backend .NET 10 — `PortfolioProfitabilityEngine`, Histórico PU Tesouro e Consolidado

- [x] 2.1 Estender `TreasuryPriceService.cs` (e `ITreasuryPriceProvider`) para extrair no mesmo stream do CSV Tesouro Transparente (CKAN) o mapa mensal de PU histórico (`Dictionary<string, IReadOnlyDictionary<string, double>>`) sem aumentar o uso de RAM; verificar com teste unitário em `CompreiNoTopo.Tests/`.
- [x] 2.2 Criar `CompreiNoTopo.Domain/Services/PortfolioProfitabilityEngine.cs` implementando: (a) TWR por subperíodos para Tesouro Direto usando histórico de PU; (b) Total Return (Modified Dietz + proventos) para Renda Variável e Cripto; (c) agregação `classSummaries` (`variationPct` e `profitabilityPct` por `AssetClass`); e (d) série `monthlyProfitability` (`portfolioTwrPct` vs `cdiTwrPct` acumulado da série BCB SGS 12); verificar com testes unitários cobrindo todas as classes e a carteira consolidada.
- [x] 2.3 Integrar `PortfolioProfitabilityEngine` em `PortfolioConsolidationEngine.cs` e `PortfolioUseCases.cs`, e atualizar `FirestorePortfolioRepository.cs` para persistir e hidratar os novos campos em `/users/{uid}/assets` e `/users/{uid}/consolidated/summary`; verificar com `dotnet build` e `dotnet vstest` 100% verdes.

## 3. Contratos OpenSpec (`openapi.yaml` e `firestore-contract.json`)

- [x] 3.1 Atualizar `openspec/contracts/openapi.yaml` e `openspec/contracts/firestore-contract.json` documentando `variationPct`, `profitabilityPct`, `totalDividendsBrl`, `profitabilityMethod`, `classSummaries` e `monthlyProfitability`; verificar integridade sintática.

## 4. Flutter App — Modelos BFF e Exibição Lado a Lado (`Var.` e `Rent.`)

- [x] 4.1 Atualizar `PortfolioAssetEntity`, `PortfolioAssetModel`, `PortfolioSnapshot`, `PortfolioApiDataSource` e `AssetClassSummaryService` para mapear e expor `variationPct`, `profitabilityPct`, `totalDividendsBrl`, `profitabilityMethod`, `classSummaries` e `monthlyProfitability` vindos do BFF; verificar com testes unitários de serialização.
- [x] 4.2 Atualizar `assets_page.dart` (cabeçalhos de grupo de classe e linhas de ativo) e `security_raiox_pane.dart` (faixa de posição/métricas) para exibir **Variação (`Var.`)** e **Rentabilidade (`Rent.`)** lado a lado estilo Investidor10 sem overflow em mobile ou desktop; verificar com testes de widget em `test/features/assets/`.
- [x] 4.3 Atualizar `overview_sections.dart` (`Visão Geral`) para exibir **Rentabilidade acumulada (TWR)** junto à **Variação** e renderizar a curva comparativa mensal **Carteira (TWR) vs CDI** usando `monthlyProfitability` do BFF; verificar com testes de widget/unitários.

## 5. Verificação Integrada

- [x] 5.1 Executar `dotnet build` + `dotnet vstest` (100% verde) em `comprei-no-topo-api`, e `flutter analyze --no-pub` (0 issues) + `flutter test --no-pub` (100% verde) em `comprei-no-topo-app`.
- [ ] 5.2 Validar após deploy e `POST /api/v1/portfolio/reconcile` contra a carteira real (`RDB-NU-CLT`, `RDB-NU-RESERVA`, `RDB-NU-FII`, `TESOURO-IPCA45`, Ações/FIIs e Visão Geral Carteira TWR vs CDI).
