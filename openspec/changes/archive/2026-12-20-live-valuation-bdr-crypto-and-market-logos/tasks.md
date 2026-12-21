# Tasks

## 1. Enriquecimento de Cotações Ao Vivo no `Reconcile` da API `.NET 10` (`comprei-no-topo-api`)

- [x] 1.1 Criar branch `feat/reconcile-live-quotes-and-crypto` em `comprei-no-topo-api`; criar interface `ILiveQuoteProvider` em `Application.Abstractions`, implementar em `MarketProxyService` (suportando ações BR, FIIs, BDRs, Stocks EUA, Cripto e `USDBRL=X`) e integrar em `ReconcilePortfolioUseCase` para atualizar preços reais e FX na consolidação; adicionar testes xUnit

## 2. Classes `BDRs` e `Cripto`, Auto-Fetch de Cotações & Rentabilidade Real no Flutter (`comprei-no-topo-app`)

- [x] 2.1 Criar branch `feat/live-valuation-bdr-crypto-logos` em `comprei-no-topo-app`; adicionar `AssetClass.bdrs` e `AssetClass.cripto` em `portfolio_enums.dart`, atualizar `CntColors.assetClassColors`, `defaultClassTargets` e todos os `switch (assetClass)` exaustivos do projeto
- [x] 2.2 Calcular `personalReturnPct` em `PortfolioApiDataSource._parseAsset`, suportar conversão `USD → BRL` para `Cripto` em `PortfolioValuationService.applyLiveQuotes`, disparar auto-fetch de `PortfolioLiveQuotesRequested` (em chunks de até 25 tickers listados) ao carregar snapshot em `PortfolioBloc` e exibir `personalReturnPct` nas linhas de `assets_page.dart`

## 3. Curva/Saldo de Previdência no Raio-X & Logos no Mercado ao Vivo (`comprei-no-topo-app`)

- [x] 3.1 Adicionar ação e modal **"Configurar Curva / Saldo"** no `SecurityRaioXPane` para `Previdência / Outros`, `Renda Fixa` e `Tesouro` disparando `PortfolioAssetValuationUpdated`
- [x] 3.2 Adicionar `CntAssetLogo` no cabeçalho do ativo selecionado e nos itens/cartões de ativos em `live_market_page.dart`
- [x] 3.3 Adicionar testes unitários cobrindo `AssetClass.bdrs`/`cripto`, conversão Cripto USD→BRL, auto-fetch de cotações no `PortfolioBloc` e `personalReturnPct`; executar `flutter analyze --no-pub` (0 issues) e `flutter test --no-pub` (100% verde) e abrir PRs nos dois repositórios

## Workflow follow-up

- Fazer merge dos PRs nos dois repositórios e arquivar a change (`openspec-archive-change live-valuation-bdr-crypto-and-market-logos`).
