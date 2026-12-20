# Design

## Context

Veja `proposal.md`. Esta change resolve integralmente os 6 pontos de inconsistência identificados após o uso real da carteira importada (auto-fetch de cotações ao vivo, rentabilidade acumulada nas linhas, classes dedicadas `BDRs` e `Cripto`, edição de curva/saldo para Previdência/Renda Fixa e logos no Mercado ao Vivo).

## Goals / Non-Goals

**Goals:**
- Garantir que **toda carga de carteira** já traga rentabilidade real calculada (tanto na API via `reconcile` quanto no Flutter via auto-fetch de cotações ao vivo no `PortfolioBloc`).
- Separar `BDRs` e `Cripto` em classes próprias (`AssetClass.bdrs`, `AssetClass.cripto`) com cores, alocação e agrupamento dedicados.
- Calcular rentabilidade real de `Cripto` (ex.: `BTC` comprado em `BRL` com cotação `BTC-USD × USDBRL=X`).
- Permitir configurar a curva anual ou saldo atual de `Previdência / Outros` e `Renda Fixa` diretamente no Raio-X do ativo.
- Exibir `CntAssetLogo` no cabeçalho e na lista do `Mercado ao Vivo`.

**Non-Goals:**
- Alterar o esquema de autenticação ou rotas de proventos (já estabilizados nas ondas anteriores).

## Decisions

### 1. Auto-Fetch de Cotações Ao Vivo + Rentabilidade Acumulada
- **Decisão**:
  - Em `PortfolioApiDataSource._parseAsset`: calcular `personalReturnPct = invested > 0 ? ((balance - invested) / invested) * 100.0 : 0.0` (eliminando `0,00%` antes mesmo do refresh!).
  - Em `PortfolioBloc._onSubscriptionRequested`: após emitir o primeiro snapshot com ativos listados, agendar automaticamente `add(const PortfolioLiveQuotesRequested())` (uma vez por carga de snapshot, protegido por `_didAutoFetchQuotesForKey` para não gerar loop).
  - Em `PortfolioBloc._onLiveQuotesRequested`: filtrar `listedTickers` excluindo `rendaFixa`, `tesouro`, `previdenciaOutros` e prefixos `RDB-`, `PREV-`, `TESOURO-`. Enviar em chunks de até 25 tickers para `/api/market/quotes` (sem estourar limite ou timeout).
  - Em `assets_page.dart`: exibir `asset.personalReturnPct` (rentabilidade acumulada sobre custo médio) na linha do ativo, alinhado ao cabeçalho do grupo (`+26,88%`, `+4,36%`).
  - Na API `.NET 10`: criar interface `ILiveQuoteProvider` em `Application.Abstractions` (implementada por `MarketProxyService`) e injetar opcionalmente em `ReconcilePortfolioUseCase` para enriquecer `CurrentPrice` e `FxRate` dos ativos listados (incluindo `Cripto` em BRL via `USDBRL=X`) também no servidor ao clicar em **Recalcular**!

### 2. Classes `AssetClass.bdrs` e `AssetClass.cripto` + Conversão Cripto USD→BRL
- **Decisão**:
  - Em `portfolio_enums.dart`: adicionar `bdrs('BDRs')` e `cripto('Cripto')` ao enum `AssetClass` (total 8 classes). Atualizar `AssetClass.fromContract` para mapear `'bdrs'/'bdr'` → `AssetClass.bdrs` e `'cripto'/'criptomoedas'/'crypto'` → `AssetClass.cripto`.
  - Atualizar todos os `switch (assetClass)` exaustivos (em `portfolio_valuation_service.dart`, `cnt_theme.dart`, `portfolio_snapshot.dart` defaultClassTargets somando 100%, `tax_calculator_service.dart`, `risk_cerrado_service.dart` etc.).
  - Em `PortfolioValuationService.applyLiveQuotes`: quando `asset.assetClass == AssetClass.cripto && asset.currency == CurrencyCode.brl` e o quote vier com `currency == 'USD'` (como `BTC-USD`), multiplicar `newPrice * (usdBrlRate ?? 5.72)` para obter o preço unitário em `BRL`!

### 3. Modal de Configuração de Curva / Saldo no Raio-X (Previdência & Renda Fixa)
- **Decisão**:
  - Em `SecurityRaioXPane`: quando `asset.assetClass` for `previdenciaOutros`, `rendaFixa` ou `tesouro`, exibir botão **"Configurar Curva / Saldo"** abrindo um modal/bottom-sheet com:
    - Seletor de curva (`% do CDI`, `IPCA +`, `Prefixado`, `CDI +`) + campo numérico da taxa anual (ex.: `100`, `120`, `12.5`)
    - Campo opcional **Saldo Atual Manual (R$)** (ex.: `82058.66` para `PREV-IFM-B3`)
    - Ao salvar, dispara `PortfolioAssetValuationUpdated(ticker: asset.ticker, manualBalanceBrl: ..., yieldCurve: ...)`!

### 4. Logos no Mercado ao Vivo
- **Decisão**:
  - Em `live_market_page.dart`: adicionar `CntAssetLogo(ticker: ..., size: 32)` no cabeçalho do gráfico do ativo selecionado e `CntAssetLogo(ticker: ..., size: 26)` nos cartões/itens da lista de ativos do Mercado ao Vivo.

## Risks / Trade-offs

- **[Switches exaustivos em `AssetClass`]** → Adicionar 2 valores ao enum `AssetClass` fará o Dart analyzer apontar imediatamente todos os `switch` exaustivos no projeto; vamos atualizar cada um e garantir `flutter analyze --no-pub` = 0 issues.
- **[Quote de `BTC` vindo em USD vs BRL]** → Adicionar campo `currency` ao `QuoteUpdateInput` (passando `entry.value.currency` de `LiveQuoteEntity`) torna a conversão `USD → BRL` 100% explícita e determinística, sem heurística frágil.

## Migration Plan

1. **API `.NET 10` (`comprei-no-topo-api`, branch `feat/reconcile-live-quotes-and-crypto`)**:
   - Adicionar `ILiveQuoteProvider` + implementação em `MarketProxyService` + uso em `ReconcilePortfolioUseCase` (incluindo conversão `USDBRL=X` para `Stocks EUA` e `Cripto` em BRL) + testes xUnit.
2. **APP Flutter (`comprei-no-topo-app`, branch `feat/live-valuation-bdr-crypto-logos`)**:
   - Adicionar `AssetClass.bdrs` e `AssetClass.cripto`, auto-fetch de cotações em `PortfolioBloc`, cálculo de `personalReturnPct` em `_parseAsset` e exibição nas linhas de `assets_page.dart`, conversão Cripto USD→BRL em `PortfolioValuationService`, modal de Curva/Saldo no `SecurityRaioXPane` e `CntAssetLogo` em `live_market_page.dart` + testes.
