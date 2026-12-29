# Tasks: Paridade da rentabilidade por ativo e por classe

Ler `proposal.md` e `design.md` desta pasta antes de começar. Ondas 0 a 5 e 6.1 a 6.3 são na API (`comprei-no-topo-api`); 6.4 em diante e a Onda 7 são no app. Cada onda é um PR. Nenhum ticker, saldo ou valor do titular entra em arquivo versionado.

Aceite comum da API: `dotnet format CompreiNoTopo.sln --verify-no-changes --no-restore`, `node tools/architecture/check.cjs`, build Release sem avisos e testes unitários 100% verdes, sem alterar expectativa existente. Aceite comum do app: `flutter analyze` com 0 problemas, `flutter test` 100% verde, `node tool/architecture/check.cjs` e `node tool/contracts/check.cjs`.

## 0. Diagnóstico (somente leitura)

- [x] 0.1 Reproduzir a busca de eventos do Yahoo com `10y` e `5y` para um ticker da B3 e um dos EUA; identificar por que `10y` devolve vazio (design D0.1).
- [x] 0.2 Ler os documentos `corporateEvents` dos quatro casos de D0.2.
- [x] 0.3 Ler `monthlyCloses` de uma ação desdobrada e decidir se há mistura de base (D0.3).
- [x] 0.4 Ler o snapshot do Tesouro e decidir o ramo de D4.2 (D0.4).
- [x] 0.5 Confirmar onde ocorre o corte de 500 e quem lê a lista cortada (D0.5).
- [x] 0.6 Escrever `diagnostico.md` nesta pasta e atualizar a coluna "Estado" de `proposal.md`. Se algum achado contrariar o design, ajustar o design antes de seguir.

## 1. API · eventos de mercado

- [x] 1.1 Testes de D1 em novo `CorporateEventHistoryTests`.
- [x] 1.2 `coveredFrom` no documento e leitura do cache por cobertura (D1.1).
- [x] 1.3 Fusão ao salvar e falha por fonte (D1.2, D1.3); `GetCorporateEventsBatchAsync` devolve os tickers em falha.
- [x] 1.4 Dedup de eventos de quantidade nos três pontos (D1.4).
- [x] 1.0 Titular: regravar o segredo `BRAPI_TOKEN` e publicar nova revisão (ver `diagnostico.md`).
- [x] 1.5 Brapi isolado e lista vazia fora da memória (D1.5, D1.6), com teste que reproduz fonte de mercado respondendo e brapi falhando.
- [x] 1.6 Aceite comum da API.

## 2. API · desdobramentos

Depende da Onda 1 só nos itens 2.4 e 2.5. Os itens 2.1 a 2.3 podem entrar antes.

- [x] 2.1 Testes de D2 em novo `CloseBasisTests.cs` e em `ObservedReturnsTests.cs`.
- [x] 2.2 `CloseBasis.Resolve` e preenchimento de `RawCloseTickers` e `UnknownCloseBasisTickers` em `ReconcilePortfolioUseCase` (D2.1, D2.2).
- [x] 2.3 Base bruta sem fator e sem bloqueio (D2.3).
- [x] 2.4 `SplitCoverageFrom` e `SplitFeedFailed`; lançamento anterior à cobertura e feed em falha (D2.4).
- [x] 2.5 Evento após venda total (D2.5).
- [x] 2.6 Aceite comum da API (itens 2.1 a 2.3 e 2.5; o 2.4 fica para depois da Onda 1). `FxSplitAndUnknownBasis` e os testes de replay mantêm as expectativas.

## 3. API · proventos na visão gerencial

Depende da Onda 1.

- [x] 3.1 Testes de D3, inclusive o de que `dividendsSummary`, `incomeBook` e a série estrita ficam idênticos.
- [x] 3.2 Direito sem data de pagamento como renda estimada (D3.1, D3.2).
- [x] 3.3 Regra contra dupla contagem (D3.3).
- [x] 3.4 Cobertura por ticker no resumo gerencial (D3.4).
- [x] 3.6 Aceite comum da API.

## 4. API · custo e preço

Independente das Ondas 1 a 3.

- [x] 4.1 Testes em `PortfolioConsolidationEngineTests.cs` e `PricingTests.cs`: compra em dólar com PTAX da data gera custo em reais e estimativa `ptax_cost`; sem PTAX mantém `missing_cost_fx`.
- [x] 4.2 Custo por PTAX (D4.1).
- [x] 4.3 Testes e correção do PU do Tesouro (D4.2).
- [x] 4.4 Classe sem preço devolve nulo (D4.3), com contrato capturado nos dois repositórios.
- [x] 4.5 Aceite comum da API e do app (contrato).

## 5. API · ativos de curva

Independente das Ondas 1 a 3.

- [x] 5.1 Testes de D5.
- [x] 5.2 Curva do cadastro em `ObservedReturns.Build` (D5.1).
- [x] 5.3 Cota por data em `ComputeDetailedAccrual` e fator diário em `ManagementInstruments` (D5.2).
- [x] 5.4 Aceite comum da API.

## 6. Classe

Depende das Ondas 3 e 5.

- [x] 6.1 Testes em novo `ManagementClassesTests.cs`: classe de dois ativos sem bloqueio; conversão interna não é fluxo; membro bloqueado em um mês deixa a classe `partial` e retoma; classe só de curva usa a média ponderada; posição encerrada entra nos meses em que existia.
- [x] 6.2 `ManagementClasses.Build` e `ManagementScope.Classes` (D6, API).
- [x] 6.3 Contrato: `openapi.yaml`, captura de execução, digests. Aceite comum da API.
- [x] 6.4 App: `ClassReturn`, `ReturnReport.classReturns` e decodificação, com teste em `test/features/portfolio/data/portfolio_read_test.dart`.
- [x] 6.5 App: `_classHeader` e `asset_class_row.dart` (D6, App), com teste de widget para `estimated`, `partial` e ausência de `classReturns`.
- [x] 6.6 App: rótulos novos em `return_reasons.dart`, com teste.
- [x] 6.7 Aceite comum do app.

## 8. Encadeamento por negócio e código anterior

Achados da validação (Onda 7). Depende da Onda 6. Só API.

- [x] 8.1 Testes de D8.1 em `ManagementInstrumentsTests`: compra grande no fim do mês depois de uma alta; posição aberta e fechada no mês com lucro; mês sem negócio igual ao de hoje.
- [x] 8.2 Âncoras por negócio em `ObservedReturns` e taxa do mês encadeada em `ManagementInstruments` (D8.1).
- [x] 8.3 Teste e regra de D8.2: ativo com meses marcados a custo usa os negócios e a marcação final.
- [x] 8.4 Teste e regra de D8.3: catálogo de mudança de código e histórico do antecessor na linha do sucessor.
- [x] 8.5 Rótulo `predecessor` no app (`return_reasons.dart`), com teste.
- [x] 8.6 Aceite comum da API e do app.

## 7. Validação

- [x] 7.1 `tool/parity/compare.cjs` e entrada ignorada pelo Git (D7), com teste em `node --test`.
- [x] 7.2 Deploy da API e do app; `POST /api/v1/portfolio/reconcile` (titular).
- [x] 7.3 Rodar a comparação e escrever `validacao.md`: grupos dentro e fora da tolerância, com a causa de cada exceção, sem valores do titular.
- [x] 7.4 Conferir no app: toda classe com posição mostra rentabilidade ou o motivo; nenhum ativo dos EUA com custo ausente; Tesouro com saldo.

## 9. Provento em duplicidade entre fontes

Achado da validação. Só API.

- [x] 9.1 Testes em `CorporateDividendCanonicalizerTests` e `IncomeBookTests`: total do feed coberto pelas parcelas de outra fonte some; parcela que falta fica como resto; feed sem outra fonte fica; mesma fonte não desconta.
- [x] 9.2 `CorporateDividendCanonicalizer.WithoutSettled` e uso nos três consumidores (D9).
- [x] 9.3 `ManagementIncome`: sai o desconto por direito oficial, fica o do recibo digitado; testes movidos.
- [x] 9.4 Aceite comum da API.
