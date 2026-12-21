# Proposal

## Why

Após validar a carteira real importada, surgiram 6 inconsistências de valuation, classificação e UX:
1. **Cotações ao vivo não buscadas automaticamente ao carregar**: `PortfolioLiveQuotesRequested` só era disparado manualmente no botão do topo, mantendo preços congelados no custo médio e linhas exibindo `0,00%` (porque `assets_page.dart` exibia `priceChangePct` diária zerada em vez da rentabilidade acumulada `personalReturnPct`, e `_parseAsset` não calculava `personalReturnPct`).
2. **BDRs misturados em `Ações BR`** (`ROXO34`, etc.) e **Cripto misturado em `Previdência / Outros`** (`BTC`, etc., sem cotação nem rentabilidade).
3. **Previdência (`PREV-IFM-B3`) sem UI para configurar a curva anual ou saldo atual** (o CSV do Investidor10 não exporta o indexador da previdência).
4. **Mercado ao Vivo sem logo do ativo** (`CntAssetLogo`).

## What Changes

- **Auto-Fetch de Cotações Ao Vivo & Rentabilidade Real (`PortfolioBloc` + `PortfolioValuationService` + API `.NET 10`)**:
  - Disparar automaticamente `PortfolioLiveQuotesRequested` quando a carteira carregar (`_onSubscriptionRequested`), filtrando ativos não-listados (`Renda Fixa`, `Tesouro`, `Previdência / Outros`).
  - Calcular `personalReturnPct` em `PortfolioApiDataSource._parseAsset` e exibir a rentabilidade acumulada (`personalReturnPct`) nas linhas de `Meus Ativos` (com variação do dia no Raio-X).
  - Enriquecer cotações de **Cripto** (`BTC` em `BRL` usando `BTC-USD × USDBRL=X` quando o quote vier em USD) e enriquecer preços ao vivo de ativos listados também durante `POST /api/v1/portfolio/reconcile` na API `.NET 10`.
- **Classes de Ativo Separadas: `BDRs` e `Cripto` (`comprei-no-topo-app`)**:
  - Adicionar `AssetClass.bdrs ('BDRs')` e `AssetClass.cripto ('Cripto')` ao enum `AssetClass`, com cores próprias em `CntColors.assetClassColors`, metas padrão ajustadas (somando 100%) e normalização em `AssetClass.fromContract`.
- **Configuração de Curva / Saldo Atual para Previdência e Renda Fixa (`comprei-no-topo-app`)**:
  - Adicionar botão e modal editorial **"Configurar Curva / Saldo"** no `SecurityRaioXPane` para ativos de `Previdência / Outros`, `Renda Fixa` e `Tesouro`, permitindo definir curva (`% CDI`, `IPCA +`, `Prefixado`, `CDI +`) ou saldo manual via `PortfolioAssetValuationUpdated` (`PUT /api/v1/portfolio/assets/{ticker}/valuation`).
- **Logo do Ativo no Mercado ao Vivo (`comprei-no-topo-app`)**:
  - Exibir `CntAssetLogo` no cabeçalho do ativo selecionado e nos itens da lista/watchlist em `live_market_page.dart`.

## Capabilities

### New Capabilities
<!-- Evolui `portfolio-api-and-persistence` com auto-fetch de cotações ao vivo, classes BDRs e Cripto, configuração de curva/saldo de Previdência e logos no Mercado ao Vivo. -->

### Modified Capabilities
- `portfolio-api-and-persistence`: Adiciona requisitos normativos para auto-atualização de cotações ao vivo no carregamento, separação das classes `BDRs` e `Cripto` (com conversão USD→BRL para Cripto), edição de curva/saldo em Previdência/Renda Fixa e exibição de logos no Mercado ao Vivo.

## Impact

- **Repositório `comprei-no-topo-api`**: `Application` (`PortfolioUseCases.cs` + `ILiveQuoteProvider`), `Infrastructure` (`MarketProxyService.cs` implementando `ILiveQuoteProvider` para `reconcile`) e testes xUnit.
- **Repositório `comprei-no-topo-app`**: `portfolio_enums.dart`, `portfolio_snapshot.dart`, `portfolio_api_datasource.dart`, `portfolio_valuation_service.dart`, `portfolio_bloc.dart`, `cnt_theme.dart`, `assets_page.dart`, `security_raiox_pane.dart`, `live_market_page.dart` e testes unitários/widget.
