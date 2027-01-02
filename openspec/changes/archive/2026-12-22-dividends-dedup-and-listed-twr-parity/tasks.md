# Tasks: Deduplicação de Proventos e Paridade de Rentabilidade TWR das Classes Listadas

## 1. Canonicalização de eventos no BFF

- [x] 1.1 Implementar o canonicalizador de domínio que colapsa dividendos/JCP de ações por tipo, `exDate` próxima e valor, e rendimentos de FII por competência (`paymentDate` ou `exDate`), com precedência `b3` > `brapi` > `yahoo` > `cvm`; verificar com testes unitários cobrindo `HGRU11` B3+CVM em meses deslocados, `PETR4` com arredondamento diferente e `B3SA3` com dois JCP distintos no mesmo dia.
- [x] 1.2 Aplicar o canonicalizador na escrita e na leitura de `market_corporate_events/{ticker}` em `MarketProxyService` e no merge CVM de `AdminEndpoints`; verificar com teste que um cache antigo com evento duplicado volta canônico na leitura.
- [x] 1.3 Fazer `BuildDividendsConsolidatedSummary`, `ComputeListedClassTwrPct` e `ReplayDividendsAndEntry` consumirem só a série canônica; verificar com teste de `VISC11` em que dois eventos brutos da mesma competência geram um único lançamento no ledger e um único incremento no TWR do ativo e da classe.
- [x] 1.4 Garantir que `dividendsSummary.entries` preserve `status` `Pago`/`A Receber` e que totais de renda recebida excluam `A Receber`; verificar com teste de `PETR4` com `paymentDate` futura entrando em `upcomingTotalBrl` e fora do total recebido.

## 2. Ledger Flutter: recebido, anunciado e heatmap

- [x] 2.1 Mapear `ConsolidatedDividendEntry.status` no `DividendsLedgerCubit` em vez de gravar `Pago` fixo; verificar com teste de cubit em que um lançamento BFF `A Receber` permanece `A Receber`.
- [x] 2.2 Fazer `computeSummary`, o KPI `Recebido` do ano e o heatmap somarem só proventos `Pago` com data menor ou igual a hoje, e o card `Anunciado` somar `A Receber`; verificar com teste de analytics/widget cobrindo PETR4/BTLG11 de dezembro fora do recebido.
- [x] 2.3 No fallback sem ledger BFF, aplicar o mesmo colapso de competência de FII e não marcar pagamento futuro como `Pago`; verificar com teste de cubit em que dois eventos de `HGRU11` na mesma competência geram um único lançamento.

## 3. Rentabilidade das classes listadas e validação da carteira real

- [x] 3.1 Após a série canônica, reconciliar a carteira e comparar `classSummaries` de `FIIs`, `Ações BR` e `Stocks EUA` com os cabeçalhos do Investidor 10; verificar que a `Rent.` de FIIs deixa de refletir rendimento duplicado e que `Var.` continua sendo o retorno sobre o custo remanescente.
- [ ] 3.2 Se restar gap material em Ações BR ou Stocks EUA, registrar a causa residual (evento faltante, fechamento mensal, split ou PTAX) e corrigir só esse insumo; verificar com novo reconcile e nova comparação dos cabeçalhos, sem alterar os motores de Renda Fixa e Previdência.
- [ ] 3.3 Validar numa carteira de conferência, após sync oficial e reconcile, o heatmap 2026 de `HGRU11` (`100`, não `200`), `VISC11`, `XPLG11`, `VRTA11`, `BTLG11`, `VGIP11`, `PETR4`, `VALE3`, `TRXF11` e `GARE11`, e o KPI `Recebido em 2026` líquido sem `A Receber`; verificar pelos valores observados na UI contra o CSV do Investidor 10.
- [x] 3.4 Executar `dotnet build` + `dotnet vstest` em `comprei-no-topo-api` e `flutter analyze --no-pub` + `flutter test --no-pub` em `comprei-no-topo-app`, com 100% verde e 0 issues.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Keep `portfolio-profitability-twr-engine` task 5.2 and `official-market-data-b3-bcb-pipeline` task 4.2 aligned with the real-wallet numbers produced by this change.
