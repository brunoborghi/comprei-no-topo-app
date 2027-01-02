# CntFundamentalsBarChart

Compara indicadores de até quatro ativos, ou mostra um indicador de um ativo ao longo dos anos.

![CntFundamentalsBarChart no tema claro: normal, um ponto, com lacuna, plano, com negativo, vazio, carregando e uma série por ano](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-fundamentals-bar-chart-claro.png#only-light)
![CntFundamentalsBarChart no tema escuro: normal, um ponto, com lacuna, plano, com negativo, vazio, carregando e uma série por ano](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-fundamentals-bar-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntfundamentalsbarchart%2Festados)

**Pergunta que responde:** qual destes ativos tem o melhor indicador?

## Anatomia

O construtor escolhe a forma:

- **`CntFundamentalsBarChart.compare`:** um grupo por indicador e uma barra por ativo, com uma cor para cada um. É a forma que o Comparador usa.
- **`CntFundamentalsBarChart`:** uma barra por período. Um segundo indicador, se houver, entra como linha.

As duas têm leitura, legenda, linha do zero e o valor sobre a barra. O traço "—" fica no lugar do dado que falta.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Três ativos fictícios em quatro indicadores |
| Um ponto | Um indicador só |
| Com lacuna | "—" no lugar dos dois valores que faltam. Dado ausente não vira zero |
| Plano | Barras iguais |
| Com negativo | A barra desce do zero |
| Vazio | "Sem dados para este período" |
| Carregando | O esqueleto de colunas |
| Série por ano | Receita em barras e lucro em linha, com um prejuízo e um ano sem lucro informado |
| 250 pontos | Não se aplica |
| Valores ocultos | Nada some: são dados públicos |

## Quando usar e quando não usar

Use para:

- comparar indicadores da mesma unidade, como percentuais.

Não use para:

- indicadores de unidades diferentes. Há um eixo só, e um deles ficaria ilegível;
- seis medidas do negócio em dez anos: use [CntSmallMultiples](cnt-small-multiples.md).

## Conteúdo

- `valueSuffix` diz a unidade: "%" ou " bi".
- O rótulo do indicador é o termo de mercado de `CntTerm`.

## Acessibilidade

- **Teclado, leitor de tela e tabela:** os da moldura.
- **Cor:** em alto contraste, cada ativo ganha um padrão. A ordem das barras é a da legenda.
- **Movimento reduzido:** as barras aparecem prontas.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `barMaxWidth`, `barRadius`, `zeroLine` e o grupo `pattern`.
- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, no primeiro ativo.
- [Cor de dado](../fundamentos/_gerado/data.md): `assetClass` nos demais, só pela ordem. Aqui a cor não diz a classe.

## Código

- Componente: [cnt_analytical_charts.dart](../../../lib/core/widgets/cnt_analytical_charts.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntFundamentalsBarChart.compare(
  assets: const ['ALFA3', 'BETA4'],
  indicators: const [
    (label: 'DY', values: [6.2, 4.8]),
    (label: 'ROE', values: [18.4, null]),
  ],
  valueSuffix: '%',
)
```

## Relacionados

- [CntSmallMultiples](cnt-small-multiples.md): um ativo, com várias medidas.

Conferido em 2027-01-02.
