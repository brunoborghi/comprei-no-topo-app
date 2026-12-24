# Proposal: Deduplicação de Proventos e Paridade de Rentabilidade TWR das Classes Listadas

## Why

Na carteira real, o patrimônio por classe já está próximo do Investidor 10, mas a **Rentabilidade (`Rent.`)** das classes listadas e o **total de proventos de 2026** divergem de forma material. Em 21/12/2026 o CNT mostrou `Recebido em 2026` **R$ 68.674,65** contra **R$ 52.883,72** no print do Investidor 10 e **R$ 55.268,11** líquidos pagos no CSV detalhado. O heatmap denuncia o padrão: `HGRU11`, `VISC11`, `XPLG11`, `VRTA11` e `BTLG11` aparecem ~**2x**, enquanto `VGIP11`, `PMLL11` e `RECR11` batem. A `Rent.` de FIIs foi **+61,08%** vs **+20,21%**, Ações BR **+212,07%** vs **+135,59%** e Stocks EUA **+245,23%** vs **+396,58%**. Previdência e Renda Fixa já estão próximas.

O mesmo fluxo de eventos corporativos alimenta o ledger de proventos e o TWR mensal das classes listadas. Enquanto um rendimento de FII entrar duas vezes, o KPI de renda infla e a cota de rentabilidade também.

## What Changes

- **Identidade canônica de evento de provento:** mesclar B3, Yahoo, Brapi e CVM pelo mesmo fato econômico (`ticker` + tipo + competência mensal + valor por cota), e não só pela chave frágil `kind_exDate_amount`.
- **Uma série deduplicada para ledger e TWR:** o replay de dividendos do ativo listado (`ReplayDividendsAndEntry`) passa a usar o mesmo filtro de competência já aplicado no ledger e no TWR da classe.
- **Recebido vs Anunciado:** preservar `status` do BFF no Flutter (`Pago` vs `A Receber`); hoje o cubit marca todo lançamento BFF como `Pago`, o que zera `Anunciado` e soma PETR4/BTLG11 de dezembro no recebido.
- **Cobertura de proventos de ações:** recuperar pagamentos omitidos ou deslocados (`VALE3`, `PETR4`, `TRXF11` nov–dez, `GARE11` R$ 249).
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
