# CntFocusHistoryChart

Mostra como a mediana do Boletim Focus mudou, semana a semana, para cada ano previsto.

![CntFocusHistoryChart no tema claro: normal, um ponto, com lacuna, plano, com negativo, 250 pontos, vazio, carregando e IPCA com a faixa da meta](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-focus-history-chart-claro.png#only-light)
![CntFocusHistoryChart no tema escuro: normal, um ponto, com lacuna, plano, com negativo, 250 pontos, vazio, carregando e IPCA com a faixa da meta](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-focus-history-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntfocushistorychart%2Festados)

**Pergunta que responde:** o mercado está mais ou menos otimista do que há algumas semanas?

Nenhuma tela usa este componente hoje. Os gráficos do Focus no app são montados em [focus_charts.dart](../../../lib/features/market_news/presentation/widgets/focus_charts.dart), sobre [CntChartFrame](cnt-chart-frame.md).

## Anatomia

1. **Leitura:** a mediana para o ano em foco.
2. **Linha do ano em foco**, em `primary`, com um ponto por semana.
3. **Linhas dos outros anos**, tracejadas.
4. **Faixa "Meta"**, opcional: o intervalo aceito do indicador, como o da inflação.

2028 e 2029 só aparecem se algum ponto os traz.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Doze semanas, com 2026, 2027 e 2028 |
| Um ponto | O aviso de que o gráfico aparece a partir da segunda semana |
| Com lacuna | A linha se interrompe na semana sem projeção |
| Plano | Linhas horizontais |
| Com negativo | A linha passa por baixo do zero |
| 250 pontos | Os rótulos do eixo são pulados para caber |
| Vazio | "Sem dados para este período" |
| Carregando | O esqueleto de linha |
| IPCA, com a meta | A faixa da meta atrás das linhas |
| Valores ocultos | Nada some: são dados públicos |

## Quando usar e quando não usar

Use para:

- a história de uma projeção, com um ano em foco.

Não use para:

- anos fora de 2026 a 2029. O modelo do ponto tem esses quatro anos fixos;
- o valor de hoje por ano, sem história: uma tabela é mais direta.

## Conteúdo

- `unitSuffix` diz a unidade. `target` só existe quando o indicador tem meta.

## Acessibilidade

- **Teclado, leitor de tela e tabela:** os da moldura.
- **Cor:** os anos fora de foco têm tracejados diferentes.
- **Movimento reduzido:** as linhas aparecem prontas.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `linePrimary`, `lineSecondary`, `zoneFill` e os tracejados de `assetClass`, usados pela ordem.
- [Cor por papel](../fundamentos/_gerado/color.md): `primary`.

A altura é fixa, em `defaultHeight`, e não depende da largura.

## Código

- Componente: [cnt_analytical_charts.dart](../../../lib/core/widgets/cnt_analytical_charts.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntFocusHistoryChart(
  data: weeks,
  unitSuffix: '%',
  focusYear: 2027,
  target: (low: 1.5, high: 4.5),
)
```

## Relacionados

- [CntYieldCurveChart](cnt-yield-curve-chart.md): a outra leitura da economia no app.

Conferido em 2027-01-02.
