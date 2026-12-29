# Design: cotações em lote

## D2.1 Cliente v2

`GET https://brapi.dev/api/v2/stocks/quote?symbols=A,B,...`, com a chave só no cabeçalho, pelo cliente `MarketUpstream` e por `SendBrapiAsync`, que continua sendo a única saída para a brapi.

- Entram só papéis que `IsBrazilianExchangeTicker` aceita. BDR entra; ação dos EUA, cripto, índice e câmbio não.
- Duplicatas saem antes de dividir em lotes de 20. 20, 21 e 25 papéis viram 1, 2 e 2 chamadas, **com a lista inteira na mesma requisição**. O app manda grupos de 25: 40 papéis chegam como 25 e 15 e custam três chamadas, não duas.
- A resposta volta na chave que o cliente pediu.
- `changed: true` é recusado, salvo quando `InstrumentDirectory` tem o vínculo com vigência e proporção 1. Motivo: em `AXIA6` a brapi devolve o preço de `AXIA3`, com proporção de 1,1.
- Papel fora de `results` é ausência daquele papel, não falha do lote. `404` quer dizer que nenhum tem cotação.
- `currency` diferente de `BRL`, preço não finito ou menor ou igual a zero: papel ausente.

## D2.2 Janela comum

Documento `market/shared/quotes/{symbol}`: `price`, `previousClose`, `currency`, `source`, `providerUpdatedAt`, `collectedAt`, `window`, `leaseUntil`. Sem titular.

- `window` é o início do intervalo de cinco minutos em UTC. Um papel já coletado na janela não gera chamada, em nenhuma instância.
- Reserva por transação antes da chamada, em lote de papéis, com vencimento de 15 s. Quem perde a reserva espera até 2 s pela resposta e, se não vier, usa o último valor datado.
- Leitura em memória por 12 s, como hoje. O pulso de 15 s do app continua lendo a API.
- Fora do pregão da B3, a janela é a sessão: uma coleta depois do fechamento serve até a próxima abertura.
- Falha guarda o instante da falha e não apaga o último preço, nem renova a data dele.

Registrar no PR o custo de leitura e escrita por usuário ativo por hora. Se o Firestore custar mais que a cota economizada, manter só a memória da instância e registrar a decisão.

## D2.3 Cota por ciclo

`BrapiSpend` conta por dia UTC e continua em uso no modo gratuito. O modo Pro usa outro documento, `market/shared/usage/brapi-cycle`: `cycleStart`, `cycleEnd`, `sent` e contagem por operação.

| Consumo do ciclo | Efeito |
|---|---|
| 70% | Aviso no log e no diagnóstico de administrador |
| 85% | Para histórico e conferência |
| 95% | Só cotação de papel sem preço no dia |
| 100%, `402` ou `429` de cota | Pausa até `cycleEnd`; último preço datado |

- `BRAPI_PLAN` (`free` padrão, `pro`), `BRAPI_CYCLE_BUDGET` (padrão 500000) e `BRAPI_CYCLE_RENEWS_AT` (data ISO, copiada do painel). `pro` sem data de renovação vale `free`, com aviso.
- Em `pro`, `BRAPI_DAILY_BUDGET` e `BRAPI_QUOTE_DAILY_BUDGET` deixam de limitar. `BRAPI_RECONCILE_BUDGET` continua até a onda 4.
- No máximo quatro chamadas simultâneas por instância, das 16 do plano. Conferir com o número máximo de instâncias do Cloud Run.
- `429` com cota sobrando é excesso de simultâneas: respeitar `Retry-After`, reduzir a uma por vez e não ligar a pausa do ciclo.
- Contador indisponível: nenhuma chamada paga. Regra de hoje, mantida.

Referência de consumo: 40 papéis, 84 janelas por pregão e 21 pregões dão até 5.292 chamadas por ciclo, 1,06% da cota. Sobram mais de 98% para as ferramentas das ondas 6 e 7.

## D2.4 Relógio e finalidade

`regularMarketTime` da v2 é a hora da atualização do provedor. **Não vira `tradedAt`**, que fica nulo. Isso vale também para o leitor v1 da brapi.

`MarketClock` ganha, todos opcionais:

| Campo | Valores | Regra |
|---|---|---|
| `priceKind` | `live`, `delayed`, `close`, `last_known` | Yahoo em sessão: `live`. brapi em sessão: `delayed`. Depois do fechamento: `close`. Fora da validade: `last_known` |
| `validUntil` | Data e hora | `delayed`: fim da janela mais 15 min. `close`: próxima abertura |
| `valuationEligible` | Booleano | Preço na validade, moeda certa e uma das condições: `tradedAt` no pregão atual ou no último encerrado; ou `delayed` que cumpra as regras abaixo |
| `alertEligible` | Booleano | Só `live` |

**Preço atrasado que marca o saldo.** A cotação da brapi vale para a estimativa quando todas as condições abaixo se cumprem:

- o calendário da B3 da API diz que a sessão está aberta e começou há pelo menos 20 min (atraso de 15 e janela de 5);
- `regularMarketTime` cai na sessão de hoje e tem no máximo 10 min quando a API coleta;
- `regularMarketVolume` maior que zero;
- `currency` é `BRL` e o papel não foi trocado (D2.1).

O risco que sobra é um papel que ainda não negociou hoje vir com o último preço conhecido. Nesse caso a estimativa repete o último fechamento, sem criar ganho nem perda. O preço atrasado marca só o saldo estimado: não vai para `dailyCloses`, série diária, retorno nem custo.

`operational` não muda de significado: verdadeiro só com negócio datado em sessão aberta. Cliente antigo continua conservador.

A sessão da brapi vem do calendário da B3 da API (feriados, horário e véspera), nunca da resposta. Fora do calendário conhecido, `session: "unknown"` e as duas elegibilidades falsas.

`changePct` só com fechamento anterior do pregão imediatamente anterior.

## D2.5 Ordem das fontes

`MarketSources:QuotesBrOrder`: `brapi-first` (padrão) ou `yahoo-first`. Só tem efeito em `pilot`.

- `brapi-first`: os papéis da B3 vão à brapi em lote; **os que faltaram** vão ao Yahoo, com as regras de hoje.
- `yahoo-first`: o inverso. É a volta rápida, sem deploy de código.

Ação dos EUA, cripto, índice e câmbio seguem no caminho de hoje.

O que se perde: hoje o Yahoo entrega preço datado e em sessão, mais novo que o da brapi. A onda 5 mede falta, idade e diferença das duas fontes. Se a brapi não reduzir as faltas, a ordem pode voltar sem abrir mão da assinatura.

## D2.6 App

- `LiveQuoteEntity` lê os quatro campos. Ausentes, vale a regra de hoje.
- `portfolio_quotes.dart`: a seleção por `source == 'brapi' || source == 'yahoo'` passa a ser por `valuationEligible`, com o critério antigo quando ausente. O rótulo sai de `priceKind`: "10:42", "Atraso de 15 min · 10:40", "Fechamento de 28/12", "Último preço de 22/12". O nome da fonte vai na ajuda.
- `isLiveMarketConnected` conta só `priceKind` `live`, ou `operational` na resposta antiga.
- `portfolio_valuation_service.dart`: reprecifica com `valuationEligible`. Continuam fora os ativos com preço calculado por regra própria (`asset.pricing`), curva, Tesouro e saldo manual.
- Alertas: `lib/app/app.dart` hoje entrega ao `PriceAlertsBloc` o `currentPrice` salvo de todos os ativos e, por cima, toda cotação recebida, sem olhar validade. O preço salvo deixa de disparar alerta. Preço com `alertEligible` (ou `operational` na resposta antiga) dispara como hoje. Preço `delayed` com `valuationEligible` marca o alvo como "atingido, com atraso de 15 min". Sem essa segunda regra, nenhum alerta da B3 funcionaria com a brapi na frente.
- Preço de perfil nunca substitui cotação mais recente.

## D2.7 Identidade

`InstrumentDirectory.Catalog` tem só PETR3 e PETR4. Passa a aceitar vínculos com praça, classe, moeda, ISIN, código por provedor e início e fim de vigência. As rotas abertas de resolução e cobertura da brapi são pista, não prova: o vínculo entra por revisão, com o comunicado oficial. Um vínculo nunca muda titular, conta ou lote. BDR e ação de origem são instrumentos diferentes.

## D2.8 Conferência dos fechamentos

Em `compare`, a rotina pede à brapi o `rawClose` dos últimos dez pregões (`/stocks/historical`, `startDate`, `endDate`, `includeRaw=true`) e compara com o `b3.raw` da onda 1. Nunca usa `close` nem `adjustedClose`, que são ajustados. Descarta a barra do dia corrente. Relatório só com contagens: iguais, diferentes acima de R$ 0,01, ausentes. A B3 vence sempre; a brapi não grava em `dailyCloses`.

## Sondas

`sondas/brapi.mjs` responde ao que a documentação não diz. Usa 20 chamadas, só papéis públicos escolhidos por classe, e imprime veredito sem preço. Inclui as rotas das ondas 6 e 7. Rodar antes de assinar.

## Reversão

`QuotesBr` em `legacy`. O app volta à regra antiga sozinho, porque os campos somem.
