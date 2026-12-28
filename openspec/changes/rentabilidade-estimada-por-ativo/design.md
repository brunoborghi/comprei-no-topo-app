# Design: Rentabilidade estimada por ativo

## Contexto

Dois repositórios: a API em `comprei-no-topo-api` e o app em `comprei-no-topo-app`. Os caminhos abaixo são relativos a cada um.

Peças da API que já existem e são reusadas sem alteração:

- `ObservedReturns.Build` produz `series` (`List<ReturnSeries>`, uma por ticker) com `ReturnInput` por mês: `Balance`, `Capital`, `Flow`, `WeightedFlow`, `Income`, `Gap`, `Source`, `Estimate`.
- `ManagementBalances.Resolve(series, rows, context, position)` devolve, por mês, `ManagementBalance(Balance, Estimate)`. Já trata `missing_close`, `split_basis` e `conversion_basis` com custo do livro, fechamento documentado ou mês anterior.
- `ManagementIncome.Resolve(ticker, input)` devolve `(Amount, Estimate)`. Sem provento observado, soma os pagamentos conhecidos e rotula `known_payments_only`, `income_review`, `income_ptax` ou `income_proof`. Devolve `Amount == null` em `income_conflict` e `missing_income_book`.
- `ManagementScope.Build` agrega essas duas peças por mês para a carteira (`portfolio_ex_rdb`).

## Decisões

### D1. Série nova em vez de afrouxar a série estrita

A proposta inicial era tornar `IncomeUnavailable` um sinal por ticker dentro de `ObservedReturns.Build`. Foi descartada:

- Na ordem de precedência de `gap`, tirar `income_coverage` expõe `unknown_basis` em todo mês com provento pago (`paid != 0 && listed && !rawBasis && !corroborated`). `ManagementBalances.ResolveMonth` devolve `null` para `unknown_basis`, então a série mensal da carteira **pioraria**.
- A série estrita alimenta `ManagementComparison`, `PortfolioRisk` e o reuso de prefixo por revisão. Mudar seus insumos invalida todas as revisões.

A série por ativo fica em `ManagementScope`, que já é declarada "management only" e nunca alimenta projeções fiscais.

### D2. Resumo por ativo, não série mensal

O app só precisa do acumulado atual. Persistir meses por ativo multiplicaria o tamanho do relatório no Firestore. O bloco novo tem um registro por ativo em carteira.

### D3. Contrato

Em `ManagementScope.cs`:

```csharp
public sealed record ManagementInstrument(string Key, decimal? LinkedPct, string LinkedQuality,
    string? From, int Months, Dictionary<string, int> Estimates, string? Blocker, string? BlockerMonth);

public sealed record ManagementScope(List<ManagementMonth> Months)
{
    public List<ManagementInstrument> Instruments { get; init; } = [];
    // membros existentes inalterados
}
```

JSON (camelCase, como o restante do relatório):

```json
"managementScope": {
  "scope": "portfolio_ex_rdb",
  "managementOnly": true,
  "months": [],
  "instruments": [
    { "key": "ABC3", "linkedPct": 12.34, "linkedQuality": "estimated", "from": "2025-01",
      "months": 24, "estimates": { "known_payments_only": 24 }, "blocker": null, "blockerMonth": null }
  ]
}
```

- `linkedQuality`: `verified` sem nenhuma estimativa, `estimated` com ao menos uma, `unavailable` quando há `blocker`.
- `linkedPct` é `null` se e somente se `blocker != null`.
- `from` é o primeiro mês contado; `months` é a quantidade de meses que entraram na corrente.
- `scope` continua descrevendo apenas `months`. `instruments` inclui RDB.

### D4. Quais ativos entram

Um registro para cada `PortfolioAsset` em `positions` com `Quantity > 0` ou `BalanceBrl > 0`. Posição sem série correspondente (órfã) gera registro com `blocker = "unsupported_book"`, `linkedPct = null`, `months = 0`. Ordenar por `Key` ordinal para o hash ser estável.

### D5. Algoritmo (`ManagementInstruments.Build`)

Novo arquivo `src/CompreiNoTopo.Domain/Services/ManagementInstruments.cs`, classe estática interna, assinatura:

```csharp
internal static List<ManagementInstrument> Build(List<ReturnSeries> series,
    IReadOnlyList<PortfolioTransaction> rows, Dictionary<string, PortfolioAsset> positions,
    ConsolidationMarketContext? context, DividendsConsolidatedSummary income, DateOnly end)
```

Para cada série de ativo em carteira:

1. `closes = ManagementBalances.Resolve(instrument, rows, context, position)`; `payments = new ManagementIncome(income, context, end)` (uma instância para todos).
2. `hasSplit = instrument.Points.Any(p => p.Input.Gap == "split_basis")`.
3. Percorrer os pontos em ordem, mantendo `previousBalance`, `previousMonth` e `linked` (decimal?, inicia `null`).
4. **Saldo do mês:**
   - partir de `closes[month]`;
   - se `hasSplit`, `input.Source` é `close`, `close_fx` ou `supplemental_close_fx`, `close.Estimate != "documented_close"` e `input.Capital > 0`: usar `input.Capital` com estimativa `split_cost`. Vale para todos os meses do ticker, inclusive os anteriores ao desdobramento (ver A2);
   - se é o último ponto, `month == through[..7]`, a posição tem `BalanceBrl > 0` e `Pricing?.ValueBrl` não é nulo quando `Pricing` existe, e o saldo resolvido é nulo ou sua estimativa é `split_cost`, `ledger_cost`, `conversion_cost` ou `prior_close`: usar `position.BalanceBrl` com estimativa `position_mark`.
5. **Provento do mês:** `(amount, reason) = payments.Resolve(key, input)`.
6. **Saldo inicial:** `previousBalance` se `previousMonth + 1 mês == month`; caso contrário `0` (posição reaberta: a corrente continua, não zera).
7. **Mês sem exposição:** se saldo inicial `== 0`, saldo `== 0` e `input.Flow == 0`, não calcular taxa nem contar o mês. Se `amount` for diferente de zero, contar a estimativa `no_exposure`. Seguir para o próximo ponto.
8. **Bloqueios**, na ordem; o primeiro encerra o ativo com `linkedPct = null`, `blocker` e `blockerMonth = month`:
   - saldo nulo ou negativo → `input.Gap ?? "missing_close"`;
   - `amount == null` → `reason ?? "income_coverage"`;
   - `input.Flow == null || input.WeightedFlow == null` → `missing_flow`;
   - `basis <= 0` → `nonpositive_base`, com `basis = input.Flow` quando o saldo inicial é `0` e `input.Flow > 0` (mês de abertura: retorno sobre o valor aportado, para não amplificar a diferença entre o preço pago e o fechamento quando a compra ocorre no fim do mês), `basis = inicial` quando o saldo final é `0`, o inicial é positivo e `input.Flow < 0` (mês de saída total: retorno sobre o saldo de abertura, pelo mesmo motivo quando a venda ocorre no início do mês), e `basis = inicial + WeightedFlow` nos demais meses;
   - `rate <= -100` → `invalid_rate`.
9. **Taxa e corrente:** `rate = (saldo - inicial - Flow + amount) * 100 / basis`; `linked = ((1 + (linked ?? 0)/100) * (1 + rate/100) - 1) * 100`. Mesma fórmula de `ObservedReturns.Chain`.
10. **Estimativas:** contar, sem duplicar no mesmo mês, a estimativa do saldo, `reason` do provento e `input.Estimate`.
11. **Série sem mês calculado:** se nenhum mês entrou na corrente e não houve bloqueio, o registro sai com `linkedPct = null`, qualidade `unavailable`, `blocker = "no_exposure"` e `blockerMonth = null`.

`ManagementBalances` e `ManagementIncome` não são alterados.

### D6. Ligação em `ObservedReturns.Build`

Depois de `var management = ManagementScope.Build(...)`:

```csharp
management = management with { Instruments = ManagementInstruments.Build(series, active, positions, context, income, end) };
```

O hash de `revision` já serializa `management`, então o bloco entra na revisão sem outra alteração. `FirestorePortfolioRepository.PackReturns`/`UnpackReturns` devem preservar o bloco; cobrir com teste de ida e volta.

### D7. App: origem do número

Em `_parseSnapshot`:

- Se `report.instrumentReturns` não está vazio, ele é a única origem: `profitabilityPct = linkedPct`, `profitabilityMethod = 'management_instrument'`, `profitabilityQuality = linkedQuality`, `profitabilityBlocker = blocker`. A chave é comparada com `ticker.trim().toUpperCase()`.
- Se está vazio (relatório anterior a esta mudança), manter exatamente o comportamento atual.

A série nova tem precedência mesmo quando a estrita tem valor, porque a estrita pode trazer um acumulado inválido (ver A1) que a nova bloqueia com `invalid_rate`.

`PortfolioAssetEntity.observedReturn` continua sendo a única leitura da UI e continua sem cair para a variação sobre o custo.

### D8. App: exibição

Alteração aditiva em arquivos Categoria A (`openspec/flutter-overrides.md`); nenhum layout, gesto ou estilo muda.

- Extrair `_reason` de `lib/features/portfolio/presentation/widgets/management_returns_table.dart` para `lib/core/copy/return_reasons.dart` como `String returnReasonLabel(String code)`, sem alterar os textos existentes. O arquivo fica em `core/copy` porque `tool/architecture/check.cjs` proíbe a apresentação de `assets` de importar a de `portfolio`. Acrescentar:
  - `'position_mark' => 'Saldo atual da posição'`
  - `'invalid_rate' => 'Variação mensal fora do intervalo calculável'`
  - `'unsupported_book' => 'Posição sem movimentações registradas'`
  - `'split_basis' => 'Desdobramento sem preço comparável'`
  - `'unknown_basis' || 'conversion_basis' => 'Posição sem base de cálculo'`

  Os três últimos são códigos de bloqueio que antes caíam no texto genérico.
- Raio-X (`security_raiox_pane_listed.dart`, `security_raiox_pane_bonds.dart`): com qualidade `estimated`, o texto vira `Rentabilidade +12,34% · Estimada`. Com `observedReturn == null` e bloqueio conhecido, `Rentabilidade indisponível · <returnReasonLabel>`.
- Detalhe da linha (`asset_perspectives.dart`, campo `(CntTerm.rentabilidade.label, 'Indisponível')`): com bloqueio conhecido, o valor vira `returnReasonLabel(blocker)`.
- `assets_page.dart` (`result(CntTerm.rentabilidade, value)`) e a célula da tabela em `asset_perspectives.dart` não mudam.

## Achados fora do escopo

Encontrados na investigação em produção. Não são corrigidos aqui. A1 e A2 são tratados na mudança `retornos-cripto-e-desdobramentos`, que é independente desta.

- **A1. Cripto em BRL com fechamento em USD.** A série estrita multiplica a quantidade pelo fechamento mensal em dólar sem converter para reais, quando o ativo está cadastrado em BRL. No mês da compra o saldo fica várias vezes menor que o aporte, a taxa do mês fica abaixo de -100% e o acumulado da classe Cripto fica abaixo de -1000%. Esse número é exibido hoje. Com esta mudança o ativo passa a `invalid_rate`; a classe continua errada.
- **A2. Fechamentos ajustados antes do desdobramento.** `ambiguousSplit` só marca meses a partir do primeiro desdobramento. Nos meses anteriores a quantidade é a da época e o fechamento vem ajustado, e o saldo fica dividido pelo fator. Esses meses saem como `income_coverage` e `ManagementBalances` os repassa como bons, o que afeta `managementScope.months`. A regra `hasSplit` de D5 evita o problema só na série por ativo.
- **A3. `IncomeUnavailable` global.** `PortfolioUseCases` liga o sinal para toda a carteira quando um único ticker tem registro em `DividendArchive`, ou quando a busca de eventos falha. Ver D1 para o motivo de não mexer aqui.
- **A4. Ativos em USD sem `variationPct`** quando o câmbio de compra não é verificado.

## Riscos

- **Número estimado lido como exato.** Mitigado pela qualidade no contrato e pelo rótulo "Estimada" no Raio-X. A lista não leva marcador.
- **Meses marcados a custo deslocam retorno entre meses.** O acumulado final é ancorado no saldo atual da posição (`position_mark`), mas com aportes no meio o resultado é uma aproximação. Por isso todo ativo com `split_cost` ou `ledger_cost` sai como `estimated`.
- **Relatório antigo.** Sem reconciliar, o app continua no comportamento atual (D7).
