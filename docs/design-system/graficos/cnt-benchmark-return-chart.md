# CntBenchmarkReturnChart

Compara a rentabilidade da carteira com a dos índices que a pessoa escolheu.

![CntBenchmarkReturnChart no tema claro: normal, um ponto, com lacuna, plano, com negativo, 250 pontos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-benchmark-return-chart-claro.png#only-light)
![CntBenchmarkReturnChart no tema escuro: normal, um ponto, com lacuna, plano, com negativo, 250 pontos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-benchmark-return-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntbenchmarkreturnchart%2Festados)

**Pergunta que responde:** estou indo melhor do que deixar no CDI ou na bolsa?

## Anatomia

1. **Leitura:** a rentabilidade da carteira no ponto.
2. **Nota:** a diferença em pontos percentuais para o primeiro índice ativo que tem dado.
3. **Linha da carteira**, em `primary`, com área e ponto de chegada.
4. **Linhas dos índices**, sem área, cada uma com a sua cor e o seu tracejado.
5. **Linha do zero.** A escala sempre a inclui.
6. **Rótulos no fim das linhas:** "Carteira", "CDI" e os demais, com o valor quando há largura.

A moldura traz cursor, controles e tabela: ver a [gramática](gramatica.md).

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Carteira, CDI e Ibovespa em doze meses |
| Um ponto | O aviso de que o gráfico aparece a partir do segundo mês |
| Com lacuna | A linha da carteira e a do Ibovespa se interrompem. O CDI segue |
| Plano | A linha não sobe nem desce, e a escala continua legível |
| Com negativo | A linha passa por baixo do zero |
| 250 pontos | Os rótulos do eixo são pulados para caber |
| Vazio | "Sem dados para este período" |
| Carregando | O esqueleto de linha |
| Índice sem nenhum valor | Fica fora do desenho e da legenda. Sem exemplo no catálogo |
| Valores ocultos | Nada some: são percentuais. Por isso não há exemplo |

## Quando usar e quando não usar

Use para:

- a carteira contra CDI, IPCA e índices de bolsa;
- o retorno de uma resposta da Bússola.

Não use para:

- o patrimônio em reais: use [CntSummitChart](cnt-summit-chart.md);
- o resultado mês a mês: use [CntReturnsTable](cnt-returns-table.md);
- mais de três índices ao mesmo tempo. O componente desenha, mas as cores deixam de se distinguir.

## Conteúdo

- A ordem de `activeBenchmarks` conta: a nota compara com o primeiro. O desenho segue a ordem fixa dos índices.
- "p.p." é ponto percentual. O leitor de tela ouve por extenso.
- O Nasdaq aparece como "Nasdaq · USD" na legenda, porque está em dólar.

## Acessibilidade

- **Teclado e tabela:** os da moldura.
- **Leitor de tela:** ouve a frase do resultado contra o índice, mesmo com ela fora da tela.
- **Cor:** cada índice tem um tracejado próprio.
- **Movimento reduzido:** as linhas aparecem prontas.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `linePrimary`, `lineSecondary`, `areaTop`, `zeroLine`, `endLabelGap` e o grupo `benchmark`, dos tracejados.
- [Cor de dado](../fundamentos/_gerado/data.md): `benchmark`, a cor de cada índice.
- [Cor por papel](../fundamentos/_gerado/color.md): `primary`.

## Código

- Componente: [cnt_analytical_charts.dart](../../../lib/core/widgets/cnt_analytical_charts.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntBenchmarkReturnChart(
  data: points,
  activeBenchmarks: const {BenchmarkSeriesKey.cdi, BenchmarkSeriesKey.ibov},
  loading: loading,
)
```

## Relacionados

- [CntChartReference](cnt-chart-reference.md): o botão que liga e desliga cada índice.
- [CntRiskReturnScatter](cnt-risk-return-scatter.md): retorno junto com risco.

Conferido em 2027-01-02.
