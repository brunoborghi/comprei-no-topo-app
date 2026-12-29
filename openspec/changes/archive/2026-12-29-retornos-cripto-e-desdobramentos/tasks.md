# Tasks: Câmbio de cripto e desdobramentos na série mensal de retornos

Ler `proposal.md` e `design.md` desta pasta antes de começar. As ondas 1 e 2 são na API (`comprei-no-topo-api`) e independentes entre si. A onda 3 é no app. Os testes novos seguem o molde de `tests/CompreiNoTopo.Tests/Domain/ObservedReturnsTests.cs` (helpers `Tx`, `Book`, `Market`, `Build`).

## 1. API · câmbio de cripto

- [x] 1.1 Aplicar o design D1 em `ObservedReturns.Build`.
- [x] 1.2 Testes em `ObservedReturnsTests.cs`:
  - a) Cripto com transações em BRL, fechamento `100` e câmbio mensal `5`: saldo `= quantidade × 500`, `Source == "close_fx"`, `Gap == null`. Com compra no dia 1 ao preço equivalente, a taxa do mês é `0`.
  - b) Mesmo caso sem câmbio no mês: saldo nulo e `Gap == "missing_close"`.
  - c) Ticker de cripto terminado em `-BRL`: câmbio `1`, `Source == "close"`.
  - d) Cripto com transações em USD: resultado idêntico ao de antes da mudança.
- [x] 1.3 Aceite: `dotnet build` e `dotnet test` 100% verdes, sem alterar expectativa de teste existente.

## 2. API · desdobramentos

- [x] 2.1 Adicionar `SplitAdjustedCloses` ao fim de `ConsolidationMarketContext` e ligá-lo em `ReconcilePortfolioUseCase` (design D2).
- [x] 2.2 Criar `SplitReconciliation` (design D3) com testes próprios em `tests/CompreiNoTopo.Tests/Domain/SplitReconciliationTests.cs`:
  - a) Evento de mercado anterior à primeira compra: `Reconciled`, `Pending` vazio.
  - b) Evento de mercado com a posição zerada entre duas posições: ignorado.
  - c) Desdobramento fator 20 no mercado e `Desdobramento` com `EventFactor = 20` no livro, três dias depois: conciliado, um item em `Pending` com a data do livro.
  - d) Bonificação de 5% no mercado (fator `1.05`) e `Bonificação` no livro com quantidade arredondada para baixo, 40 dias depois: conciliado.
  - e) Evento de mercado com posição aberta e sem lançamento no livro: não conciliado.
  - f) Lançamento no livro sem evento de mercado: não conciliado.
  - g) Grupamento 10:1 (fator de mercado `0.1`) com `EventFactor = 10` e com `EventFactor = 0.1` no livro: conciliado nos dois casos.
  - h) Fatores divergentes em mais de 2%: não conciliado.
- [x] 2.3 Aplicar o design D4 em `ObservedReturns.Build`.
- [x] 2.4 Testes em `ObservedReturnsTests.cs`, todos com `SplitAdjustedCloses = true` e `RawCloseBasis = false`:
  - a) Compra em janeiro, desdobramento 1:2 conciliado em março, fechamentos ajustados `5, 5, 5`: saldo de janeiro e fevereiro `= quantidade × 2 × 5` com `Estimate == "split_adjusted"`; março em diante sem estimativa; nenhum mês com `Gap == "split_basis"`; taxa `0` em todos os meses.
  - b) Mesmo caso sem o lançamento no livro: todos os meses com `Gap == "split_basis"` e saldo nulo, inclusive janeiro e fevereiro.
  - c) Evento de mercado anterior à primeira compra: nenhum mês com `split_basis`.
  - d) Mesmo livro do caso (a) com `SplitAdjustedCloses = false`: resultado idêntico ao atual (regressão).
  - e) Ticker em `RawCloseTickers`: nenhum fator aplicado.
- [x] 2.5 Aceite: `dotnet build` e `dotnet test` 100% verdes. `FxSplitAndUnknownBasis` e os testes de replay continuam com as expectativas atuais; se algum replay mudar, parar e reportar.

## 3. App · rótulo

- [x] 3.1 Aplicar o design D5.
- [x] 3.2 Teste em `test/returns_audit_test.dart`: ponto com `estimate == 'split_adjusted'` mostra "Quantidade ajustada pelo desdobramento".
- [x] 3.3 Aceite: `flutter analyze` com 0 problemas e `flutter test` 100% verde.

## 4. Validação em produção (titular)

- [ ] 4.1 Deploy da API e `POST /api/v1/portfolio/reconcile`.
- [ ] 4.2 Cripto: em `Memória da rentabilidade`, o saldo do mês da compra fica próximo do valor aportado e o acumulado do ativo e da classe fica acima de -100%.
- [ ] 4.3 Ativo com desdobramento lançado no extrato: os meses anteriores ao evento mostram "Quantidade ajustada pelo desdobramento" e os posteriores voltam a ter retorno.
- [ ] 4.4 Ativo comprado depois do último evento de mercado: deixa de mostrar bloqueio por desdobramento.
- [ ] 4.5 Ativo com evento de mercado e sem lançamento no extrato: continua bloqueado. Lançar o evento em `Extrato` e reconciliar de novo.
- [ ] 4.6 Conferir a tabela mensal da carteira em `Visão geral`: os meses de ativos com eventos mudam; anotar as diferenças relevantes antes de aceitar.
