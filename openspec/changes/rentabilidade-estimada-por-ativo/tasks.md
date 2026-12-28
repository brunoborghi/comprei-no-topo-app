# Tasks: Rentabilidade estimada por ativo

Ler `proposal.md` e `design.md` desta pasta antes de começar. As ondas 1 e 2 são na API (`comprei-no-topo-api`); as ondas 3 e 4 são no app (`comprei-no-topo-app`). A onda 3 pode começar depois da 1.1, com o contrato de D3.

## 1. API · série gerencial por ativo

- [x] 1.1 Em `src/CompreiNoTopo.Domain/Services/ManagementScope.cs`, adicionar o record `ManagementInstrument` e a propriedade `Instruments` (design D3). Aceite: `dotnet build` sem avisos novos.
- [x] 1.2 Criar `src/CompreiNoTopo.Domain/Services/ManagementInstruments.cs` com `Build` conforme design D4 e D5. Não alterar `ManagementBalances`, `ManagementIncome` nem `ObservedReturns.Link`.
- [x] 1.3 Ligar em `ObservedReturns.Build` (design D6).
- [x] 1.4 Criar `tests/CompreiNoTopo.Tests/Domain/ManagementInstrumentsTests.cs`, no molde de `ManagementScopeTests.cs` (helper `Buy`, `ConsolidationMarketContext`, `PortfolioConsolidationEngine.BuildConsolidatedSummary`). Um teste por caso:
  - a) Série comprovada (`RawCloseBasis: true`, dividendos conhecidos vazios): `linkedPct` igual ao `LinkedPct` do último ponto da série estrita; `linkedQuality == "verified"`; `estimates` vazio.
  - b) `IncomeUnavailable: true` com um `Dividendo` pago no livro: `linkedPct` não nulo, inclui o provento, `linkedQuality == "estimated"`, `estimates["known_payments_only"] >= 1`. No mesmo relatório, o último ponto da série estrita tem `LinkedPct == null` e `Gap == "income_coverage"`.
  - c) Mês sem fechamento no meio da série: o ativo não bloqueia; a estimativa `prior_close` ou `ledger_cost` aparece em `estimates`.
  - d) Ticker com `Desdobramento` no livro e `CorporateSplitsByTicker` preenchido: todos os meses com fonte `close` usam custo (`split_cost`), inclusive os anteriores ao evento; o último mês usa `position_mark` e `linkedPct` reflete o saldo da posição.
  - e) Compra, venda total, meses com provento residual e recompra: `linkedPct` não nulo, `blocker == null`, os meses zerados não entram em `months`.
  - f) Mês com saldo muito menor que o aporte (taxa `<= -100`): `linkedPct == null`, `blocker == "invalid_rate"`, `blockerMonth` é o mês.
  - i) Compra única no último dia do mês por valor 2% acima de `quantidade × fechamento`: a taxa do mês de abertura é `-2%` aproximadamente, não a taxa amplificada pelo peso do dia.
  - g) Posição em `positions` sem transações: registro com `blocker == "unsupported_book"`.
  - h) Ida e volta `FirestorePortfolioRepository.UnpackReturns(PackReturns(report))` preserva `Instruments`; duas execuções com os mesmos insumos produzem a mesma `Revision`.
- [x] 1.5 Aceite da onda: `dotnet build` e `dotnet test` 100% verdes; `ManagementScopeTests`, `ObservedReturnsTests` e `DailyTwrTests` sem alteração de expectativa.

## 2. API · contrato

- [x] 2.1 No app, em `openspec/contracts/openapi.yaml`, no schema `managementScope`, adicionar `instruments` (array; item com `key`, `linkedPct` number|null, `linkedQuality` enum `estimated|verified|unavailable`, `from` string|null no padrão `^[0-9]{4}-[0-9]{2}$`, `months` integer mínimo 0, `estimates` objeto de inteiros, `blocker` string|null, `blockerMonth` string|null). Não entra em `required`, para aceitar relatórios antigos.
- [x] 2.2 Atualizar `tool/contracts/` seguindo `tool/contracts/README.md`: mesma captura em `contracts.runtime.json` nos dois projetos, SHA-256 em `architecture/runtime.sha256` nos dois, `runtimeDigest` e o digest de `ReturnReport` em `tool/contracts/reference.json`. Aceite: `node tool/contracts/check.cjs` e `node --test tool/contracts/check.test.cjs` passam, como no CI (`.github/workflows/ci-pr.yml`).

## 3. App · dados

- [x] 3.1 Em `lib/features/portfolio/domain/entities/portfolio_reports.dart`, adicionar a entidade `InstrumentReturn` (`key`, `linkedPct`, `linkedQuality`, `from`, `months`, `estimates`, `blocker`, `blockerMonth`; Equatable, Dart puro) e `ReturnReport.instrumentReturns` (lista imutável, padrão vazia; incluir em `props` e no `copyWith`, se houver).
- [x] 3.2 Em `lib/features/portfolio/data/models/portfolio_reports_model.dart`, decodificar `managementScope.instruments`. Item sem `key` texto é descartado. `linkedPct` não numérico ou não finito vira `null`.
- [x] 3.3 Em `PortfolioAssetEntity` e `PortfolioAssetModel`, adicionar `profitabilityQuality` (String?) e `profitabilityBlocker` (String?) no construtor, `copyWith`, `fromEntity`, `_fromMap`, `toJson` e `toEntity`. Em `PortfolioAssetEntity.props`, incluir os dois campos novos e também `profitabilityPct` e `profitabilityMethod`, hoje ausentes.
- [x] 3.4 Em `portfolio_api_datasource.dart`, `_parseSnapshot` e `_parseAsset`, aplicar a regra de origem do design D7.
- [x] 3.5 Testes em `test/features/portfolio/data/`:
  - relatório com `instruments`: o ativo recebe `linkedPct`, qualidade e bloqueio do bloco novo, mesmo quando a série estrita tem outro valor;
  - ticker do ativo em minúsculas ou com espaços casa com a chave;
  - ativo bloqueado: `observedReturn == null` e `profitabilityBlocker` preenchido;
  - relatório sem `instruments`: resultado idêntico ao atual (usar um fixture existente).
- [x] 3.6 Aceite da onda: `flutter analyze` com 0 problemas e `flutter test` 100% verde.

## 4. App · exibição

- [x] 4.1 Extrair `returnReasonLabel` para `lib/core/copy/return_reasons.dart` e acrescentar os códigos do design D8. `management_returns_table.dart` passa a usar a função; os textos existentes não mudam.
- [x] 4.2 Raio-X: `security_raiox_pane_listed.dart` (chave `raiox_twr_profitability`) e os dois blocos de `security_raiox_pane_bonds.dart`, conforme design D8.
- [x] 4.3 Detalhe da linha em `asset_perspectives.dart`, conforme design D8.
- [x] 4.4 Testes de widget do Raio-X:
  - qualidade `estimated`: o texto termina em "· Estimada";
  - bloqueio `invalid_rate`: o texto é `Rentabilidade indisponível · ${returnReasonLabel('invalid_rate')}`, montado no teste com a própria função;
  - qualidade `verified` ou nula: o texto é o atual.
- [x] 4.5 Não se aplica: nenhum preview do Widgetbook constrói `PortfolioAssetEntity` com rentabilidade. `lib/widgetbook/catalog_fixtures.dart` usa um modelo próprio e o único `PortfolioAssetEntity` do catálogo é o de lacunas de preço.
- [x] 4.6 Aceite da onda: `flutter analyze` com 0 problemas, `flutter test` 100% verde, nenhum golden existente alterado sem ser um dos casos acima.

## 5. Validação em produção (titular)

- [ ] 5.1 Deploy da API e, em seguida, `POST /api/v1/portfolio/reconcile`.
- [ ] 5.2 Conferir em `GET /api/v1/portfolio` que `consolidatedSummary.returns.managementScope.instruments` tem um registro por ativo em carteira.
- [ ] 5.3 Conferir em `Meus ativos` que os ativos listados passam a mostrar rentabilidade, que os de desdobramento e os sem fechamento mensal aparecem como estimados, e que o ativo de cripto deixa de mostrar acumulado abaixo de -100%.
- [ ] 5.4 Conferir que a rentabilidade da carteira e a tabela mensal de `Visão geral` não mudaram.
