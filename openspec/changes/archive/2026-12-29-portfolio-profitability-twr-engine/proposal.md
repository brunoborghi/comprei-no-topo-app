# Proposal: Motor de Rentabilidade (TWR / Método da Cota) vs Variação

## Why

Atualmente o Comprei no Topo exibe apenas a **Variação** simples sobre o custo dos lotes remanescentes (`(Saldo Atual - Custo Remanescente) / Custo Remanescente`). Em ativos com aportes e resgates frequentes (como RDBs de liquidez diária, Previdência, ou posições de Renda Variável com vendas parciais e proventos), a Variação fica artificialmente baixa (~2% a 3%), enquanto a **Rentabilidade acumulada real (Time-Weighted Return / Método da Cota ANBIMA)** desde o primeiro aporte é de ~68%. Além disso, comparar a Variação simples com benchmarks de mercado (CDI, IBOV, IPCA) gera leitura distorcida.

Precisamos construir um **Motor de Rentabilidade (`PortfolioProfitabilityEngine`) no BFF `.NET 10`** que separe explicitamente **Variação** e **Rentabilidade (TWR / Total Return)** por ativo, por classe e na carteira consolidada, entregando ambos os indicadores prontos para o Flutter exibir lado a lado (sem cálculo local).

## What Changes

- **Separação explícita entre `variationPct` (Variação) e `profitabilityPct` (Rentabilidade TWR / Total Return) no contrato BFF:**
  - `PortfolioAsset` passa a expor `variationPct`, `profitabilityPct`, `totalDividendsBrl` e `profitabilityMethod` (`twr_daily`, `twr_treasury`, `modified_dietz`).
  - `PortfolioConsolidatedSummary` passa a expor `totalVariationPct`, `totalProfitabilityPct`, `classSummaries[]` (com `variationPct` e `profitabilityPct` por classe de ativo) e `monthlyProfitability[]` (série mensal de Rentabilidade TWR da carteira vs CDI histórico BCB SGS 12).
- **Motor de Rentabilidade TWR exato para Renda Fixa, Previdência (com curva) e Tesouro Direto:**
  - Renda Fixa & Previdência: acumulador de cota diária `Q_t = Q_{t-1} * fator_curva_dia` sobre a série histórica real do BCB (SGS 12 / SGS 433) em todo dia útil com saldo `> 0`, isolando aportes e resgates.
  - Tesouro Direto: aproveitamento do stream do CSV oficial do Tesouro Transparente (CKAN) para manter o histórico de PU nas datas relevantes dos títulos em carteira, computando o TWR real por subperíodos.
- **Motor Total Return (Modified Dietz + Proventos) para Renda Variável e Cripto:**
  - Considera compras, vendas realizadas (ganho/perda realizado) e proventos recebidos (`Dividendo`, `Rendimento`, `JCP` nas transações e/ou cache de eventos corporativos) no numerador da rentabilidade acumulada, respeitando conversão cambial em ativos `USD`.
- **Exibição lado a lado de Variação e Rentabilidade no Flutter:**
  - Cabeçalhos de classe (`Meus Ativos`): exibem Saldo, **Variação (`Var.`)** e **Rentabilidade (`Rent.`)** vindos do BFF.
  - Linhas de ativo (`Meus Ativos`): exibem Saldo + **Variação** e **Rentabilidade** de forma compacta e legível.
  - `SecurityRaioXPane`: exibe **Variação** e **Rentabilidade acumulada (TWR)** claramente rotulados.
  - `Visão Geral`: exibe Rentabilidade acumulada (TWR) da carteira e série comparativa mensal **Carteira (TWR) vs CDI**.

## Capabilities

### New Capabilities

*(Nenhuma nova capability top-level; os requisitos evoluem o contrato da API de carteira, a visualização de ativos e a visão geral executiva.)*

### Modified Capabilities

- `portfolio-api-and-persistence`: Adiciona o motor server-side `PortfolioProfitabilityEngine` (TWR diário para RF/Previdência, TWR por PU histórico para Tesouro, Total Return Modified Dietz + proventos para RV/Cripto), estendendo `PortfolioAsset` e `PortfolioConsolidatedSummary` com `variationPct`, `profitabilityPct`, `classSummaries` e `monthlyProfitability` (Carteira vs CDI).
- `assets-and-custom-curves`: Exibe **Variação** e **Rentabilidade (TWR)** lado a lado nos cabeçalhos de classe, nas linhas de ativo e no `SecurityRaioXPane` a partir dos campos do BFF.
- `portfolio-overview`: Exibe Rentabilidade acumulada (TWR) e Variação na Visão Geral, além da série comparativa mensal `Carteira (TWR) vs CDI` vinda do BFF.

## Impact

- **Backend `.NET 10` (`comprei-no-topo-api`):**
  - `CompreiNoTopo.Domain/Entities/PortfolioEntities.cs` (campos de Variação vs Rentabilidade em `PortfolioAsset`, `AssetClassPerformanceSummary` e `MonthlyProfitabilityPoint` em `PortfolioConsolidatedSummary`).
  - `CompreiNoTopo.Domain/Services/FixedIncomeYieldEngine.cs` (expor `TwrProfitabilityPct` e série mensal de cota diária BCB).
  - `CompreiNoTopo.Domain/Services/PortfolioProfitabilityEngine.cs` (novo serviço de domínio puro: TWR por ativo, por classe e consolidado da carteira + benchmark CDI histórico).
  - `CompreiNoTopo.Domain/Services/PortfolioConsolidationEngine.cs` (integrar `PortfolioProfitabilityEngine` na consolidação e em `BuildConsolidatedSummary`).
  - `CompreiNoTopo.Infrastructure/Market/TreasuryPriceService.cs` (extrair série histórica de PU por título/mês no mesmo stream do CSV CKAN).
  - `CompreiNoTopo.Infrastructure/Persistence/Firestore/FirestorePortfolioRepository.cs` (persistir/hidratar novos campos em `assets` e `consolidated/summary`).
- **App Flutter (`comprei-no-topo-app`):**
  - `lib/features/portfolio/domain/entities/` e `data/` (mapear `variationPct`, `profitabilityPct`, `totalDividendsBrl`, `classSummaries`, `monthlyProfitability`).
  - `lib/features/assets/presentation/pages/assets_page.dart` e `security_raiox_pane.dart` (exibir `Var.` e `Rent.` em cabeçalhos de classe, linhas de ativo e Raio-X).
  - `lib/features/portfolio/presentation/widgets/overview_sections.dart` (KPI e comparativo Carteira TWR vs CDI).
  - `openspec/contracts/openapi.yaml` e `openspec/contracts/firestore-contract.json`.
