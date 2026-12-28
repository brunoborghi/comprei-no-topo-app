# Viabilidade em Flutter

Tudo o que a direção Cume desenha foi conferido contra o Flutter 3.50.3 e os pacotes que o app já usa. Este documento diz, técnica por técnica, com que API se constrói, o que foi provado, onde há limite de plataforma e qual é a saída quando o limite aparece.

## Como ler a coluna "Estado"

| Estado | Significa |
|---|---|
| **Provado** | Rodou em Flutter e está em [prova/prova.png](prova/prova.png). Código em [prova/](prova/README.md) |
| **Medido** | Medido no navegador com a fonte servida pelo Google Fonts |
| **Conferido** | A API existe na versão instalada: lido na fonte do pacote em cache ou no arquivo do repositório |
| **A provar** | Técnica conhecida, sem prova nesta rodada. Tem tarefa própria no portão da onda 0 |

Nada neste plano depende de pacote novo, com uma exceção opcional (`two_dimensional_scrollables`, item 5.3) e uma de teste (`alchemist`).

## 1. Tipografia

| Técnica | API | Estado | Limite e saída |
|---|---|---|---|
| Bricolage variável com três eixos | Fonte embarcada em `assets/fonts`, declarada no `pubspec.yaml`. `TextStyle.fontVariations: [FontVariation('wght', 650), FontVariation('opsz', 48), FontVariation('wdth', 96)]` | Provado em Flutter ([prova/fonte_test.dart](prova/fonte_test.dart)): a largura do texto muda nos três valores testados de cada eixo | O Flutter não ajusta `opsz` ao tamanho do texto. Sem `FontVariation('opsz', …)`, a fonte desenha no extremo de 96. Todo papel de display declara o eixo, como já está em [tokens.md](tokens.md) |
| Algarismos tabulares na Bricolage | `fontFeatures: [FontFeature.tabularFigures(), FontFeature.liningFigures()]` | Provado em Flutter: a 48 px, dez dígitos repetidos medem de 119,0 a 286,5 sem `tnum` e 268,8 em todos com `tnum`. No navegador, a mesma leitura (240,41 px) | O sinal de mais e o menos tipográfico (U+2212) têm a mesma largura entre si (23,3), menor que a do dígito (26,9). Coluna de variação alinha pelo último dígito, à direita |
| Valor em dois tamanhos na mesma linha de base | Um `Text.rich` com três `TextSpan` | Provado | Não usar `Row` com três `Text`: desalinha a linha de base e quebra a seleção |
| Estilos pré-computados | `CntTextStyles` como `ThemeExtension`, criada uma vez por tema | Conferido: é como o app já faz | `FontVariation` entra nos mesmos objetos. Nada de estilo criado em `build()` |
| Setas de variação | `Path` de triângulo em `CustomPaint`, 8 px | Provado o problema: "▲" e "▼" saem como caixa vazia na IBM Plex Sans | Nunca digitar seta como texto. `CntDelta` desenha |
| Texto dentro de pintor | `TextPainter` com `layout()` | Provado | Guardar os `TextPainter` de eixo entre quadros: refazer só quando os dados ou a largura mudam |
| Fonte dentro do TradingView | `@font-face` na página, com a fonte em base64 | A provar (7.4) | Na Web a página entra por `iframe.srcdoc` (conferido em `cnt_tradingview_chart_web.dart:96`), então caminho relativo de arquivo não resolve. Embutir em base64 só o recorte de dígitos e pontuação da IBM Plex Mono |

## 2. Cor

| Técnica | API | Estado | Limite e saída |
|---|---|---|---|
| Paleta em OKLCH | Calculada fora do app por `tool/design/palette_check.dart` e gravada como `Color(0xFF…)` constante | A provar em Dart (1.2); os valores vieram de um script equivalente | O Flutter não interpreta OKLCH em tempo de execução, e não precisa: a rampa é fixa |
| Transparência | `Color.withValues(alpha:)` | Provado | `withOpacity` está em desuso. Cores translúcidas dos tokens ficam pré-calculadas |
| Mistura de cores do protótipo (`color-mix`) | Cor pré-calculada no token | Conferido | Nada de mistura em `build()` |
| Tinta sobre cor de dado | `Color.computeLuminance() > 0.3` escolhe tinta escura ou clara | Provado no mapa de posições e na tabela mensal | Calcular uma vez por passo da escala, não por célula |
| Tema dentro do TradingView | `chart.applyOptions` e `series.applyOptions` com o objeto `theme` | Conferido: a biblioteca local aceita troca de opções sem recriar o gráfico | [graficos.md](graficos.md) 6.2 |

## 3. Superfície e profundidade

| Técnica | API | Estado | Limite e saída |
|---|---|---|---|
| Canto superelíptico | `RoundedSuperellipseBorder` em `ShapeDecoration` | Provado | Onde o motor não desenha a superelipse, o próprio Flutter cai em canto circular. Sem código condicional |
| Realce de 1 px no topo | `CustomPaint.foregroundPainter` com `ui.Gradient.linear` horizontal | Provado | O Flutter não tem sombra interna (`inset`). Não simular com `Stack` de caixas |
| Sombra de camada flutuante | Duas `BoxShadow` | Conferido | Só em gaveta, diálogo, menu, tooltip e aviso flutuante: poucas por tela |
| Véu | `ColoredBox` com cor translúcida | Conferido | `BackdropFilter` proibido: custa quadros na Web |
| Borda de 1 px | `BorderSide(width: 1)` | Provado | Sem meia-largura: em tela de densidade 1 some |
| Anel de foco fora da forma | `CustomPaint.foregroundPainter`, retângulo inflado 3 px | Provado | Só com teclado: `FocusManager.instance.highlightMode == FocusHighlightMode.traditional` |

## 4. Gráficos

### 4.1 O que fica no fl_chart 1.3.2

| Necessidade | API | Estado |
|---|---|---|
| Linha tracejada por série | `LineChartBarData.dashArray` | Provado |
| Faixa entre cenários | `LineChartData.betweenBarsData` | Provado |
| Ponto de chegada só no fim da série | `FlDotData.checkToShowDot` e um `FlDotPainter` próprio | Provado |
| Área com degradê | `BarAreaData.gradient` | Conferido |
| Eixo à direita | `AxisTitles` em `rightTitles` | Provado |
| Dispersão com raio por peso | `ScatterChart`, `FlDotCirclePainter` por ponto | Provado |
| Rosca com vão | `PieChartData.sectionsSpace` | Conferido |
| Sem animação | `duration: Duration.zero` | Provado |

Dois cuidados que a prova mostrou:

- O `fl_chart` escreve os rótulos de mínimo e máximo do eixo além dos de intervalo ("34%" e "-6%" na prova). Filtrar em `getTitlesWidget` com `meta.min` e `meta.max`.
- O sinal de menos dos rótulos automáticos é hífen. Formatar todo rótulo com `cnt_format.dart`.

### 4.2 O que passa a ser pintor próprio

Onde o `fl_chart` não desenha o que a direção pede, o gráfico é um `CustomPainter` dentro de `CntChartFrame`. São desenhos simples e ficam mais leves que o pacote.

| Gráfico | Por que sai do fl_chart | Estado |
|---|---|---|
| Barras com previsto hachurado | O pacote só preenche barra com cor ou degradê. Um degradê repetido muda de espessura com a altura da barra. A hachura constante exige `clipRRect` e linhas | Provado |
| `CntSummitChart` | Nível do topo tracejado, vão hachurado, alfinetes de compra com etiqueta e ponto de chegada | Provado |
| `CntMeter` | `drawArc` com `StrokeCap.round` | Provado |
| `CntTreemap` | Disposição em Dart puro e retângulos | Provado, com a função de disposição |
| `CntPinArt` | Recorte da série de `CntPinChart`, com alfinete, nível e ponto de chegada | Provado, nas quatro variantes |
| `CntDriftChart`, `CntRangeBar`, `CntWaterfall`, `CntDividendLadder`, `CntSmallMultiples`, `CntDistribution` | Barras e marcas simples | A provar. Mesma técnica das barras |
| `CntHeatGrid`, `CntCorrelationMatrix`, `CntReturnsTable` | Grade de até 12 colunas | Provado como `Table` de widgets. Acima de 300 células, passar para pintor |

Regras de pintor, para as seis leis de desempenho:

1. `shouldRepaint` compara os dados por identidade, e os dados chegam imutáveis do Bloc.
2. O cursor é um `ValueNotifier` passado em `super(repaint: …)`. Mover o cursor repinta o gráfico e não reconstrói nenhum widget. Provado no gráfico do topo.
3. Cada gráfico dentro de `RepaintBoundary`.
4. Tracejado por `PathMetric` calculado uma vez e guardado, não a cada quadro.
5. Série com mais pontos que pixels passa por `cnt_downsample.dart` antes do pintor.
6. Nada de `saveLayer` nem `Opacity` sobre o gráfico: a transparência vai na cor.

### 4.3 TradingView

| Necessidade | API da biblioteca local 5.4.0 | Estado |
|---|---|---|
| Marcas de compra e venda | `createSeriesMarkers(series, markers)` | Conferido: presente no arquivo em `assets/charts` |
| Linha do preço médio | `series.createPriceLine` | Conferido: a página já usa em três pontos |
| Trocar tema sem recriar | `applyOptions` | Conferido |
| Popover do Flutter sobre a marca | Coordenadas no evento de cursor que a ponte já envia | A provar (10.6). Na Web, manter `pointer-events: none` no iframe enquanto o popover está aberto, como manda a lei 4 |

## 5. Componentes e interação

| Técnica | API | Estado | Limite e saída |
|---|---|---|---|
| Menu, seleção e filtro | `PopupRoute` | Conferido | Prende o foco, atende ao voltar do Android e avisa o iframe do TradingView |
| Sugestões do `CntCombobox` e popover | `OverlayPortal` | Conferido | Só para o que não prende foco. Fecha com Esc e com toque fora. Não é rota: a tela avisa o iframe |
| Tooltip | `Tooltip` do `material_ui` 1.14, com `showOnFocus` | Conferido | Fecha com Esc |
| Número que desliza por dígito | Uma coluna por dígito com `ClipRect` e `SlideTransition`, 220 ms, dentro de `RepaintBoundary` | A provar (9.1) | Com movimento reduzido (`MediaQuery.disableAnimationsOf`), troca seca |
| Indicador de aba que desliza | `CustomPaint` que lê a área da aba escolhida ao pintar | Conferido | Sem deslizar entre linhas diferentes |
| 5.3 Tabela com coluna e cabeçalho presos | `TableView.builder` de `two_dimensional_scrollables`, com `pinnedRowCount` e `pinnedColumnCount` | A provar (10.1) | Pacote do time do Flutter, único acréscimo. Recusado, a bancada rola só na vertical |
| Teclado na bancada | `Shortcuts`, `Actions` e `FocusTraversalGroup` | Conferido: o app já usa na barra de comandos | Tecla de uma letra desligada com campo em foco |
| Vibração ao percorrer o gráfico | `HapticFeedback.selectionClick()` a cada ponto novo | Conferido: `CntHaptics` existe | Sem efeito na Web, sem erro |
| Preferência de lente | `Cubit` e `shared_preferences`, igual à densidade | Conferido: `app_density_preference.dart` é o molde | |
| Reordenar blocos por lente | Lista de construtores ordenada pela lente, dentro de `AnimatedSwitcher` | Conferido | Chave estável por bloco, para o Flutter mover e não recriar |

## 6. Acessibilidade

| Técnica | API | Estado |
|---|---|---|
| Gráfico com descrição | `Semantics(label: frase, child: ExcludeSemantics(...))`, a frase vinda de `cnt_readouts.dart` | Conferido |
| Dados do gráfico em tabela | Ação "Ver dados" abre os mesmos pontos em `CntDataRow` | Conferido |
| Escala de texto | Estilos sem altura fixa em caixas; testes em 1,0, 1,3 e 2,0 | A provar por tela (9.5) |
| Alvo de toque | 48 px no celular por `CntSize.touch` | Conferido |

## 7. Teste de imagem

| Técnica | API | Estado |
|---|---|---|
| Imagem de referência com fonte real | `FontLoader` com os arquivos de `assets/fonts`, e `matchesGoldenFile` | Provado: é como a prova foi gerada |
| Variação por tema e largura | `alchemist` | A provar (2.1) |
| Diferença entre sistemas | Referências geradas só no CI (Linux) | Regra em [padroes.md](padroes.md) 9 |

## 8. O que a prova mudou no plano

1. **Bricolage confirmada em Flutter.** O arquivo oficial (repositório `google/fonts`, licença OFL, 408 KB antes do recorte) foi carregado num teste: algarismos tabulares, três eixos, acentos do português, menos tipográfico e espaço fino presentes. Setas ▲ e ▼ ausentes, como na IBM Plex Sans. O eixo `opsz` precisa ser declarado em cada estilo. A tarefa 0.1 passa a ser só embarcar e recortar.
2. **Setas são desenho.** `CntDelta` e toda legenda desenham o triângulo. Entra regra em `literals_check.cjs` contra "▲" e "▼" em texto.
3. **Realce de topo é pintor.** Não existe sombra interna no Flutter.
4. **Barras com previsto saem do fl_chart.** As barras de proventos passam a pintor próprio.
5. **Rótulos de borda do fl_chart** precisam de filtro.
6. **A importação do Material** já é `material_ui` no app. A prova usou o caminho antigo, que avisa desuso desde a 3.47. O executor usa o do repositório.

## 9. O que ainda não foi provado

| Item | Risco | Tarefa |
|---|---|---|
| `FontVariation` na Bricolage em Android e iOS reais | Baixo. Provado no motor de teste do Flutter (mesmo Skia/Impeller de texto); falta ver em aparelho | 0.1 |
| Bricolage depois do recorte para 120 KB | Baixo. O recorte pode derrubar `tnum` ou um eixo se a ferramenta não for instruída a manter | 0.3, rodando `fonte_test.dart` no arquivo recortado |
| Peso do arquivo da fonte depois do recorte | Médio. Alvo de 120 KB | 0.3 |
| Quadros por segundo na Web com cinco gráficos em pintor na Visão geral | Médio | 5.8 e 9.6 |
| `TableView` com 250 linhas e coluna presa na Web | Médio | 10.1 |
| Fonte em base64 dentro do `srcdoc` | Baixo | 7.4 |
| Número que desliza sem repintar o entorno | Baixo | 9.1 |
