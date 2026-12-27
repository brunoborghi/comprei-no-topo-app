# Proposal: Câmbio de cripto e desdobramentos na série mensal de retornos

## Why

A série mensal estrita de retornos (`ObservedReturns.Build`, na API) calcula o saldo de fechamento de ativos listados como `quantidade × fechamento mensal × câmbio`. Dois defeitos tornam esse saldo errado, verificados em produção:

1. **Cripto cadastrada em reais.** O fechamento de cripto é buscado no Yahoo como `<TICKER>-USD` (`MarketProxyService.ToYahooCandidates`), em dólar. `Build` decide o câmbio pela moeda das transações; quando elas estão em BRL, usa câmbio `1`. O saldo de todos os meses fica dividido pela cotação do dólar. No mês da compra a taxa fica abaixo de -100% e o acumulado do ativo e da classe Cripto fica abaixo de -1000%. Esse número é exibido hoje como "comprovado".

2. **Desdobramento, grupamento e bonificação.** Os fechamentos vêm do campo `quote.close` do Yahoo (`MarketProxyService.GetCandlesAsync`), que é ajustado por desdobramentos até hoje. A quantidade do livro é a da época. Consequências:
   - nos meses **anteriores** a um evento ocorrido com a posição aberta, o saldo fica dividido pelo fator do evento e o mês sai como bom;
   - nos meses **a partir** do evento, o mês é bloqueado com `split_basis`;
   - `firstSplit` considera todos os eventos do histórico de mercado, inclusive os anteriores à primeira compra, e bloqueia ativos que nunca tiveram evento com a posição aberta.

Os dois defeitos também entram em `managementScope.months` (a tabela mensal da carteira), porque `ManagementBalances` repassa o saldo da série estrita quando o mês não tem bloqueio.

## What Changes

- **Cripto:** fechamento de cripto passa a ser convertido pelo câmbio mensal quando a cotação é em dólar, independentemente da moeda das transações.
- **Base declarada dos fechamentos:** o contexto de mercado passa a declarar que os fechamentos mensais são ajustados por desdobramentos (`SplitAdjustedCloses`).
- **Eventos fora do período da posição** deixam de bloquear o ativo.
- **Eventos conciliados** entre o mercado e o livro passam a ajustar a quantidade dos meses anteriores ao lançamento, com a estimativa `split_adjusted`. Os meses posteriores voltam a ser calculados.
- **Eventos não conciliados** bloqueiam todos os meses do ativo com fechamento de mercado, não só os posteriores.
- **App:** rótulo em português para a estimativa `split_adjusted`.

Sem a declaração `SplitAdjustedCloses`, o comportamento atual é preservado integralmente.

## Capabilities

### Modified

- `portfolio-api-and-persistence`: saldo de fechamento mensal de cripto e de ativos com eventos de quantidade.
- `portfolio-overview`: rótulo da nova estimativa na memória da rentabilidade.

## Impact

- **API (`comprei-no-topo-api`)**
  - `src/CompreiNoTopo.Domain/Services/ObservedReturns.cs`
  - `src/CompreiNoTopo.Domain/Services/PortfolioConsolidationEngine.cs` (`ConsolidationMarketContext`)
  - novo `src/CompreiNoTopo.Domain/Services/SplitReconciliation.cs`
  - `src/CompreiNoTopo.Application/UseCases/Portfolio/PortfolioUseCases.cs`
  - testes em `tests/CompreiNoTopo.Tests/Domain/`
- **App (`comprei-no-topo-app`)**
  - `lib/features/portfolio/presentation/widgets/returns_audit.dart`
  - `lib/features/portfolio/presentation/widgets/management_returns_table.dart` (ou `return_reasons.dart`, se a mudança `rentabilidade-estimada-por-ativo` já tiver sido aplicada)
- **Números que mudam depois da reconciliação:** rentabilidade do ativo e da classe Cripto; meses de ativos com eventos de quantidade; por consequência, meses da tabela mensal da carteira e a `revision` do relatório. `dailyTwr` não muda.
- **Relação com `rentabilidade-estimada-por-ativo`:** independentes; podem ser aplicadas em qualquer ordem.
