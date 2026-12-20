# Proposal

## Why

Após a importação real das 1.682 movimentações (2020–2026), surgiram 4 lacunas críticas na consolidação e exibição patrimonial:
1. **Previdência Privada (`PREV-IFM-B3`) exibindo ~R$ 30 mil em vez de R$ 63.007,54 aplicados / R$ 82.058,66 atuais**: `PortfolioConsolidationEngine` congelava `CurrentPrice` no valor do 1º aporte de 2020 (`R$ 402,94`) e multiplicava por 76 aportes (`76 × 402,94 = R$ 30.623,44`), além de não permitir atualizar o saldo/cota atual de planos sem cotação em bolsa.
2. **Renda Fixa (Caixinhas Nu `100% CDI`, `120% CDI`) e Tesouro Direto sem rentabilidade**: `FirestorePortfolioRepository` não persistia nem lia `yieldCurve` (retornando `null` hardcoded), e o motor de consolidação não aplicava juros compostos diários pela curva contratada nem consultava o PU de mercado secundário do Tesouro Direto.
3. **Recálculo ao vivo custoso no cliente**: a carteira precisa trabalhar com **posição consolidada persistida** no Firestore, atualizada automaticamente pela API `.NET 10` a cada movimentação/importação/ajuste (e recalculável sob demanda via endpoint).
4. **Gráfico de Evolução Patrimonial limitado a 2024–2026**: `portfolio_overview_page.dart` ainda gera uma série sintética fixa de 18 meses em vez de exibir o histórico mensal real desde a 1ª movimentação cadastrada (2020).

## What Changes

- **Motor de Consolidação & Valuation na API `.NET 10` (`comprei-no-topo-api`)**:
  - Persistir e hidratar `yieldCurve` em `FirestorePortfolioRepository` (`transactions` e `assets`) e suportar `manualBalanceBrl` / `manualUnitPrice` para ativos sem cotação em bolsa (Previdência Privada / Outros).
  - Corrigir o cálculo de `Previdência / Outros` (nunca congelar `CurrentPrice` no 1º aporte; usar `manualBalanceBrl` quando informado ou `investedBrl` como piso real).
  - Implementar cálculo de **rentabilidade acumulada para Renda Fixa** (juros compostos em dias úteis — `252 du/ano` — respeitando `pct_cdi`, `ipca_plus`, `cdi_plus` e `prefixado` sobre cada fluxo de aporte/resgate).
  - Integrar busca do **PU do mercado secundário do Tesouro Direto** (com cache e matching de títulos como `TESOURO-IPCA45`) durante a consolidação e refresh.
  - Materializar `users/{uid}/consolidated/summary` no Firestore a cada movimentação/importação/exclusão, incluindo a **série mensal real de evolução patrimonial desde o mês da 1ª transação (ex.: `2020-04`) até hoje**.
  - Expor `POST /api/v1/portfolio/reconcile` (recalcula toda a posição consolidada + histórico para transações já importadas) e `PUT /api/v1/portfolio/assets/{ticker}/valuation` (atualiza saldo atual ou curva de um ativo não-listado).
- **Consumo da Posição Consolidada & Gráfico Histórico Real no Flutter (`comprei-no-topo-app`)**:
  - Mapear `consolidatedHistory` (`List<MonthlyWealthPoint>`) e `yieldCurve` no `PortfolioApiDataSource` e `PortfolioSnapshot`.
  - Substituir a série sintética de 18 meses em `portfolio_overview_page.dart` pela curva mensal real vinda da API (desde 2020), com horizontes `6M`, `1A`, `2A`, `5A` e `Tudo`.
  - Permitir atualizar o saldo/curva de ativos não-listados (Previdência/Renda Fixa) e acionar recálculo consolidado diretamente pelo app.

## Capabilities

### New Capabilities
<!-- Evolui a capability existente `portfolio-api-and-persistence` cobrindo consolidação materializada, rentabilidade de Renda Fixa/Tesouro/Previdência e evolução patrimonial histórica real. -->

### Modified Capabilities
- `portfolio-api-and-persistence`: Adiciona requisitos normativos para persistência de `yieldCurve` e valuation de Renda Fixa/Tesouro/Previdência, materialização do resumo consolidado a cada movimentação e série mensal histórica real desde a primeira transação.

## Impact

- **Repositório `comprei-no-topo-api`**: `Domain` (`PortfolioEntities`, `PortfolioConsolidationEngine`, `FixedIncomeYieldEngine`), `Application` (`PortfolioDtos`, `PortfolioUseCases`), `Infrastructure` (`FirestorePortfolioRepository`, `TreasuryPriceService`), `Api` (`PortfolioEndpoints`) e testes xUnit.
- **Repositório `comprei-no-topo-app`**: `lib/features/portfolio/` (`PortfolioSnapshot`, `PortfolioApiDataSource`, `PortfolioRepository`, `PortfolioBloc`, `portfolio_overview_page.dart`) e testes unitários/widget.
