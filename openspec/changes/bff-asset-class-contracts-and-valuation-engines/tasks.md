# Tasks: Contratos BFF por Classe de Ativo e Motores de Valuação

## 1. Backend .NET 10 — Contrato `AssetDisplayProfile`, Multi-Moeda e Campos Bruto/Líquido

- [x] 1.1 Adicionar `AssetDisplayProfile`, `DailyChangePct`, `InvestedNative`, `BalanceNative`, `GrossProfitBrl`, `GrossProfitPct`, `EstimatedIrRatePct`, `EstimatedIrBrl`, `NetBalanceBrl`, `NetProfitBrl` e `NetProfitPct` em `CompreiNoTopo.Domain/Entities/PortfolioEntities.cs` e criar fábrica determinística `AssetDisplayProfileResolver.ForAssetClass(string assetClass)` cobrindo `equities_br`, `fii`, `equities_intl`, `etf`, `fixed_income`, `treasury` e `crypto`; verificar com testes unitários em `CompreiNoTopo.Tests/Domain/` cobrindo todos os 7 perfis.
- [x] 1.2 Atualizar `FirestorePortfolioRepository.cs` para serializar e hidratar os novos campos em `/users/{uid}/assets/{assetId}` mantendo compatibilidade retroativa com documentos existentes; verificar com teste unitário/build (`dotnet test`).
- [x] 1.3 Adicionar `bool ClearManualBalance = false` em `UpdateAssetValuationRequest` (`PortfolioDtos.cs`) e atualizar `UpdateAssetValuationUseCase` (`PortfolioUseCases.cs`) para limpar `ManualBalanceBrl = null` quando `ClearManualBalance == true`, recalculando imediatamente pela curva composta; verificar com teste unitário no `CompreiNoTopo.Tests/Application/`.

## 2. Backend .NET 10 — Motor Histórico de Renda Fixa/Previdência (BCB SGS 12/433) e IR Regressivo

- [x] 2.1 Evoluir `TreasuryPriceService.cs` (ou novo serviço `BcbHistoricalRatesService` injetado via `ITreasuryPriceProvider`) para buscar e cachear as séries históricas oficiais do Banco Central: CDI diário (`bcdata.sgs.12`) e IPCA mensal (`bcdata.sgs.433`) com fallback gracioso para a taxa de referência anual; verificar com testes unitários de parsing e fallback.
- [x] 2.2 Refatorar `FixedIncomeYieldEngine.cs` para capitalizar aportes e resgates cronologicamente usando a série diária real do BCB (que já exclui feriados ANBIMA), suportar cálculo por lotes para estimar o IR regressivo (22,5% / 20% / 17,5% / 15%, com isenção 0% para LCI/LCA/CRI/CRA) e retornar saldo e rendimento **Bruto** e **Líquido**; verificar com testes unitários cobrindo `100% CDI`, `120% CDI`, `IPCA+`, `Prefixado`, resgates parciais e títulos isentos.
- [x] 2.3 Integrar o novo retorno bruto/líquido no `PortfolioConsolidationEngine.cs` tanto para `Renda Fixa` quanto para `Previdência / Outros` (quando `yieldCurve != null` e `manualBalanceBrl == null`), garantindo que `Renda Fixa` e `Previdência / Outros` com curva apliquem juros compostos globais sobre todas as movimentações; verificar com testes unitários em `PortfolioConsolidationEngineTests` (incluindo cenário `PREV-IFM-B3` com 76 aportes e `RDB-NU-*`).

## 3. Backend .NET 10 — PU Resiliente do Tesouro Direto, Stocks USD/BRL e `DailyChangePct`

- [x] 3.1 Evoluir `TreasuryPriceService.cs` para consumir o dataset oficial do **Tesouro Transparente (CKAN — `PrecoTaxaTesouroDireto.csv`)** em leitura stream (mantendo apenas a data mais recente por título/vencimento) como fonte resiliente junto ao `treasurybondsinfo.json`, persistindo o mapa no `ISharedMarketRepository` (`/market/snapshots/treasury`) e normalizando aliases (incluindo `TESOURO-IPCA45`, `TESOURO-IPCA-2045`, `TESOURO-SELIC29`); verificar com testes unitários cobrindo `TESOURO-IPCA45` e títulos encerrados para compra.
- [x] 3.2 Corrigir a consolidação multi-moeda (`USD` vs `BRL`) em `PortfolioConsolidationEngine.cs` e `ReconcilePortfolioUseCase.cs` para manter `AvgPrice`, `CurrentPrice`, `InvestedNative` e `BalanceNative` em moeda nativa (`USD`) e calcular `InvestedBrl`, `BalanceBrl` e `ProfitPct` na mesma base cambial (eliminando a distorção BRL/USD como `+699,57%`), além de preencher `DailyChangePct` a partir do `ILiveQuoteProvider` para ativos listados; verificar com testes unitários reproduzindo o caso `IRS` (`184.39` ações, `PM US$ 8.31`, `Atual US$ 11.76`, `FX 5.65`).
- [x] 3.3 Executar `dotnet test` na solução `CompreiNoTopo.sln` e confirmar 100% dos testes verdes com zero warnings novos.

## 4. Contratos OpenSpec (`openapi.yaml` e `firestore-contract.json`)

- [x] 4.1 Atualizar `openspec/contracts/openapi.yaml` e `openspec/contracts/firestore-contract.json` documentando `displayProfile`, campos nativos/BRL, campos bruto/líquido de IR, `dailyChangePct` e `clearManualBalance` em `PUT /api/v1/portfolio/assets/{ticker}/valuation`; verificar integridade sintática YAML/JSON.

## 5. Flutter App — Modelos BFF e `SecurityRaioXPane` Declarativo

- [x] 5.1 Criar `AssetDisplayProfileEntity` e atualizar `PortfolioAssetEntity` e `PortfolioAssetModel` (`fromJson`/`fromFirestore`/`toFirestore`) em `lib/features/portfolio/` para mapear `displayProfile`, `dailyChangePct`, `investedNative`, `balanceNative`, `grossProfitBrl`, `grossProfitPct`, `estimatedIrRatePct`, `estimatedIrBrl`, `netBalanceBrl`, `netProfitBrl`, `netProfitPct` e `manualBalanceBrl`, além de enviar `clearManualBalance` no `PortfolioAssetValuationUpdated` / datasource; verificar com testes unitários de serialização/desserialização.
- [x] 5.2 Refatorar `SecurityRaioXPane` (`lib/features/assets/presentation/widgets/security_raiox_pane.dart`) para renderizar cabeçalho, strip de posição e abas exclusivamente a partir de `asset.displayProfile`:
  - Remover fallbacks inventados no cliente (`dy = 5.5%`, `lpa = price / 9.2`, `vpa = price / 1.38`, `Score` em classes não elegíveis).
  - Mover a variação diária (`dailyChangePct`) para o cabeçalho ao lado do preço principal (quando `hasDailyChange == true`) e removê-la do card `Preço médio vs Atual`.
  - Formatar `PM`, `Atual`, `Saldo Nativo` e `Custo Nativo` respeitando `asset.currency` (`US$` para Stocks EUA, `R$` para BRL) exibindo o câmbio aplicado.
  - Exibir o strip específico de `fixed_income` (Saldo Bruto + Saldo Líquido estimado, Valor Aplicado, Rendimento Bruto e Líquido em `R$` e `%`, Curva — sem `Qtd.` e sem `PM`), `treasury` (PU Médio vs PU Atual, Cotas, Saldo Bruto/Líquido, Rendimento), `etf` e `crypto` (enxutos, sem Valuation/Checklist/DRE/IA).
  - Corrigir `_openValuationEditor` para abrir o campo "Saldo atual manual" **vazio** quando `asset.manualBalanceBrl == null` e enviar `clearManualBalance: true` ao salvar com o campo vazio.
  - Verificar com testes de widget em `test/features/assets/` cobrindo os perfis `fixed_income`, `treasury`, `crypto`, `etf`, `equities_intl` (USD) e `equities_br` (variação diária no header).

## 6. Verificação Integrada

- [x] 6.1 Executar `flutter analyze` (0 erros/warnings) e `flutter test` (100% verde) em `comprei-no-topo-app`, e `dotnet test` (100% verde) em `comprei-no-topo-api`.
- [ ] 6.2 Validar contra os cenários reais da carteira após reconciliação (`POST /api/v1/portfolio/reconcile`): `RDB-NU-*` (curva histórica BCB + bruto/líquido), `PREV-IFM-B3` (curva sem saldo manual travado), `TESOURO-IPCA45` (PU real != PM), `IRS` (US$ vs R$ e retorno coerente) e variação diária no header de Renda Variável.
