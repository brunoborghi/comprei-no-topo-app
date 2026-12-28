# Design: Paridade da rentabilidade por ativo e por classe

Caminhos da API relativos a `comprei-no-topo-api/src/`. Abreviações: `Dom` = `CompreiNoTopo.Domain/Services/`, `App` = `CompreiNoTopo.Application/UseCases/Portfolio/`, `Mkt` = `CompreiNoTopo.Infrastructure/Market/`, `FS` = `CompreiNoTopo.Infrastructure/Persistence/Firestore/`.

Números de linha são de `main` em 28/12/2026 e servem de ponto de partida; confirme antes de editar.

## Regras gerais

- Teste de aceite antes do código, no molde dos testes vizinhos.
- Nenhum ticker, saldo ou valor do titular em código, teste, log, commit ou PR. Os testes usam livros sintéticos.
- Diferenciar zero, ausente e estimado: todo número novo que dependa de aproximação leva um código de estimativa.
- Não alterar expectativa de teste existente para fazer passar. Se um teste de replay mudar, parar e reportar.
- Cada onda é um PR. A ordem é a numérica; as Ondas 4 e 5 não dependem das Ondas 1 a 3.

## D0. Diagnóstico (Onda 0)

Somente leitura. O resultado entra em `diagnostico.md` nesta pasta, descrito por tipo de ativo ("uma ação com desdobramento em 2021"), sem ticker nem valor.

1. **Eventos `10y`.** Em produção, `GET /api/v1/market/events?tickers=…&range=10y` devolveu lista vazia para tickers em que o padrão `5y` devolveu eventos do Yahoo. Reproduzir localmente `FetchYahooEventsAndMetaAsync` com `10y` e `5y` para um ticker da B3 e um dos EUA. Verificar: resposta do Yahoo para a faixa, limite de 4 s por ticker (`Mkt/MarketProxyService.CorporateEvents.cs:135-145`), e a entrada de memória `events:{ticker}|{range}` (`:232`).
2. **Documentos de eventos.** Para um ticker de cada caso (desdobramento antigo na B3, desdobramento nos EUA, bonificação, só dividendos), ler `market/shared/corporateEvents/{ticker}`: fontes, evento mais antigo, contagem de desdobramentos por data, `updatedAt`.
3. **Base dos fechamentos.** Em `market/shared/monthlyCloses/{ticker}` de uma ação com desdobramento, ler `origins` e comparar os valores anteriores ao evento com a cotação bruta da época.
4. **Tesouro.** Ler `market/shared/snapshots/treasury`: presença do alias do título do titular em `unitPrices` e data do snapshot. Decide entre os ramos de D4.2.
5. **Corte de 500.** `dividendsSummary.entries` e `incomeBook.rights` saem com exatamente 500 itens. Confirmar em `Dom/PortfolioConsolidationEngine.cs:628-630` se o corte ocorre depois dos totais e se o resumo gerencial lê a lista cortada.

Critério de saída: cada item "a confirmar" da proposta vira "confirmado" ou "descartado", com a evidência.

## D1. Eventos de mercado (Onda 1)

Arquivos: `Mkt/MarketProxyService.CorporateEvents.cs`, `Mkt/MarketProxyService.Dividends.cs`, `FS/FirestoreSharedMarketRepository.cs`, `Mkt/OfficialDividendCacheSyncService.cs`.

1. **Faixa coberta.** O documento passa a guardar `coveredFrom` (data ISO do início da faixa efetivamente coletada com sucesso no Yahoo). Um pedido cuja faixa começa antes de `coveredFrom` não é atendido pelo cache e dispara coleta. A entrada de memória deixa de ser por faixa: guarda a lista completa e filtra na saída.
2. **Fusão ao salvar.** `GetCorporateEventsAsync` passa a fundir o resultado novo com o documento salvo, com a mesma regra de `MergeOfficialDividendHistory`. Evento salvo só sai se a mesma fonte o devolver revisado.
3. **Falha não é vazio.** O resultado da coleta carrega, por fonte, `ok` ou `failed`. Com Yahoo `failed`, os eventos de quantidade salvos são mantidos e `coveredFrom` não avança. `GetCorporateEventsBatchAsync` devolve, além do mapa, o conjunto de tickers cuja coleta falhou.
4. **Dedup de eventos de quantidade.** Chave `kind + exDate + numerator + denominator`, aplicada em `MergeOfficialDividendHistory`, em `CanonicalizeServerEvents` e, por defesa, em `App/ReconcilePortfolioUseCase.cs:87-104`.
5. **Brapi isolado.** O token é normalizado na leitura (`Trim`, remoção de U+FEFF); se restar caractere fora do ASCII imprimível, o brapi é desligado na inicialização com um único aviso em log, sem o valor. A chamada ao brapi deixa de entrar no `Task.WhenAll` com prazo comum: cada fonte tem seu prazo e o resultado das que responderam é usado. Requisição que falha antes de sair (`HttpRequestException` sem resposta) não é repetida.
6. **Lista vazia não vai para a memória** quando alguma fonte falhou. A reconciliação usa o documento salvo, de qualquer idade, quando a coleta falha.

Testes: `MarketProxyEventsFilterTests` (fusão preserva desdobramento salvo quando a coleta nova traz só proventos; desdobramento repetido vira um; faixa menor não reduz o documento; falha do Yahoo mantém o salvo).

## D2. Desdobramentos (Onda 2)

Arquivos: `Dom/SplitReconciliation.cs`, `Dom/ObservedReturns.cs`, `App/ReconcilePortfolioUseCase.cs`, `Dom/PortfolioConsolidationEngine.cs` (`ConsolidationMarketContext`).

O diagnóstico (0.3) mostrou que os fechamentos da B3 são brutos e os dos EUA são ajustados. A base passa a ser decidida por ticker.

1. **Base por ticker.** Novo `Dom/CloseBasis.cs`, função pura `Resolve(closes, events) -> "raw" | "adjusted" | "unknown"`. Para cada evento de quantidade (do livro ou do feed) com fator `f` fora de `[0.9, 1.1]` e com fechamento no mês anterior (`a`) e no mês do evento (`b`): se `a / b` está a até 25% de `f`, o evento indica base bruta; se `a / b` está entre `0.6` e `1.67` e `f` está fora desse intervalo, indica base ajustada. Todos os eventos testáveis concordam: essa é a base. Sem evento testável: `raw` para ticker da B3 e `adjusted` para os demais. Eventos discordantes: `unknown`.
2. **Uso em `ReconcilePortfolioUseCase`.** Preenche `RawCloseTickers` com os tickers de base `raw`. `SplitAdjustedCloses` continua `true` e passa a valer só para os demais. Novo `UnknownCloseBasisTickers` ao fim de `ConsolidationMarketContext`; ticker nele tem todos os meses com fechamento de mercado bloqueados com `split_basis`.
3. **Base bruta.** Com `rawBasis`, `ObservedReturns` não aplica fator e não bloqueia por desdobramento: a quantidade do livro na data vezes o fechamento bruto é o saldo. Conferir que o ramo `rawBasis` atual já faz isso para lançamentos de `Desdobramento`, `Grupamento` e `Bonificação`; se o mês do evento ficar inconsistente porque o lançamento do livro tem data diferente da data-ex, o mês do evento usa a quantidade posterior ao lançamento quando o fechamento já é pós-evento.
4. **Base ajustada, lançamento anterior à cobertura do feed.** `ConsolidationMarketContext` ganha `IReadOnlyDictionary<string, DateOnly>? SplitCoverageFrom = null` (o `coveredFrom` de D1) e `IReadOnlySet<string>? SplitFeedFailed = null`. Em `SplitReconciliation.Resolve`, lançamento do livro sem par e anterior a `SplitCoverageFrom[ticker]` é aceito com o fator do livro. Ticker em `SplitFeedFailed`: `plan` nulo e regra anterior a `retornos-cripto-e-desdobramentos`.
5. **Base ajustada, evento após venda total.** O plano passa a devolver `Later` (eventos de mercado posteriores à última posição) e `ObservedReturns` aplica o produto desses fatores aos meses em que havia posição.

Testes: novo `CloseBasisTests.cs` com as quatro séries do diagnóstico (duas brutas, duas ajustadas, valores sintéticos de mesma proporção), uma série sem evento para cada bolsa e uma discordante. Em `ObservedReturnsTests.cs`: desdobramento 1:3 em base bruta com lançamento no livro dá taxa do mês coerente e nenhum `split_basis`, mesmo sem evento de mercado; em base ajustada os casos de `retornos-cripto-e-desdobramentos` continuam passando; lançamento anterior à cobertura concilia; evento após venda total ajusta os meses anteriores.

## D3. Proventos na visão gerencial (Onda 3)

Arquivos: `Dom/ManagementIncome.cs`, `Dom/ManagementInstruments.cs`, `Dom/ObservedReturns.cs` (só o que alimenta o resumo gerencial), `Dom/PortfolioProfitabilityEngine.Income.cs` (somente leitura do que já produz).

Regra: o livro oficial (`dividendsSummary`, `incomeBook`, série estrita) não muda. A mudança é restrita a `ManagementIncome.Resolve`.

1. **Direito sem data de pagamento.** Um direito `missing_payment` com quantidade e valor unitário conhecidos passa a contar no mês da data-ex, com estimativa `ex_date_income`. Em dólar: líquido de 30% e convertido pela PTAX de venda da data-ex (`ObservedReturns.PtaxSale`); sem PTAX, o mês segue bloqueado com `missing_fx`.
2. **Evento não rotulado como JCP.** Evento do Yahoo em ticker da B3 é contado pelo valor bruto, com a estimativa `ex_date_income`. A qualidade do ativo fica `estimated`. Não se tenta separar JCP.
3. **Sem dupla contagem.** Se existe, para o mesmo ticker, um direito oficial `paid` com data-base a até 5 dias da data-ex do evento do Yahoo e valor unitário a até 2%, o evento do Yahoo é ignorado.
4. **Cobertura por ticker.** `income_coverage` no resumo gerencial passa a ser avaliado por ticker: bloqueia só o ativo cujo ticker está em falha de coleta (D1.3) ou sem nenhum evento e sem confirmação de ausência. A flag global `IncomeUnavailable` continua valendo para a série estrita.

Testes em `ManagementInstrumentsTests.cs` e novo `ManagementIncomeTests.cs`: direito sem pagamento conta no mês da data-ex com estimativa; em dólar aplica 30% e PTAX; direito oficial equivalente evita dupla contagem; sem PTAX bloqueia; a série estrita e `dividendsSummary` ficam idênticas.

## D4. Custo e preço (Onda 4)

### D4.1 Custo em reais de compras em dólar
Arquivo: `Dom/PortfolioConsolidationEngine.cs:237-247` e `:322`.

Para transação em USD fora de conversão, quando `TotalBrl` é ambíguo (a até 5% do custo nativo): `fx = ObservedReturns.PtaxSale(data, marketContext.DailyPtaxSales)`, com o mesmo arredondamento de `ObservedReturns.cs:250`. Com PTAX, o custo entra em `InvestedBrl`, o ticker não entra em `unknownCost`, e `Pricing` leva a estimativa `ptax_cost`. Sem PTAX, mantém `missing_cost_fx`. Bonificação em dólar usa a PTAX da data.

Renomear `DailyTwr.LastPtaxDate` não é necessário: em produção ele coincide com a última operação em dólar.

### D4.2 PU do Tesouro
Arquivos: `Dom/PortfolioConsolidationEngine.cs:408-429`, `Mkt/TreasuryPriceService.cs`, `Dom/AssetPricing.cs`.

- Causa confirmada no diagnóstico (0.4): o preço existe e é rejeitado pela igualdade. Substituir a igualdade exata com o histórico do mês de corte por: usar o PU mais recente disponível, com sua data-base; rejeitar só se a data-base tiver mais de 10 dias corridos.
- `Pricing.AsOf` passa a ser a data-base do PU.
- `TreasuryPriceService`: não publicar snapshot quando a planilha oficial falhou; não sobrescrever PU datado por PU sem data; registrar a falha em log sem valores.
- Meses anteriores sem histórico continuam `missing_close`.

### D4.3 Classe sem preço
Arquivo: `Dom/PortfolioProfitabilityEngine.AssetClasses.cs:33-38`.

Quando todo ativo da classe tem `Pricing.Reason` e não tem rentabilidade, `ProfitabilityPct` e `VariationPct` da classe saem nulos. Isso muda o contrato: campo anulável em `PortfolioEntities.cs:132-139`, `FS/FirestorePortfolioRepository.cs:211, 412-421` e nos contratos dos dois repositórios.

## D5. Ativos de curva (Onda 5)

Arquivos: `Dom/ObservedReturns.cs:207, 300-321`, `Dom/ManagementInstruments.cs`, `Dom/FixedIncomeYieldEngine.cs`.

1. **Curva do cadastro.** Quando nenhum lançamento do ativo tem `YieldCurve`, `ObservedReturns.Build` usa `position.YieldCurve`. O saldo mensal sai com fonte `curve` e estimativa `asset_curve`. Para `ipca_plus`, passar `HistoricalMonthlyIpcaPct` e bloquear com `missing_rate` o mês sem índice.
2. **Fator diário no resumo gerencial.** `FixedIncomeYieldEngine.ComputeDetailedAccrual` passa a expor a cota por data (hoje só o total em `TwrProfitabilityPct`). Em `ManagementInstruments`, ativo com curva única e avaliação válida usa, como taxa do mês, a razão entre a cota do fim e a do início do mês, em vez de Dietz. Meses sem saldo têm taxa zero e preservam o acumulado. Estimativa: `daily_curve`.
3. A série estrita não muda de método.

Testes: previdência com curva só no cadastro e 12 aportes mensais dá o acumulado da curva, não o do último mês; RDB com resgate total no dia 5 e reaplicação no dia 25 acumula só os dias aplicados; RDB continuamente aplicado dá o mesmo resultado de antes a até 0,05 ponto.

## D6. Rentabilidade gerencial por classe (Onda 6)

### API
Arquivos: novo `Dom/ManagementClasses.cs`, `Dom/ManagementScope.cs`, `Dom/ObservedReturns.cs`, `Dom/ManagementInstruments.cs`.

`ManagementInstruments.Build` passa a devolver também os meses resolvidos por ativo (saldo, fluxo, fluxo ponderado, renda, taxa, estimativa, bloqueio). Inclui posições encerradas: a classe precisa delas.

`ManagementClasses.Build` agrega por classe e mês:
- soma saldo, fluxo, fluxo ponderado e renda dos membros com exposição no mês;
- conversão entre ativos da mesma classe não é fluxo da classe;
- taxa do mês por Dietz sobre os agregados, com as mesmas regras de abertura e saída de `ManagementInstruments.Link`;
- exceção: classe composta só por ativos `daily_curve` usa a média das taxas dos membros ponderada pelo saldo inicial mais o fluxo ponderado;
- um membro bloqueado no mês bloqueia o mês da classe com o motivo dele; o acumulado é retomado no mês seguinte e a classe fica `partial`.

Registro novo, ao fim de `ManagementScope`:

```csharp
public sealed record ManagementClass(
    string Key, double? LinkedPct, string LinkedQuality, string? From,
    int Months, int BlockedMonths, IReadOnlyDictionary<string, int> Estimates,
    string? Blocker, string? BlockerMonth);
public IReadOnlyList<ManagementClass> Classes { get; init; } = [];
```

`LinkedQuality`: `verified` sem estimativa nem bloqueio, `estimated` com estimativa, `partial` com mês bloqueado, `unavailable` sem nenhum mês contado.

### Contrato
`managementScope.classes` em `openspec/contracts/openapi.yaml`; captura do contrato de execução nos dois repositórios e digests em `tool/contracts/reference.json`.

### App
- `ReturnReport.classReturns` (`Map<String, ClassReturn>`), decodificado de `managementScope.classes`.
- `assets_page.dart`, `_classHeader`: com `classReturns` presente, é a única fonte; a série estrita deixa de ser lida ali. Sem `classReturns` (resumo antigo), vale o comportamento atual.
- `asset_class_row.dart`: nota de qualidade pelo mesmo `returnNote` de `lib/core/copy/return_reasons.dart`. `partial` mostra o número com a nota "N meses sem dado". Texto só; sem mudança de layout nem de tokens.
- Rótulos novos em `return_reasons.dart`: `ex_date_income` "Provento estimado pela data-ex", `ptax_cost` "Custo convertido pela PTAX", `asset_curve` "Curva do cadastro", `daily_curve` "Rendimento diário da curva".

## D7. Validação (Onda 7)

`tool/parity/compare.cjs` (app), sem dados embutidos: recebe dois arquivos JSON locais, fora do repositório (resumo da nossa API e exportação da referência), e imprime por ativo e por classe: nosso acumulado, o da referência, diferença, estimativas e bloqueio. Os arquivos de entrada ficam em pasta ignorada pelo Git.

Tolerâncias de aceite, em pontos percentuais de acumulado:

| Grupo | Tolerância |
|---|---|
| Carteira | 3 |
| FIIs, por ativo | 4 |
| Ações BR sem diferença de método (C11), por ativo | 5 |
| Renda fixa e previdência, por ativo | 2 |
| Tesouro | 2 |
| Classe (exceto Stocks EUA) | 5 |

Stocks EUA: a referência publica em dólar. A comparação é feita contra a variação em dólar derivada do nosso livro, não contra o nosso número em reais. O que ficar fora da tolerância é listado com a causa em `validacao.md`.

## D8. Encadeamento por negócio e código anterior (Onda 8)

Arquivos: `Dom/ObservedReturns.cs`, `Dom/ManagementInstruments.cs`, novo `Dom/TickerSuccessions.cs`.

Causa. A taxa mensal do ativo pondera o aporte pelos dias (Dietz modificado). Uma compra várias vezes maior que a posição, perto do fim do mês e depois de uma variação de preço, distorce o mês inteiro. Ativo com meses marcados a custo (`split_cost`, `ledger_cost`, `conversion_cost`) perde toda a variação entre o primeiro negócio e a marcação final. Ativo que mudou de código começa do zero.

### D8.1 Taxa do mês encadeada nos negócios
- `ObservedReturns` entrega, por ativo, uma âncora por compra ou venda: data, quantidade antes, quantidade depois e valor unitário em reais (o mesmo valor que entra no fluxo, sem taxas). Perna de conversão e negócio sem valor em reais geram âncora sem valor unitário. As âncoras não são persistidas nem entram no contrato.
- `ManagementInstruments` mantém o último valor conhecido da posição. Em cada âncora com valor: fator = quantidade antes × valor unitário / último valor, quando os dois são positivos; o último valor passa a ser quantidade depois × valor unitário. No fim do mês com saldo de mercado: fator = saldo / último valor; o último valor passa a ser o saldo. Âncora sem valor apaga o último valor, sem fator.
- Taxa do mês = produto dos fatores − 1 + renda / base. A base da renda é a de hoje; se não for positiva, o maior valor da posição no mês.
- Vale para ativo com quantidade e preço por negócio. Contrato de curva segue em `daily_curve`. Ativo sem âncoras segue como hoje.
- Mês sem negócio dá o mesmo número de hoje. A linha (`ManagementRow`) mantém saldo inicial, saldo, fluxo e fluxo ponderado: a classe continua somando os membros.

### D8.2 Meses marcados a custo
Fim de mês com marca `split_cost`, `ledger_cost` ou `conversion_cost` não é avaliação: não gera fator nem altera o último valor. A variação entre negócios entra nos meses dos negócios e a do último trecho no mês da marcação final (`position_mark`).

Limite: a classe soma saldos, então continua recebendo a variação desses ativos só no mês da marcação final.

### D8.3 Código anterior
- `TickerSuccessions`: catálogo de pares (de, para, documento). Entrada inicial: IRCP para IRS, incorporação aprovada em 23/12/2021 (formulário 6-K da SEC com as resoluções da assembleia).
- O par vale quando o livro tem, no mesmo dia, a venda que zera o antecessor e a primeira compra do sucessor. Nada é inferido de preço ou de data sem o catálogo.
- A linha do sucessor encadeia os meses do antecessor antes dos seus e ganha a estimativa `predecessor`. `from` é o primeiro mês do antecessor. Antecessor com mês bloqueado é ignorado.
- Não altera custo, classe, série estrita nem imposto.
- As mudanças de código de fundos do catálogo fiscal (`TaxConversion`) não entram agora: a referência não encadeia esses casos. Decisão do titular.

## D9. Provento em duplicidade entre fontes (Onda 9)

Arquivos: `Dom/CorporateDividendCanonicalizer.cs`, `Dom/PortfolioProfitabilityEngine*.cs`, `Dom/ManagementIncome.cs`.

Causa. O feed de mercado publica um total por distribuição, sem data de pagamento, datado no pregão seguinte à data oficial. A fonte oficial publica uma linha por parcela, com data de pagamento. Os dois têm identificador próprio, e eventos identificados não são comparados entre si. O livro de proventos mostra o total do feed como pagamento não encontrado, ao lado das parcelas pagas, e o total de proventos do ativo soma os dois. A Onda 3 só descontou a duplicidade na visão gerencial.

Regra, em `WithoutSettled`, aplicada depois de `Canonicalize` no livro de proventos, no total de proventos do ativo e no resumo por classe:
- Evento sem data de pagamento é comparado com os eventos de outra fonte, na mesma moeda, com data de pagamento, cuja data-ex ou data-base fica a até 5 dias da sua data-ex.
- Soma dos valores unitários dessas parcelas ÷ valor unitário do evento ≥ 0,98: o evento sai.
- Abaixo disso: o evento fica com o valor unitário que falta.
- Cada parcela desconta um evento só.
- Eventos da mesma fonte não se descontam: parcela oficial sem data de pagamento continua como está.

`ManagementIncome` deixa de descontar direitos oficiais, porque o livro já chega sem a duplicidade. O desconto por recibo digitado à mão fica.

A regra não entra em `Canonicalize` porque a lista é canonicalizada mais de uma vez no caminho, e descontar duas vezes apagaria o resto.

## Riscos

- **JCP contado como dividendo** (D3.2) superestima a renda de ações brasileiras cobertas só pelo Yahoo. Mitigação: estimativa visível e D1 reduz os casos, porque a B3 passa a ser preservada.
- **Fator sobre preço bruto** triplicaria o saldo de uma ação desdobrada. D2.1 decide a base por ticker a partir dos próprios fechamentos e bloqueia quando os eventos discordam.
- **Aceitar lançamento do livro sem par** (D2.4) confia no titular para eventos antigos. É restrito a datas anteriores à cobertura do feed.
- **Contrato:** D4.3 e D6 mudam o contrato. O app antigo ignora campos novos; o campo anulável exige que o app publicado já trate nulo (hoje trata: `group.profitabilityPct` é `double?`).

## Desvios na execução

### Onda 2
- A base é decidida dentro de `ObservedReturns.Build`, por `CloseBasis.Resolve`, e não em `ReconcilePortfolioUseCase`. O domínio já tem os fechamentos, os eventos e o livro; não foi preciso criar `UnknownCloseBasisTickers` no contexto.
- O teste de base usa distância em logaritmo: o evento é testável quando o fator é menor que 0,6 ou maior que 1,67; a base é a leitura mais próxima, a até 35% do tamanho do fator. Movimento que não casa com nenhuma leitura não conta.
- Em base negociada, um evento de mercado do período da posição sem lançamento no livro bloqueia os meses a partir do evento (`SplitPlan.Missing`). Sem isso a quantidade ficaria errada em silêncio.
- Eventos de mercado repetidos (mesma data e fator) contam uma vez em `SplitReconciliation.Resolve`.
- Não tratado: bonificação creditada no mês seguinte ao da data-ex, em base negociada, subavalia o saldo do mês da data-ex em poucos pontos e o mês seguinte compensa.

### Onda 4
- O marcador de custo estimado é `pricing.costEstimate = "ptax"`, campo novo em `PricingBasis`. O app já tinha `costSource`, preenchido por ele mesmo; passa a aceitar os dois.
- Tesouro: o contexto não tem a data-base do PU. A regra implementada aceita o PU quando o histórico não tem o mês de corte ou quando difere dele em até 2%. `Pricing.AsOf` e as mudanças em `TreasuryPriceService` não foram feitas.
- Classe sem preço: a variação fica nula; a rentabilidade só fica nula quando o motor da classe não produziu número.
- Sem teste de app para o resumo de classe nulo; o analisador confirma que os consumidores aceitam nulo.

### Onda 1
- A fusão usa uma regra nova, `MergeCollectedHistory`, e não a de `MergeOfficialDividendHistory`: cada fonte substitui só os próprios eventos, na janela que respondeu. A regra antiga mantinha todo evento de quantidade salvo e somava os novos.
- A coleta pede sempre 10 anos à fonte de mercado; o leitor recebe o recorte da faixa que pediu.
- O prazo das fontes continua comum. Caiu de 5s para 3s, abaixo dos 4s por ticker do lote, e a gravação do histórico não usa o prazo de quem chamou.
- A repetição de chamada não mudou: com o token normalizado a falha antes do envio deixa de ocorrer.
- O lote novo é `GetCorporateEventsCoverageAsync`, com eventos, faixa coberta e tickers em falha. `GetCorporateEventsBatchAsync` continua existindo.
- Não provado: qual passo descartava a resposta da fonte de mercado quando a brapi falhava. O teste do cenário passa, mas não foi rodado contra o código anterior.
- No primeiro reconcile depois do deploy todos os tickers são recoletados, porque nenhum documento tem `coveredFrom`.

### Onda 2, item 2.4
- Lançamento do livro sem par e anterior à faixa coberta entra em `SplitPlan.Pending` com o fator do livro. Sem faixa conhecida, nada muda.
- Ticker em `SplitFeedFailed` não resolve a base e segue a regra anterior, mesmo quando há histórico salvo.

### Onda 3
- Sem PTAX da data-ex, o provento em dólar fica de fora e o mês sai como `income_review`. Não bloqueia com `missing_fx`: bloquear derrubaria a rentabilidade acumulada inteira do ativo.
- D3.4 não precisou de código: a visão gerencial já não bloqueia por `income_coverage`.
- Regra a mais contra dupla contagem: recebimento lançado à mão, sem data-ex, nos 35 dias seguintes e com valor entre 69% e 102% da estimativa.
- Uma expectativa existente mudou em `ManagementIncomeTests.ScopeReviewAndExcludePendingOrFuturePayments`: o direito sem pagamento do cenário é reconhecido como duplicata do direito vinculado.
- Correção feita junto: a rentabilidade nula da classe (Onda 4) era gravada no Firestore e lida como zero. O campo passa a ficar ausente e a leitura devolve nulo.

### Onda 5
- Curva IPCA+ continua fora, como já estava.
- A cota do contrato (`daily_curve`) só é usada quando todos os meses do ativo têm fonte de curva e nenhum tem pendência. Os outros casos seguem no método mensal.
- `FixedIncomeAccrualResult.TwrQuota` expõe a cota que o motor já calculava; não há cota por data.
- Não provado: o teste do resgate com reaplicação não foi rodado contra o código anterior.

### Onda 6
- `ManagementInstruments` resolve os meses de todas as séries em `ManagementRow` e monta o resumo por ativo a partir deles.
- Conversão dentro da classe não tem regra própria: as duas pernas se anulam na soma. Sobra um dia na base do mês, pela convenção de datas da série.
- O mês seguinte a um mês sem saldo é bloqueado com `missing_opening`.
- `LinkedPct` da classe é decimal, como no ativo.
- No app, `classReturns` é uma lista tipada com busca por rótulo: a regra de arquitetura não aceita `Map` de objetos na entidade.
- O rótulo de `ptax_cost` é "Custo convertido pelo dólar oficial": o teste de textos exibidos não aceita a sigla.
- Sem evidência visual da linha da classe; o teste de widget cobre 320, 390 e 1440.

### Onda 7
- A comparação registrada em `validacao.md` foi feita à mão, com os números lidos das duas telas. `tool/parity/compare.cjs` existe e tem teste, mas não foi usado na rodada.
- O script não compara Stocks EUA: sai como "moeda diferente". A comparação em dólar derivada do livro foi feita à parte, só com preço.
- Três defeitos achados na validação foram corrigidos fora das ondas (API #71): provento parcelado contado em dobro, preço do Tesouro sem snapshot recente e mês com posição aberta e fechada.
- O item 7.4 foi conferido primeiro pela resposta da API e só depois da Onda 9 na tela do app.

### Onda 8
- Mês com perna de conversão segue no cálculo anterior.
- A base da renda de um mês sem base positiva é o maior valor da posição no mês.
- O bloqueio `invalid_rate` deixa de ocorrer em ativo encadeado: o fator nunca é negativo. O teste que o esperava foi trocado pelo da perda real.
- O mês da troca de código tem uma linha em cada código e conta como um mês só.
- O catálogo tem só IRCP para IRS.

### Onda 9
- A regra não é idempotente: uma segunda passada sobre a mesma lista desconta o resto. Não há proteção além de aplicá-la uma vez em cada ponto de leitura.
- Dois testes de `ManagementIncomeTests` mudaram: os casos de desconto por direito oficial foram para `CorporateDividendCanonicalizerTests`, e um caso que esperava zero passou a esperar a estimativa.
- A simulação de encadeamento por negócio na classe foi feita no navegador, sem código no repositório, e não virou onda.
