# Design: proventos pela brapi v2

## D4.1 Rotas

| Classe | Rota | Cuidado |
|---|---|---|
| Ações, units e BDRs | `/api/v2/stocks/dividends?includeRaw=true` | FII aqui dá `400` e derruba o lote: separar antes |
| FIIs | `/api/v2/fii/dividends` | Sem `startDate`, vem só o último ano. Mandar sempre |
| ETFs, FI-Infra, FIAGRO | `/api/v2/funds/dividends` | Paginada: `limit` padrão 20, seguir `hasNextPage` |
| Desdobramento, bonificação e subscrição de FII | v1, `dividends=true` | A v2 não tem |

Até 20 papéis por chamada, pelo cliente e pela cota da onda 2. `changed: true` segue a regra de D2.1. Uma coleta por papel por dia, como hoje.

`startDate` filtra provento em dinheiro por **data de pagamento**. Pedir desde 90 dias antes da primeira compra, para não perder direito pago depois.

## D4.2 Valor

- `rawRate` presente e maior que zero: é o valor pago na época. Não passa por `BrapiQuantityFactors` nem por `RestateFeedDividends`.
- `rawRate` nulo ou ausente: o evento usa a reconstrução v1 e leva `basis: "reconstructed"`. Nunca zero.
- `rate` fica guardado só para a comparação.
- O valor de BDR é o publicado em reais para o próprio BDR.

## D4.3 Datas

| Campo da brapi | Campo nosso | Observação |
|---|---|---|
| `lastDatePrior` | `RecordDate` (data-com) | |
| `exDate` | `ExDate` | Só se posterior à data-com |
| `paymentDate` | `PaymentDate` | `paymentDateIsDeadline: true` marca prazo, não data certa |
| `approvedOn` | Data de aprovação | Informativa |

Hoje o leitor v1 grava a data-com no campo `ExDate`, e o identificador do evento a contém. Ajustes manuais e vínculos dependem dele. **O identificador e o `ExDate` de evento já existente não mudam**; a data ex verdadeira entra em campo próprio, `exDateActual`. Trocar o sentido de `ExDate` no livro é outra mudança.

`exDate` nula fica nula. `exDate` igual à data-com, como num exemplo da própria documentação, é tratada como nula. Em FII, `remarks` que indique informe mensal quer dizer que data-com e pagamento são só a referência do mês: o evento não confirma data.

## D4.4 Identidade e conciliação

Chave de comparação: ISIN (ou papel, sem ISIN), tipo, data-com e data de pagamento. Mesmo valor sozinho não une dois eventos. Duas parcelas legítimas do mesmo mês continuam duas.

`AMORTIZAÇÃO` entra como tipo próprio e não soma em rendimento nem em DY.

Entra pelo mesmo caminho de hoje até `CorporateDividendCanonicalizer`, com a mesma precedência: B3, brapi, feed, CVM. Ajuste manual, escolha administrativa e cancelamento vencem.

`verified: false` não rejeita o evento; vai para o diagnóstico.

## D4.5 Comparação

Em `compare`, `DividendSourceReconciliationService` classifica cada evento: `same`, `amount`, `date`, `only_v1`, `only_v2`, `duplicate`. Valor igual quer dizer igual em seis casas.

Aceite para `pilot`:

- 100% dos eventos comuns das quatro ações abertas (PETR4, VALE3, ITUB4, MGLU3) de 01/01/2024 a 28/12/2026 em `same`, ou com explicação individual;
- HGLG11 e MXRF11 de 01/01/2025 a 28/12/2026 conferidos com fonte que não seja a brapi;
- das 1.259 linhas da referência local (980 compatíveis, 279 pendentes), cada transição explicada e nenhuma compatível virando pendente sem causa. A tolerância não muda e os 321 casos de revisão são contados à parte;
- VRTA11, BBAS3 e EGIE3 da etapa 24 revistos, com o ajuste do titular preservado.

## Reversão

`IncomeBr=legacy`. O documento guarda os dois leitores; não é preciso nova coleta. `Restatement` não sobe de versão nesta mudança.
