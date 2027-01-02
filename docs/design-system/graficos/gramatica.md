# Gramática dos gráficos

Para quem desenha, escreve ou programa um gráfico do Comprei no Topo. Ao fim, você sabe o que todo gráfico do produto respeita, e onde cada regra está no código.

A página de cada gráfico diz só o que é dele. O que é comum está aqui.

## As três bases

| Base | Serve a | Onde está |
|---|---|---|
| Moldura | Gráficos com eixo de tempo ou de categoria | [CntChartFrame](cnt-chart-frame.md) |
| Grade de células | Correlação, mapa de proventos, cascata, mapa de posições, tabela de rentabilidade, distribuição e escada de proventos | [cnt_chart_cells.dart](../../../lib/core/widgets/cnt_chart_cells.dart) |
| Itens | Barra de alocação, desvio, medidor, faixa e meses, que têm poucas partes | `CntChartItems` e `CntChartData`, em [cnt_chart_items.dart](../../../lib/core/widgets/cnt_chart_items.dart) |

Os gráficos da Travessia têm desenho próprio e seguem as mesmas regras de cor, movimento e leitura. O preço com velas é o [TradingView](tradingview.md).

## A linha e o alfinete

O grafismo da marca é o mesmo dos gráficos com dado real. `CntPinChart` é a ilustração: conta uma compra no topo, a queda e a volta. Ela não tem eixo, código nem número, e nunca representa a posição de alguém. As marcas são estas:

| Marca | Significa | Desenho |
|---|---|---|
| Linha | O valor no tempo | Cheia, em `primary`, com área |
| Alfinete | Uma compra | Ponto com halo. Em `pin` se foi perto do topo, em `textPrimary` nas demais |
| Nível do topo | O maior valor | Tracejado, com o rótulo "TOPO" |
| Vale | A distância até o topo | Hachura sob o nível |
| Ponto de chegada | O último valor | Ponto cheio, contornado pela cor do card |

O alfinete só existe sobre um gráfico ou na legenda dele. Card, menu e título não levam alfinete. O código das marcas está em [cnt_pin_marks.dart](../../../lib/core/widgets/cnt_pin_marks.dart) e em [cnt_chart_marks.dart](../../../lib/core/widgets/cnt_chart_marks.dart).

## Cor

A cor vem do tema, por papel. Nenhum gráfico escreve uma cor.

| Papel | De onde vem |
|---|---|
| Série principal | `primary` |
| Classe de ativo | `assetClass`, em [cor de dado](../fundamentos/_gerado/data.md). A mesma em toda tela |
| Índice | `benchmark`, com cor e tracejado fixos |
| Ganho e perda | `positive` e `negative`, ou a escala `gainLoss` |
| Acima e abaixo, sem ser bom nem ruim | A escala `diverging` |
| Intensidade | A escala `sequential` |
| Série sem significado próprio | A ordem das classes, a partir de `primary` |
| Grade, zero, cursor e fundo | `grid`, `zeroLine`, `cursor` e `surface`, em [gráfico](../fundamentos/_gerado/chart.md) |

`CntChartTheme` monta esses valores uma vez por tema, e o gráfico os lê em `context.cntChart`. O texto sobre uma cor de dado usa a tinta que garante contraste de 4,5 para 1.

**A cor nunca está sozinha.** Sempre há um segundo sinal:

- tracejado na linha de comparação, na projeção e no trecho estimado;
- hachura na barra que ainda não aconteceu e na parcela que subtrai;
- sinal no número;
- em alto contraste, um padrão de preenchimento por classe.

## Eixos e escala

- A escala é a da série inteira. Ampliar um trecho não a muda.
- Barra sempre inclui o zero. Linha só parte do zero quando o gráfico pede.
- Há três, quatro ou cinco marcas de valor, conforme a largura. O eixo fica à direita. Abaixo de `mediumWidth`, fica dentro do desenho, à esquerda.
- A grade é só horizontal. A linha do zero é mais forte.
- Os rótulos de período nunca giram. Os que não cabem são pulados, pela largura medida.
- O período corrente fica em negrito.

## Rótulos diretos

O nome da série fica no fim da linha, e não só na legenda.

| Largura do gráfico | No fim da linha |
|---|---|
| Abaixo de `mediumWidth` | Nada. A legenda faz o papel |
| A partir de `mediumWidth` | O valor |
| A partir de `wideWidth` | O nome e o valor |

Rótulos próximos se afastam por `endLabelGap`. Quando todos os nomes cabem, a legenda some em repouso, e o lugar dela fica reservado. Nas barras, o valor aparece sobre cada uma até seis barras. Com mais, só na barra em foco.

## Leitura

A leitura é o valor do ponto escolhido, escrito acima do desenho, com a data. Sem escolha, é a do último ponto ou a do período inteiro.

Além dela, um gráfico pode ter uma **frase**: "5,8 p.p. acima do CDI em 12 meses". As frases estão em [cnt_readouts.dart](../../../lib/core/utils/cnt_readouts.dart).

- O **leitor de tela** sempre a recebe, no `Semantics` do gráfico.
- Na **tela**, ela só aparece com a opção "Mostrar leitura dos gráficos", que vem desligada. O gráfico a lê em `CntReadings`.
- Um **aviso**, como "Ainda sem mês fechado.", aparece sempre: sem ele, não se entende a falta do desenho.

## Interação

| Gesto | O que faz |
|---|---|
| Ponteiro | Mostra o ponto, sem fixar |
| Toque ou clique | Fixa o ponto. Um toque fora solta |
| Setas | Trocam de ponto e o fixam |
| Home e End | Vão às pontas. Na tabela de rentabilidade, às pontas da linha |
| Esc | Solta |
| Enter | Só age quando o ponto tem ação, como abrir o extrato |
| Arraste horizontal | Percorre os pontos |
| Arraste com Shift, ou dois dedos | Mede um trecho |
| Clique na legenda | Isola a série. As outras esmaecem |

O arraste vertical continua a rolar a página. As três últimas linhas valem só para a moldura. O tooltip dela aparece a partir de 500 px e traz todas as séries do ponto.

Todo gráfico das três bases tem o botão **"Ver dados do gráfico"**, que troca o desenho por uma tabela. As formas de uma linha só, como `compact` e `inline`, não o têm.

## Estados e conjuntos de dados

Um gráfico novo é testado com estes conjuntos. A página de cada um diz quais a história usa.

| Conjunto | O que todo gráfico faz |
|---|---|
| Normal | O desenho completo |
| Um ponto | Linha não se desenha com um ponto: aparece um aviso. Barra, sim |
| Com lacuna | A linha se interrompe. Dado ausente nunca vira zero. Em texto, "—" |
| Plano | A escala continua legível |
| Com negativo | Desce do zero |
| 250 pontos | Rótulos pulados. Acima de `maxPoints`, a série é reduzida para desenhar |
| Valores ocultos | Ver a seção seguinte |
| Vazio | O estado "Sem dados para este período", ou a frase própria do gráfico |
| Carregando | O esqueleto com a forma do gráfico |

Na moldura, um dado atrasado traz a data no rodapé. Um período em andamento traz o selo "Parcial", e um valor calculado, "Estimado".

## Valores ocultos

A máscara cobre dinheiro e quantidade. Percentual fica, e a forma do desenho também.

- Somem os números do eixo, da leitura, dos rótulos, do tooltip, da tabela e do leitor de tela.
- Dado público, como a cotação, não some.
- Quando a **posição** de uma marca revelaria o valor, a marca também some. É o caso do preço médio em [CntRangeBar](cnt-range-bar.md).
- Quando a **proporção** revelaria o valor, o desenho muda. O [mapa de proventos](cnt-heat-grid.md) perde a intensidade, e a [projeção de independência](cnt-fire-projection-chart.md) perde a meta, a chegada e a base no zero.

Parte dos gráficos recebe `masked` ou `isMasked` de quem usa. Outros, como [CntAllocationBar](cnt-allocation-bar.md), leem a preferência sozinhos. Textos que você escreve, como `note` e `label`, são responsabilidade sua.

## Movimento e desempenho

- A entrada acontece uma vez, quando o gráfico aparece. Linhas são reveladas da esquerda para a direita, e barras crescem do zero. Muitos gráficos não têm entrada.
- **Trocar o dado ou o período não anima.** Um gráfico que responde a um controle precisa mudar na hora. Os que usam `fl_chart` recebem duração zero.
- Com movimento reduzido, tudo aparece pronto.
- Só dois gráficos têm movimento contínuo, os dois na Travessia: o ponto de hoje em [CntJourneyChart](cnt-journey-chart.md) e o "Você está aqui" de [CntIncomeStairs](cnt-income-stairs.md). O movimento reduzido para os dois.
- O desenho fica num `RepaintBoundary`, e o cursor, em outro. Mover o ponteiro não redesenha a série.

## Tamanho

A altura depende da largura da área: `heightCompact`, `heightMedium` ou `heightWide`. Com texto a 200%, cresce 20%. Passe `height` só quando a tela tiver um motivo.

## Criar um gráfico

1. Procure nesta pasta um que responda à mesma pergunta.
2. Escreva a pergunta numa frase. Sem ela, um número ou uma tabela resolvem melhor.
3. Use uma das três bases. Elas já trazem teclado, leitor de tela e tabela.
4. Faça a história no catálogo com os conjuntos de dados acima.
5. Escreva a página dele, a partir do [modelo](../_modelo-componente.md).

Conferido em 2027-01-02.
