# Tasks

## 1. Motor de Consolidação, Renda Fixa, Tesouro, Previdência & Histórico na API `.NET 10` (`comprei-no-topo-api`)

- [x] 1.1 Criar branch `feat/consolidated-valuation-and-history` em `comprei-no-topo-api`; estender `PortfolioAsset` (`ManualBalanceBrl`), `PortfolioSnapshot` (`ConsolidatedSummary`) e criar `MonthlyWealthPoint` / `PortfolioConsolidatedSummary` em `Domain`
- [x] 1.2 Implementar `FixedIncomeYieldEngine` (juros compostos em dias úteis `252 du/ano` para `pct_cdi`, `ipca_plus`, `cdi_plus`, `prefixado`), corrigir `Previdência / Outros` em `PortfolioConsolidationEngine` (sem congelar `CurrentPrice` no 1º aporte, preservando `ManualBalanceBrl`) e implementar `BuildMonthlyHistory` gerando a curva mensal real desde o mês da 1ª transação; cobrir tudo com testes xUnit
- [x] 1.3 Corrigir persistência/hidratação de `yieldCurve` e `manualBalanceBrl` em `FirestorePortfolioRepository`, persistir `users/{uid}/consolidated/summary`, criar `TreasuryPriceService` (PU mercado secundário Tesouro Direto com cache 6h e fallback) e expor `POST /api/v1/portfolio/reconcile` + `PUT /api/v1/portfolio/assets/{ticker}/valuation` em `PortfolioEndpoints` + testes xUnit

## 2. Histórico Patrimonial Real & Valuation Consolidado no Flutter (`comprei-no-topo-app`)

- [x] 2.1 Criar branch `feat/consolidated-history-and-valuation-ui` em `comprei-no-topo-app`; estender `PortfolioSnapshot`, `PortfolioApiDataSource`, `PortfolioRepository` e `PortfolioBloc` para ler `consolidatedHistory` + `yieldCurve`, acionar `reconcilePortfolio` e atualizar saldo/curva de ativos não-listados (`updateAssetValuation`)
- [x] 2.2 Atualizar `portfolio_overview_page.dart` para renderizar a evolução patrimonial real desde a 1ª movimentação (2020+) com horizonte `Tudo` e adicionar ação de atualização de saldo/reconciliação na UI; adicionar testes unitários cobrindo histórico desde 2020 e `PortfolioApiDataSource`

## 3. Verificação Integrada & Pull Requests

- [x] 3.1 Executar `flutter analyze --no-pub` (0 erros/warnings) e `flutter test --no-pub` (100% verde), commitar/enviar as duas branches e abrir PRs para validar `CI (.NET 10 Build & Test)` e `CI (Flutter Analyze & Test)`

## Workflow follow-up

- Fazer merge dos PRs da Onda A, clicar em "Recalcular Consolidação" na carteira para validar imediatamente `PREV-IFM-B3`, Caixinhas Nu, `TESOURO-IPCA45` e gráfico desde 2020.
- Arquivar a Onda A e iniciar a **Onda B** (`robust-dividends-cache-and-admin-menu`: cache persistente de proventos na `data-com` + item de menu `Administração` separado).
