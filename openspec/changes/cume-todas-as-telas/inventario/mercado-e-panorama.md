# Inventário e lacunas: Mercado e Panorama de mercado

Abreviações de caminho: `P/` = `lib/features/market_news/presentation/pages/`, `W/` = `lib/features/market_news/presentation/widgets/`, `C/` = `lib/core/widgets/`.
"Captura 8.5" = imagem de `openspec/changes/archive/2026-12-28-ds-cume/evidencias/onda8/8.5/`. É evidência de entrega, em 390, 800 ou 1440, e não imagem de referência comparada no CI.

## Superfícies

Nenhuma tela desta área tem imagem em `test/golden`. Só os componentes têm. No Widgetbook, `CatalogSection.mercado` e `noticias` (`lib/widgetbook/catalog_fixtures.dart:143`) são montagens de exemplo, e não as páginas reais.

| Superfície | Rota | Arquivo | Componentes Cnt | Imagem/história | Categoria A |
|---|---|---|---|---|---|
| Mercado, página | `/mercado?symbol=` | `P/live_market_page.dart`, `live_market_page_layout.dart` | `CntDivider`, `CntNotice` | Captura 8.5 em 390, 800 e 1440. Exemplo no Widgetbook | Sim: "Mercado com um só horário e Opções do gráfico" |
| Cabeçalho da cotação | idem | `P/live_market_page_quote.dart` | `CntAssetCell`, `CntRollingNumber`, `CntDelta`, `CntFreshness` (por `QuoteFreshness`), `CntButton`, `CntIconButton`, `CntPending`, `CntRefreshMark` | Captura 8.5 | Sim |
| Busca de ativo, com lista | idem | `P/live_market_page_quote.dart:7` | `CntCombobox` | Golden do componente | Não |
| Faixa de controles | idem | `P/live_market_page_toolbar.dart:48` | `CntSegmentedTabs`, `CntButton`, `CntIconButton`, `CntCount` | Captura 8.5 | Não |
| Selo de atualização | idem | `W/tradingview/cnt_tradingview_types.dart:386` | `CntButton`, `CntTooltip` | Exemplo no Widgetbook | Sim, pelo horário único |
| Leitura da vela (OHLCV) | idem | `P/live_market_page_chart.dart:30` | `CntStatStrip`, `CntMetric`, `CntDelta`, `CntCandleCountdown` | Captura 8.5 | O contador, sim |
| Velas | idem | `W/tradingview/*`, `assets/charts/tv_chart.html` | `CntTradingViewChart` | Sem imagem: nas capturas há só um texto no lugar | Sim: tema das velas |
| Etiqueta de compra sobre a vela | idem | `W/tradingview/cnt_tradingview_chart.dart:206` | `CntElevation`, `CntPurchaseLabel` por `PositionTrades` | Golden da etiqueta | Sim: alfinetes |
| Velas carregando | idem | `P/live_market_page.dart:132` | `CntAreaSkeleton`, `CntBone` | `loading_page_preview.dart` | Não |
| Velas indisponíveis | idem | `P/live_market_page_chart.dart:196` | `CntEmptyState` | Não | Não |
| Série anterior após falha | idem | `P/live_market_page_quote.dart:249` | `CntNotice` | Não | Não |
| Instrução de desenho | idem | `P/live_market_page_layout.dart:54` | `CntNotice` | Não | Não |
| Tela cheia | idem, sem rota própria | `P/live_market_page_chart.dart:247` | Os do cabeçalho, da faixa e da leitura | Não | Não |
| Referências (faixa macro) | idem | `W/live_market_macro_strip.dart` | `CntQuoteTile`, `CntRefreshMark`, `CntNotice` | Captura 8.5 | Não |
| Brasil no exterior | idem | `W/brazil_market_strip.dart` | `CntQuoteTile`, `CntSparkline`, `CntFilterMenu`, `CntPager.compact`, `CntTooltip` | Captura 8.5 | Não |
| Carteira, lista lateral | idem, a partir de 1130 px úteis | `W/live_market_portfolio_chips.dart:105` | `CntQuoteTile.row`, `CntFilterMenu`, `CntFreshness` | Captura 8.5 em 1440 | Não |
| Carteira, chips | idem, abaixo de 1130 px úteis | `W/live_market_portfolio_chips.dart:193` | `CntQuoteTile.chip`, `CntUnderlineTabs` | Captura 8.5 em 390 | Não |
| Carteira vazia | idem | `W/live_market_portfolio_chips.dart:76` | Nenhum: o bloco some | Não | Não |
| Painel Indicadores | painel lateral | `P/live_market_page_panels.dart:27` | `showCntRightDrawer`, `CntPreferenceSwitch`, `CntLegendMarkPainter` | Não | Não |
| Painel Opções do gráfico | painel lateral | `P/live_market_page_panels.dart:71` | `showCntRightDrawer`, `CntSegmentedTabs`, `CntButton`, `CntKeyValueList` | Não | Sim |
| Painel Faixa de referência | painel lateral | `W/live_market_macro_strip.dart:225` | `showCntRightDrawer`, `CntFilterChip`, `CntButton` | Não | Não |
| Panorama, página e abas | `/noticias?tab=` | `P/news_focus_page.dart:335` | `CntUnderlineTabs`, `CntSegmentedTabs`, `CntButton` | Captura 8.5 | Não |
| Notícias | `/noticias` | `P/news_focus_page.dart:470` | `CntSectionCard`, `CntSearchRegion`, `PortfolioFilters`, `CntPagedList`, `CntCardSurface`, `CntDataRow`, `CntBadge`, `CntIconButton` | Captura 8.5 em 390 e 1440 | Não |
| Notícias: carregando, falha, filtro vazio, vazio, atualizando, parcial | idem | `P/news_focus_page.dart:477-546` | `CntAreaSkeleton`, `CntLoadFailure`, `CntEmptyState`, `CntRefreshMark` | Golden do componente | Não |
| Resumo do dia | idem | `lib/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart`, ligado em `lib/app/market_actions.dart:49` | `CntCardSurface` `featured`, `CntBadge`, `CntPopover`, `CntLoadFailure` | Captura 8.5 | Não |
| Boletim Focus | `?tab=focus` | `P/news_focus_page.dart:34` e `:576`, `W/focus_charts.dart` | `CntTableHeader`, `CntDataRow`, `CntChartFrame`, `CntSegmentedTabs` | Captura 8.5 em 1440 | Não |
| Focus: carregando, falha, vazio, dado antigo | idem | `P/news_focus_page.dart:49`, `:581-638` | `CntAreaSkeleton`, `CntLoadFailure`, `CntEmptyState`, `CntRefreshMark` | `loading_page_preview.dart` | Não |
| Indicadores e curva de juros | `?tab=indicadores` | `W/bcb_macro_section.dart` | `CntKpiCard` `inset`, `CntFreshness`, `CntYieldCurveChart`, `CntLoadFailure`, `CntEmptyState` | Captura 8.5 em 1440 | Não |
| Tesouro | `?tab=tesouro` | `W/treasury_flow_tab.dart:107` | `CntUnderlineTabs`, `CntTableHeader`, `CntDataRow`, `CntRecord`, `CntPressable` | Captura 8.5 em 1440 | Não |
| Fluxo na B3 | `?tab=fluxo` | `W/treasury_flow_tab.dart:223` | `CntStatStrip`, `CntMetric`, `CntInvestorFlowChart`, `CntSegmentedTabs` | Captura 8.5 em 390 | Não |
| Calendário | `?tab=calendario` | `P/news_focus_page.dart:668` | `CntPagedList`, `CntDataRow`, `PortfolioFilters`, `CntLoadFailure`, `CntEmptyState` | Captura 8.5 em 390 | Não |
| Painel Detalhes da notícia e do evento | painel lateral | `P/news_focus_page.dart:913` | `showCntRightDrawer`, `CntKeyValueList`, `CntButton` | Não | Não |
| Painel do título do Tesouro | painel lateral | `W/treasury_flow_tab.dart:425` | `showCntRightDrawer`, `CntKeyValueList` | Não | Não |
| Bloco Mercado hoje e notícias | `/`, dentro da Visão geral | `W/market_indices_and_news_row.dart` | `CntSectionCard`, `CntQuoteTile`, `CntLinkCard`, `CntDataRow`, `CntLoadFailure` | Não verificado aqui | A ordem dos blocos da Visão geral, sim |

Registrar e Raio-X abrem a partir daqui (`lib/app/market_actions.dart:75-76`), mas pertencem a outras áreas.
Valores ocultos: esta área mostra dado público. O preço médio já some das velas com valores ocultos.

## Lacunas

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|---|
| ME-01 | Mercado e Panorama, página | largura | TELA | `P/live_market_page_layout.dart:150-155`, `P/news_focus_page.dart:327-331`: rolagem e margem próprias, 24 em toda largura a partir de 768 | Margem de 16, 24 e 32, com troca em 680 e 1440 (`padroes.md` 1.1; `CntPageScaffold.marginFor`) | Usar `CntPageScaffold` no Panorama. No Mercado, ao menos `marginFor`. Ver o risco do `SliverList` em "Largura" |
| ME-02 | Panorama, abas | componente | TELA | `P/news_focus_page.dart:335-366`: abas dentro da coluna, somem ao rolar | Abas presas ao topo, com divisor ao rolar e controles à direita (`padroes.md` 1.3) | Passar abas e "Atualizar" a `tabs` e `controls` de `CntPageScaffold` |
| ME-03 | Mercado, primeira dobra a partir de 768 | hierarquia | TELA | `P/live_market_page_layout.dart:168-174`: referências e Brasil no exterior antes da cotação. Na captura 8.5 de 1440, o preço começa perto de 420 px e as velas, em 655 px | Valor principal, indicadores e depois o gráfico (`padroes.md` 1.2). O celular já faz isso | Depende do responsável (D1) |
| ME-04 | Tela cheia no celular | responsivo | TELA | `P/live_market_page_chart.dart:256-276`: cabeçalho, controles e OHLCV fixos, e as velas ficam com o resto. Pelas medidas da captura 8.5 de 390, sobram cerca de 150 px num aparelho de 844, contra 380 fora da tela cheia. Sem rolagem, com texto ampliado a coluna pode estourar | Tela cheia serve para ampliar o gráfico. Texto a 200% sem corte (`padroes.md` 6) | Em tela cheia abaixo de 768, reduzir o cabeçalho a ativo e preço e tirar a faixa OHLCV de cima das velas. A forma exata é D5 |
| ME-05 | Tela cheia, todas as larguras | hierarquia | TELA | `P/live_market_page_layout.dart:35`: troca só o miolo da página. `lib/core` e `lib/app` não têm tratamento de tela cheia, então cabeçalho, barra lateral e barra inferior continuam | Nenhuma referência define | D5 |
| ME-06 | Tela cheia no celular | estados | TELA | O temporizador vive em `CntIsolatedLiveCountdown`. No celular ele só é montado fora da tela cheia (`P/live_market_page_layout.dart:81-84`). `P/live_market_page_quote.dart:326` só o monta no ramo de computador | Atualizar sem o conteúdo sumir, e selo fiel ao dado (`padroes.md` 2; spec "Selo de atualização fiel ao dado") | Montar o selo também na tela cheia do celular. Hoje a atualização automática para sem aviso |
| ME-07 | Tela cheia, desenho | estados | TELA | O `CntNotice` de instrução está em `P/live_market_page_layout.dart:54-65` e falta em `_buildFullscreenChart` | Dica de desenho em `CntNotice` `sm` (`telas.md` 9) | Extrair a instrução e usar nos dois modos |
| ME-08 | Cabeçalho da cotação | vocabulario | TELA | `P/live_market_page_quote.dart:166` usa `state.displayTicker`, que só tira ".SA" (`presentation/bloc/live_market_bloc.dart:127`). "^BVSP" e "USDBRL=X" saem crus. A causa está no app, e não na simulação | Nome legível no lugar do símbolo (`pendencias.md`, "Título do Mercado"; spec, cenário de símbolos legíveis) | Usar `CntFormat.friendlyTicker` ou `GlobalIndexSpec.shortLabel` só no texto. O símbolo da consulta não muda. Conferir o logotipo |
| ME-09 | Carteira, lista lateral | componente | DS | `C/cnt_quote_tile.dart:138` e `:246-262`: preço em `FittedBox`, preso a 2/5 da linha. Com a coluna de 266 sobram perto de 90 px | Preço em `kpiSm`, igual em todas as linhas (`componentes.md`, `CntQuoteTile`; `pendencias.md`, "Carteira do Mercado") | Em `CntQuoteTile.row`, dar ao preço a largura natural e deixar o nome encurtar. Nova imagem com preço longo |
| ME-10 | Carteira, lista lateral | largura | TELA | `W/live_market_portfolio_chips.dart:39`: 266 fixos em qualquer janela | Coluna lateral de 320 a 392 (`CntPageScaffold.asideMin` e `asideMax`) | Usar a regra do `aside`. O limiar de 1130 da linha 105 precisa ser revisto junto |
| ME-11 | Velas | largura | TELA | `P/live_market_page_chart.dart:177-181`: alturas 380, 460 e 540 escritas na tela. Em 2560, a área passa de 2.000 px de largura com 460 de altura | Nenhuma referência dá a altura das velas. `graficos.md` 2.7 trata dos analíticos | D2. Depois, a altura vira valor nomeado em `CntChartTheme` |
| ME-12 | Carteira, lista lateral | largura | TELA | `W/live_market_portfolio_chips.dart:140`: `maxHeight: 660`, sem relação com a altura das velas | Colunas vizinhas alinhadas (`padroes.md` 1.1) | Derivar da altura do bloco do gráfico |
| ME-13 | Leitura da vela | largura | DS | `P/live_market_page_chart.dart:125-127` e `C/cnt_stat_strip.dart:29`: até sete itens dividem toda a largura. Em 2560, cada um passa de 280 px para um valor de 60 a 80 | Faixa compacta (`graficos.md` 6.4) | D3: teto de largura por item em `CntStatStrip` |
| ME-14 | Referências | largura | TELA | `W/live_market_macro_strip.dart:213-218`: cinco telhas em `Expanded`, perto de 500 px cada em 2560 | Telha com mínimo de 168 e sem máximo definido (`componentes.md`) | Tratar junto de D3 |
| ME-15 | Brasil no exterior | largura | TELA | `W/brazil_market_strip.dart:44-50`: no máximo quatro por página. Setores tem dez itens | Ocupar a largura (pedido novo) | Somar colunas enquanto cada telha tiver `CntQuoteTile.minWidth`. A paginação some quando tudo cabe |
| ME-16 | Brasil no exterior | responsivo | TELA | `W/brazil_market_strip.dart:44-51`: o limiar não divide pela escala de texto, ao contrário das vizinhas. Com 276 px, duas colunas dão 134 cada | Mínimo de 168. Limiar dividido pela escala (`tokens.md`, pontos de quebra) | Calcular as colunas pelo mínimo e pela escala. Resolve junto com ME-15 |
| ME-17 | Mercado, números e datas | vocabulario | TELA | `P/live_market_page_chart.dart:54-55` e `:97`, `P/live_market_page.dart:60-61`, `W/tradingview/cnt_tradingview_types.dart:272-273`, `bloc/brazil_reference.dart:11`, `AppFormatters` em `W/treasury_flow_tab.dart:451`, `:468`, `:503-504`, `W/bcb_macro_section.dart:86` e `P/live_market_page_quote.dart:135` | `CntFormat` é o único lugar que formata (`padroes.md` 4.1) | Levar para `CntFormat`, com o mesmo texto de saída. Falta lá a contagem curta do volume |
| ME-18 | Velas, roda do mouse | a11y | DS | `assets/charts/tv_chart.html` não define `handleScroll` nem `handleScale`: vale o padrão da biblioteca, e a roda amplia | A página continua rolando (`pendencias.md`, "Roda do mouse") | D4. A página do gráfico é Categoria A em cor e controles |
| ME-19 | Velas, leitor de tela | a11y | DS | `W/tradingview/cnt_tradingview_chart.dart:122-201`: só a etiqueta de compra tem `Semantics`. `cnt_tradingview_chart_web.dart:77-84` cria o `iframe` sem título | Resumo em uma frase (`graficos.md` 2.9). `acessibilidade.md` já registra que o quadro não tem leitura | `Semantics` do Flutter em volta, com ativo, período, primeira e última vela, máxima e mínima. Título no `iframe`. A página do gráfico não muda |
| ME-20 | Velas com leitor de tela, na Web | a11y | DS | `pendencias.md` e `acessibilidade.md`, "Falha conhecida": o ponteiro não chega ao quadro. Não reproduzido aqui | Cursor e etiquetas respondem ao mouse | Investigar com ME-19. Sem correção conhecida |
| ME-21 | Carteira carregando | estados | TELA | `W/live_market_portfolio_chips.dart:61-76`: não lê `status`. Carteira ainda em leitura parece carteira vazia, e a coluna surge depois, encolhendo o gráfico | Esqueleto na primeira carga (`padroes.md` 2) | Reservar a coluna com esqueleto enquanto a leitura não termina |
| ME-22 | Mercado e Panorama sem conexão | estados | DS | Busca por "Sem conexão" e "offline" em `lib/core/widgets` e `lib/app`: só comentários. Cada bloco mostra a própria falha | `CntNotice` no topo do conteúdo, com o cache à vista (`padroes.md` 2) | Estado único do sistema, na onda 1. Não criar um por tela |
| ME-23 | Painel Faixa de referência | token | TELA | `W/live_market_macro_strip.dart:241`: `runSpacing: 8` | Espaço da escala | `CntSpace.x2`. O verificador não acusa `runSpacing` |
| ME-24 | Detalhes da notícia | vocabulario | TELA | `P/news_focus_page.dart:1002`: códigos sem `friendlyTicker`, embora o selo da linha 1062 use | Símbolos legíveis (spec, cenário de formatação limpa) | Aplicar `CntFormat.friendlyTicker` |
| ME-25 | Fontes de Focus, Tesouro e Fluxo | vocabulario | TELA | `W/dados_de_mercado_widgets.dart:35-37`: "Snapshot Local (Dump .jsonl.zip)", "Dados de Mercado API", "Dados Abertos Gov.BR (BCB / Tesouro)" | Texto sem código técnico (`padroes.md` 4.2) | D7: nomes novos. A chave da API não muda |
| ME-26 | Calendário, tipo do evento | vocabulario | TELA | `P/news_focus_page.dart:769` e `:807` mostram a chave "Datas-Com" | Só a primeira palavra em maiúscula (`padroes.md` 4.2) | Mapa de exibição ("Data-com"). A chave do filtro em `lib/shared/portfolio/portfolio_filters.dart:92` não muda |
| ME-27 | Focus, frase de instrução | token | TELA | `P/news_focus_page.dart:624` e `:636`: `Text` sem estilo. Na captura 8.5, o entreletra difere do resto | Todo texto por `context.cntText` | Usar `t.body` com `textSecondary` |
| ME-28 | Focus, títulos dos gráficos | componente | TELA | `W/focus_charts.dart:103`: `heading()` feito à mão | `CntSectionCard` o substitui (`componentes.md`, `CntSectionCard`) | Usar `CntSectionCard` `embedded`, com os anos em `action` |
| ME-29 | Focus, célula sem dado | a11y | TELA | `P/news_focus_page.dart:86`: travessão em `bodyStrong`, sem rótulo de leitura | Travessão em `textTertiary` (`componentes.md`, `CntAmount`) | Mesma forma de `C/cnt_quote_tile.dart:311-315` |
| ME-30 | Fluxo, totais | hierarquia | TELA | `W/treasury_flow_tab.dart:346-350`: verde para entrada e vermelho para saída | Entrar ou sair não é ganho nem perda: a cor é a do tipo de investidor (`graficos.md` 3.10) | Retirar `valueTone`. O sinal já dá a direção |
| ME-31 | Fluxo, totais e gráfico | vocabulario | DS | `W/treasury_flow_tab.dart:320-322` e `:338`: "Estrangeiro", uma casa. `CntInvestorFlowChart` em `C/cnt_analytical_charts.dart`: "Estrangeiros", duas casas. O título repete "(R$ milhões)" na linha 226 | O mesmo dado, um só nome e formato (`padroes.md` 4.1) | Um formato e um nome nos dois. Tirar a unidade do título |
| ME-32 | Tesouro, tabela | componente | TELA | `W/treasury_flow_tab.dart:195-219`: todas as linhas numa `Column`, com cabeçalho que não prende | Cabeçalho fixo com mais de 12 linhas (`componentes.md`, tabela). Lista sob demanda (AGENTS.md 4.6) | `CntPagedList` com `header`, que já faz os dois |
| ME-33 | Notícias | largura | TELA | `P/news_focus_page.dart:373-383` e `:1040-1081`: uma coluna. Em 2560, o ícone de saída fica a mais de 2.000 px do título | Divisões 8 + 4 e 7 + 5 (`padroes.md` 1.1) | D6: manchetes em 8 e Resumo do dia em 4, com as manchetes primeiro na ordem de leitura |
| ME-34 | Resumo do dia | largura | TELA | `ai_market_briefing_card.dart:181`, `:224` e `:240`: prosa na largura do card | Texto corrido até 680 (`CntSize.readingMax`) | `CntReadingWidth` nos parágrafos. Com 8 + 4 o limite atua pouco, mas continua valendo |
| ME-35 | Focus, indicadores e fluxo | largura | TELA | `W/focus_charts.dart:86` fixa 240. `CntChartTheme.heightWide` é 320 para qualquer largura a partir de 720 (`lib/core/theme/cnt_chart_theme.dart:126-137`). Em 2560, a curva fica perto de 8:1 | Altura de 300 a 340 a partir de 720 (`graficos.md` 2.7) e 240 no Focus (3.11) | Dividir a largura em vez de esticar: ver "Largura" |
| ME-36 | Calendário | largura | TELA | `P/news_focus_page.dart:754-825`: uma coluna, com a seta na margem oposta | Nenhuma referência define | D6 |
| ME-37 | Resumo do dia | estados | TELA | `ai_market_briefing_card.dart:51-58`: a chave do bloco leva carteira, resumo e manchetes. Se um deles muda, o resumo gerado some e é preciso pedir de novo | Atualizar sem o conteúdo sumir (`padroes.md` 2) | D8: manter o texto com a hora e o aviso de que os dados mudaram, só para o mesmo titular |
| ME-38 | Bloco Mercado hoje e notícias | largura | TELA | `W/market_indices_and_news_row.dart:118-121`: `flexes: [5, 7]` | A divisão 5:7 migra para 8 + 4 ou 7 + 5 (`padroes.md` 1.1) | Decidir na onda da Visão geral. O arquivo é desta área e pede um só dono |
| ME-39 | Catálogo | componente | DS | `lib/widgetbook/catalog_fixtures.dart:740`: o Mercado do catálogo é feito de `Text` com números escritos | Grupo Telas com as composições em 390, 768, 1200 e 1440 (`padroes.md` 7) | Histórias das páginas reais, com os dados de `test/widgetbook/onda8_mercado_capture.dart`, e imagens de tela |

Contagem: 39 lacunas.

| Classe | Itens | Total |
|---|---|---|
| largura | ME-01, 10, 11, 12, 13, 14, 15, 33, 34, 35, 36, 38 | 12 |
| vocabulario | ME-08, 17, 24, 25, 26, 31 | 6 |
| componente | ME-02, 09, 28, 32, 39 | 5 |
| estados | ME-06, 07, 21, 22, 37 | 5 |
| a11y | ME-18, 19, 20, 29 | 4 |
| hierarquia | ME-03, 05, 30 | 3 |
| responsivo | ME-04, 16 | 2 |
| token | ME-23, 27 | 2 |
| movimento | nenhuma | 0 |

Origem DS: ME-09, 13, 18, 19, 20, 22, 31 e 39 (8). As outras 31 são de TELA.

## Largura acima de 1440

As duas páginas não usam `CntPageScaffold`. Por isso **já ocupam 100% da largura**, e retirar `contentMax` não muda nada nelas. O trabalho aqui é refluir.

| Tela | Estica bem | Precisa refluir | Precisa de decisão |
|---|---|---|---|
| Mercado | Busca, faixa de controles, velas na horizontal | Brasil no exterior: de 4 para mais colunas, pelo mínimo de 168. Carteira: de 266 para a faixa de 320 a 392 | Altura das velas (D2). Largura máxima de OHLCV e referências (D3) |
| Notícias | Linhas com título à esquerda | De uma coluna para 8 + 4, com o Resumo do dia ao lado. Prosa em 680 | O ponto de quebra (D6) |
| Boletim Focus | Tabela de anos, com colunas proporcionais | Tabela e dois gráficos: hoje os gráficos ficam lado a lado a partir de 1160 px úteis. Acima de 1440, a tabela pode ficar em 4 e os gráficos em 8 | Aceitar a divisão (D6) |
| Indicadores | Quatro taxas numa linha | Taxas em 4, em duas colunas, e curva em 8, no lugar da curva na largura toda | Idem |
| Tesouro | Tabela com colunas proporcionais | Nada obrigatório | Nenhuma |
| Fluxo na B3 | Barras: mais largura melhora a leitura de 30 pregões | Totais em 4, empilhados, e gráfico em 8 | Idem |
| Calendário | Linhas | Nada sem decisão | Uma ou duas colunas (D6) |
| Painéis laterais | Seguem `showCntRightDrawer`, de 560 a 960 | Nada | Nenhuma |

Cuidado técnico: sem `aside`, `CntPageScaffold` monta as seções num `SliverList` (`C/cnt_page_scaffold.dart:188-194`), que descarta o que sai da tela. No Mercado isso pode destruir e recriar o quadro das velas ao rolar, com perda de ampliação. Com `aside`, ele usa `SliverToBoxAdapter` e não há esse risco. As telhas de Brasil no exterior também têm um bloco cada, criado ao montar.

## Arquivos que a onda tocaria

Em `lib/`:
- `features/market_news/presentation/pages/live_market_page.dart`, `_layout`, `_chart`, `_quote`, `_toolbar`
- `features/market_news/presentation/pages/news_focus_page.dart` (1.091 linhas: convém separar por aba antes de mudar)
- `features/market_news/presentation/widgets/`: `live_market_macro_strip.dart`, `brazil_market_strip.dart`, `live_market_portfolio_chips.dart`, `focus_charts.dart`, `bcb_macro_section.dart`, `treasury_flow_tab.dart`, `dados_de_mercado_widgets.dart`
- `features/market_news/presentation/widgets/tradingview/`: `cnt_tradingview_chart.dart`, `cnt_tradingview_chart_web.dart`, `cnt_tradingview_types.dart`
- `features/market_news/presentation/bloc/brazil_reference.dart` (só formato)
- `features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart` (combinar com a área de IA)

Na onda 1, por serem do sistema:
- `core/widgets/cnt_quote_tile.dart`, `core/widgets/cnt_stat_strip.dart`, `core/widgets/cnt_analytical_charts.dart`, `core/utils/cnt_format.dart`, `core/theme/cnt_chart_theme.dart` e o estado sem conexão

Fora desta onda: `market_indices_and_news_row.dart` (Visão geral). `assets/charts/tv_chart.html` só entra se D4 pedir.

Testes que cobrem a área e podem mudar:
- `test/features/market_quote_strip_test.dart`
- `test/features/market_news/live_market_start_and_mobile_chart_test.dart`
- `test/features/market_news/loading_layouts_test.dart`
- `test/features/market_news/investor_flow_bdi_test.dart`
- `test/features/market_news/refresh_activity_test.dart`
- `test/features/market_news/tradingview_mobile_lifecycle_test.dart` e `tradingview_theme_test.dart`
- `test/tradingview_web_lifecycle_test.dart`
- `test/features/market_news_focus_treasury_calendar_test.dart` (procura o texto "Datas-Com")
- `test/features/layout/news_selic_raiox_drawer_test.dart` (manchetes antes do resumo)
- `test/features/ux_market_planning_wave_test.dart` (Resumo do dia)
- `test/features/ux_phase_1_surfaces_test.dart` e `ux_honest_states_test.dart`
- `test/golden/dados/cnt_quote_tile`, `test/golden/dados/cnt_stat_strip`, `test/golden/graficos/cnt_investor_flow_chart`

Testes novos:
- Mercado e as seis seções do Panorama em 390, 768, 1200, 1440, 1920 e 2560
- Tela cheia no celular: altura das velas, atualização automática e texto a 200%
- Título legível para "^BVSP" e "USDBRL=X", com a consulta no símbolo original
- Carteira carregando sem salto
- Resumo em `Semantics` das velas

## Decisões do responsável

| # | Pergunta | Opções | Recomendação |
|---|---|---|---|
| D1 | No computador, a cotação vem antes das referências? A tela está em Categoria A | (a) manter. (b) cotação, velas e carteira primeiro, referências depois, como no celular. (c) só Brasil no exterior desce | (c): preserva a faixa de índices no topo e sobe o gráfico cerca de 170 px, pela captura 8.5 |
| D2 | Que altura as velas têm em telas grandes? | (a) manter 460 e 540. (b) acompanhar a altura da janela, com mínimo de 460. (c) proporção fixa | (b). O máximo precisa ser dado pelo responsável |
| D3 | OHLCV e referências esticam sem limite? | (a) sim. (b) teto por item, alinhado à esquerda | (b). A largura do teto precisa ser dada pelo responsável |
| D4 | O que a roda do mouse faz sobre as velas? | (a) amplia, como hoje. (b) rola a página, e Ctrl com a roda amplia. (c) amplia só em tela cheia | (b), no Mercado e no Raio-X |
| D5 | O que é "tela cheia"? | (a) o miolo da página, como hoje. (b) cobrir também a moldura | (b), com OHLCV fora de cima das velas no celular |
| D6 | Como o Panorama usa a largura, e a partir de quanto? | (a) uma coluna. (b) 8 + 4 a partir de 1200. (c) 8 + 4 só acima de 1440. Calendário em uma ou duas colunas | (b), pelo ponto de quebra que `aside` já usa. Calendário em uma coluna |
| D7 | Como chamar as fontes técnicas? | Texto do responsável para `dump`, `dadosdemercado_api` e `bcb_public` | "Cópia local", "Dados de Mercado" e "Banco Central e Tesouro Nacional", se corresponderem à origem real |
| D8 | O Resumo do dia some quando a carteira ou as manchetes mudam. É intencional? | (a) sim. (b) manter com hora e aviso | (b), só para o mesmo titular |
| D9 | A lista lateral da carteira mostra preço, e a spec "Carteira filtrável no Mercado ao Vivo" pede só código e variação | (a) atualizar a spec. (b) tirar o preço | (a). O requisito entraria como MODIFIED. Já constava como "Confirmar" no PR 8.5 |

Já pendente em `pendencias.md` e não reaberto aqui: preço em reais sem "R$" no cabeçalho e entrada da tela cheia só na faixa de controles.

## Não verificado

- Nada foi executado: nem app, nem testes. As larguras de 1920 e 2560 foram deduzidas do código. Não há captura nelas.
- As capturas 8.5 são de 28/12/2026. A largura da moldura não aparece nelas: a página foi montada sozinha.
- A sobra de 150 px na tela cheia do celular é conta feita sobre a captura de 390, e não medida.
- Se Esc sai da tela cheia quando o foco está dentro do `iframe`.
- Roda do mouse e ponteiro com leitor de tela: vêm de `pendencias.md` e `acessibilidade.md`.
- Se a API real devolve "^BVSP" com outro nome. O título não usa o nome da série, então o defeito vale nos dois casos.
- Densidade compacta, alto contraste e contraste de cor nas telas montadas.
- Quantos títulos o Tesouro devolve de verdade, e portanto se passa de 12 linhas.
- Android e iOS reais.
