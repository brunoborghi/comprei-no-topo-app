# Tasks

## 1. Cache Compartilhado de Proventos & Concorrência Controlada na API `.NET 10` (`comprei-no-topo-api`)

- [x] 1.1 Criar branch `feat/robust-dividends-shared-cache` em `comprei-no-topo-api`; estender `ISharedMarketRepository` e `FirestoreSharedMarketRepository` com leitura/gravação de cache compartilhado `market_corporate_events/{ticker}` (TTL 24h)
- [x] 1.2 Atualizar `MarketProxyService` (`IsNonExchangeTicker` filtrando `RDB-*`, `PREV-*`, `TESOURO-*`, integração com cache Firestore + `IMemoryCache` e concorrência controlada via `SemaphoreSlim(6)` no endpoint `/api/v1/market/events`); adicionar testes xUnit

## 2. Proventos na `data-com` em Chunks + Menu `Administração` Separado no Flutter (`comprei-no-topo-app`)

- [x] 2.1 Criar branch `feat/robust-dividends-and-admin-menu` em `comprei-no-topo-app`; implementar `quantityHeldOnDate` (replay cronológico até `exDate`) em `DividendsAnalyticsService` e refatorar `DividendsLedgerCubit` para filtrar ativos listados e buscar `/api/market/events` em chunks de até 12 tickers
- [x] 2.2 Adicionar `AppNavGroup.administracao` e `AppDestination.administracao` (`/admin`, `adminOnly: true`), atualizar `AppShell` e `AppRouter` (visível somente quando `isAdmin == true`), criar `AdminPanelPage` concentrando `DumpsHubTab` + status da API e remover a aba administrativa de `NewsFocusPage`
- [x] 2.3 Adicionar testes unitários e de widget cobrindo `quantityHeldOnDate`, chunks de 12 tickers e visibilidade do menu/página `Administração` para `isAdmin` vs investidor padrão

## 3. Verificação Integrada & Pull Requests

- [x] 3.1 Executar `flutter analyze --no-pub` (0 erros/warnings) e `flutter test --no-pub` (100% verde), commitar/enviar as duas branches e abrir PRs para validar `CI (.NET 10 Build & Test)` e `CI (Flutter Analyze & Test)`

## Workflow follow-up

- Fazer merge dos PRs da Onda B e arquivar a change (`openspec-archive-change robust-dividends-cache-and-admin-menu`).
