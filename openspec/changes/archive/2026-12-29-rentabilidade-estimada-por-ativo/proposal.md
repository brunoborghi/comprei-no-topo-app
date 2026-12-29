# Proposal: Rentabilidade estimada por ativo

## Why

Em produção, a maioria dos ativos aparece com "Rentabilidade indisponível" em `Meus ativos` e no Raio-X, enquanto a carteira mostra a rentabilidade normalmente.

A causa está na origem do número, não na tela:

- O app lê a rentabilidade do ativo em `consolidatedSummary.returns.instruments[].points[-1].linkedPct` (`lib/features/portfolio/data/datasources/portfolio_api_datasource.dart`, `_parseSnapshot`).
- Essa é a série mensal **estrita** de `ObservedReturns.Build` (API). Ela só calcula um mês quando todos os insumos estão comprovados, e o acumulado (`LinkedPct`) nunca se recupera depois de um mês vazio.
- Em produção `IncomeUnavailable` fica verdadeiro para a carteira inteira (`incomeBook.complete == false`), então todo mês de todo ativo listado recebe `income_coverage`. Só escapam as classes que não dependem de proventos (Renda Fixa e Cripto).
- A carteira não sofre porque usa `dailyTwr` e `managementScope`, que aceitam estimativas rotuladas (custo, último preço, apenas pagamentos conhecidos). Não existe série equivalente por ativo.

## What Changes

- **API:** `returns.managementScope` ganha `instruments[]`, um resumo gerencial por ativo em carteira com o acumulado estimado, a qualidade, os tipos de estimativa usados e, quando não há número, o motivo e o mês do bloqueio. O cálculo reusa `ManagementBalances.Resolve` e `ManagementIncome.Resolve`.
- **API:** a série estrita (`instruments`, `classes`, `portfolio`), `dailyTwr` e os meses de `managementScope` **não mudam**.
- **App:** a rentabilidade do ativo passa a vir de `managementScope.instruments[]` quando presente, com queda para o comportamento atual em relatórios antigos.
- **App:** o ativo passa a carregar a qualidade ("Estimada") e o motivo do bloqueio, exibidos no Raio-X e no detalhe da linha. Nenhum número é recalculado no cliente.

Fora do escopo, registrado em `design.md`: correção da série estrita (câmbio de cripto, fechamentos ajustados antes de desdobramento, `IncomeUnavailable` global).

## Capabilities

### Modified

- `portfolio-api-and-persistence`: novo bloco `managementScope.instruments[]` no relatório de retornos.
- `assets-and-custom-curves`: origem, qualidade e motivo da rentabilidade por ativo em `Meus ativos` e no Raio-X.

## Impact

- **API (`comprei-no-topo-api`)**
  - novo `src/CompreiNoTopo.Domain/Services/ManagementInstruments.cs`
  - `src/CompreiNoTopo.Domain/Services/ManagementScope.cs` (propriedade `Instruments`)
  - `src/CompreiNoTopo.Domain/Services/ObservedReturns.cs` (uma chamada em `Build`)
  - novo `tests/CompreiNoTopo.Tests/Domain/ManagementInstrumentsTests.cs`
- **App (`comprei-no-topo-app`)**
  - `openspec/contracts/openapi.yaml` e `tool/contracts/`
  - `lib/features/portfolio/domain/entities/portfolio_reports.dart`, `portfolio_asset_entity.dart`
  - `lib/features/portfolio/data/models/portfolio_reports_model.dart`, `portfolio_asset_model.dart`
  - `lib/features/portfolio/data/datasources/portfolio_api_datasource.dart`
  - `lib/features/assets/presentation/` (quatro pontos de exibição, alteração aditiva)
- **Operação:** o relatório persistido não é recalculado por uma atualização de código. Depois do deploy da API é preciso reconciliar a carteira (`POST /api/v1/portfolio/reconcile`) para o bloco novo existir.
- **Revisão do relatório:** `revision` muda na primeira reconciliação, porque `managementScope` entra no hash. `qualityVersion` permanece `1`.
