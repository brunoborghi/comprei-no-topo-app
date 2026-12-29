# Design: Motor de Rentabilidade (TWR / Método da Cota) vs Variação

## Context

Veja `proposal.md` para motivação e escopo. Com o motor histórico BCB SGS 12 já ativo no backend `.NET 10`, os saldos de Renda Fixa convergiram com alta precisão contra o extrato real (diferenças de centavos a dezenas de reais), mas o percentual exibido hoje representa apenas a **Variação** simples sobre o custo dos lotes remanescentes (`(BalanceBrl - InvestedBrl) / InvestedBrl`). Falta um motor dedicado no BFF que calcule a **Rentabilidade acumulada (TWR / Método da Cota ANBIMA)** isolando fluxos de caixa (aportes e resgates) e incorporando proventos, entregando `variationPct` e `profitabilityPct` prontos para o Flutter.

## Goals / Non-Goals

**Goals:**
- Separar rigorosamente **Variação** (`variationPct`) e **Rentabilidade** (`profitabilityPct`) em todo o domínio do BFF (`PortfolioAsset` e `PortfolioConsolidatedSummary`).
- Implementar **Método da Cota (TWR)** exato para Renda Fixa, Previdência (com curva) e Tesouro Direto usando séries oficiais (BCB SGS 12, SGS 433 e CSV histórico Tesouro Transparente CKAN).
- Implementar **Total Return (Modified Dietz + Proventos)** para Renda Variável e Cripto, incorporando proventos recebidos e resultados realizados.
- Materializar `classSummaries` (Variação + Rentabilidade por classe) e `monthlyProfitability` (`Carteira TWR vs CDI`) no resumo consolidado para consumo direto do Flutter sem recálculo local.

**Non-Goals:**
- Não exigir ingestão prévia de dumps de cotações diárias de 5 anos de todas as ações/FIIs para funcionar (usar Modified Dietz + proventos como motor determinístico imediato para RV, extensível para TWR diário quando séries históricas de preço estiverem presentes).
- Não substituir o gráfico de Evolução Patrimonial (R$ aplicado vs R$ patrimônio); a série `monthlyProfitability` complementa-o com comparação percentual justa contra o CDI.

## Decisions

### 1. TWR Diário em Renda Fixa e Previdência (`FixedIncomeYieldEngine`)
- **Decisão:** Durante o loop cronológico já existente em `FixedIncomeYieldEngine.ComputeDetailedAccrual`, manter `double twrQuota = 1.0`. Sempre que houver saldo positivo (`lots.Count > 0 && lots.Sum(l => l.AccruedBrl) > 0.01`) entre `prevDate` e `nextDate`, multiplicar `twrQuota *= compoundFactor`. Quando o saldo zerar (`lots.Count == 0`), a cota fica congelada até o próximo aporte.
- **Racional:** Custo computacional zero adicional (aproveita exatamente o mesmo fator composto diário da série BCB SGS 12/433) e entrega TWR matematicamente exato (padrão ANBIMA).
- **Saída:** `TwrProfitabilityPct = Math.Round((twrQuota - 1.0) * 100.0, 2)` em `FixedIncomeAccrualResult`.

### 2. TWR por Subperíodos em Tesouro Direto (`TreasuryPriceService` + `PortfolioProfitabilityEngine`)
- **Decisão:** No streaming do CSV `PrecoTaxaTesouroDireto.csv`, além do último PU (`latestByBond`), extrair também um mapa enxuto de fechamento mensal `Dictionary<string, SortedDictionary<string, double>>` (`tickerAlias -> ("yyyy-MM" -> lastPuOfMonth)`) — uso de RAM < 2 MB.
- **Racional:** Permite calcular o TWR por subperíodos (entre movimentações e fechamentos mensais) para títulos como `TESOURO-IPCA45` sem baixar nenhum dataset extra.

### 3. Total Return (Modified Dietz + Proventos) para Renda Variável e Cripto
- **Decisão:** Criar `PortfolioProfitabilityEngine` em `CompreiNoTopo.Domain/Services/` que, para cada ativo listado:
  - Soma `totalDividendsBrl` a partir das transações de renda (`Dividendo`, `Rendimento`, `JCP`) daquele ticker.
  - Calcula o ganho total acumulado do ciclo de vida do ativo: `totalGain = (FinalBalanceBrl + TotalSalesBrl + TotalDividendsBrl) - TotalBuysBrl`.
  - Calcula o capital médio ponderado pelo tempo (**Modified Dietz**): `avgCapital = sum(flow_i * weight_i)` sobre a janela `[firstTxDate, asOfDate]` (com floor seguro de `Math.Max(avgCapital, currentInvestedBrl)` para evitar explosão quando há vendas totais e reentradas).
  - `profitabilityPct = avgCapital > 0 ? (totalGain / avgCapital) * 100 : variationPct`.
- **Alternativa considerada:** Buscar cotações diárias históricas de 5 anos no Yahoo Finance para todos os 30+ ativos em cada reconciliação. Descartada por latência e rate-limiting (429) no Yahoo; o Modified Dietz com proventos é instantâneo, determinístico e 100% server-side.

### 4. Consolidação por Classe (`classSummaries`) e Série Mensal (`monthlyProfitability`)
- **Decisão:**
  - `classSummaries`: para cada `AssetClass` presente na carteira, calcular `variationPct` (`(sumBalance - sumInvested) / sumInvested * 100`) e `profitabilityPct` (média ponderada pelo capital/saldo dos ativos da classe, ou TWR composto da classe quando RF/Previdência/Tesouro).
  - `monthlyProfitability`: para cada mês `yyyy-MM` desde `firstTransactionDate` até `asOfDate`, acumular `cdiTwrPct` a partir da série diária real BCB SGS 12 e calcular `portfolioTwrPct` via Modified Dietz / cota mensal sobre os fluxos líquidos mensais e patrimônio mensal, ancorado exatamente em `totalProfitabilityPct` no mês atual.

### 5. Exibição Lado a Lado no Flutter (Estilo Investidor10)
- **Decisão:**
  - **Cabeçalho de classe (`assets_page.dart`):** exibir saldo à direita com duas pílulas/linhas compactas: `Var. +2,68%` e `Rent. +68,75%` (usando `classSummaries` do BFF).
  - **Linha de ativo (`assets_page.dart`):** exibir saldo + linha compacta `Var. +3,22% · Rent. +67,75%` com `Flexible`/`FittedBox` para zero overflow em mobile.
  - **Raio-X (`security_raiox_pane.dart`):** exibir ambos os indicadores rotulados (`Variação` e `Rentabilidade acumulada (TWR)`).
  - **Visão Geral (`overview_sections.dart`):** exibir `Rentabilidade (TWR)` no KPI de retorno junto à `Variação`, e exibir a série `monthlyProfitability` (`Carteira TWR vs CDI`).

## Risks / Trade-offs

- **[Divergência pontual de saldo em RDB com muitos resgates líquidos vs IR retido na fonte]** → Documentar e avaliar opcionalmente em testes o efeito de resgates líquidos vs brutos; a Rentabilidade TWR (cota diária BCB) é imune a aportes/resgates e bate diretamente com o CDI acumulado do período.
- **[Densidade visual em telas mobile estreitas (`< 380px`) ao mostrar `Var.` e `Rent.` na mesma linha]** → Usar `Wrap` / layout em duas sublinhas compactas com `IBM Plex Sans` tabular (`11px`) para garantir zero `RenderFlex overflow`.
- **[Compatibilidade retroativa com snapshots antigos no Firestore]** → Todos os novos campos (`variationPct`, `profitabilityPct`, `classSummaries`, `monthlyProfitability`) são opcionais no parser JSON/Firestore com fallback seguro até a próxima reconciliação.

## Migration Plan

1. Implementar `PortfolioProfitabilityEngine` e evoluções em `FixedIncomeYieldEngine`, `TreasuryPriceService`, `PortfolioConsolidationEngine` e `FirestorePortfolioRepository` no `comprei-no-topo-api` com cobertura de testes unitários.
2. Atualizar `openspec/contracts/openapi.yaml` e `openspec/contracts/firestore-contract.json`.
3. Atualizar modelos e UI do Flutter (`assets_page.dart`, `security_raiox_pane.dart`, `overview_sections.dart`) com testes de widget/unitários.
4. Após deploy da API, executar `POST /api/v1/portfolio/reconcile` para materializar `variationPct`, `profitabilityPct`, `classSummaries` e `monthlyProfitability`.
