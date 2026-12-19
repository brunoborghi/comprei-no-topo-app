# Capability: Proventos, Indicadores de Renda e Extrato

## Purpose
Consolida toda a renda passiva recebida (Dividendos, JCP, Rendimentos de FIIs) com comparativos ano a ano (YoY), Yield on Cost vs Dividend Yield, ranking de pagadores, matriz mensal e extrato completo filtrável de movimentações.

## Requirements

### Requirement: Análise Comparativa de Proventos
The `Proventos e Extrato` workspace MUST display 12m received income, monthly average, YoY growth, YoC vs DY, annual projection, unified FIRE coverage, multi-year comparison chart, top payers ranking, class distribution, and monthly dividend heatmap (`heat0`–`heat5`) adapted for mobile readability.

#### Scenario: Heatmap legível no mobile sem ruído visual
- GIVEN the user opens `Mapa Anual (Heatmap)` on a mobile viewport (`< 768px`)
- WHEN the monthly dividend matrix renders
- THEN months without dividends MUST render as clean neutral cells (without repeating `N/D` text in every empty cell)
- AND the total `Recebido` column MUST remain completely visible without clipping the currency value.

#### Scenario: Filtragem de extrato por grupo e busca textual
- GIVEN the user switches to the `Extrato` tab and filters by group (`Negociação`, `Renda`, `Fluxo externo`, `Custo`) or ticker search
- WHEN the filter state updates
- THEN the ledger MUST update synchronously displaying dates formatted in `dd/MM/yyyy` and distinct semantic icons/colors differentiating buys/contributions, dividends/income, and sells/withdrawals.
