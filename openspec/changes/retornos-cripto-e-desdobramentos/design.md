# Design: Câmbio de cripto e desdobramentos na série mensal de retornos

Os caminhos da API são relativos a `comprei-no-topo-api`; os do app, a `comprei-no-topo-app`.

## Fatos verificados no código

- `MarketProxyService.GetMonthlyClosesBatchAsync` monta os fechamentos com `GetCandlesAsync(ticker, "10y", "1mo")`, que lê `indicators.quote[0].close` do Yahoo. Esse campo é ajustado por desdobramentos e não é ajustado por dividendos. O cache (`SaveCachedMonthlyClosesAsync`) guarda só mês e preço, sem moeda.
- `MarketProxyService.ToYahooCandidates` devolve `<TICKER>-USD` para os tickers em `CryptoBaseTickers`. Um ticker que já contém `-` é usado como está.
- Em `ObservedReturns.Build`, `usd` vem de `NormalizeCurrency(first.Currency, cls)`, ou seja, da moeda das transações.
- Em `Build`, a quantidade muda só por transações do livro. `firstSplit` é o menor `ExDate` de `context.CorporateSplitsByTicker[key]`, sem olhar o período da posição. `ambiguousSplit = (firstSplit <= last || split) && !rawBasis && !verifiedClose`.
- `HistoricalSplitEvent.Factor` é `Numerator / Denominator` (desdobramento 1:20 → `20`; grupamento 10:1 → `0.1`), montado em `PortfolioUseCases`.
- No livro, `Desdobramento` e `Grupamento` trazem `EventFactor`; `Bonificação` costuma trazer só a quantidade creditada.

## Decisões

### D1. Cripto: moeda da cotação separada da moeda do livro

Em `Build`, no ramo `else if (!money)`:

```csharp
var quoteUsd = usd || cls == "Cripto" && !key.EndsWith("-BRL", StringComparison.Ordinal);
decimal? currency = quoteUsd
    ? context?.MonthlyUsdBrl?.TryGetValue(ym, out var fx) == true && fx > 0 ? (decimal)fx : null
    : 1m;
balance = quantity * (decimal)price * currency;
source = quoteUsd ? "close_fx" : "close";
```

- `usd` continua governando fluxos, custo e `fxBasis`. Só o saldo de fechamento usa `quoteUsd`.
- Mês sem câmbio continua resultando em saldo nulo e `missing_close`, como já acontece com ações em dólar.
- Não cria estimativa: é o mesmo tratamento de `close_fx` das ações em dólar.

### D2. Base dos fechamentos declarada no contexto

`ConsolidationMarketContext` ganha, **no fim** da lista de parâmetros, `bool SplitAdjustedCloses = false`.

`PortfolioUseCases` define `SplitAdjustedCloses = true` no mesmo `with` que define `MonthlyClosesByTicker = closesTask.Result`. Procurar outras atribuições de `MonthlyClosesByTicker` cuja origem seja `GetMonthlyClosesBatchAsync` e aplicar o mesmo.

Com `SplitAdjustedCloses == false`, ou com `rawBasis == true` para o ticker, `Build` mantém exatamente o comportamento atual. Isso preserva todos os testes existentes, que montam o contexto sem a declaração.

### D3. Conciliação de eventos (`SplitReconciliation`)

Novo arquivo `src/CompreiNoTopo.Domain/Services/SplitReconciliation.cs`, função pura:

```csharp
public sealed record SplitPlan(bool Reconciled, IReadOnlyList<(DateOnly Applied, decimal Factor)> Pending);

public static class SplitReconciliation
{
    public static SplitPlan Resolve(IReadOnlyList<PortfolioTransaction> rows,
        IReadOnlyList<HistoricalSplitEvent>? market, DateOnly end);
}
```

`rows` são as transações do ticker com data válida, na ordem em que `Build` as processa.

1. Refazer a quantidade com as mesmas regras de `Build` (compra e aporte somam; venda e retirada subtraem; eventos aplicam `EventFactor` ou a quantidade), guardando a quantidade antes e depois de cada transação.
2. **Eventos de mercado relevantes:** `ExDate <= end` e quantidade do livro imediatamente antes de `ExDate` maior que zero. Os demais são ignorados.
3. **Eventos do livro:** transações `Desdobramento`, `Grupamento`, `Bonificação` ou `Bonificacao` com quantidade anterior maior que zero. Fator efetivo `= quantidade depois / quantidade antes`.
4. **Pareamento**, em ordem de data: cada evento de mercado relevante casa com o primeiro evento do livro ainda livre com data em `[ExDate - 7 dias, ExDate + 60 dias]` e `|fator do livro / fator de mercado - 1| <= 0.02`.
5. `Reconciled` é verdadeiro quando todo evento de mercado relevante e todo evento do livro têm par.
6. `Pending` traz, para cada par, a data do lançamento no livro e o fator de mercado.

Sem eventos relevantes e sem eventos do livro, o resultado é `Reconciled = true` com `Pending` vazio.

A janela de 60 dias cobre bonificações creditadas semanas depois da data ex. A tolerância de 2% cobre o arredondamento de frações na bonificação.

### D4. Uso em `Build`

Por ticker listado, uma vez, antes do laço de meses:

```csharp
var plan = context?.SplitAdjustedCloses == true && !rawBasis
    ? SplitReconciliation.Resolve(orderedRows, context.CorporateSplitsByTicker?.GetValueOrDefault(key), end)
    : null;
```

Quando `plan == null`: nada muda.

Quando `plan != null`:

- **Conciliado:** `ambiguousSplit = false` em todos os meses. No saldo vindo de `MonthlyClosesByTicker`, multiplicar por `factor = produto dos Factor de Pending com Applied > last`. Se `factor != 1`, a estimativa do mês é `split_adjusted`.
- **Não conciliado:** `ambiguousSplit = !verifiedClose` em **todos** os meses do ticker, não só a partir do primeiro evento. O saldo de fonte `close` ou `close_fx` vira nulo e o `gap` é `split_basis`, como hoje.

O fator só se aplica ao ramo `MonthlyClosesByTicker` de ativos listados. Não se aplica a `HistoricalMonthlyTreasuryPu`, `SupplementalUsdCloses`, `EstimatedMonths` nem ao saldo vindo de `position.Pricing`.

Por que o fator usa a data do lançamento no livro: o fechamento ajustado de um mês equivale ao preço bruto dividido pelos fatores dos eventos posteriores, e a quantidade do livro só muda quando o evento é lançado. Multiplicar pelos fatores ainda não lançados no fim do mês iguala as duas bases, inclusive no intervalo entre a data ex e o crédito.

Precedência de `estimate` no `ReturnInput`:

```
corroborated → fxBasis ("ptax") → factor != 1 ("split_adjusted") → supplemental ("market") → tax → curve
```

### D5. App: rótulo

- `returns_audit.dart`, lista do subtítulo de cada mês: `if (input.estimate == 'split_adjusted') 'Quantidade ajustada pelo desdobramento'`.
- Mapa de motivos da tabela mensal (`_reason` em `management_returns_table.dart`, ou `returnReasonLabel` em `return_reasons.dart`): `'split_adjusted' => 'Quantidade ajustada pelo desdobramento'`.

O contrato não enumera valores de `estimate`; não há mudança em `openapi.yaml`.

## Riscos

- **Lista de eventos e fechamentos de fontes diferentes.** Os eventos são fundidos de Yahoo, brapi e B3; os fechamentos vêm só do Yahoo. Um evento que o Yahoo não aplicou ao preço geraria um fator indevido. A exigência de par no livro reduz o risco, mas não o elimina, e por isso os meses ajustados saem como estimativa e não como comprovados.
- **Bonificações pequenas.** Com fator próximo de 1, um par errado passa na tolerância. O erro máximo é o próprio fator.
- **Artefatos privados de homologação** (`InstrumentRelease`, `EquityRelease`, `TwrPrivateRelease`, `InvestorHistoryReplay`). Se algum teste de replay mudar de resultado, parar e reportar em vez de ajustar a expectativa.
- **Revisões.** Os insumos mudam para os tickers afetados, o que invalida o reuso de prefixo e muda `revision` na primeira reconciliação.

## Fora do escopo

- `unknown_basis` em meses com provento pago. Sabendo que os fechamentos não são ajustados por dividendos, esse bloqueio poderia ser revisto em mudança própria.
- `IncomeUnavailable` global.
- Distorção do método mensal quando a primeira compra ocorre no fim do mês: o peso do aporte fica pequeno e amplifica a diferença entre o preço pago e o fechamento. Na série por ativo isso é tratado em `rentabilidade-estimada-por-ativo`; na série estrita, permanece.
- Evento de mercado sem lançamento no livro. O ativo continua bloqueado; a correção é lançar o evento no extrato.
