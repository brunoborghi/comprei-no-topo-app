# CntChartFrame

A moldura de todo gráfico com eixo de tempo ou de categoria: leitura, desenho, cursor, legenda, controles e tabela.

![CntChartFrame no tema claro: linha, colunas com negativo e previsto, ponto escolhido, fim parcial com dado atrasado, um ponto, sem dados e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-chart-frame-claro.png#only-light)
![CntChartFrame no tema escuro: linha, colunas com negativo e previsto, ponto escolhido, fim parcial com dado atrasado, um ponto, sem dados e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-chart-frame-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntchartframe%2Festados)

**Pergunta que responde:** nenhuma em especial. Ela dá a mesma forma e os mesmos gestos a gráficos que respondem a perguntas diferentes.

## Anatomia

1. **Leitura:** a série, a data e o valor do ponto escolhido. Em repouso, o último ponto, ou o total do período se há `totalLabel`.
2. **Variação** e **nota**, sob o valor, quando quem usa as pede.
3. **Desenho:** linhas, colunas ou barras empilhadas, conforme `kind`. Uma série pode ter outra forma: linha sobre colunas, faixa entre cenários ou referência horizontal.
4. **Eixos:** valores à direita e períodos embaixo. Em largura pequena, os valores ficam dentro do desenho, à esquerda.
5. **Rótulos no fim das linhas**, a partir de `mediumWidth`.
6. **Marcas**, opcionais: nível, faixa, chegada, início, topo, alfinetes.
7. **Legenda**, quando há mais de uma série e os rótulos diretos não bastam.
8. **Controles:** ponto anterior, próximo ponto, ampliar seis pontos e ver os dados em tabela. O de ampliar aparece a partir de sete pontos.
9. **Data do dado**, no rodapé, quando o dado está atrasado.

O comportamento comum está na [gramática dos gráficos](gramatica.md).

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Linha | Uma série principal, com área e ponto de chegada |
| Colunas com negativo e previsto | O negativo desce do zero. O previsto é hachurado |
| Ponto escolhido | A leitura e o cursor no ponto de `selected` |
| Fim parcial e dado atrasado | O trecho final tracejado, o selo "Parcial" e a data no rodapé |
| Um ponto | O aviso de `onePointMessage`, no lugar da linha |
| Sem dados | O vazio "Sem dados para este período" |
| Carregando, linha e colunas | O esqueleto com a forma do gráfico que vem |
| Lacuna, plano, 250 pontos e valores ocultos | Estão nas páginas dos gráficos que usam a moldura, como [CntBenchmarkReturnChart](cnt-benchmark-return-chart.md) |

## Estados

| Estado | O que muda |
|---|---|
| Ponteiro sobre o desenho | A leitura mostra o ponto, sem fixar |
| Ponto fixado | Por toque, clique, arraste ou seta. Solta com Esc ou toque fora |
| Trecho medido | Arraste com Shift, ou dois dedos. A leitura passa a ser a do trecho |
| Série isolada | Clique na legenda ou no rótulo. As outras esmaecem |
| Ampliado | Uma janela de seis pontos. A escala vertical não muda |
| Em tabela | Os mesmos dados, no lugar do desenho |

## Quando usar e quando não usar

Use para:

- um gráfico de tela que nenhum componente pronto atende, como os do Focus e os dos demonstrativos.

Não use para:

- uma pergunta que já tem gráfico nesta pasta;
- grade, mapa ou ranking: eles não têm eixo de tempo e usam outra base;
- o preço com velas: use o [TradingView](tradingview.md).

## Conteúdo

- `title` diz ao leitor de tela o que o gráfico mostra. O título visível é o da seção em volta.
- `format` escreve o valor inteiro na leitura e na tabela. `shortFormat` serve aos rótulos sobre o desenho.
- `note` e `readout` são escritos por quem usa, que também cuida dos valores ocultos neles.

## Acessibilidade

- **Teclado:** o desenho recebe foco. As setas para os lados trocam de ponto; Home e End vão às pontas; Esc solta. Enter só age quando a barra tem ação.
- **Leitor de tela:** lê o título, um resumo da série e a frase de `readout`, mesmo com ela fora da tela.
- **Tabela:** o botão "Ver dados do gráfico".
- **Cor:** comparação é tracejada e previsão é hachurada. Em alto contraste, as barras ganham o padrão da classe.
- **Movimento reduzido:** o desenho aparece pronto.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): todo o grupo `marks`, `grid`, `zeroLine`, `cursor`, `surface` e `readBand`.
- [Opacidade](../fundamentos/_gerado/opacity.md): `dimmed` nas séries fora de foco.
- [Movimento](../fundamentos/_gerado/motion.md): `deliberate` na entrada e `ripple` na onda.

Sem `height`, a altura depende da largura: `heightCompact`, `heightMedium` ou `heightWide`.

## Código

- Componente: [cnt_chart_frame.dart](../../../lib/core/widgets/cnt_chart_frame.dart). As partes estão nos arquivos `cnt_chart_frame_*.dart` da mesma pasta.
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntChartFrame(
  title: 'Receita por ano',
  kind: CntPlotKind.columns,
  labels: years,
  series: [CntSeries('Receita', context.cnt.primary, (i) => revenue[i])],
  format: CntFormat.brl,
  loading: loading,
)
```

## Relacionados

- [Gramática dos gráficos](gramatica.md): as regras que a moldura cumpre.
- [CntChartTabs](cnt-chart-tabs.md) e [CntChartReference](cnt-chart-reference.md): controles que ficam fora dela.

Conferido em 2027-01-02.
