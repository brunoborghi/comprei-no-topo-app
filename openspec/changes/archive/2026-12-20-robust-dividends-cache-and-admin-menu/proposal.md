# Proposal

## Why

Após a importação real das 1.682 movimentações e 39 posições, duas frentes operacionais ficaram evidentes:
1. **Proventos quase não carregavam**: o Flutter disparava 1 única chamada `GET /api/market/events` com todos os 39+ tickers (incluindo `RDB-NU-*`, `PREV-IFM-B3`, `TESOURO-IPCA45`), estourando o timeout de 12s enquanto o backend consultava Yahoo/Brapi ao vivo sem cache durável no Firestore; além disso, o cálculo usava a quantidade atual em vez da quantidade histórica na `data-com`.
2. **Área administrativa misturada ao conteúdo da plataforma**: a `Central de Dumps` e o refresh de snapshots globais ficavam embutidos na tela de Notícias/Macro em vez de um item próprio no menu restrito a administradores.

## What Changes

- **Cache Compartilhado de Proventos na API `.NET 10` (`comprei-no-topo-api`)**:
  - Persistir proventos/eventos corporativos por ticker na coleção compartilhada `market_corporate_events/{ticker}` no Firestore (TTL 24h) via `ISharedMarketRepository`.
  - Em `MarketProxyService.GetCorporateEventsBatchAsync`: filtrar tickers não-listados (`RDB-*`, `PREV-*`, `TESOURO-*`), servir do cache em memória/Firestore primeiro e consultar upstream (Dumps B3 + Yahoo + Brapi) com concorrência controlada (`SemaphoreSlim(6)`) e timeout isolado por ticker.
- **Proventos em Lotes + Quantidade Histórica na `data-com` no Flutter (`comprei-no-topo-app`)**:
  - Em `DividendsLedgerCubit`: filtrar apenas ativos listados pagadores (excluindo Renda Fixa, Tesouro e Previdência), consultar `/api/market/events` em chunks de até 12 tickers e calcular cada provento pela **quantidade real detida na `data-com`** (replay cronológico de compras, vendas e splits/grupamentos/bonificações até `exDate`).
- **Menu & Tela Dedicada `Administração` (`/admin`) no Flutter (`comprei-no-topo-app`)**:
  - Criar `AppNavGroup.administracao` e `AppDestination.administracao` (`/admin`, `adminOnly: true`), visível no menu lateral e no sheet "Mais" apenas para `authState.isAdmin == true`.
  - Criar `AdminPanelPage` concentrando a `Central de Dumps (.jsonl.zip)`, atualização de snapshots globais e status da API, removendo a sub-aba administrativa da tela pública de Notícias/Macro.

## Capabilities

### New Capabilities
<!-- Evolui a capability `portfolio-api-and-persistence` com cache compartilhado de proventos, cálculo histórico na data-com e segregação da área administrativa no menu. -->

### Modified Capabilities
- `portfolio-api-and-persistence`: Adiciona requisitos normativos para cache compartilhado de proventos (`market_corporate_events`), cálculo pela posição histórica na `data-com` e segregação da área administrativa em rota/menu dedicado `/admin`.

## Impact

- **Repositório `comprei-no-topo-api`**: `Application` (`Repositories.cs`), `Infrastructure` (`FirestoreSharedMarketRepository.cs`, `MarketProxyService.cs`), `Api` (`MarketAndIntelligenceEndpoints.cs`) e testes xUnit.
- **Repositório `comprei-no-topo-app`**: `lib/core/navigation/app_destination.dart`, `lib/core/widgets/app_shell.dart`, `lib/app/router/app_router.dart`, `lib/features/admin/presentation/pages/admin_panel_page.dart`, `lib/features/market_news/presentation/pages/news_focus_page.dart`, `lib/features/dividends/presentation/cubit/dividends_ledger_cubit.dart` e testes unitários/widget.
