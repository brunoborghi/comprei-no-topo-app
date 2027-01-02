# CntMarketValue

Dado público de mercado com a unidade certa: preço, múltiplo ou percentual. Nunca se esconde.

![CntMarketValue no tema claro: preço em reais, preço em dólar, múltiplo, percentual e um indicador sem dado](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-market-value-claro.png#only-light)
![CntMarketValue no tema escuro: preço em reais, preço em dólar, múltiplo, percentual e um indicador sem dado](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-market-value-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntmarketvalue%2Festados)

## Anatomia

1. **Rótulo**, opcional, acima do número.
2. **Número com a unidade.**

## Variantes

| Unidade (`unit`) | Exemplo |
|---|---|
| `brl` | R$ 34,20 |
| `usd` | US$ 512,38 |
| `multiple` | 12,40x |
| `percent` | 6,80% |

`decimals` muda as casas de múltiplo e percentual. `showLabel` mostra o rótulo e alinha tudo à esquerda; sem ele, o número fica à direita, para coluna de tabela.

## Estados

| Estado | O que aparece |
|---|---|
| Sem dado | Um travessão com sublinhado pontilhado; o balão diz "Indicador indisponível" |
| Valores ocultos | Nada muda: o dado é público |

## Quando usar e quando não usar

Use para:

- dado de mercado simples, com unidade fixa, em tabela ou comparação.

Não use para:

- valor da carteira: use [CntAmount](cnt-amount.md) ou [CntMaskedValue](cnt-masked-value.md), que se escondem;
- indicador com explicação ou origem: use [CntMetric](cnt-metric.md);
- variação: use [CntDelta](cnt-delta.md);
- cotação que se atualiza: use [CntQuoteTile](cnt-quote-tile.md).

Hoje nenhuma tela do produto usa este componente: as telas usam [CntMetric](cnt-metric.md) e as células de [CntDataGrid](cnt-data-grid.md).

## Conteúdo

- `label` é obrigatório mesmo escondido: é o nome lido pelo leitor de tela.

## Acessibilidade

- **Leitor de tela:** "P/L, 12,40x". Sem dado, "P/VP, indisponível".
- **Teclado e toque:** não recebe foco. O balão abre com o cursor e com toque longo.
- **Escala do texto:** acompanha o aparelho.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `bodyStrong` e `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`, na falta de dado.

## Código

- Componente: [cnt_market_data.dart](../../../../lib/core/widgets/cnt_market_data.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntMarketValue(
  label: 'P/L',
  value: priceEarnings,
  unit: CntMarketUnit.multiple,
)
```

## Relacionados

- [CntMetric](cnt-metric.md): o indicador completo.
- [CntValuationStrip](cnt-valuation-strip.md): os múltiplos de um ativo.

Conferido em 2027-01-02.
