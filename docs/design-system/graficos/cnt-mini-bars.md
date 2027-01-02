# CntMiniBars

Mostra doze valores mensais em barras pequenas, com destaque para uma.

![CntMiniBars no tema claro: ano completo, últimos doze meses até novembro, meses sem dado e mês zerado, e sem valores](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-mini-bars-claro.png#only-light)
![CntMiniBars no tema escuro: ano completo, últimos doze meses até novembro, meses sem dado e mês zerado, e sem valores](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-mini-bars-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntminibars%2Festados)

**Pergunta que responde:** como foi o ano, mês a mês, de relance?

## Anatomia

1. **Doze barras**, com a inicial do mês.
2. **Barra em destaque**, em `primary`: a maior do ano. Com `endsAt`, a do último mês.
3. **Mês zerado:** uma barra mínima. **Mês sem dado:** nenhuma.

Não há eixo nem valor no desenho.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Ano completo | Doze barras, com a maior em destaque |
| Últimos doze meses, até novembro | O destaque vai para novembro |
| Meses sem dado e mês zerado | O vão e a barra mínima, lado a lado |
| Sem valores | Nenhuma barra |
| Valores ocultos | As barras ficam. Quem usa tira os valores de `label` |

## Quando usar e quando não usar

Use para:

- o formato do ano no fechamento do mês e na retrospectiva da Travessia.

Não use para:

- ler valores: use [CntStackedDividendsChart](cnt-stacked-dividends-chart.md) ou [CntChartFrame](cnt-chart-frame.md);
- valores negativos: a barra parte da base.

## Conteúdo

- `label` é a única forma de chegar aos valores. Com valores ocultos, escreva-o sem eles.

## Acessibilidade

- **Teclado:** não recebe foco.
- **Leitor de tela:** ouve só `label`.
- **Cor:** o destaque é a maior barra ou a última, e o texto ao lado diz qual.
- **Movimento reduzido:** as barras aparecem prontas.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `borderControl`, `card`.
- [Raio](../fundamentos/_gerado/radius.md): `tag`.

## Código

- Componente: [cnt_mini_bars.dart](../../../lib/core/widgets/charts/cnt_mini_bars.dart)
- História: [journey_stories.dart](../../../lib/widgetbook/stories/journey_stories.dart)

```dart
CntMiniBars(
  values: income,
  endsAt: 11,
  label: masked ? 'Proventos dos últimos 12 meses' : spoken,
)
```

## Relacionados

- [CntMonthDots](cnt-month-dots.md): só se houve ou não.

Conferido em 2027-01-02.
