# CntMonthlyComparisonBarChart

Põe o mesmo mês de dois anos lado a lado.

![CntMonthlyComparisonBarChart no tema claro: normal, um ponto, plano, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-monthly-comparison-bar-chart-claro.png#only-light)
![CntMonthlyComparisonBarChart no tema escuro: normal, um ponto, plano, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-monthly-comparison-bar-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntmonthlycomparisonbarchart%2Festados)

**Pergunta que responde:** recebi mais neste mês do que no mesmo mês do outro ano?

## Anatomia

1. **Leitura:** o valor do mês no período atual.
2. **Nota:** a diferença em reais, "acima de" ou "abaixo de" o período anterior, ou "Igual a" ele.
3. **Barra do período anterior**, à esquerda, em `primary` mais clara, com contorno.
4. **Barra do período atual**, à direita, em `primary` cheia.
5. **Legenda** com os dois períodos.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Doze meses de dois anos |
| Um ponto | Um mês, com as duas barras |
| Plano | Barras da mesma altura |
| Valores ocultos | Somem os valores e a nota. As barras ficam |
| Vazio | "Sem dados para este período" |
| Carregando | O esqueleto de colunas |
| Lacuna, negativo e 250 pontos | Não se aplicam |

## Quando usar e quando não usar

Use para:

- comparar proventos recebidos em dois anos.

Não use para:

- mais de dois períodos: use [CntAnnualDividendsChart](cnt-annual-dividends-chart.md) ou uma tabela;
- o que ainda vai entrar: o gráfico lê só o recebido. Use [CntStackedDividendsChart](cnt-stacked-dividends-chart.md).

## Conteúdo

- Passe o nome dos períodos em `previousLabel` e `currentLabel`: "2025" e "2026". Sem eles, aparecem "Período anterior" e "Período atual".

## Acessibilidade

- **Teclado, leitor de tela e tabela:** os da moldura.
- **Cor:** as duas barras têm a mesma cor. A de comparação é mais clara e tem contorno, e a posição é sempre a mesma.
- **Movimento reduzido:** as barras aparecem prontas.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `barMaxWidthPaired`, `comparedFill`, `barRadius`.
- [Cor por papel](../fundamentos/_gerado/color.md): `primary`.

## Código

- Componente: [cnt_analytical_charts.dart](../../../lib/core/widgets/cnt_analytical_charts.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntMonthlyComparisonBarChart(
  data: months,
  previousLabel: '2025',
  currentLabel: '2026',
  isMasked: masked,
)
```

## Relacionados

- [CntStackedDividendsChart](cnt-stacked-dividends-chart.md): um ano só, com o que falta receber.

Conferido em 2027-01-02.
