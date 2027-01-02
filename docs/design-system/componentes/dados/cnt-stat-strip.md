# CntStatStrip

Indicadores lado a lado, separados por divisores, sem card próprio. Quando não cabem, a faixa vira duas colunas e depois uma.

![CntStatStrip no tema claro: faixa larga com três indicadores, a mesma faixa no celular em duas colunas e em área larga com limite por item](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-stat-strip-claro.png#only-light)
![CntStatStrip no tema escuro: faixa larga com três indicadores, a mesma faixa no celular em duas colunas e em área larga com limite por item](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-stat-strip-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntstatstrip%2Festados)

## Anatomia

1. **Indicadores:** cada um é um [CntMetric](cnt-metric.md) no tom padrão.
2. **Divisor vertical** entre colunas.
3. **Divisor horizontal** entre linhas, quando a faixa quebra.

## Variantes

| Opção | O que faz | Quando usar |
|---|---|---|
| `minItemWidth` | A menor largura de um item antes de a faixa quebrar. Padrão: 160 | Indicadores de nome curto, que cabem em menos |
| `maxItemWidth` | O item para nessa largura e a faixa fica à esquerda | Área larga. Use `CntStatStrip.itemMax`, que é 392 |

Sem `maxItemWidth`, a faixa que não cabe passa direto para duas colunas. Com ele, usa antes três ou mais, sem deixar a última linha quase vazia.

## Estados

| Estado | O que muda |
|---|---|
| Uma coluna | O texto encosta na margem, sem recuo |
| Sem itens | Não ocupa espaço |
| Alto contraste | Cada item ganha borda, no lugar dos divisores |
| Carregando e valores ocultos | São de cada [CntMetric](cnt-metric.md) |

## Quando usar e quando não usar

Use para:

- poucos indicadores que se leem juntos.

Não use para:

- indicadores que a pessoa pode reordenar: use [CntArrangedStrip](cnt-arranged-strip.md);
- números repetidos em cada linha de uma lista no celular: use [CntMetricGrid](cnt-metric-grid.md);
- pares de rótulo e valor em coluna: use [CntKeyValue](cnt-key-value.md).

## Acessibilidade

- **Leitor de tela:** lê os indicadores na ordem da lista. A faixa não tem nome próprio: o título da seção o dá.
- **Teclado:** o foco é o de cada indicador.
- **Escala do texto:** as larguras mínima e máxima crescem com o texto, e a faixa quebra antes de apertar.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `borderFaint`, e `borderStrong` em alto contraste.
- [Espaço](../../fundamentos/_gerado/space.md): `x5` ao lado de cada divisor; `x3` acima e abaixo.

## Código

- Componente: [cnt_stat_strip.dart](../../../../lib/core/widgets/cnt_stat_strip.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntStatStrip(
  maxItemWidth: CntStatStrip.itemMax,
  children: [
    CntMetric(label: 'Recebido no mês', value: CntAmount(received)),
    CntMetric(label: 'A receber', value: CntAmount(expected)),
  ],
)
```

## Relacionados

- [CntArrangedStrip](cnt-arranged-strip.md): a faixa na ordem da pessoa.
- [CntKpiCard](cnt-kpi-card.md): cada indicador no próprio card.
- [CntValuationStrip](cnt-valuation-strip.md): esta faixa, com os múltiplos do ativo.

Conferido em 2027-01-02.
