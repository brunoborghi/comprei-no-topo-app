# Gráfico de preço (TradingView)

Para quem mexe no gráfico de velas. Ao fim, você sabe quem desenha o quê, como o Flutter fala com a página e o que o tema controla.

**Pergunta que responde:** como o preço deste ativo andou?

O gráfico usa a biblioteca `lightweight-charts` 5.4.0, da TradingView, guardada no próprio app. Ela roda numa página HTML dentro do Flutter. Por isso ele não tem história no catálogo, e o lugar dele fica em branco nas imagens de tela do site.

## Onde é usado

- **Mercado ao Vivo:** completo, com tipo de gráfico, indicadores, desenhos e tela cheia.
- **Tela de um ativo:** só velas e volume, montado em [position_chart.dart](../../../lib/app/position_chart.dart).

## Quem desenha o quê

| Parte | Quem desenha |
|---|---|
| Velas, linha, área, volume, médias, RSI e MACD | A página |
| Eixos, grade, cursor e linha do preço atual | A página |
| Compras, vendas, proventos e preço médio | A página, com o que o Flutter envia |
| Títulos "RSI 14" e "MACD 12, 26, 9" | O Flutter, por cima, onde a página informa |
| Etiqueta do movimento sob o ponteiro | O Flutter |
| Faixa com abertura, máxima, mínima e fechamento | O Flutter |
| Tempo restante da vela | O Flutter, em `CntCandleCountdown` |
| Período, tipo, indicadores e restaurar escala | O Flutter |

## A ponte

`CntTradingViewChart` é o único componente que a tela usa. Ele escolhe a implementação da plataforma:

| | Android e iOS | Web |
|---|---|---|
| Como a página abre | `webview_flutter`, a partir do arquivo | `iframe` com `srcdoc`, com a biblioteca embutida no texto |
| Flutter para a página | `window.cntChartCommand` | `postMessage`, com `target: 'cnt_tv_chart'` |
| Página para o Flutter | Um canal de JavaScript do WebView | `postMessage`, com `source: 'cnt_tv_chart'` |

Nada vem de fora do app: nem a biblioteca, nem a fonte. Na Web, o Flutter só aceita mensagens do próprio quadro.

### Do Flutter para a página

| Ação | O que faz |
|---|---|
| `render` | Envia tudo: velas, tipo, indicadores, desenhos, marcadores e tema |
| `applyTheme` | Troca as cores, sem recriar o gráfico |
| `setIndicators` | Liga e desliga indicadores, sem perder o trecho visível |
| `setMarkers` | Troca os movimentos da pessoa |
| `setPriceLines` | Troca os níveis, como o preço médio |
| `resetScale` | Volta a mostrar o período inteiro |

O Flutter envia `render` só quando mudam as velas, o tipo, os desenhos ou o `seriesKey`. O resto usa a ação menor.

`seriesKey` junta ativo, período e intervalo. Com a mesma chave, a página atualiza o gráfico e mantém o trecho visível. Com outra, recria.

### Da página para o Flutter

| Mensagem | Quando |
|---|---|
| `ready` | A página e a fonte estão prontas |
| `hover` | O cursor mudou de vela. Traz a vela e o RSI |
| `click` | Um toque no gráfico, com a data e o preço. Serve aos desenhos |
| `marker` | O ponteiro chegou a um movimento, ou saiu dele |
| `panes` | Mudou a posição ou a altura dos painéis de RSI e MACD |
| `wheel` | A roda do mouse, para a página em volta rolar |
| `escape` | Esc, com o foco dentro do quadro |

## O que o tema controla

`CntTvTheme` é montado a partir de `context.cnt` e `context.cntChart`, e vai inteiro para a página. Com o tema, nenhuma cor visível é decidida no HTML.

| No gráfico | Papel no tema |
|---|---|
| Fundo | `card` |
| Números dos eixos | `textTertiary` |
| Grade, só horizontal | `borderFaint` |
| Bordas e separador dos painéis | `borderSubtle` |
| Cursor e linha do preço atual | `borderStrong` |
| Etiqueta do cursor no eixo | `overlay` |
| Etiqueta do preço atual | `primaryButtonBg`, com `textOnPrimary` |
| Vela de alta e de baixa | `up` e `down`, do grupo `indicators` |
| Linha e área | `primary` |
| Indicadores e desenhos | O grupo `indicators`, em [cor de dado](../fundamentos/_gerado/data.md) |
| Compra perto do topo | `pin`. As demais, `textPrimary` |
| Provento | `positive` |

A legenda dos indicadores, no Flutter, lê as mesmas cores.

O tema também leva três preferências da pessoa:

- **Tamanho do texto:** muda a letra dos eixos. Ela é menor em tela estreita.
- **Alto contraste:** a vela de baixa fica vazada, como segundo sinal.
- **Movimento reduzido:** desliga o deslize que continua depois do toque.

A fonte dos eixos é `IBM Plex Mono`, num recorte embutido na página. É um dos dois lugares do produto que a usam.

**O que o tema não controla:** a espessura das linhas, as margens da escala, o desenho das velas e os períodos dos indicadores. Estão na página. Ela guarda também cores antigas, que só valem se o tema não vier.

## Movimentos da pessoa

| Movimento | Desenho |
|---|---|
| Compra | Círculo cheio, sob a vela |
| Venda | Círculo vazado, sobre a vela |
| Provento | Ponto pequeno, na base |
| Preço médio | Nível tracejado, com "PM" no eixo |

O Flutter leva cada movimento à vela da data e junta os do mesmo tipo. O preço médio não é enviado com valores ocultos. A cotação continua à vista, porque é pública.

## Altura, roda e toque

- No Mercado, a altura é fixa no celular. Em tela maior, as velas ocupam o que sobra da janela, com um mínimo, que cresce com RSI ou MACD.
- A roda rola a página em volta. Com Ctrl ou Cmd, ou com a pinça, amplia. A roda lateral percorre o tempo.
- **Camada aberta por cima.** Na Web, o quadro roubaria o ponteiro de uma folha, um diálogo ou uma busca. Passe `disablePointerEvents` enquanto houver algo por cima.

## Estados

| Estado | O que aparece |
|---|---|
| Carregando | No Mercado, o esqueleto do gráfico, no lugar do quadro |
| Sem velas | "Gráfico indisponível", com "Tentar de novo" |
| Indicador sem velas suficientes | O indicador não é desenhado |
| Sem WebView, como nos testes | Um texto com a quantidade de velas |

## Acessibilidade

- **Leitor de tela:** o quadro tem um resumo em português, com ativo, tipo, período, último preço, variação, máxima e mínima. As velas não são lidas uma a uma.
- **Teclado:** Esc fecha a etiqueta e sai da tela cheia, mesmo com o foco dentro do quadro. As setas não percorrem as velas.
- **Tabela:** não há. É uma diferença em relação aos [outros gráficos](gramatica.md).
- **Cor:** em alto contraste, alta é cheia e baixa é vazada.

## Mudar o gráfico

1. Uma cor nova entra em `CntTvTheme`, a partir do tema. Não a escreva no HTML.
2. Um dado novo pede uma ação ou um campo nos dois lados da ponte, e nas duas plataformas.
3. Rode o verificador da página. Ele abre um Chrome e confere o comportamento:

```powershell
node tool/charts/tv_chart_check.cjs
```

## Código

- Componente: [cnt_tradingview_chart.dart](../../../lib/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart.dart)
- Mensagens e tema: [cnt_tradingview_types.dart](../../../lib/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart)
- Android e iOS: [cnt_tradingview_chart_mobile.dart](../../../lib/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_mobile.dart)
- Web: [cnt_tradingview_chart_web.dart](../../../lib/features/market_news/presentation/widgets/tradingview/cnt_tradingview_chart_web.dart)
- Página: [tv_chart.html](../../../assets/charts/tv_chart.html)

```dart
CntTradingViewChart(
  bars: bars,
  chartStyle: CntTvChartStyle.candlestick,
  indicators: const CntTvIndicatorFlags(rsi: false),
  isIntraday: false,
  seriesKey: '$ticker|$range|$interval',
  name: ticker,
)
```

## Relacionados

- [CntSummitChart](cnt-summit-chart.md): o valor da posição, com o topo e as compras.
- [CntSparkline](cnt-sparkline.md): a tendência do preço numa linha de tabela.

Conferido em 2027-01-02.
