# Telas

O que muda em cada tela na adoção (onda 8), com a composição final, os componentes usados e o que sai do código. A ordem de leitura de cada tela é a definida em `ux-experiencia-clara` e não muda aqui: muda a forma. Evidências do levantamento de 27/12/2026.

**Regras de composição que valem para todas as telas**

1. Toda página é um `CntPageScaffold`. Nenhuma escreve margem ou espaço entre seções.
2. A primeira dobra tem um valor principal (`hero`) sem card, seguido dos indicadores. O primeiro card vem depois.
3. Um botão violeta cheio por região visível. Um card `featured` por tela, no máximo.
4. Card dentro de card é `inset`. Nunca borda dentro de borda.
5. Cada tela tem os quatro estados desenhados: carregando, vazio, falha e valores ocultos. O estado ocupa a mesma área do conteúdo.
6. No celular, o que é tabela vira lista de `CntRecord`, o que é painel lateral vira folha inferior e a ação principal fica ao alcance do polegar.
7. Detalhe abre em painel lateral `standard` (560). Formulário longo, em `wide` (720). Confirmação, em diálogo.

## Mapa

| Tela | Rota | Onda | Mudança principal |
|---|---|---|---|
| [Visão geral](#1-visão-geral) | `/visao-geral` | 8.1 | Valor principal em display, Topo no gráfico, faixa de indicadores, mapa de posições |
| [Pendências](#2-pendências) | `/pendencias` | 8.1 | Passos numerados, sanfonas e vazio "tudo em dia" |
| [Meus ativos](#3-meus-ativos) | `/ativos` | 8.1 | Barra de alocação no topo, tabela nova, minigráfico único |
| [Raio-X](#4-raio-x) | painel | 8.2 | Cabeçalho com faixa de preço, avaliação com `CntRangeBar`, resultados em gráfico |
| [Registro](#5-registro) | folha ou diálogo | 8.2 | Campos numéricos, combobox de ativo, resumo como recibo |
| [Proventos](#6-proventos) | `/proventos` | 8.3 | Hachura no previsto, mapa novo, quem mais pagou com faixa de meses |
| [Extrato](#7-extrato) | `/extrato` | 8.3 | Selos de situação, intervalo de datas, linha de total |
| [Risco e metas](#8-risco-e-metas) | `/risco` | 8.4 | Medidor, desvio da meta, matriz de correlação |
| [Mercado](#9-mercado) | `/mercado` | 8.5 | Uma faixa de controles, cartão de índice único, tema do gráfico |
| [Panorama](#10-panorama-de-mercado) | `/noticias` | 8.5 | Notícia em destaque, tabelas e gráficos na gramática nova |
| [Explorar](#11-explorar-ativos) | `/explorar` | 8.6 | Filtros com `CntSliderField`, comparador com destaques, alertas |
| [Independência](#12-independência-financeira) | `/fire` | 8.6 | Resposta em display, faixa de cenários, composição em cascata |
| [Imposto de Renda](#13-imposto-de-renda) | `/ir` | 8.6 | Roteiro em passos, meses como grade, cálculo em cascata |
| [Conta](#14-conta-e-preferências) | painel | 8.7 | Prévia de tema, linhas de ferramenta |
| [Arquivos](#15-arquivos-da-carteira) | folha ou diálogo | 8.7 | Área de soltar arquivo, etapas, zona de risco |
| [Entrada](#16-entrada) | — | 4.5 | Display e tokens; a ilustração do alfinete fica |
| [Administração](#17-administração) | `/admin` | 8.7 | Faixa de indicadores |

## 1. Visão geral

`portfolio_overview_page.dart:75` e `overview_sections*.dart`.

**Composição no computador (1440)**

```
Patrimônio total                                          [Preço | Negócio]
R$ 184.213,56
Estimado · 13 ativos · Cotações de 28/12 às 10:48

Valor investido    Resultado sobre o custo   Proventos a receber   Rendimento sobre o custo
R$ 158.269,20      +R$ 25.944,36             R$ 93,50              4,76%
┌ Evolução do patrimônio ─────────[6M 1A 2A 5A Tudo]┐ ┌ Próximos proventos ─┐
│ 2,7% abaixo do topo de R$ 189,4 mil, há 61 dias.  │ ├ Progresso FIRE ─────┤
│   gráfico com o nível do topo e o investido       │ ├ Alertas monitorados ┤
└───────────────────────────────────────────────────┘ └─────────────────────┘
Seis blocos na ordem da lente (lentes.md 3), e depois os demais
```

Patrimônio e rentabilidade são dois blocos, e não duas abas de um card. Cada um tem o próprio período, e o histórico dos índices carrega ao abrir a tela. A faixa acima é a da lente Negócio; a da lente Preço está em [lentes.md](lentes.md) 3.

| Região | Antes | Depois |
|---|---|---|
| Valor principal | Um dos quatro indicadores da faixa, em 26 px, dentro da grade 13/10/11/11 | `CntMetric` no tom `hero`, fora de card, com `CntAmount` em display e `CntRollingNumber`. Abaixo, a contagem de ativos e `CntFreshness`. A variação do dia da carteira não aparece: o domínio só a tem por ativo |
| Indicadores | Grade com quatro métricas e, abaixo de 560 px, um desenho próprio (`overview_sections.dart:225` a `:447`) | `CntStatStrip` com os indicadores da lente ([lentes.md](lentes.md) 3). A distância do topo é um deles, na lente Preço. A quebra é do componente |
| Aviso de conferência | `OverviewReviewLink` com fundo de alerta a 7% | `CntBanner` de aviso, acima do valor principal |
| Dado antigo | Texto e botão feitos à mão (`portfolio_overview_page.dart:104`) | `CntNotice` de aviso com a hora e "Tentar de novo" |
| Gráfico | `CntChartTabs` e gráfico | Dois blocos, sem abas: `CntSummitChart` no topo e a rentabilidade na posição que a lente pede. Patrimônio com Topo, total investido tracejado e a leitura "R$ 25,9 mil acima do investido" |
| Coluna lateral | Três `_TriadCard` numa régua com borda à esquerda | Três `CntLinkCard` empilhados, sem borda em volta do grupo. "Progresso FIRE" usa `CntProgress` com a marca de meta |
| Altas, quedas e maiores posições | Três listas | As listas são o padrão. `CntTreemap` é uma segunda visão a partir de 1040, só com o último pregão: não há mês nem 12 meses por posição |
| Saúde e risco | Grade com bordas feitas à mão | `CntStatStrip` com três métricas e o link "Ver risco" |
| Metas por classe | Mini-tabela | `CntDriftChart` com as três classes mais distantes |
| Mercado hoje | Quatro `_IndexMiniTile` e uma faixa do Focus com `TextStyle` cru | `CntQuoteTile` e `CntKeyValue` |

**Celular (390).** Valor principal em 36 px. Indicadores em grade de duas colunas. Gráfico com 210 de altura. `CntAllocationBar` no lugar do mapa. Os três cartões da coluna lateral vêm depois do gráfico, como lista.

**Estados.** Carregando: o valor principal é um bloco de 48 de altura, a faixa são quatro blocos e o gráfico é o esqueleto de curva. Vazio: `CntEmptyState` no tamanho `page`, com `CntPinArt` `inicio`, "Sua carteira começa aqui" e "Registrar primeira movimentação". Valores ocultos: o valor principal mostra a máscara, o gráfico mantém a curva sem eixo, o mapa mantém as áreas e esconde os valores em dinheiro. Percentuais continuam.

**Sai do código.** `_QuoteTime`, `OverviewReviewLink`, `_PartialBalance`, `_TriadCard`, `_RankingEmpty`, `_RiskMetricCell` e a grade de bordas (`overview_sections_risk.dart:97`). Os cinco `fontSize` de `overview_sections_operations.dart` (12, 12, 16, 22, 23).

## 2. Pendências

`portfolio_issues_page.dart:43`.

| Região | Depois |
|---|---|
| Cabeçalho | Contagem em `CntCount` ao lado do título. Quando zero, `CntEmptyState` do tipo `done`: "Tudo em dia" |
| Para você conferir | Cada pendência é um `CntCardSurface` com título, uma frase, "Como conferir" em `CntDisclosure` com `CntStepHeading` por passo, de título curto ("Primeiro", "Depois") e a frase no corpo, e a ação. Preenchimento 20, no lugar de 22 |
| Atualizações automáticas | Lista de `CntDisclosure`, com o resumo à direita |
| Histórico de rentabilidade | `CntSectionCard` na variante `collapsible` com a `ManagementReturnsTable` |
| Tabela de rentabilidade | Cabeçalho novo, `CntDelta` na coluna de rentabilidade, linha que abre com o detalhe do cálculo em `CntKeyValueList`, guia de leitura em `CntPopover` |

Sai: `_SectionHeading`, `_ReviewCard`, `_UpdateRow`, `_Disclosure`, `_StatusCard`, os círculos numerados de 22 e `_ReadingGuide`.

## 3. Meus ativos

`assets_page.dart:160`, `asset_perspectives.dart`, `asset_class_row.dart`.

| Região | Antes | Depois |
|---|---|---|
| Topo | `MarketSnapshotHeader` com barra de altas, estáveis e quedas (altura 7) e legenda em texto colorido | Valor da carteira em `kpi` e a distância do topo, só sem filtro. `CntAllocationBar` por classe. `CntSplitBar` de altas, estáveis e quedas com `CntLegend` |
| Abas | Por classe, Lista | Iguais, com `CntCount` |
| Linha de classe | Faixa de cor, cápsula de contagem (raio 12), mini-barra de peso (altura 5) | Ponto da classe, nome, `CntCount`, `CntProgress` na variante `weight`, saldo e `CntDelta`. A linha abre com `CntDisclosure` |
| Linha de posição | `AssetPositionRow` com dez colunas montadas à mão | `CntDataRow` com `CntAssetCell`, cotação e sessão, variação do dia (`CntDelta`), rentabilidade, saldo com `CntSparkline` e ações. Custo e resultado em aberto a partir de 1260 |
| Detalhe da linha | Painel com rótulo e valor feitos à mão | `CntKeyValueList` em duas colunas e os links "Ver proventos" e "Abrir Raio-X" |
| Ordenação no celular | `PositionOrderMenu` | `CntFilterMenu` com o valor no rótulo |
| Sem resultado | Texto | `CntEmptyState` do tipo `filtered` |
| Sincronizando | Texto "Sincronizando cotação e perfil…" | `CntRefreshMark` e esqueleto só nas células que faltam |

**Celular.** Valor e variação no topo. Barra de alocação. Lista de `CntRecord`: `CntAssetCell` à esquerda, saldo e variação à direita. Tocar abre o Raio-X. O detalhe da linha abre por um botão próprio e continua no celular: é onde estão custo, proventos e o registro.

`_PositionLaunchButton` fica, com `CntIconButton` e `CntButton`: registrar pela linha e devolver o foco são comportamento protegido.

Sai: `PositionsTotal`, `PositionOrderMenu`, `SessionQuote`, a barra e a legenda de `MarketSnapshotHeader`, a cápsula e a mini-barra de `AssetClassRow`.

## 4. Raio-X

`security_raiox_pane*.dart`, aberto por `open_portfolio_position.dart:11`. É a tela com mais tamanhos de fonte escritos à mão: 19 em `security_raiox_pane_listed.dart`, 18 em `_bonds`, 16 em `_valuation`.

| Região | Antes | Depois |
|---|---|---|
| Cabeçalho | Monograma de 46, preço, variação, selo de curva feito à mão, nota em texto colorido | `CntAssetCell` no tamanho `lg`, preço em `kpi` com `CntRollingNumber`, `CntDelta`, `CntFreshness`. `CntSparkline` de 160 por 44 com o último ano. `CntRangeBar` com a faixa de 52 semanas e a marca do preço médio. Selos em `CntBadge` |
| Ações | Quatro botões | Registrar (`primary`), Ver gráfico (`secondary`) e o resto em `CntActionMenu` |
| Minha posição | `_OwnedPositionStrip` com telhas | `CntStatStrip`: quantidade, preço médio, saldo, resultado (`CntDelta` com valor e percentual), peso na carteira, proventos recebidos |
| Aba Análise | Cartões de Bazin e Graham com seletor de raio 6, checklist com linhas feitas à mão | Cada método é um `CntCardSurface` `inset` com o preço-teto em `kpiSm`, `CntRangeBar` (preço atual contra o teto), `CntChoiceChips` para o rendimento desejado e a margem em `CntDelta`. Checklist: `CntMeter` linear com a nota e a lista de critérios com tique ou X e o porquê |
| Aba Indicadores | Telhas `CntKpiCard` e os resultados de cinco anos só em texto | Grade de `CntMetric` `inset`. Resultados de cinco anos em `CntFundamentalsBarChart` (receita em barras, lucro em linha) e a tabela abaixo |
| Aba Movimentações | Gráfico de barras e lista | Sem mudança de estrutura. `CntBadge` no tipo (Compra, Venda, Provento) |
| Demonstrativos da CVM | Tabelas de cinco colunas | Cabeçalho fixo, primeira coluna presa, números à direita, linha de total em `CntKeyValue.emphasis` |
| Renda fixa e Tesouro | Blocos de texto com 18 tamanhos escritos | `CntKeyValueList`: indexador, taxa, vencimento, valor na curva e a mercado. `CntProgress` com o tempo decorrido até o vencimento |
| Análise com IA | Usa `Theme.textTheme` e marcadores "•" em texto | `CntCardSurface` `inset`. Veredito em `sectionTitle`. Pontos fortes e riscos como listas com ícone. Rodapé em `caption` com o modelo e a data |

Largura: painel `wide` (720) no computador, página cheia no celular.

Sai: todo `fontSize:` de `security_raiox_pane_*`, o selo de curva, a nota em texto colorido, `_OwnedPositionStrip`, o seletor de Bazin, as caixas de vazio com borda e `_RatioMiniCard`.

## 5. Registro

`quick_composer_sheet*.dart`.

| Região | Depois |
|---|---|
| Camada | Diálogo `dialogWide` no computador, folha inferior no celular, pelos ajudantes novos. Saem os raios 24 e 18 escritos à mão |
| Ativo | `CntCombobox` com `CntAssetCell`, preço e variação em cada sugestão. Escolhido, vira um cartão `inset` com o ativo, o preço e "Trocar" |
| Tipo | `CntSegmentedTabs`: Compra, Venda |
| Quantidade e preço | `CntNumberField` (`quantity` e `money`), lado a lado. "Usar preço atual" como `CntButton.ghost` de tamanho `sm` dentro do campo de preço, no lugar da cápsula "Usar" |
| Quantidades rápidas | `CntChoiceChips` |
| Data e taxas | `CntDateField` e `CntNumberField` |
| Resumo | `CntKeyValueList` com a linha de total em `emphasis`. Fica na coluna lateral de 260 a partir de 760 e preso acima do teclado no celular |
| Rodapé | `CntActionBar`: Cancelar e Registrar, com estado de espera |
| Revisão de venda | Segundo passo, com `CntStepHeading` (1 Dados, 2 Revisão) e o resultado da venda em `CntDelta` |
| Sucesso | Aviso flutuante "Compra de 10 PETR4 registrada" com "Desfazer". No primeiro registro da conta, `CntMoment` |

Produtos sem código (`custom_products_overlay.dart`): mesmo tratamento. O formulário vai para `CntSectionCard`, a lista de produtos usa `CntLinkCard` com "Registrar aporte" e o vazio é `CntEmptyState` do tipo `first`.

## 6. Proventos

`dividends_ledger_page*.dart`, `dividend_payers_card.dart`, `income_heatmap.dart`.

**Aba Análise**

| Região | Antes | Depois |
|---|---|---|
| Valor principal | Um dos quatro indicadores | "Recebido em 2026" no tom `hero`, com `CntDelta` contra o ano anterior |
| Indicadores | `_dividendGrid` com réguas de 1 px | `CntStatStrip`: A receber, Média mensal, Rendimento sobre o custo |
| Cobertura parcial | Ícone e texto | `CntNotice` de informação: o aviso não tem ação, e `CntBanner` exige uma |
| Evolução mensal | Barras com previsto em cinza | Previsto hachurado, linha da média, mês atual marcado |
| Evolução anual e comparativo | Dois gráficos em abas | Iguais, com `CntDelta` sobre as barras anuais |
| Proventos por classe | Rosca e legenda feita à mão | Rosca com o total no centro e `CntLegend` em lista, clicável |
| Quem mais pagou | Mini-barra (altura 5) e faixa de meses (altura 14) feitas à mão | `CntAssetCell`, `CntMonthStrip`, `CntProgress` `mini` na participação, valor à direita |
| Conferência com o arquivo | Linhas de texto e `ExpansionTile` | `CntDisclosure`, chips de situação com `CntCount`, `CntBadge` em cada linha |

**Aba Mapa anual**

| Região | Depois |
|---|---|
| Resumo | `CntStatStrip` com dois indicadores e `CntSplitBar` de posições atuais e fora da carteira |
| Controles | `CntSearchField`, dois `CntFilterMenu` e `CntSegmentedTabs` para a escala |
| Mapa | `CntHeatGrid` com a escala `sequential`, totais por linha e por mês, previsto hachurado |
| Legenda | `CntLegend` em escala |
| Detalhe da célula | Painel `CntPanelSize.sm` com `CntStatStrip` e as listas de recebidos e previstos |

Sai: `_sectionBreak`, `_dividendGrid`, a legenda da rosca, a legenda de amostras, `_cell`, a mini-barra, `_calendar`, a barra dividida e sua legenda, os seis `fontSize` da área.

## 7. Extrato

`dividends_ledger_page_statement.dart`, `statement_widgets.dart`, `ledger_panel.dart`.

| Região | Depois |
|---|---|
| Filtros | `CntSearchField` e `CntFilterMenu` de grupo, com efeito imediato, sem `CntFilterBar`. O intervalo de datas não entra: a consulta não o aceita |
| Resumo | `CntStatStrip`: Aportes menos retiradas, Proventos recebidos e previstos, Compras, Vendas |
| Previstos | `CntSectionCard` `collapsible`, com contagem e total no cabeçalho |
| Realizados | Tabela nova. Coluna Movimentação com `CntBadge` do tipo. Coluna Situação com `CntBadge` do estado. Valor com sinal. Agrupamento por mês com cabeçalho preso e subtotal |
| Detalhe | Painel `standard` com o valor em `kpi`, `CntKeyValueList` e "Abrir Raio-X" |
| Histórico da carteira | Painel `wide`. Paginador do componente no lugar do feito à mão (`ledger_panel.dart:390`). "Exportar consulta em CSV" como `CntButton.secondary` com ícone |

## 8. Risco e metas

`risk_cerrado_page*.dart`, `allocation_goals_card.dart`.

**Aba Risco**

| Região | Antes | Depois |
|---|---|---|
| Onde está o risco? | Dois `CntMetric` | `CntMeter` de diversificação com faixas nomeadas e, ao lado, o peso das três maiores |
| Quanto oscila? e Compensa? | `CntMetric` em grade | `CntStatStrip` por pergunta, com a pergunta em `sectionTitle` |
| Maiores exposições | Barra de 4 px relativa à maior | `CntAssetCell`, `CntProgress` `weight` na cor da classe, valor e percentual |
| Desvio por classe | Mini-tabela | `CntDriftChart` completo |
| Correlação | `Table` em cinza, sem distinguir sinal | `CntCorrelationMatrix` com a frase de leitura |
| Amostras | Lista que abre | `CntSectionCard` `collapsible` |

**Aba Metas**

| Região | Depois |
|---|---|
| Topo | `CntAllocationBar` com a variante `withTarget`: atual em cima, meta embaixo |
| Aporte planejado | `CntNumberField` de dinheiro. Com valores ocultos, este campo e "Aporte simulado" ficam só para leitura |
| Linhas por classe | Ponto e nome, atual, `CntSliderField` editável para a meta, desvio em `CntDelta` neutro, aporte sugerido em `CntAmount` |
| Soma | Indicador fixo no rodapé do card: "Soma das metas: 100%" com `CntBadge` positivo, ou "Faltam 4 p.p." em aviso, e "Normalizar para 100%" |
| Rodapé | `CntActionBar` com "Salvar metas" em espera |

**Aba Notas por ativo.** Tabela nova com `CntSliderField` de 1 a 10 por linha, peso atual e ideal com `CntProgress` `mini` e marca de meta, desvio em `CntDelta` neutro e aporte sugerido. "Salvo" vira `CntBadge`.

**Aba Simulações.** Cenários em `CntChoiceChips`. Resultado em `CntStatStrip`. `CntSplitBar` de restante e perda. `CntSliderField` para a duração no caso da Selic.

Sai: `AllocationGaps`, `_RebalanceClassCard`, `_GoalColumns`, `_RiskDetails`, `_CerradoSlider`, `_ContributeButton`, `_RateExposure`, a barra relativa, a célula de correlação, a barra de duas cores. `AllocationTargetsDialog` não está montado em nenhuma tela e é removido.

## 9. Mercado

`live_market_page*.dart` e os widgets de `market_news`.

| Região | Antes | Depois |
|---|---|---|
| Cotação | Preço com `fontSize` 24 ou 28 escrito, `QuoteStatusText` em texto | `CntAssetCell` `lg`, preço em `hero` reduzido (36) com `CntRollingNumber`, `CntDelta`, `CntFreshness` |
| Busca | `TextField` cru com lista em `Container` e `ListTile` | `CntCombobox` |
| Ações | Outlined, Filled, Text e ícone misturados | Registrar (`primary`), Raio-X (`secondary`), tela cheia e opções como `CntIconButton` |
| Faixa de controles | Segmentado, sublinhado e chips na mesma linha | Uma linha só, ver [graficos.md](graficos.md) 6.4 |
| OHLCV | `_OhlcvToken` com percentual colorido à mão | `CntStatStrip` compacto com `CntDelta` |
| Gráfico | Cores próprias | Tema pela ponte. Contador da vela e restaurar escala passam para o Flutter |
| Dica de desenho | Faixa feita à mão | `CntNotice` `sm` |
| Referências | `_MacroStripTile` com piscar de 420 ms | `CntQuoteTile` `tile` com `CntRollingNumber` e `flash` |
| Brasil no exterior | `_ReferenceTile`, `PopupMenuButton`, paginador próprio | `CntQuoteTile` com `CntSparkline`, `CntFilterMenu`, `CntPager` compacto |
| Carteira | `_QuoteChip` | `CntQuoteTile` `row` na lista lateral e `chip` na faixa |
| Painéis | Ponto de cor e linhas de chave e valor feitas à mão | `CntLegend` com o traço de cada indicador e `CntKeyValueList` |
| Sem velas | Texto | `CntEmptyState` `section`, tipo `unavailable` |

Sai: `_OhlcvToken`, `_MacroStripTile`, `_ReferenceTile`, `_IndexMiniTile`, `_QuoteChip`, `QuoteStatusText`, `CntIsolatedLiveCountdown` como desenho próprio, `CandlestickChartWidget`, `CntTradingViewHeightHelper`, os doze `fontSize` da área.

## 10. Panorama de mercado

`news_focus_page.dart`, `treasury_flow_tab.dart`, `bcb_macro_section.dart`, `focus_charts.dart`.

| Região | Depois |
|---|---|
| Notícias | A primeira notícia é um card com título em `pageTitle` (24, no lugar de 20 escrito), fonte, hora e os ativos da carteira citados em `CntBadge`. As demais são linhas com título em `bodyStrong`, fonte e hora em `caption`. Ícone de saída em cada uma |
| Resumo do dia | `CntCardSurface` `featured`. Sentimento em `CntBadge`. Listas com ícone. "Sobre este resumo" em `CntPopover` |
| Falha de notícias | Hoje uma falha aparece como lista vazia (`dataOrNull ?? const []`). Passa a mostrar `CntLoadFailure` |
| Boletim Focus | Tabela nova e gráficos na gramática nova. A faixa da meta de inflação não entra: nenhuma fonte traz a meta |
| Indicadores | Quatro `CntMetric` `inset` com `CntFreshness` no lugar dos rótulos de procedência |
| Curva de juros | Eixo em prazo e rótulos no fim |
| Tesouro Direto | Tabela nova com taxa em destaque e vencimento. Detalhe em `CntKeyValueList` |
| Fluxo na B3 | Barras a partir do zero e `CntStatStrip` com os três totais |
| Calendário | Linha com a data num quadrado de 44 (dia em `kpiSm`, mês em `overline`), o evento e o ativo |

## 11. Explorar ativos

`explore_page*.dart`, `explore_screener.dart`, `explore_filters.dart`, `asset_comparison.dart`.

| Região | Antes | Depois |
|---|---|---|
| Filtros | Chips de classe e quatro deslizantes feitos à mão | Chips e quatro `CntSliderField` editáveis, com a contagem de resultados atualizada ao soltar |
| Tabela | Cabeçalho próprio com ajuda de termo | Tabela nova, `CntAssetCell`, números à direita, "N/D" em `textSecondary` para dado ausente. "s/d" só no gráfico |
| Bandeja de comparação | Chips removíveis e "Comparar (n/4)" | Barra presa ao rodapé da lista quando há seleção: `CntAssetLogo` empilhados, contagem e "Comparar" |
| Cartões do comparador | Cápsula "n destaques" de raio 999, raios 6 e 14 | `CntCardSurface` com `CntAssetCell`, preço, `CntDelta`, `CntBadge` "3 destaques" e remover |
| Tabela do comparador | Célula com rótulo de destaque | Melhor valor de cada linha com `CntBadge` `brand` em ponto e peso 600. Grupos em `CntDisclosure` |
| Gráfico | Barras | `CntFundamentalsBarChart` novo |
| Adicionar | `Dialog` cru de 520 por 570 | `CntCombobox` dentro do cartão "Adicionar" |
| Alertas | Telha de 34, texto de estado colorido | `CntLinkCard` com `CntBadge` de estado e `CntRangeBar` com a faixa de 52 semanas, o preço atual e a marca do alvo. Formulário com `CntCombobox`, `CntSelectField` e `CntNumberField` |
| Listas parciais ou vencidas | Texto solto | `CntNotice` `sm` |
| Vazios | Texto centrado | `CntEmptyState` com `CntPinArt` `paciencia` |

## 12. Independência financeira

`fire_simulator_page.dart` (1324 linhas), `fire_answer.dart`.

| Região | Antes | Depois |
|---|---|---|
| Resposta | Frase, conselho, premissas e barra de 8 px | A frase é o valor principal: "Você chega lá em 2041" em `display`, com o ano em `hero`. Abaixo, `CntProgress` com a marca de meta e "R$ 184 mil de R$ 1,2 mi · 15% do caminho" |
| Indicadores | `FireKpiStrip` | `CntStatStrip`. "Valor necessário" deixa de ser `featured`: o destaque da tela é a resposta |
| Ajuste | Quatro `_FireSliderControl`, chips de retorno, três interruptores | `CntSliderField` editáveis, `CntChoiceChips`, `CntSwitch`. "Editar valores" abre o painel `CntPanelSize.sm` com `CntNumberField` |
| Projeção | Três linhas | Linha base, faixa de cenários, linha da meta e ponto de chegada na chegada |
| Resultado no ano | Tabela de cenários e composição em linhas de rótulo e valor | Três colunas (Conservador, Base, Otimista) com saldo e prazo. Composição em `CntWaterfall`: saldo atual, aportes, rendimento, total |
| Renda da carteira | Dois indicadores | `CntStatStrip` e o link para os proventos |
| Número mágico por ativo | Cartões com barra de 5 px e raios 6 e 999 | `CntCardSurface` com `CntAssetCell`, `CntProgress` e "faltam 38 cotas" |
| Momento | — | Ao cruzar 100% da meta pela primeira vez, `CntMoment` |

A página é dividida em arquivos por região, como as demais, para o executor trabalhar em partes.

## 13. Imposto de Renda

`tax_report_page.dart` e `tax_*.dart`. `tax_document.dart` é o gerador do PDF e não entra nesta onda, a não ser pelas seis cores escritas (`:36` a `:41`), que passam a ler a paleta clara.

| Região | Antes | Depois |
|---|---|---|
| Período | Card com seletor de ano | Cabeçalho da página: ano em `CntSegmentedTabs` (últimos cinco) e `CntFreshness` com a data dos dados |
| Roteiro | `_TaxStepHeading` feito à mão | `CntStepHeading` nos três passos, com o estado de cada um (a fazer, atual, feito) |
| Meses | `_MonthTile` com mini-barra e borda de seleção | Grade de 12 células em `CntCardSurface` clicável: mês, vendas em `CntAmount` compacto, `CntBadge` ("Isento", "DARF a pagar", "DARF pago", "Sem DARF", "Abaixo do mínimo", "A conferir", "Sem vendas"). Mês escolhido com `selected` |
| Cálculo do mês | Tríade de números e grades de rótulo e valor | `CntStatStrip` com Vendas, Resultado, Imposto e Prejuízo a compensar. `CntWaterfall` das vendas à base de cálculo, uma por modalidade, com seletor: o prejuízo de uma não abate o ganho de outra. O imposto fica numa frase abaixo, porque é a base vezes a alíquota. Por modalidade, `CntDisclosure` com `CntKeyValueList` |
| Progresso da revisão | `_ReviewProgress` | `CntProgress` com "12 de 30 itens conferidos" |
| Bens e rendimentos | `_TaxRow` com texto "Sem diferença" e botão de revisão | Linha com `CntCheckbox` de conferido, título, resumo, `CntBadge` e detalhe em `CntDisclosure`. Filtros em `CntFilterMenu` |
| Resumo | Dois botões | `CntCardSurface` com o que o PDF contém e "Gerar PDF" em espera |
| Textos para a declaração | Passador anterior e próximo feito à mão | `CntPager` compacto, campos com botão de copiar, que confirma "Copiado" no próprio botão: o aviso flutuante ficaria atrás do painel |
| Falha | Ícone e texto feitos à mão | `CntLoadFailure` |
| Carregando | Só o card do período tem esqueleto | Esqueleto do roteiro inteiro |

## 14. Conta e preferências

`auth_account_button.dart`, `account_appearance.dart`, `account_portfolio.dart`.

Painel `CntPanelSize.sm`. Identidade com `CntUserAvatar` de 36. Temas: duas telhas (Escuro e Claro; "Sistema" não existe no contrato) em `CntCardSurface` clicável com `selected`, e a prévia redesenhada com a moldura, a linha e o ponto de chegada do tema. Tamanho do texto e densidade em `CntSegmentedTabs`. Contraste, movimento e privacidade em `CntPreferenceSwitch`. Aba Carteira: estado da conexão em `CntNotice` `sm`, ferramentas em `CntLinkCard`, detalhes de sincronização em `CntDisclosure` com `CntKeyValueList`. "Sair" como `CntButton.dangerGhost` no rodapé.

## 15. Arquivos da carteira

`smart_import_export_sheet.dart` (1169 linhas).

| Etapa | Depois |
|---|---|
| Escolher | `CntFileDrop` com os formatos aceitos e o link para os exemplos |
| Lendo | `CntStepHeading` em linha (1 Arquivo, 2 Leitura, 3 Revisão, 4 Gravação) e `CntProgress` com o que está sendo feito |
| Revisar | `CntStatStrip` com as contagens (novos, repetidos, com problema). Lista com `CntBadge` por linha e a ação por linha em `CntSelectField` `sm`. Filtro por situação em chips |
| Gravando | `CntProgress` com "Gravando parte 2 de 5" |
| Concluído | `CntEmptyState` `done` com o resumo, e `CntMoment` |
| Falha | `CntLoadFailure` com a causa e "Tentar de novo" ou "Importar sem IA" |
| Exportar | Um `CntLinkCard` por formato, com o que cada um contém |
| Zona de risco | `CntCardSurface` `danger` com a confirmação por palavra digitada |

## 16. Entrada

`auth_login_gate.dart`. Onda 4.

O painel da marca mantém `CntPinChart` e a história do nome, como estão. Muda só o que é do sistema: Nome do produto em `display`. Frase de apoio em `body`. Cartão "Acesse sua carteira" em camada `flat` com borda, botão do Google no padrão da marca Google sobre `CntButton.secondary` de tamanho `lg`. Erro em `CntNotice`. Acesso restrito: `CntEmptyState` com `CntPinArt` `paciencia`, o e-mail em `CntBadge` neutro e "Entrar com outra conta". Saem os cinco `fontSize`, os quatro raios e o valor 4,5 de preenchimento.

A tela de abertura (`web/index.html` e os recursos nativos) troca o fundo `#101114` por `#0E0E12` e, no claro, `#FFFFFF` por `#F5F5F8`. A animação não muda.

## 17. Administração

`admin_panel_page.dart`. `CntStatStrip` com Estado da API (`CntBadge`), Escopo e Perfil. "Verificar conexão" em `CntButton.secondary` com espera.

## Código sem uso a remover

Encontrado no levantamento, sem referência fora do próprio arquivo, do catálogo ou de testes:

| Item | Onde |
|---|---|
| `AllocationTargetsDialog` | `allocation_targets_dialog.dart` |
| `ReturnsAudit` e `ManagementReturns` | `returns_audit.dart`, `management_returns.dart` |
| `PortfolioPricingGaps` | `portfolio_pricing_gaps.dart` |
| `CandlestickChartWidget` | `candlestick_chart_widget.dart` |
| `CntTradingViewHeightHelper` | `cnt_tradingview_types.dart:279` |
| `CntStatusText`, `CntDensityListRow`, `CntPagedEmptyState` | `cnt_primitives.dart:548`, `cnt_pagination.dart:11` e `:266` |
| Segundo caminho de busca "Ir para seção" | `app_shell.dart:194` |
| `phase2_capture.dart` | `test/widgetbook/`, grava numa pasta que não existe mais |

A remoção de cada um é confirmada com o responsável na tarefa 8.9, porque alguns podem estar reservados para as ondas 5 e 6 de `ux-experiencia-clara`.
