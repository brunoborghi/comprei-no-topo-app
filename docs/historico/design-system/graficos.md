# Gráficos

Gramática comum e especificação de cada gráfico. Os valores de traço, cor e medida vêm de `CntChartTheme` em [tokens.md](tokens.md), seção 12. O princípio que orienta tudo: o gráfico responde a uma pergunta, e o que não ajuda a responder sai.

## 1. Inventário

Nenhuma tela usa `fl_chart` direto. Todos os gráficos passam por `lib/core/widgets/cnt_analytical_charts.dart` e `CntChartFrame`, o que torna o redesenho centralizado.

| Gráfico | Onde aparece hoje | Ação |
|---|---|---|
| `CntSummitChart` (era `CntWealthEvolutionChart`) | Visão geral, posição no Raio-X | Redesenho, com Topo |
| `CntBenchmarkReturnChart` | Visão geral (aba Rentabilidade) | Redesenho |
| `CntAllocationDonutChart` | Metas, Proventos por classe | Redesenho |
| `CntStackedDividendsChart` | Proventos, evolução mensal | Redesenho, com hachura |
| `CntAnnualDividendsChart` | Proventos, evolução anual | Redesenho |
| `CntMonthlyComparisonBarChart` | Proventos, comparativo mensal | Redesenho |
| `CntFundamentalsBarChart` | Comparador, Raio-X (movimentações) | Redesenho |
| `CntFocusHistoryChart` e `FocusCharts` | Panorama, Boletim Focus | Redesenho |
| `CntFireProjectionChart` | Independência financeira | Redesenho, com faixa de cenários |
| `CntYieldCurveChart` | Panorama, curva de juros | Redesenho |
| `CntInvestorFlowChart` | Panorama, fluxo na B3 | Redesenho, divergente a partir do zero |
| `CntMicroSparkline`, `PositionSparkline` | Brasil no exterior, Meus ativos | Unificados em `CntSparkline` |
| `IncomeHeatmap` (células em `Container`) | Proventos, mapa anual | Vira `CntHeatGrid` |
| Matriz de correlação (`Table`) | Risco | Vira `CntCorrelationMatrix` |
| `CandlestickChartWidget` | Nenhuma tela (sem referência em `lib` nem em `test`) | **Remover** |
| TradingView | Mercado | Tema pela ponte (seção 6) |

Gráficos novos: `CntSparkline`, `CntAllocationBar`, `CntDriftChart`, `CntCorrelationMatrix`, `CntHeatGrid`, `CntMeter`, `CntRangeBar`, `CntWaterfall`, `CntMonthStrip`, `CntTreemap`.

## 2. Gramática comum

### 2.1 Anatomia

```
┌ título da seção (CntSectionCard) ────────────── controles ┐
│ leitura: valor em destaque · variação · período           │
│                                                    ● Topo │
│        ╭──╮      ╭───────╮                       ╭─●  189 │  rótulos no fim
│   ╭────╯  ╰──────╯       ╰───────────────────────╯   ┄ 158│  das séries
│ ──┴────────────────────────────────────────────────  60k  │  eixo à direita
│  fev      mai      ago      nov      fev      mai    dez  │
│ fonte e horário do dado                     ver como tabela│
└───────────────────────────────────────────────────────────┘
```

| Região | Regra |
|---|---|
| Título | Diz o que se vê, sem verbo: "Evolução do patrimônio". Fica no `CntSectionCard`, não dentro da área de desenho |
| Leitura | Linha acima do desenho com o valor do ponto em foco. Sem cursor, mostra o último valor e a variação do período. Com cursor, mostra o valor da data sob ele. Usa `CntAmount` em `kpiSm` e `CntDelta`. Com valores ocultos, a variação em dinheiro some e não vira percentual |
| Controles | Período em `CntSegmentedTabs` à direita do título. Séries de comparação em `CntLegend` clicável. No celular, descem para baixo do título |
| Eixo Y | À direita, para o olho chegar ao último valor. Abaixo de 420 px, à esquerda, dentro da área. De três a cinco marcas em números redondos ("R$ 60 mil", "R$ 100 mil"). Sem linha de eixo. A primeira marca nunca fica colada na base |
| Eixo X | Datas curtas e sem repetição: "fev", "mai", e o ano só quando muda ("jan 26"). Primeiro e último rótulo sempre presentes. Rótulos nunca inclinados: quando não cabem, pula-se de dois em dois |
| Grade | Só horizontal, cheia, em `borderFaint`. Linha do zero em `borderStrong` quando o zero está no intervalo |
| Rodapé | `CntFreshness` à esquerda. "Ver como tabela" à direita |

### 2.2 Escala

- Linha de patrimônio, preço e taxa: o eixo não começa no zero. O intervalo é o dos dados com 8% de folga acima e abaixo.
- Barra: o eixo sempre começa no zero.
- Duas séries com unidades diferentes nunca dividem o mesmo eixo. Não há eixo duplo: usam-se dois gráficos alinhados ou valores em base 100.
- Comparação de rentabilidade: todas as séries partem de 0% na data inicial do período.
- Valores em dinheiro no eixo usam a forma curta ("R$ 184 mil"). Na leitura e no tooltip, a forma completa.

### 2.3 Cor e segundo sinal

- A série principal usa `primary` e linha cheia de 2 px. Só ela tem área e ponto de chegada.
- As séries de comparação usam as cores e os traços da seção 4.2 dos tokens. No máximo quatro coloridas.
- Positivo e negativo só colorem quando a marca representa ganho ou perda. Uma barra de proventos recebidos não é verde: é a cor da classe ou `primary`.
- Estimado, previsto e projetado usam a mesma cor do realizado, com hachura (barra), tracejado (linha) ou faixa a 16% (intervalo). Cinza deixa de significar "estimado".
- Toda diferença de cor tem um segundo sinal: traço, padrão, rótulo direto ou posição.

### 2.4 Rótulos diretos

- Cada linha tem no fim o nome curto e o valor ("Carteira 189", "CDI 158"), na cor da série. Rótulos a menos de 14 px um do outro são afastados na vertical, com um traço fino até o ponto.
- Quando os rótulos do fim cabem, a legenda some em repouso e volta com o valor do ponto escolhido, no lugar que já estava reservado. De 420 a 719 px, ficam só os valores e a legenda volta para baixo. Abaixo de 420 px não há rótulo no fim: a legenda fica embaixo.
- Barras mostram o valor no topo só na barra em foco ou quando há até seis barras.
- Fatias da rosca não têm rótulo em cima: a lista ao lado é a legenda e a tabela ao mesmo tempo.

### 2.5 Interação

| Entrada | Comportamento |
|---|---|
| Passar o mouse | Cursor vertical de 1 px, ponto de cursor (raio 3,5 com halo de 6,5) em cada série, tooltip e leitura atualizada. A data fica presa ao eixo num rótulo próprio |
| Tocar e arrastar (celular) | Mesmo cursor, com vibração de seleção ao trocar de ponto. Arrastar na vertical continua rolando a página: o gráfico só captura o gesto horizontal depois de 8 px |
| Clicar ou tocar | Fixa o ponto. Clicar fora solta |
| Arrastar com Shift, ou dois dedos | Mede um intervalo: faixa de leitura entre os dois pontos e a variação entre eles na leitura |
| Teclado | Como hoje: setas, Home, End, Enter fixa, Esc solta. O foco desenha o anel do sistema em volta da área |
| Legenda | Clicar isola a série. Passar o mouse destaca e leva as outras a 35% |
| Barra clicável | Quando leva a outro lugar (mês que abre o Extrato), o cursor vira mão e o tooltip diz "Abrir extrato de março" |

Tooltip: camada `raised`, raio `control`. Primeira linha, a data em `caption`. Depois uma linha por série, ordenada pelo valor, com a marca, o nome e o valor à direita. Linha final, separada por divisor, com a diferença ou o total. Nunca cobre o ponto em foco: fica do lado com mais espaço. Com valores ocultos, mostra só percentuais.

### 2.6 Estados

| Estado | Desenho |
|---|---|
| Carregando | Esqueleto com a forma do tipo: curva suave para linha, colunas de alturas variadas para barra, anel para rosca, grade para mapa. Eixos e título já visíveis |
| Vazio | `CntEmptyState` no tamanho `section`, com `CntPinArt` `paciencia`, dentro da mesma altura |
| Um só ponto | Ponto de chegada no centro e o valor. A frase "O gráfico aparece a partir do segundo mês" |
| Lacuna | A linha é interrompida. Não se liga por cima do buraco. O tooltip do período diz "Sem dado" |
| Parcial | Trecho com dado incompleto em tracejado, e um `CntBadge` "Parcial" na leitura |
| Falha | `CntLoadFailure` no tamanho `section` |
| Dado antigo | Gráfico normal e `CntFreshness` em tom `stale` no rodapé |
| Valores ocultos | Eixo Y sem números, leitura e tooltip sem valores em dinheiro. A forma da curva continua. Onde a forma sozinha revelaria o valor (rosca com centro, barras com rótulo), mostra-se só a proporção |

### 2.7 Tamanho e resposta

| Largura da área | Comportamento |
|---|---|
| A partir de 720 | Altura de 300 a 340. Rótulos no fim das séries. Até cinco marcas no eixo Y |
| De 420 a 719 | Altura de 260. Rótulos no fim só com o valor. Legenda abaixo |
| Abaixo de 420 | Altura de 200 a 220. Três marcas no eixo Y, à esquerda e dentro da área de desenho, para ganhar largura sem cobrir o valor mais recente. Legenda abaixo: em linha com rolagem nos gráficos de linha, e em mais de uma linha, sem rolar, nos de barras |

Com texto a 200%, a altura cresce 20% e os rótulos do eixo X caem pela metade.

### 2.8 Entrada

A linha se revela da esquerda para a direita por um recorte sobre o `RepaintBoundary`, em `deliberate`. As barras crescem da base, com 12 ms de atraso entre vizinhas, até o teto de 240 ms no total. A rosca se desenha no sentido horário. Acontece uma vez por montagem. Trocar de período ou de série não reanima: a troca é direta. Quem usa o gráfico não põe o período nem o ano na chave dele. `fl_chart` continua com `duration: Duration.zero`.

Numa lista preguiçosa, `CntChartFrame` e `CntEntrance` guardam o estado: rolar para longe e voltar não refaz a entrada nem solta o ponto escolhido. A rosca e o mapa usam `CntEntrance`. Com movimento reduzido, todo gráfico nasce pronto.

**Com entrada**

| Gráfico | Como entra |
|---|---|
| Os de `CntChartFrame` em linha: `CntSummitChart`, `CntBenchmarkReturnChart`, `CntFocusHistoryChart`, `FocusCharts`, `CntFireProjectionChart`, `CntYieldCurveChart` | Da esquerda para a direita |
| Os de `CntChartFrame` em barra: `CntStackedDividendsChart`, `CntAnnualDividendsChart`, `CntMonthlyComparisonBarChart`, `CntFundamentalsBarChart`, `CntInvestorFlowChart` | As barras crescem do zero, em sequência |
| `CntAllocationDonutChart` | No sentido horário |
| `CntWaterfall` | As barras crescem do zero, em sequência, em pé ou em lista. Nomes e valores já estão no lugar |
| `CntDriftChart` | As barras crescem da meta para os lados, uma linha depois da outra. O desvio escrito já está no lugar |
| `CntTreemap` | Da esquerda para a direita. Crescer mudaria a área, que é o dado. A leitura, os controles e a legenda já estão no lugar |
| Da Travessia: `CntJourneyChart`, `CntJourneyTimeline`, `CntMonthDots`, `CntMiniBars`, `CntIncomeStairs`, `CntYearRings`, `CntCrossingFrame` | Cada um como a Travessia definiu, uma vez. `CntCrossingFrame` só quando a tela pede |

**Aparecem prontos**

`CntSparkline`, `CntAllocationBar`, `CntHeatGrid`, `CntMonthStrip`, `CntCorrelationMatrix`, `CntMeter`, `CntRangeBar`, `CntReturnsTable`, `CntPeriodReturns`, `CntRiskReturnScatter`, `CntContribution`, `CntDistribution`, `CntDividendLadder`, `CntValuationStrip` e `CntSmallMultiples`.

### 2.9 Acessibilidade

- Resumo em uma frase para o leitor de tela, gerado dos dados: "Evolução do patrimônio de fevereiro de 2025 a dezembro de 2026. Começou em 62 mil, terminou em 184 mil, com topo de 189 mil em outubro de 2026."
- "Ver como tabela" troca o desenho por uma tabela de verdade, com cabeçalho, no mesmo espaço.
- Todas as marcas com 3:1 sobre a superfície. Texto com 4,5:1.
- Alvo de toque das barras: a faixa inteira da categoria, não só a barra.
- Nada depende só de hover: o que o hover mostra também aparece ao fixar o ponto.

### 2.10 Desempenho

`RepaintBoundary` por gráfico. O cursor e o tooltip são pintados numa camada acima, e mexer o mouse não repinta as séries. Séries com mais de 400 pontos são reduzidas por maior triângulo em três baldes (LTTB) para a largura em pixels, em `lib/core/utils/cnt_downsample.dart`, com teste. O brilho da linha é um segundo traço com `MaskFilter`, desligado no Flutter Web quando a série tem mais de 200 pontos.

## 3. Gráficos existentes

### 3.1 O topo (`CntSummitChart`)

Substitui `CntWealthEvolutionChart` a partir da onda 10. Medidas e fases em [assinatura.md](../../../openspec/changes/archive/2026-12-28-ds-cume/assinatura.md) 1.1 e 1.2.

**Pergunta:** quanto tenho, como cheguei até aqui e quão longe estou do topo?

| | |
|---|---|
| Séries | Patrimônio (linha `primary` de 2 px, com área). Total investido (linha tracejada 6-4 em `textTertiary`, sem área) |
| Topo | Nível do topo tracejado (4 e 5, 1 px, `textPrimary` a 24%) do maior valor até a borda direita, distância hachurada entre o nível e a série, e o rótulo "TOPO" em `overline` e "R$ 189,4 mil · out 26" em `caption`. Com uma compra no topo, o rótulo sobe o raio do halo (`pinHalo`), e a escala abre o lugar dele. Se o maior valor é o último ponto, o rótulo vira "Novo topo" e o ponto do fim da linha é o próprio Topo. Se a série é plana ou tem menos de três pontos, não há Topo |
| Frase | Com a leitura ligada, acima do desenho: "2,7% abaixo do topo de R$ 189,4 mil, há 61 dias.", "No topo desde 12 de dezembro." com o selo "Novo topo", ou "Ainda sem histórico para medir o topo." |
| Nota do ponto | "X% abaixo do topo" e "Y% acima do investido". `gap` tira a distância do último ponto quando a frase da página já a disse (`exceptLast`, Visão geral) ou tira a nota inteira (`never`, queda máxima em Risco e metas) |
| Período | Cortar o período corta o desenho, não o topo: a frase é sempre sobre a série inteira. Com o topo fora do período, não há nível, hachura nem fase |
| Fases | Com o tom descontraído, o cursor diz a fase do ponto ao lado da data |
| Alfinetes | Só no gráfico de uma posição, um por compra. A Travessia usa outro gráfico (4.12). `pin` quando a compra foi perto da máxima, `textPrimary` nas demais. Acima de 24, os vizinhos se juntam |
| Variante `compact` | 120 px, sem eixo, sem cursor e sem aporte. A frase vira uma linha |
| Valores ocultos | Os eixos e os valores somem. O percentual da distância fica |
| Fim da linha | Ponto de chegada e o valor |
| Faixa entre as linhas | Não se preenche. O ganho aparece na leitura: "R$ 25,9 mil acima do investido" |
| Aportes | Opcional (`showContributions`): pequenos traços na base nos meses com aporte, com o valor no tooltip |
| Períodos | 6M, 1A, 2A, 5A, Tudo |
| Antes | Linha de 3,2 px com sombra, área em três paradas de 32% a 2%, grade tracejada, cursor em gradiente |

### 3.2 Rentabilidade contra índices (`CntBenchmarkReturnChart`)

**Pergunta:** estou indo melhor do que deixar no CDI ou na bolsa?

| | |
|---|---|
| Séries | Carteira em `primary`. Até três índices escolhidos, cada um com sua cor e seu traço. Todas partem de 0% |
| Área | Nenhuma. Com área, a comparação fica ilegível |
| Linha do zero | Em `borderStrong` |
| Rótulos no fim | "Carteira +24,1%", "CDI +18,3%", afastados entre si |
| Leitura | "Carteira +24,1% · 5,8 p.p. acima do CDI". A diferença contra o primeiro índice escolhido é o dado principal |
| Escolha de índices | `CntLegend` clicável com os índices disponíveis. Os desligados ficam vazados |
| Antes | Rótulo de fim só na série principal |

### 3.3 Rosca de alocação (`CntAllocationDonutChart`)

**Pergunta:** como meu dinheiro está dividido?

| | |
|---|---|
| Anel | 12 px, vão de 2 px, pontas redondas, cor cheia da classe, ordem da tabela de classes |
| Centro | Rótulo em `caption` ("Total") e o valor em `kpi`. Com uma fatia em foco: o nome da classe, o percentual e o valor |
| Lista ao lado | `CntLegend` em lista: ponto, classe, valor e percentual. Clicar na linha põe a fatia em foco. É a legenda e a tabela |
| Foco | A fatia cresce 3 px para fora e as demais vão a 35% |
| Fatias pequenas | Abaixo de 1,5% são somadas em "Outros", com o detalhamento no tooltip |
| Meta | Opcional: um traço fino por fora do anel marca onde a fatia terminaria se estivesse na meta |
| Largura | Abaixo de 480 px, a rosca dá lugar ao `CntAllocationBar` com a mesma lista |
| Antes | Gradiente nas fatias, sem centro útil |

### 3.4 Proventos por mês (`CntStackedDividendsChart`)

**Pergunta:** quanto recebi em cada mês e quanto ainda vem?

| | |
|---|---|
| Barras | Empilhadas por classe, na ordem da tabela, com vão de 2 px. Raio 4 só no topo da pilha |
| A receber | Mesma cor, com hachura a 45°. Fica acima do recebido na pilha |
| Mês atual | Rótulo do eixo em `textPrimary` de peso 600 |
| Média | Linha tracejada 3-3 em `textTertiary` com o rótulo "Média R$ 1.240" à direita |
| Leitura | Total do mês em foco, recebido e a receber separados. Se houver estimativa na soma, ela se chama "Previsto" |
| Toque | Abre o Extrato do mês. O tooltip avisa |
| Foco | As outras barras vão a 35%. Uma marca de 2 px sob a barra em foco |
| Antes | Previsto em cinza, gradiente para branco, faixa em gradiente na seleção |

### 3.5 Proventos por ano (`CntAnnualDividendsChart`)

Barras simples em `primary`, valor no topo de cada barra (são poucas). O ano corrente tem a parte recebida cheia e a parte a receber hachurada. Sobre cada barra, a partir da segunda, um `CntDelta` na variante `inline` com o crescimento sobre o ano anterior.

### 3.6 Comparativo mensal (`CntMonthlyComparisonBarChart`)

Duas barras por mês: ano escolhido em `primary`, ano de comparação em `primary` a 40% com contorno. Legenda com os dois anos. Leitura com a diferença do mês em foco. Barras agrupadas com 2 px entre si e a largura máxima de 14 cada.

### 3.7 Indicadores comparados (`CntFundamentalsBarChart`)

Barras agrupadas por indicador, uma cor por ativo (na ordem de classes, começando em `primary`), até quatro ativos. Valor no topo. Indicador sem dado mostra um traço curto na base e "—" em `caption`. No Raio-X, a variante de série temporal (receita e lucro em cinco anos) usa barras para o primeiro e linha com pontos para o segundo, no mesmo eixo só quando a unidade é a mesma.

### 3.8 Projeção de independência (`CntFireProjectionChart`)

**Pergunta:** quando chego lá?

| | |
|---|---|
| Séries | Cenário base em `primary`, linha tracejada longa (10-4), porque tudo aqui é projeção. Conservador e otimista não são linhas: formam uma faixa em `primary` a 14% em volta da base |
| Meta | Linha horizontal tracejada em `textSecondary`, com o rótulo "Meta R$ 1,2 mi" à direita |
| Chegada | Ponto de chegada onde a base cruza a meta, com o rótulo "2041 · aos 52 anos". Se não cruza no horizonte, o rótulo fica na borda direita: "Depois de 2066" |
| Hoje | Linha vertical fina no início, com "Hoje" |
| Tudo é projeção | A linha da base é toda tracejada. Não há trecho realizado neste gráfico |
| Leitura | Saldo do ano em foco nos três cenários |
| Escala | Parte do zero com os valores à vista |
| Valores ocultos | Só a forma das curvas. Saem a meta, a chegada e a frase do leitor de tela, porque o prazo revela o tamanho da carteira. A escala não parte do zero: do zero, a altura da curva e a porcentagem alcançada permitiriam estimar o ano da chegada |
| Antes | Três linhas de cores diferentes, sem relação visual entre si |

### 3.9 Curva de juros (`CntYieldCurveChart`)

Eixo X em prazo (1A, 2A, 5A, 10A), não em data. Curva de hoje em `primary` com pontos nos vértices. Curvas de uma semana e de um mês atrás em `textSecondary`, tracejadas 4-3 e 9-4. Rótulos no fim ("Hoje", "Há 1 semana", "Há 1 mês"). Leitura com a taxa do prazo em foco e a diferença em pontos percentuais.

### 3.10 Fluxo de investidores (`CntInvestorFlowChart`)

Barras a partir do zero, para cima (entrada) e para baixo (saída). Como entrar ou sair não é ganho nem perda, a cor é a do tipo de investidor (estrangeiro, institucional, pessoa física), e a direção é dada pela posição. Linha do zero em `borderStrong`. Acumulado do período como linha fina sobre as barras, opcional.

### 3.11 Boletim Focus (`CntFocusHistoryChart`, `FocusCharts`)

Linha com pontos, lacunas respeitadas. A projeção para o ano em foco em `primary`. A meta de inflação, quando o indicador é o IPCA, como faixa horizontal em `positive` a 10% com o rótulo "Meta". Altura de 240.

## 4. Gráficos novos

Em `lib/core/widgets/`, com `CustomPainter`, sem pacote novo. A pasta `charts/` tem só `CntSparkline`, `CntSummitChart` e a rosca. `CntRiskReturnScatter` usa o `fl_chart`. Cada um tem tabela de dados, navegação por teclado, resumo para leitor de tela, máscara, esqueleto, história e imagem de referência.

### 4.1 CntSparkline

Substitui `CntMicroSparkline` e `PositionSparkline`.

| | |
|---|---|
| Desenho | Linha de 1,5 px, área a 14%, ponto de 4 no fim. Sem eixo |
| Cor | `positive` ou `negative` pelo sinal do período, ou `neutral` (`textSecondary`) quando a direção não é ganho |
| Referência | Linha tracejada opcional no valor inicial, para ver o que ficou acima e abaixo |
| Tamanhos | 56 por 20 (tabela), 96 por 32 (cartão), 160 por 44 (cabeçalho do Raio-X) |
| Sem dado | Traço reto em `borderSubtle`. Menos de três pontos conta como sem dado |
| Leitura | O gráfico pequeno não tem tooltip. O número ao lado é a leitura. Para o leitor de tela: "Alta de 4,2% em 30 dias" |

### 4.2 CntAllocationBar

**Pergunta:** a mesma da rosca, em pouco espaço.

Barra única de 100%, altura 12, raio `pill`, vão de 2 px, na ordem das classes. Abaixo, `CntLegend` em lista com valor e percentual. Fatia em foco cresce 2 px na altura. Variante `withTarget`: uma segunda barra fina (4 px) logo abaixo mostra a meta, para comparar posição a posição. Usada no celular no lugar da rosca, no topo de Meus ativos e no cabeçalho de Metas.

### 4.3 CntDriftChart

**Pergunta:** onde estou longe da meta?

| | |
|---|---|
| Desenho | Uma linha por classe. Eixo central na meta. O nome da medida é "Desvio da meta": o título padrão é "Desvio da meta por classe", e a coluna da tabela de dados, "Desvio". Barra para a direita quando a classe está acima da meta, para a esquerda quando está abaixo |
| Cor | Escala `diverging`: violeta acima, turquesa abaixo. Estar acima ou abaixo não é bom nem ruim, então não se usa verde e rosa |
| Tolerância | Faixa central em `elevated` com a margem aceita (padrão de 2 p.p.). Barra dentro da faixa fica em `textTertiary` e a classe recebe "Na meta" |
| Rótulos | À esquerda, a classe com seu ponto de cor. Na ponta da barra, o desvio em p.p. À direita, atual e meta ("18% de 25%") |
| Ordem | Pelo tamanho do desvio, maior primeiro |
| Aporte | Variante `withSuggestion`: coluna a mais com o aporte sugerido por classe |
| Substitui | A mini-tabela `AllocationGaps` (`allocation_goals_card.dart:449`) e a coluna de desvio de `_RebalanceClassCard` |

### 4.4 CntCorrelationMatrix

**Pergunta:** o que anda junto na minha carteira?

| | |
|---|---|
| Desenho | Grade quadrada. Só o triângulo inferior, sem a diagonal: a metade de cima repete a de baixo |
| Cor | Escala `diverging`: violeta para correlação positiva, turquesa para negativa, neutro em zero |
| Número | Em cada célula, com duas casas, na tinta escolhida por contraste. Abaixo de 36 px de célula, o número some e fica só no foco |
| Foco | A célula ganha contorno `primary` de 2 px, a linha e a coluna são realçadas nos cabeçalhos e a frase do par diz "FIIs e Ações BR andam juntos na maior parte do tempo (0,72)" |
| Frase | A leitura traduz o número: acima de 0,7 "andam juntos", de 0,3 a 0,7 "têm alguma relação", de −0,3 a 0,3 "são independentes", abaixo "andam em sentidos opostos" |
| Onde a frase aparece | Num quadro flutuante ao lado da célula em foco, no ponteiro, no toque e no teclado. Sem célula em foco, não aparece nem reserva altura. Com "Mostrar leitura dos gráficos" ligada, fica acima da grade, também em repouso, com a altura da maior frase. O leitor de tela a recebe sempre |
| Legenda | `CntLegend` em escala, de −1 a +1 |
| Celular | Rolagem horizontal com a primeira coluna presa, ou a variante `list`: lista dos pares ordenada pela correlação, com uma barra divergente por par |
| Substitui | A `Table` de `risk_cerrado_page_exposure.dart:107`, que usa cinza a 2%, 5%, 10% e 16% e não distingue positivo de negativo |

### 4.5 CntHeatGrid

Base do mapa de proventos e de qualquer grade de intensidade.

| | |
|---|---|
| Desenho | Linhas (ativos) por colunas (meses). Célula de raio `tag`, vão de 2 px, altura mínima de 44 no toque e 32 no computador |
| Cor | Escala `sequential` em sete passos. Célula sem valor em `elevated` com "—". Texto por contraste |
| Escala | Geral (todas as células na mesma escala) ou por linha (cada ativo na sua). A legenda diz qual está valendo |
| A receber | Célula com hachura, no passo de cor do valor a receber |
| Totais | Coluna final com o total da linha e linha final com o total do mês, em `bodyStrong`, sem cor |
| Foco | Contorno `primary` na célula, cabeçalhos da linha e da coluna em `textPrimary` |
| Mês atual | Cabeçalho da coluna em peso 600 e um traço de 2 px em `primary` sob ele |
| Legenda | `CntLegend` em escala, "Menor" a "Maior", com os valores das pontas |
| Celular | A primeira coluna (ativo) fica presa e os meses rolam |
| Substitui | `IncomeHeatmap._cell` (`income_heatmap.dart:74`) e seus cinco níveis |

### 4.6 CntMeter

**Pergunta:** em que ponto de uma escala eu estou?

| | |
|---|---|
| Desenho | Arco de 240°, traço de 10, pontas redondas. Trilho em `elevated`. Faixas opcionais em tons neutros (não em verde, âmbar e vermelho) com rótulos ("Concentrada", "Equilibrada", "Diversificada") |
| Marcador | Círculo de raio 5 em `textPrimary` com contorno da superfície, na posição do valor |
| Centro | O valor em `kpi` e o nome da faixa em `label` |
| Variante | `linear`: a mesma leitura em barra horizontal com faixas e marcador, para espaços baixos |
| Uso | Diversificação em Risco, progresso da independência, nota do checklist do Raio-X |
| Regra | Só para um valor numa escala conhecida. Não é velocímetro decorativo: sem faixas com significado, usa-se `CntProgress` |

### 4.7 CntRangeBar

**Pergunta:** onde o preço de hoje está em relação a uma faixa?

Trilho de 4 px com o mínimo e o máximo nas pontas (`caption`), um marcador (círculo de raio 5 em `textPrimary`) no valor atual e marcas opcionais com rótulo (preço médio, preço-teto de Bazin, valor justo de Graham). Usos: faixa de 52 semanas no Raio-X, "preço atual contra preço-teto" nos cartões de avaliação, distância do Topo. A leitura para o leitor de tela é uma frase: "R$ 34,20, a 12% do máximo de 52 semanas".

### 4.8 CntWaterfall

**Pergunta:** de que é feito este número?

Barras flutuantes que partem de onde a anterior terminou: início, parcelas que somam (em `primary`), parcelas que subtraem (em `textSecondary`, com hachura) e o total (barra cheia em `textPrimary` a 80%). Linhas finas ligam o topo de uma barra à base da próxima. Valor sobre cada barra. Usos: composição do patrimônio (investido, valorização, proventos reinvestidos), cálculo do imposto do mês (lucro, prejuízo compensado, imposto retido, a pagar), "Resultado em 2041" do simulador. No celular, vira lista vertical com barras horizontais.

### 4.9 CntMonthStrip

Doze células pequenas (altura 14, raio 2, vão de 2) com as iniciais dos meses abaixo, que mostram em que meses algo acontece. Célula cheia na cor do item quando houve pagamento, hachurada quando está a receber, `elevated` quando não. Substitui `_calendar` (`dividend_payers_card.dart:586`). Leitura para o leitor de tela: "Paga em março, junho, setembro e dezembro". Com meses a receber: "Paga em março. A receber em setembro".

### 4.10 CntTreemap

**Pergunta:** o que pesa na minha carteira e como cada coisa foi hoje?

| | |
|---|---|
| Desenho | Retângulos com área proporcional ao saldo, agrupados por classe, com vão de 2 px entre posições e de 6 px entre classes. Raio `tag` |
| Cor | Modo `variação`: escala `gainLoss` pela variação do dia, do mês ou de 12 meses. Modo `classe`: cor da classe. Um controle alterna |
| Texto | Código em `bodyStrong` e a variação em `caption`, por contraste. Retângulo menor que 56 por 36 fica sem texto. Menor que 24 por 24 entra em "Outros" da classe |
| Rótulo da classe | Em `overline`, no canto do grupo |
| Foco | Contorno de 2 px e tooltip com saldo, peso e variação. Clique abre o Raio-X |
| Algoritmo | Quadriculação (squarified) em Dart puro, em `lib/core/utils/cnt_treemap_layout.dart`, com teste de proporção e de estabilidade |
| Máscara | A área é o peso relativo, então continua visível. O tooltip mostra só o percentual |
| Celular | Altura de 280, e o toque abre uma folha com o detalhe |
| Decisão pendente | Se substitui ou acompanha as listas de altas e quedas na Visão geral (pergunta 3 do [design.md](../../../openspec/changes/archive/2026-12-28-ds-cume/design.md)) |

### 4.11 CntReturnsTable

**Pergunta:** em que meses ganhei e perdi?

| | |
|---|---|
| Desenho | As medidas de [lentes.md](../../../openspec/changes/archive/2026-12-28-ds-cume/lentes.md) 5.1: anos nas linhas, doze meses, "Ano" e "CDI". Célula de 30 px, raio 4, vão de 2 |
| Cor | Escala `gainLoss` em sete passos, com o meio em `elevated`. Satura em −3% e +3%. "Ano" e "CDI" não têm cor |
| Texto | `caption` em peso 600, com sinal e uma casa. Tinta escolhida pela luminância do fundo |
| Mês em andamento | Borda tracejada 3-3 em `borderStrong`. Não entra em "Ano" nem na frase |
| Mês estimado | Ponto de 4 px no canto de cima da célula, na tinta do número, e no total do ano que inclui um deles. A leitura diz "Estimado" e o motivo. Legenda "Estimado" |
| Indicadores | "Meses positivos" (19 de 24) e "Pior mês" (−3,1% · mar/26), sempre na tela, da mesma conta da frase. Com mês estimado na conta, "Inclui 5 meses estimados" ou "Mês estimado" embaixo |
| Frase | "19 de 24 meses positivos. Pior mês: −3,1%, em março de 2026." |
| Foco | Contorno `primary` de 2 px, cabeçalhos da linha e da coluna em `textPrimary`, leitura com o mês por extenso e o CDI do mês |
| Teclado | Setas entre células; Início e Fim na linha |
| Celular | Abaixo de 600 px, `CntHeatGrid` sem número; o toque abre o valor na leitura |
| Carregando e sem dado | Esqueleto com a forma da grade. Sem mês fechado, só a frase "Ainda sem mês fechado." |
| Valores ocultos | Nada some: são percentuais |

### 4.12 CntRiskReturnScatter

**Pergunta:** o risco que corro está sendo pago?

| | |
|---|---|
| Desenho | As medidas de [lentes.md](../../../openspec/changes/archive/2026-12-28-ds-cume/lentes.md) 5.2, em `ScatterChart` do `fl_chart` |
| Rótulos | Diretos, em `caption`, afastados entre si. O que não couber fica sem rótulo e aparece no foco |
| Eixos | "Volatilidade anual" e "Rentabilidade em 12 meses", a partir de zero no X. Linha do zero do Y em `borderStrong` |
| Frase | "Ações BR renderam mais que a carteira com volatilidade maior." Fala da classe de maior peso |
| Foco | O círculo mais próximo do ponteiro, num raio de 24 px. Os demais a 35%. Leitura com as duas medidas e o peso |
| Teclado | Setas percorrem do maior para o menor peso |
| Sem dado | Com menos de duas classes medidas, "Faltam N meses para medir a volatilidade." e nenhum desenho |
| Tabela | Classe, volatilidade, rentabilidade e % da carteira |
| Valores ocultos | Nada some: não há dinheiro no gráfico |

### 4.13 CntContribution

**Pergunta:** de onde veio o resultado?

| | |
|---|---|
| Desenho | Uma barra horizontal por classe ou ativo, de 10 px, a partir do zero: ganho para a direita em `positive`, perda para a esquerda em `negative` |
| Ordem | Do maior ganho para a maior perda. Até oito linhas; as demais somam em "Outros", que abre a tabela |
| Rótulos | Nome à esquerda, valor em `CntDelta` de dinheiro à direita e, em `caption`, a parte do total |
| Parte do total | Só quando todos têm o mesmo sinal. Com ganhos e perdas juntos, a parte é sobre a soma dos ganhos, e a legenda diz isso |
| Frase | "Ações BR responderam por 46% do resultado." |
| Sem dado | "Sem resultado no período." Posição sem preço fica fora, e o rodapé diz quantas |
| Valores ocultos | O dinheiro some. A barra e a parte ficam |
| Teclado e toque | Cada linha é um alvo de 44 px e abre a classe ou o ativo |

### 4.14 CntDistribution

**Pergunta:** como se distribuem meus meses?

| | |
|---|---|
| Desenho | Histograma de nove faixas de largura igual, com a do meio centrada no zero. Largura da faixa: o maior mês em módulo dividido por 4,5, arredondado para cima em passos de 0,5 ponto |
| Cor | Faixas acima de zero em `positive`, abaixo em `negative`, a do meio em `textTertiary` |
| Marcas | Média em linha tracejada 3-3 com rótulo. Mês mais recente com ponto de chegada sobre a barra dele |
| Rótulos | Quantidade de meses sobre cada barra; limites das faixas no eixo |
| Indicador | "Faixa central (50%)" (−0,8% a +1,9%), sempre na tela, da mesma conta da frase |
| Frase | "Metade dos meses ficou entre −0,8% e +1,9%." |
| Sem dado | Com menos de 12 meses fechados, "Faltam N meses para mostrar a distribuição." |
| Foco | A faixa inteira. Leitura com os limites e os meses que caíram nela |
| Valores ocultos | Nada some: são percentuais |

### 4.15 CntDividendLadder

**Pergunta:** quanto paga e está crescendo?

| | |
|---|---|
| Desenho | Cinco barras, uma por ano, de proventos por ação. Largura máxima de 40, raio 4 no topo, `primary`. O ano corrente é cheio até o recebido e hachurado no que falta receber |
| Rótulos | Valor por ação sobre a barra; ano abaixo |
| Ao lado | `CntMetric` de DY, **YoC** e crescimento ao ano. O YoC só com posição e preço médio conhecido |
| Frase | "Proventos por ação cresceram 8% ao ano em 5 anos." O ano corrente não entra no crescimento |
| Ano sem provento | Traço de 2 px na base, com "0,00". Ano sem dado: vão e "—" |
| Sem dado | "Menos de dois anos de proventos." |
| Valores ocultos | O provento por ação é dado público e fica. O YoC é percentual e fica |
| Celular | As métricas vão para baixo do desenho |

### 4.16 CntSmallMultiples

**Pergunta:** como o negócio andou em 10 anos?

| | |
|---|---|
| Desenho | As medidas de [lentes.md](../../../openspec/changes/archive/2026-12-28-ds-cume/lentes.md) 5.3: seis quadros de 120 px, com a mesma escala de tempo e cada um com a própria escala de valor, a partir do zero |
| Colunas | Seis numa linha quando cada quadro tem 208 ou mais. Senão três, duas ou uma |
| Cabeçalho | Nome em `label`, último valor em `kpiSm`, crescimento composto de 5 anos em `CntDelta`. Se um dos extremos é negativo ou zero, não há crescimento: "—" |
| Frase | "Receita cresceu 9% ao ano e o lucro, 12%, em 5 anos." |
| Cursor | Um só para os seis. O quadro sob o ponteiro mostra o ano, e os seis trocam o último valor pelo do ano |
| Teclado | Um ponto de tabulação; as setas mudam o ano |
| Dívida líquida | Negativa é caixa: fica abaixo do zero em `textSecondary`, e não em `negative` |
| Sem dado | Quadro sem série: o nome e "Indisponível". Sem demonstrativo nenhum, só a frase "Demonstrativos indisponíveis para este ativo." |
| Tabela | Anos nas linhas e as seis medidas nas colunas |
| Valores ocultos | Nada some: são dados públicos da empresa |

### 4.12 CntJourneyChart

**Pergunta:** o que aconteceu em cada mês da minha história?

| | |
|---|---|
| Onde | Só na aba Linha da Travessia. O gráfico da Visão geral continua sem alfinetes |
| Série | O patrimônio mensal da Visão geral. Mês sem saldo é lacuna |
| Alfinetes | `CntJourneyPin`, um por mês, com o glifo do grupo e a contagem quando há mais de um marco. O filtro por grupo vale para o gráfico e para a lista |
| Interação | O ponteiro, o dedo ou as setas leem um mês. Tocar um alfinete escolhe o mês e lista os marcos dele na base do bloco |
| Valores ocultos | O valor lido some. O mês e o percentual ficam |
| Dados | Os marcos de topos chegam conforme os preços de cada ativo são avaliados. A linha não espera por eles |

## 5. Regras de escolha

| Quero mostrar | Uso | Não uso |
|---|---|---|
| Um valor no tempo | Linha com área | Barras, quando há mais de 24 pontos |
| Vários valores no tempo, comparados | Linhas sem área, base comum | Área empilhada |
| Valores por mês ou por ano | Barras | Linha, que sugere continuidade entre meses |
| Partes de um todo, até cinco | Rosca ou barra de alocação | Pizza cheia |
| Partes de um todo, muitas | Mapa de posições ou lista com barras de peso | Rosca com dez fatias |
| Distância de uma meta | Desvio ou `CntProgress` com marca | Rosca dupla |
| Um valor numa escala | `CntMeter` ou `CntRangeBar` | Velocímetro com três cores |
| Relação entre pares | Matriz de correlação | Dispersão, com poucas classes |
| Intensidade em duas dimensões | `CntHeatGrid` | Barras empilhadas de 12 por 30 |
| Composição de um resultado | `CntWaterfall` | Texto com sinais de mais e de menos |
| Tendência num espaço mínimo | `CntSparkline` | Gráfico com eixo espremido |

Proibido em todo o produto: três dimensões, eixo duplo, pizza com mais de cinco fatias, gradiente arco-íris, sombra em marca de dado e animação em laço.

## 6. TradingView

O gráfico de preço continua no `lightweight-charts` 5.4.0 local. Muda o que o Flutter envia e o que a página deixa de decidir sozinha.

### 6.1 Problemas de antes da onda 7

| Problema | Evidência |
|---|---|
| A página tem 30 cores escritas, nenhuma igual à de um token | `tv_chart.html:13` a `:421`. Fundo `#12151C`, alta `#22C55E`, baixa `#EF4444` |
| A legenda do app não bate com o que é desenhado | `CntColors.tvIndicatorDotColors` troca EMA 9 com EMA 21 e difere em SMA 50, SMA 200, RSI e MACD |
| A fonte `IBM Plex Mono` não é carregada pela página | Não há `@font-face`. Depende de a fonte estar instalada no aparelho |
| O tema chega só como "dark" ou "light" | Alto contraste, escala de texto e movimento reduzido não chegam |
| Qualquer mudança destrói e recria o gráfico | `tv_chart.html:234`. O zoom se perde ao ligar um indicador |
| A página usa `backdrop-filter` no contador | `tv_chart.html:46`. É o desfoque que o resto do produto evita |
| Dois itens de velas sem quem os chamasse | Removidos na onda 9 |

### 6.2 Contrato novo

A mensagem `render` ganha o campo `theme` como objeto. Sem ele, a página usa os valores atuais, para que uma versão antiga do Flutter continue funcionando.

```json
{
  "theme": {
    "mode": "dark",
    "background": "#19191E", "text": "#91919B", "grid": "rgba(255,255,255,0.07)",
    "border": "rgba(255,255,255,0.12)", "crosshair": "rgba(255,255,255,0.22)",
    "crosshairLabel": "#2A2A31", "priceLabel": "#7B3AEC", "priceLabelText": "#FFFFFF",
    "up": "#4BDBA0", "down": "#FF7686", "volumeAlpha": 0.34,
    "line": "#AF97FF", "areaTop": "rgba(175,151,255,0.20)", "areaBottom": "rgba(175,151,255,0)",
    "pin": "#FF7686",
    "indicators": { "ema9": "#6EE4FF", "ema21": "#F8C829", "sma50": "#AF97FF", "sma200": "#D789C6",
                    "bollinger": "#93BEF5", "bollingerSoft": "…", "rsi": "#AF97FF", "rsiUpper": "…", "rsiLower": "…",
                    "macd": "#6EE4FF", "macdSignal": "#F8C829", "macdUp": "…", "macdDown": "…" },
    "drawing": { "horizontal": "#F8C829", "trend": "#6EE4FF" },
    "fontFamily": "IBM Plex Mono", "fontSize": 11, "reducedMotion": false, "highContrast": false
  }
}
```

Entram duas ações novas: `applyTheme` (troca as cores com `applyOptions`, sem recriar) e `setIndicators` (liga e desliga séries sem recriar e sem perder o zoom). As chaves com "…" são as mesmas cores com a transparência de [tokens.md](tokens.md) 4.4.

`render` leva `seriesKey`, formada por ativo, período e intervalo. Com a mesma chave, a página atualiza as velas e o tipo do gráfico sem recriar e sem perder o trecho visível. Com outra chave, ou sem ela, recria. O período entra na chave porque 3M, 6M e 1A têm o mesmo intervalo.

A página responde com `panes`, que traz o nome, o topo e a altura de cada painel de indicador, também enquanto o separador é arrastado. O Flutter usa a mensagem para escrever o título de cada um.

**Marcadores e níveis (onda 10).** Mais duas ações, `setMarkers` e `setPriceLines`. Os mesmos campos podem vir no `render`, que só os leva quando há o que marcar. Sem eles, a página desenha como antes.

```json
{
  "markers": [
    { "id": "0", "time": 1773446400, "kind": "purchase", "color": "#FF7686" },
    { "id": "1", "time": 1778716800, "kind": "sale", "color": "#EDEDF2" },
    { "id": "2", "time": 1781481600, "kind": "income", "color": "#4BDBA0" }
  ],
  "priceLines": [
    { "price": 9.38, "title": "PM", "color": "#B9B9C3", "labelColor": "#2A2A31", "labelText": "#EDEDF2" }
  ]
}
```

`time` é o de uma vela que está no gráfico: o Flutter leva cada movimento à vela dele e junta os do mesmo tipo. A página responde com `marker`, que traz `{ id, x, y }` quando o ponteiro ou o toque chega a um marcador e `null` quando sai. A etiqueta é do Flutter, e o quadro fica sem eventos de ponteiro enquanto ela está aberta. O preço médio não é enviado com valores ocultos.

### 6.3 Aparência

| Elemento | Especificação |
|---|---|
| Fundo | `theme.background`, a cor do card em volta. A página só é transparente antes do primeiro desenho |
| Velas | Corpo cheio em `positive` e `negative`, pavio de 1 px na mesma cor, sem borda. Em alto contraste, a vela de baixa é vazada, como segundo sinal |
| Linha e área | `primary`, 2 px, área de 20% a 0% no escuro e de 14% a 0% no claro |
| Preço atual | Linha tracejada fina em `borderStrong` e a etiqueta do eixo em `primaryButtonBg` com texto branco. Na série em linha, o último ponto é o ponto de chegada |
| Grade | Só horizontal, em `borderFaint` |
| Cursor | Linhas de 1 px em `borderStrong`, etiquetas do eixo em `overlay`. O texto é preto ou branco, escolhido pela biblioteca |
| Eixos | `IBM Plex Mono` 11 (10 abaixo de 640 px), em `textTertiary`. A fonte vai embutida na página por `@font-face`, num recorte de 104 sinais. Número a partir de 1 milhão não tem casas; a partir de 10 tem duas; abaixo de 10, de duas a seis |
| Contador da vela | Sai da página e passa para o Flutter, na faixa OHLCV, como `CntBadge` com o tempo restante. Elimina o desfoque e os dois temas escritos na página |
| "Restaurar escala" | Sai da página e vira um `CntIconButton` na faixa de controles do Flutter |
| Painéis de RSI e MACD | Separador em `borderSubtle`. Título do painel em `caption` no canto ("RSI 14", "MACD 12, 26, 9"), desenhado pelo Flutter por cima, na posição que a mensagem `panes` informa |
| Movimento | Com movimento reduzido, a página desliga a animação de rolagem do `lightweight-charts` |

### 6.4 Faixa de controles (Flutter)

Uma só linha, com rolagem horizontal no celular: período em `CntSegmentedTabs`, tipo em `CntSegmentedTabs` com texto (Velas, Linha, Área), "Indicadores" como `CntButton.secondary` com `CntCount`, ferramentas de desenho como `CntIconButton` com estado selecionado, restaurar escala e tela cheia. No celular, as ferramentas de desenho também ficam na faixa.

| | |
|---|---|
| Altura | Abaixo de 768, 380. A partir daí, o que sobra da janela, com mínimo de 460, ou de 540 com RSI ou MACD. Sem máximo |
| Roda | Rola a página em volta. Com Ctrl ou Cmd, e na pinça do touchpad, amplia. A roda lateral percorre o tempo. Vale também no Raio-X |
| Tela cheia | Cobre a janela inteira do app, com a moldura. Esc sai, mesmo com o foco dentro do quadro. Não aciona a tela cheia do navegador |
| Leitor de tela | O quadro tem um resumo: ativo, tipo, período, último preço, variação e extremos. No Raio-X, sai sem o nome do ativo |

A faixa OHLCV vira um `CntStatStrip` compacto: Abertura, Máxima, Mínima, Fechamento com a variação (`CntDelta`), Volume, Força relativa e o tempo restante da vela, com os valores da vela sob o cursor ou da última.

**Preço na carteira.** A lista ao lado das velas mostra o preço de cada papel na moeda dele. Ele continua à vista com valores ocultos, porque é público. Os chips, em tela estreita, mostram só ticker e variação.

### 6.5 Testes

`test/tradingview_web_lifecycle_test.dart` e os testes de contrato da ponte ganham casos para: `theme` ausente (valores atuais), `applyTheme` sem recriar, `setIndicators` preservando o intervalo visível e igualdade entre as cores da legenda e as enviadas. `tool/charts/tv_chart_check.cjs` confere a página, mas ainda não cobre a roda, Ctrl com a roda, Esc e a mudança de largura.
