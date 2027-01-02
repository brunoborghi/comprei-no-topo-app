# Proposal: Deduplicação de Proventos e Paridade de Rentabilidade TWR das Classes Listadas

## Why

Numa carteira de conferência, o patrimônio por classe já estava próximo do de uma plataforma de referência, mas a **Rentabilidade (`Rent.`)** das classes listadas e o **total de proventos de 2026** divergiam de forma material. O total recebido no ano aparecia acima do da referência e do extrato detalhado. O heatmap denunciava o padrão: parte dos FIIs aparecia ~**2x**, enquanto outros batiam. A `Rent.` de FIIs, de Ações BR e de Stocks EUA também divergia. Previdência e Renda Fixa já estavam próximas.

O mesmo fluxo de eventos corporativos alimenta o ledger de proventos e o TWR mensal das classes listadas. Enquanto um rendimento de FII entrar duas vezes, o KPI de renda infla e a cota de rentabilidade também.

## What Changes

- **Identidade canônica de evento de provento:** mesclar B3, Yahoo, Brapi e CVM pelo mesmo fato econômico (`ticker` + tipo + competência mensal + valor por cota), e não só pela chave frágil `kind_exDate_amount`.
- **Uma série deduplicada para ledger e TWR:** o replay de dividendos do ativo listado (`ReplayDividendsAndEntry`) passa a usar o mesmo filtro de competência já aplicado no ledger e no TWR da classe.
- **Recebido vs Anunciado:** preservar `status` do BFF no Flutter (`Pago` vs `A Receber`); hoje o cubit marca todo lançamento BFF como `Pago`, o que zera `Anunciado` e soma PETR4/BTLG11 de dezembro no recebido.
- **Cobertura de proventos de ações:** recuperar pagamentos omitidos ou deslocados (`VALE3`, `PETR4`, `TRXF11` nov–dez, `GARE11`).
- **Rentabilidade das classes listadas:** depois da série de proventos correta, recalibrar o TWR de FIIs, Ações BR, Stocks EUA, BDRs e Cripto para a carteira real, incluindo fechamentos mensais, PTAX e posições encerradas.
- **Validação da carteira real:** reconciliar e conferir classes, heatmap 2026 e tickers âncora contra o Investidor 10. Renda Fixa e Previdência permanecem nos motores atuais, salvo regressão.

## Capabilities

### New Capabilities

*(Nenhuma. O comportamento evolui capabilities já existentes.)*

### Modified Capabilities

- `portfolio-api-and-persistence`: exige deduplicação canônica de proventos multi-fonte, uso da mesma série no ledger e no TWR, status `Pago`/`A Receber` estável e paridade de `profitabilityPct` das classes listadas após reconciliação.
- `dividends-and-ledger`: o KPI `Recebido` do ano, o heatmap e o card `Anunciado` MUST refletir apenas proventos pagos, sem duplicar o mesmo rendimento mensal de FII.
- `assets-and-custom-curves`: o cabeçalho de classe em `Meus Ativos` MUST exibir a `Rent.` da classe listada já corrigida pelo BFF, distinta da `Var.`

## Impact

- **`comprei-no-topo-api`:** `MarketProxyService`, `B3OfficialMarketDataService`, `CvmFiiDividendsService`, `AdminEndpoints` (merge CVM), `PortfolioProfitabilityEngine`, `PortfolioConsolidationEngine`, `PortfolioUseCases` e testes de domínio.
- **`comprei-no-topo-app`:** `DividendsLedgerCubit`, `dividends_ledger_page.dart`, `dividends_analytics_service.dart` e testes de cubit/widget da tela de Proventos.
- **Validação:** `POST /api/v1/admin/market/sync-official` + `POST /api/v1/portfolio/reconcile` na carteira real; changes em voo `portfolio-profitability-twr-engine` e `official-market-data-b3-bcb-pipeline` continuam com a validação âncora ainda aberta.
