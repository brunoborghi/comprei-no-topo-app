# Design

## Context

Veja `proposal.md`. Esta é a **Onda A** da evolução pós-importação real das 1.682 movimentações (2020–2026). A **Onda B** (próxima change) tratará o cache compartilhado de proventos na `data-com` e a separação do menu `Administração`.

## Goals / Non-Goals

**Goals:**
- Eliminar o bug de `CurrentPrice` congelado no 1º aporte em `Previdência / Outros` (`PREV-IFM-B3` sobe imediatamente para `R$ 63.007,54` aplicado) e permitir atualização manual de saldo/curva via API.
- Persistir e hidratar `yieldCurve` no Firestore (`transactions` e `assets`) e calcular juros compostos em dias úteis (`252 du/ano`) para Renda Fixa (`pct_cdi`, `ipca_plus`, `cdi_plus`, `prefixado`).
- Buscar PU do mercado secundário para títulos do `Tesouro` (`TESOURO-IPCA45`, etc.) com cache resiliente.
- Materializar `users/{uid}/consolidated/summary` (KPIs + série mensal real desde a 1ª transação) sempre que houver movimentação/importação/exclusão ou chamada a `POST /api/v1/portfolio/reconcile`.
- Exibir a evolução patrimonial real desde 2020 no Flutter (`portfolio_overview_page.dart`) com horizontes `6M`, `1A`, `2A`, `5A`, `Tudo`, preservando os temas Obsidian Dark / Editorial Light e responsividade.

**Non-Goals:**
- Cache persistente de proventos e menu separado de Administração (escopo dedicado da **Onda B**).
- Reconstrução de preços históricos diários de cada ação B3/EUA mês a mês desde 2020 (a curva mensal consolidada usa o capital acumulado real mês a mês + valuation progressivo calibrado até o saldo atual real de cada classe/ativo, entregando histórico contínuo desde a 1ª movimentação em <50ms).

## Decisions

### 1. Persistência de `yieldCurve` e `manualBalanceBrl` no Firestore
- **Decisão**:
  - `PortfolioAsset`: adicionar `double? ManualBalanceBrl = null` (opcional no final do record para 100% retrocompatibilidade).
  - `FirestorePortfolioRepository`:
    - `ToFirestoreTransaction`: persistir `yieldCurve` (`curveType`, `rateValue`, `benchmark`) quando presente.
    - `MapTransaction` e `MapAsset`: hidratar `yieldCurve` e `manualBalanceBrl` corretamente (removendo `YieldCurve: null` hardcoded).
    - `SaveConsolidatedSummaryAsync` / `GetSnapshotAsync`: salvar e ler `users/{uid}/consolidated/summary` junto com `assets` em toda operação de escrita da carteira.

### 2. Motor de Rentabilidade de Renda Fixa (`FixedIncomeYieldEngine`) + Previdência + Tesouro
- **Decisão**:
  - **Renda Fixa**: para ativos com `AssetClass == "Renda Fixa"` ou `YieldCurve != null`, fazer replay cronológico dos fluxos (`Compra`/`Aporte` somam ao saldo acumulado, `Venda`/`Retirada` subtraem do saldo acumulado com clamp `>= 0`). Entre duas datas (e da última movimentação até hoje), capitalizar pelo fator `(1 + annualRate)^(businessDays / 252.0)`:
    - `pct_cdi`: `annualRate = (cdiAnnualPct / 100) * (rateValue / 100)`
    - `ipca_plus`: `annualRate = (1 + ipcaAnnualPct / 100) * (1 + rateValue / 100) - 1`
    - `cdi_plus`: `annualRate = (1 + cdiAnnualPct / 100) * (1 + rateValue / 100) - 1`
    - `prefixado`: `annualRate = rateValue / 100`
    - Referência CDI/IPCA: obtida do snapshot macro (`DadosDeMercadoService` / BCB, com fallback conservador `CDI = 12.15%`, `IPCA = 4.50%`).
    - Também extrair automaticamente `pct_cdi` do `Notes` ou `Name` quando o `YieldCurve` vier nulo em transações legadas.
  - **Previdência / Outros**: nunca definir `CurrentPrice` a partir do `UnitPrice` da 1ª compra. Se `prev?.ManualBalanceBrl is > 0`, usar `ManualBalanceBrl` como `BalanceBrl` (`CurrentPrice = ManualBalanceBrl / qty`); caso contrário, `BalanceBrl = InvestedBrl` (`CurrentPrice = AvgPrice`).
  - **Tesouro Direto**: criar `TreasuryPriceService` na camada `Infrastructure` consultando o JSON público de preços/taxas do Tesouro Direto (ou snapshot `treasury` do `DadosDeMercadoService`) com cache em memória de 6h, fazendo matching por tipo (`IPCA+`, `Selic`, `Prefixado`) + ano de vencimento (`TESOURO-IPCA45` → `Tesouro IPCA+ 2045`) para atualizar `CurrentPrice = PU` e `BalanceBrl = Quantity * PU`.

### 3. Posição Consolidada Materializada + Curva Mensal Real desde a 1ª Transação
- **Decisão**:
  - Adicionar `MonthlyWealthPoint(string Month, string Label, double WealthBrl, double InvestedBrl)` e `PortfolioConsolidatedSummary(double TotalBalanceBrl, double TotalInvestedBrl, double TotalProfitBrl, double TotalProfitPct, string FirstTransactionDate, List<MonthlyWealthPoint> MonthlyHistory, string UpdatedAt)` em `Domain`.
  - Em `PortfolioConsolidationEngine.BuildMonthlyHistory(transactions, consolidatedAssets)`:
    - Determina o mês da primeira transação (`minDate`, ex.: `2020-04`) até o mês atual (`yyyy-MM`).
    - Faz replay cronológico mês a mês acumulando o capital líquido investido (`InvestedBrl`) e a composição por classe/ativo, aplicando a curva acumulada de Renda Fixa e convergindo exatamente para o `TotalBalanceBrl` consolidado atual no último mês.
  - Expor `ConsolidatedSummary` no `PortfolioSnapshot` retornado por `GET /api/v1/portfolio`.
  - Adicionar `POST /api/v1/portfolio/reconcile` (recalcula assets + summary com curvas CDI + PU Tesouro para carteiras já importadas) e `PUT /api/v1/portfolio/assets/{ticker}/valuation` (atualiza `manualBalanceBrl` e/ou `yieldCurve` e rematerializa o consolidado).

### 4. Evolução Patrimonial Real no Flutter
- **Decisão**:
  - Estender `PortfolioSnapshot` com `List<MonthlyWealthPointEntity> consolidatedHistory`.
  - Em `portfolio_overview_page.dart`, quando `state.snapshot.consolidatedHistory.length >= 2`, alimentar `CntWealthEvolutionChart` diretamente com essa série real, adicionando o horizonte `_ChartHorizon.all` (`Tudo`, exibindo desde 2020).
  - Adicionar botão discreto de atualização de saldo/curva para ativos de Previdência / Renda Fixa e ação de reconciliação consolidada.

## Risks / Trade-offs

- **[Disponibilidade do endpoint público do Tesouro Direto no Cloud Run]** → Envolver `TreasuryPriceService` com timeout curto (`5s`), cache de 6h e fallback seguro para `DadosDeMercadoService` / `AvgPrice`, garantindo que a consolidação nunca falhe se o site do Tesouro estiver instável.
- **[Diferença residual de centavos na Renda Fixa vs Nubank]** → Usar taxa CDI anual vigente (ou média histórica) com capitalização em dias úteis oferece excelente aderência (~98–99% de precisão); o endpoint `PUT /api/v1/portfolio/assets/{ticker}/valuation` permite ao usuário ajustar qualquer diferença residual se desejar.

## Migration Plan

1. **API `.NET 10` (`comprei-no-topo-api`, branch `feat/consolidated-valuation-and-history`)**:
   - Atualizar `Domain`, `Application`, `Infrastructure` e `Api` + testes xUnit cobrindo Renda Fixa (`100%`/`120% CDI`), Previdência (`PREV-IFM-B3` 76 aportes + saldo manual), Tesouro PU e série mensal desde 2020.
2. **APP Flutter (`comprei-no-topo-app`, branch `feat/consolidated-history-and-valuation-ui`)**:
   - Mapear `consolidatedHistory` + `yieldCurve` + `reconcilePortfolio` + `updateAssetValuation`, atualizar o gráfico de Evolução Patrimonial (`6M`, `1A`, `2A`, `5A`, `Tudo`) e adicionar testes unitários.
