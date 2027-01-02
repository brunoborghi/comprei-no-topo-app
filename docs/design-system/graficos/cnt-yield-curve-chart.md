# CntYieldCurveChart

Mostra a taxa de juros de cada prazo, hoje e há algum tempo.

![CntYieldCurveChart no tema claro: normal, um ponto, com lacuna, plano, com negativo, vazio, carregando e sem histórico](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-yield-curve-chart-claro.png#only-light)
![CntYieldCurveChart no tema escuro: normal, um ponto, com lacuna, plano, com negativo, vazio, carregando e sem histórico](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-yield-curve-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntyieldcurvechart%2Festados)

**Pergunta que responde:** quanto o mercado cobra por prazo, e isso subiu ou caiu?

## Anatomia

O eixo de baixo é o **prazo**, não o tempo passado: "6M", "1A", "10A".

Com as taxas anteriores (`weekAgo`, `monthAgo`):

1. **Curva de hoje**, em `primary`, com um ponto por prazo.
2. **Curvas de 1 semana e de 1 mês atrás**, em `textSecondary`, com tracejados diferentes.
3. **Nota:** a diferença de hoje para a primeira curva anterior, em pontos percentuais.

Sem elas, três curvas de hoje: prefixado, IPCA+ e inflação implícita.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Oito prazos, com a semana e o mês anteriores |
| Um ponto | O aviso de que a curva precisa de pelo menos dois prazos |
| Com lacuna | A curva se interrompe no prazo sem taxa |
| Plano | A mesma taxa em todos os prazos |
| Com negativo | A curva passa por baixo do zero |
| Vazio | "Sem dados para este período" |
| Carregando | O esqueleto de linha |
| Sem histórico | Prefixado, IPCA+ e implícita |
| 250 pontos | Não se aplica: são poucos prazos |
| Valores ocultos | Nada some: são dados públicos |

## Quando usar e quando não usar

Use para:

- a curva de juros no panorama da economia.

Não use para:

- a história de uma taxa no tempo: use [CntChartFrame](cnt-chart-frame.md) com uma linha.

## Conteúdo

- O prazo chega como "12m" e é escrito "1A".
- As taxas são ao ano.

## Acessibilidade

- **Teclado, leitor de tela e tabela:** os da moldura. As setas trocam de prazo.
- **Cor:** as curvas se distinguem também pelo tracejado, e a de hoje tem pontos.
- **Movimento reduzido:** as curvas aparecem prontas.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `linePrimary`, `lineSecondary`, `endLabelGap`.
- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `textSecondary`.
- [Cor de dado](../fundamentos/_gerado/data.md): `assetClass`, pela ordem, no IPCA+ e na implícita.

## Código

- Componente: [cnt_analytical_charts.dart](../../../lib/core/widgets/cnt_analytical_charts.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntYieldCurveChart(
  data: terms,
  weekAgo: lastWeek,
  monthAgo: lastMonth,
  loading: loading,
)
```

## Relacionados

- [CntFocusHistoryChart](cnt-focus-history-chart.md): o que o mercado espera para os próximos anos.

Conferido em 2027-01-02.
