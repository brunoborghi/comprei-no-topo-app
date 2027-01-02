# CntStackedDividendsChart

Mostra os proventos de cada mês: o recebido cheio e o que falta entrar hachurado.

![CntStackedDividendsChart no tema claro: normal, um ponto, plano, valores ocultos, vazio, carregando e por classe com um mês escolhido](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-stacked-dividends-chart-claro.png#only-light)
![CntStackedDividendsChart no tema escuro: normal, um ponto, plano, valores ocultos, vazio, carregando e por classe com um mês escolhido](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-stacked-dividends-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntstackeddividendschart%2Festados)

**Pergunta que responde:** quanto recebi em cada mês e quanto ainda vem?

## Anatomia

1. **Leitura:** o total do período em repouso, com o nome de `totalLabel`. Com um mês em foco, o valor dele.
2. **Barras empilhadas.** O recebido embaixo, o que falta em cima.
3. **Parte hachurada:** o que ainda não entrou.
4. **Linha da média**, tracejada, quando `averageBrl` vem preenchido.
5. **Mês corrente** em negrito no eixo.
6. **Tooltip**, com o que o toque faz, se houver `tapLabel`.

As barras se dividem por situação. Se os pontos trazem os valores por classe, dividem-se por classe, na cor de cada uma.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Doze meses. Os três últimos ainda não entraram, e dois deles têm estimativa |
| Um ponto | Uma barra só. Gráfico de barras não precisa de dois pontos |
| Plano | Barras da mesma altura |
| Valores ocultos | Somem os números do eixo, da leitura e a nota. As barras ficam |
| Vazio | "Sem dados para este período" |
| Carregando | O esqueleto de colunas |
| Por classe, com um mês escolhido | Uma cor por classe, com a parte a receber hachurada na mesma cor |
| Lacuna, negativo e 250 pontos | Não se aplicam: mês sem provento é zero |

## Estados

| Estado | O que muda |
|---|---|
| Mês em foco | As outras barras esmaecem e a leitura passa a ser a do mês |
| Mês escolhido | `onMonthTapped` recebe o índice. Outro toque no mesmo mês devolve nulo |

## Quando usar e quando não usar

Use para:

- os proventos de um ano, mês a mês;
- levar ao extrato do mês tocado. Quem usa decide o que o toque abre.

Não use para:

- comparar dois anos: use [CntMonthlyComparisonBarChart](cnt-monthly-comparison-bar-chart.md);
- o crescimento de ano em ano: use [CntAnnualDividendsChart](cnt-annual-dividends-chart.md);
- só em que meses um ativo paga: use [CntMonthStrip](cnt-month-strip.md).

## Conteúdo

- "A receber" é o que já tem data. "Estimado" é projeção. Com os dois juntos, a série se chama "Previsto", e a leitura separa um do outro.
- Com a divisão por classe, a nota diz quanto foi recebido e quanto falta.

## Acessibilidade

- **Teclado:** as setas trocam de mês. Enter faz o mesmo que o toque.
- **Leitor de tela e tabela:** os da moldura.
- **Cor:** o que falta entrar é hachurado, nunca só mais claro.
- **Toque:** a faixa inteira do mês responde, não só a barra.
- **Movimento reduzido:** as barras aparecem prontas.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `barMaxWidth`, `barRadius`, `stackGap`, `hatchStep`, `hatchFill`.
- [Cor por papel](../fundamentos/_gerado/color.md): `primary`.
- [Cor de dado](../fundamentos/_gerado/data.md): `assetClass`, na divisão por classe.

## Código

- Componente: [cnt_analytical_charts.dart](../../../lib/core/widgets/cnt_analytical_charts.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntStackedDividendsChart(
  data: months,
  isMasked: masked,
  totalLabel: 'Total do ano',
  averageBrl: average,
  currentMonthIndex: currentMonth,
  selectedMonthIndex: selected,
  onMonthTapped: openMonth,
)
```

## Relacionados

- [CntHeatGrid](cnt-heat-grid.md): os mesmos meses, ativo por ativo.

Conferido em 2027-01-02.
