# Design

## Context

Veja `proposal.md`. Esta é a **Onda B**, completando os dois últimos itens do diagnóstico pós-importação real: robustez na busca/cálculo de proventos e segregação da área administrativa em item dedicado no menu.

## Goals / Non-Goals

**Goals:**
- Eliminar timeouts e lacunas de proventos com cache compartilhado durável no Firestore (`market_corporate_events/{ticker}`, TTL 24h) + chunks de 12 tickers no Flutter.
- Calcular cada provento pela **quantidade histórica real detida na `data-com`** (`exDate`), respeitando compras, vendas e eventos corporativos até a data.
- Segregar a `Central de Dumps` e gestão de snapshots globais em um destino de menu dedicado **`Administração`** (`/admin`), visível somente para `isAdmin == true`, mantendo o tema Obsidian Dark / Editorial Light e responsividade nos 3 breakpoints.

**Non-Goals:**
- Criar telas CRUD completas para edição manual de catálogo global ou gestão de allowlist nesta onda (a `AdminPanelPage` já nasce modular para receber novas abas administrativas no futuro).

## Decisions

### 1. Cache Compartilhado de Eventos Corporativos (`market_corporate_events/{ticker}`)
- **Decisão**:
  - Adicionar em `ISharedMarketRepository` / `FirestoreSharedMarketRepository`:
    - `Task<List<ServerCorporateEvent>?> GetCachedCorporateEventsAsync(string ticker, TimeSpan maxAge, CancellationToken ct)`
    - `Task SaveCachedCorporateEventsAsync(string ticker, IReadOnlyList<ServerCorporateEvent> events, CancellationToken ct)`
  - Em `MarketProxyService.GetCorporateEventsAsync(ticker, range, ct)`:
    1. Rejeitar imediatamente tickers não-listados (`IsNonExchangeTicker` cobrindo `RDB-*`, `PREV-*`, `TESOURO-*`, `CDB-*`, `LCI-*`, `LCA-*`).
    2. Checar `IMemoryCache` (6h).
    3. Checar `ISharedMarketRepository.GetCachedCorporateEventsAsync(clean, TimeSpan.FromHours(24))` — se hit válido e não vazio, popular `IMemoryCache` e retornar em ~20ms!
    4. Em cache miss: consultar Dumps B3 + Yahoo + Brapi (com timeout isolado de 5s por fonte), mesclar e persistir em `market_corporate_events/{clean}` no Firestore (fire-and-forget seguro ou await curto).
  - Em `MarketAndIntelligenceEndpoints`: ao atender `GET /api/v1/market/events?tickers=...`, limitar concorrência com `SemaphoreSlim(6)` para não saturar o upstream.

### 2. Chunks de 12 Tickers + Replay na `data-com` no Flutter
- **Decisão**:
  - Em `DividendsLedgerCubit.syncPortfolioData`:
    - Filtrar apenas ativos cuja classe seja listada (`acoesBr`, `fiis`, `stocksEua`) e cujo ticker não comece com `RDB-`, `PREV-`, `TESOURO-`.
    - Dividir os tickers em chunks de até `12` e buscar via `MarketQuotesRepository.fetchCorporateEvents(chunk, range: '5y')` acumulando o mapa `eventsByTicker` progressivamente (mesmo que 1 chunk falhe parcialmente, os demais proventos carregam normalmente!).
  - Criar função pura `quantityHeldOnDate(List<PortfolioTransactionEntity> txs, String ticker, String exDate)` em `DividendsAnalyticsService`:
    - Ordena transações do ticker com `tx.date <= exDate` (compra/aporte soma, venda/retirada subtrai com clamp `>= 0`, desdobramento multiplica por `eventFactor` ou soma `qty`, grupamento divide/multiplica, bonificação soma `qty`).
    - No `_mergeEventsIntoTransactions`: se `qtyOnExDate <= 1e-6`, ignora o provento; senão `total = amountPerShare * qtyOnExDate`.

### 3. Rota e Menu Dedicado `Administração` (`/admin`)
- **Decisão**:
  - `AppNavGroup`: adicionar `administracao('Administração')`.
  - `AppDestination`: adicionar `administracao(id: 'admin', path: '/admin', label: 'Administração', mobileLabel: 'Admin', ..., group: AppNavGroup.administracao, icon: LucideIcons.shield, isMobilePrimary: false, adminOnly: true)`.
  - `AppShell`: receber `bool isAdmin = false` e filtrar destinos com `d.adminOnly && !isAdmin` tanto na sidebar desktop quanto no bottom sheet "Mais" do mobile.
  - `AppRouter`: adicionar 10º `StatefulShellBranch` (`/admin` → `AdminPanelPage`), passando `isAdmin: authState.isAdmin` ao `AppShell`.
  - `AdminPanelPage` (`lib/features/admin/presentation/pages/admin_panel_page.dart`):
    - Se `!isAdmin`: exibe card de acesso restrito.
    - Se `isAdmin`: exibe header executivo + `DumpsHubTab` (Central de Dumps `.jsonl.zip` + Atualizar Snapshots Globais) + card de status da API.
  - `NewsFocusPage`: remover a sub-aba `Central de Dumps` (mantendo apenas conteúdo de mercado para investidores).

## Risks / Trade-offs

- **[Tickers históricos já vendidos com proventos passados]** → Além dos ativos atualmente em carteira (`assets`), o `DividendsLedgerCubit` pode incluir tickers únicos das transações listadas para capturar proventos históricos de posições encerradas (limitado a até 60 tickers listados em chunks de 12).
- **[Fallback offline / Firestore indisponível na API]** → `FirestoreSharedMarketRepository.GetCachedCorporateEventsAsync` captura `FirestoreUnavailableException` e retorna `null` sem quebrar a busca ao vivo.

## Migration Plan

1. **API `.NET 10` (`comprei-no-topo-api`, branch `feat/robust-dividends-shared-cache`)**:
   - Adicionar cache compartilhado `market_corporate_events/{ticker}` em `ISharedMarketRepository` / `FirestoreSharedMarketRepository`, integrar em `MarketProxyService` com filtro de não-listados e concorrência controlada + testes xUnit.
2. **APP Flutter (`comprei-no-topo-app`, branch `feat/robust-dividends-and-admin-menu`)**:
   - Implementar `quantityHeldOnDate` + chunks de 12 tickers em `DividendsAnalyticsService` / `DividendsLedgerCubit`.
   - Criar destino `/admin` + `AdminPanelPage` (visível apenas para `isAdmin`) e remover `Central de Dumps` de `NewsFocusPage`.
   - Cobrir com testes unitários e widget tests (`isAdmin` menu visibility + `data-com` quantity replay + chunked fetch).
