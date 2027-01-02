# CntAnnualDividendsChart

Mostra os proventos de cada ano, com o crescimento sobre o anterior.

![CntAnnualDividendsChart no tema claro: normal, um ponto, plano, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-annual-dividends-chart-claro.png#only-light)
![CntAnnualDividendsChart no tema escuro: normal, um ponto, plano, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-annual-dividends-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntannualdividendschart%2Festados)

**Pergunta que responde:** meus proventos crescem de um ano para o outro?

## Anatomia

1. **Leitura:** o total do ano em foco.
2. **Nota:** o total dividido em Ações BR, FIIs e uma terceira classe, cujo nome vem de `otherLabel`.
3. **Barra do ano**, em `primary`, com o recebido.
4. **Parte hachurada**, no ano corrente: "A receber".
5. **Crescimento** sobre a barra, em percentual.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Cinco anos. O último está em andamento e tem parte a receber |
| Um ponto | Um ano só, sem crescimento |
| Plano | Barras iguais |
| Valores ocultos | Somem os valores e a nota por classe. As barras ficam |
| Vazio | "Sem dados para este período" |
| Carregando | O esqueleto de colunas |
| Lacuna, negativo e 250 pontos | Não se aplicam |

## Quando usar e quando não usar

Use para:

- o total de proventos da carteira por ano.

Não use para:

- o provento por ação de um ativo: use [CntDividendLadder](cnt-dividend-ladder.md);
- os meses de um ano: use [CntStackedDividendsChart](cnt-stacked-dividends-chart.md).

## Conteúdo

- O ano em andamento não mostra crescimento, nem serve de base para o seguinte. Faltam meses, e pareceria uma queda.
- Marque o ano em andamento com `partial`. Ele também fica em negrito no eixo.

## Acessibilidade

- **Teclado, leitor de tela e tabela:** os da moldura.
- **Cor:** o que falta receber é hachurado. O crescimento traz sinal.
- **Movimento reduzido:** as barras aparecem prontas.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `barMaxWidth`, `barRadius`, `stackGap`, `hatchStep`, `hatchFill`.
- [Cor por papel](../fundamentos/_gerado/color.md): `primary`.

## Código

- Componente: [cnt_analytical_charts.dart](../../../lib/core/widgets/cnt_analytical_charts.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntAnnualDividendsChart(
  data: years,
  isMasked: masked,
  loading: loading,
)
```

## Relacionados

- [CntMonthlyComparisonBarChart](cnt-monthly-comparison-bar-chart.md): dois anos, mês contra mês.

Conferido em 2027-01-02.
