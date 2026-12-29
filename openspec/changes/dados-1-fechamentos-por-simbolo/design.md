# Design: fechamentos diários por ativo

Caminhos da API relativos a `src/`. Pontos do código em `2505ff2`; confirmar antes de editar.

## D1.1 Corte por ativo

`Application/UseCases/Portfolio/TwrMarketRefresh.cs` calcula `cutoff = prices.Keys.Max(k => k.Day)`. Passa a haver um corte por símbolo:

- símbolo presente na base privada: a última data **dele**;
- símbolo ausente: o corte global de hoje. Buscar antes disso mudaria meses já aprovados;
- Tesouro sem cupom e cripto ausentes da base continuam desde a primeira compra (`pendencias-da-carteira`, D1.6).

O preço da base privada vence sempre. A extensão só acrescenta data ausente.

Lacuna **interna** (dia de pregão sem preço antes do corte do ativo) é contada em `priceCoverage`, não preenchida. Preencher é ensaio isolado da onda 5.

## D1.2 Gravação que acrescenta

`SaveDailyClosesAsync` troca o documento e atende o Tesouro, cuja fonte entrega a série inteira. Fica como está.

Nova operação na porta `ISharedMarketRepository`:

```csharp
Task<int> AppendDailyClosesAsync(DailyCloseBatch batch, CancellationToken ct);
// DailyCloseBatch(Symbol, Currency, Source, Closes, CollectedAt)
```

Dentro de `RunContendedAsync`, no molde de `OfficialSeries.Publish`:

| Situação do dia | Ação |
|---|---|
| Ausente | Grava valor e origem |
| Igual, mesma origem | Nada |
| Origem provisória (`yahoo`) e chega a oficial (`b3.raw`) | Troca e guarda o anterior em revisão |
| Oficial guardado e chega provisório | Nada |
| Mesma origem, valor diferente | Troca e guarda o anterior em revisão; entra no relatório da rotina |
| Moeda diferente, ou documento com `source` do Tesouro | Recusa o lote inteiro |

Documento `market/shared/dailyCloses/{symbol}`: mantém `symbol`, `currency`, `source`, `closes`, `updatedAt` e ganha `origins` (mapa data → origem) e `revision`. Revisões em `dailyCloses/{symbol}/revisions/{id}` com `source`, `previous`, `changes` e `collectedAt`. Documento sem `origins` é do Tesouro.

Chave: símbolo de mercado com a praça, `PETR4.SA` e `AAPL`. Evita que um código igual em duas praças divida o documento.

`compare` e `pilot` escrevem no mesmo lugar. O que muda é quem lê: em `compare`, o cálculo não consulta esses documentos.

## D1.3 Brasil pelo COTAHIST

`ParseCotahistStream` já percorre cada linha diária e já filtra lote padrão, FII, ETF e BDR com moeda e fator conferidos. Passa a devolver também os dias pedidos, sem segundo download nem segunda leitura:

- `FetchCotahistYearAsync` devolve `MonthlyCloses` e `DailyCloses`. O diário guarda só datas posteriores ao corte pedido, para não carregar o ano inteiro em memória.
- `MarketRoutines.Official` grava o diário no mesmo passo do mensal. O recibo `cotahist/{ticker}/{ano}` só completa quando os dois gravaram; hoje um recibo completo pularia o diário.
- Origem `b3.raw`. Preço original do dia, na mesma base do arquivo privado, que o livro ajusta pelos desdobramentos.
- O arquivo do dia pode não estar pronto às 21h. Ausência da data de hoje não é falha: a execução seguinte completa.

Verificar no ensaio a hora real de publicação do arquivo anual. Se atrasar mais de um pregão, usar `COTAHIST_D{ddMMyyyy}`, que `BrazilDisclosures` já lê.

O filtro de códigos BDI atual não muda aqui. Ativo da carteira sem linha no arquivo aparece no relatório, com o código BDI encontrado, para decisão.

## D1.4 Estados Unidos pelo Yahoo

A rotina já pede velas mensais (`syncUsCloses`). Passa a pedir também as diárias dos ativos em dólar, do corte de cada um até ontem.

- Só entra barra com `interval` `1d`, moeda `USD`, símbolo devolvido igual ao pedido e data de pregão **encerrado** no fuso de Nova York.
- O Yahoo divide os preços antigos por desdobramentos posteriores. Barra anterior a um desdobramento conhecido entre a data dela e a coleta não é gravada; vira lacuna `price_basis`.
- Origem `yahoo`, provisória. Moeda de origem, sem conversão.

## D1.5 Leitura e câmbio

Em `pilot`, `ExtendAtAsync` lê `dailyCloses` primeiro, em lotes de 100, e só pede ao provedor o que falta, com o limite de quatro segundos de hoje. Esse limite não aumenta: quem completa o histórico é a rotina.

USD converte por `ObservedReturns.PtaxSale` na leitura, uma vez. Sem taxa aplicável, o preço continua guardado, o dia não entra em reais e o ativo recebe o motivo `missing_fx`.

Falha do Firestore na leitura mantém o caminho de hoje, com aviso sem ativo nem titular.

## D1.6 Cobertura publicada

`consolidatedSummary.returns.dailyTwr.priceCoverage`, opcional:

```json
{
  "asOf": "2026-12-28",
  "markets": [
    { "market": "B3", "lastSession": "2026-12-28", "expected": 40, "covered": 39 },
    { "market": "US", "lastSession": "2026-12-28", "expected": 12, "covered": 12 }
  ],
  "missing": [
    { "symbol": "TEST3", "lastClose": "2026-12-22", "reason": "source_gap" }
  ],
  "ptaxDate": "2026-12-28"
}
```

`expected` conta ativos com posição aberta e preço de mercado. `reason` é um de `source_gap`, `missing_fx`, `price_basis`, `unresolved_symbol`, `venue_out_of_scope`. `missing` tem no máximo 128 itens, com `missingTotal` quando houver corte.

É dado privado: sai só na resposta da carteira do próprio titular.

## D1.7 App

- `ReturnReport` lê `priceCoverage`, tolerando a ausência.
- Visão geral: uma linha discreta sob o gráfico, "Fechamentos até 28/12", só com o menor `lastSession` entre os mercados. Com ativo em falta, "Fechamentos até 28/12 · 1 ativo sem preço", que leva a Pendências.
- Pendências: um item por motivo, com a lista de ativos e a última data. `price_basis` e `unresolved_symbol` ficam em "conferir"; os demais em "aguardando atualização". Reaproveita a regra de atraso de um dia útil de `pendencias-da-carteira`, D2.1.
- Percentual, data e código do ativo continuam visíveis com "Valores ocultos".

## D1.8 Comparação e liberação

Em `compare`, a rotina calcula, fora do caminho do usuário e sem gravar projeção, a diferença entre os fechamentos guardados e os da base privada nas datas comuns: contagem de iguais, de diferentes acima de uma unidade mínima e de ausentes. O relatório traz números agregados, sem ativo.

Passar a `pilot` exige a comparação dos 82 meses da onda 5.

## Reversão

Voltar o modo a `legacy` e reconciliar. Os documentos podem ficar: ninguém os lê. Nenhuma operação do livro é tocada. Trocar só a configuração não reescreve revisão já publicada.
