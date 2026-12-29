# Inventário e lacunas: design system

Lido em 29/12/2026, no ramo `docs/cume-todas-as-telas`. Nada foi executado no Flutter: o comportamento em 1920 e 2560 vem da leitura do código e de conta, não de captura. Caminhos sem pasta são de `lib/core/widgets`.

Verificadores, como rodaram hoje:

| Verificador | Resultado |
|---|---|
| `catalog_check.cjs` | 191 componentes, 151 histórias, 302 imagens, 12 exceções. Passa |
| `literals_check.cjs` | 67 literais. Passa |
| `material_check.cjs` | Zero em tudo |

## 1. Tokens

### Divergências de valor (só registro: vale o código)

A comparação automática entre `ref/ds/tokens.json` e `openspec/contracts/design-tokens.json` cobriu cor nos quatro temas, dados, tipografia, espaço, raio, traço, tamanho, faixa, opacidade, duração e densidade. Não há divergência. Curvas, sombras, camadas e medidas de gráfico foram conferidas à vista e também batem.

A divergência está nas pranchas:

| # | Item | Classe | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|
| DS-R1 | `negative` no escuro | token | Contrato: `#FF7686` | `#FC7182`, em `Fundamentos` e em outras dez pranchas | Nenhuma. Vale o código |
| DS-R2 | `chrome` no claro | token | Contrato: `#E7E7EC` | `#EFF0F4`, em `Fundamentos` | Nenhuma. Vale o código |
| DS-R3 | Passos 1 e 6 de `gainLoss` no escuro | token | Contrato: `#FF7686` e `#288B63` | `#FC7182` e `#248860` | Nenhuma. Vale o código |

### Papéis que faltam

A direção não usa papel de cor, fonte, espaço, raio, traço ou duração que o tema não tenha. O que falta vem do pedido de largura e do movimento:

| # | Item | Classe | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|
| DS-01 | `contentMax` deixa de ter uso | largura | `cnt_tokens.dart:144`, `token_tables.dart:156`, `design-tokens.json:713` | Pedido novo: 100% da largura útil | Retirar do tema e do contrato, e republicar com `publish_tokens.dart`. Ver decisão 1 |
| DS-02 | Nada descreve a janela acima de 1441 | largura | `cnt_tokens.dart:154`: `wide(1441)` é a última faixa | Nenhuma referência define outra faixa | Não criar número. Refluir pela largura da área. Ver decisão 2 |
| DS-03 | A margem muda em 1440 e a faixa `wide`, em 1441 | token | `cnt_page_scaffold.dart:52-56` e `cnt_tokens.dart:154` | `padroes.md` 1.1: "A partir de 1440" | Registrar. Alinhar só se a onda mexer em `CntBreakpoint` |
| DS-04 | Curvas escritas fora de `CntMotion` | movimento | Ver seção 6 | `Movimento`: a curva do logotipo é própria e está escrita na prancha | Nomear as duas curvas próprias. Ver seção 6 |

## 2. Componentes

### O que as pranchas mostram e o sistema não tem

Quase tudo o que `Componentes`, `Graficos` e `Assinatura` desenham existe em `lib/core/widgets`. As exceções:

| # | Item | Classe | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|
| DS-05 | Barra de comandos sem história nem imagem | componente | `CntCommandBar` vive em `lib/app/cnt_command_bar.dart`. O verificador só lê `lib/core/widgets` | `componentes.md`, "Barra de comandos" (família Navegação) | História e duas imagens. Decidir se o verificador passa a ler `lib/app`. Ver decisão 8 |
| DS-06 | Gráfico de velas sem história | componente | `CntTradingViewChart` vive em `features/market_news/presentation/widgets/tradingview/` | `RaioPreco` e `graficos.md` | Registrar como fora do catálogo: é uma página web dentro do app, e a imagem de teste não a desenha |
| DS-07 | Grade que reflui pela largura | componente | `JourneyTopsTab.columnsFor` (`journey_tops_tab.dart:36`) faz a conta na tela. `CntMetricGrid` só serve a indicador (mínimo de 98) | Pedido novo de largura | Componente novo, com largura mínima de item declarada por quem usa. Ver seção 4 |
| DS-08 | Aviso de "sem conexão" | estados | Ver seção 5 | `padroes.md` 2 | Ver seção 5 |

### Exceções do catálogo

As doze estão em `tool/design/catalog_check.cjs`. O script exige um motivo para cada uma:

| Componente | Motivo escrito no script |
|---|---|
| `CntBonePulse` | Só distribui a opacidade dos esqueletos |
| `CntEntrance` | Só anima a entrada do que recebe |
| `CntLoadingHost` | Reserva o trilho. O desenho é o de `CntTopProgress` |
| `CntLoadingLoop` | Relógio das animações de carga |
| `CntModalEscape` | Atalho de teclado |
| `CntRefreshMark` | Sinal de carga sem tamanho |
| `CntTapTarget` | Área de toque. Quem usa desenha o controle |
| `CntSearchRegion` | Mantém a rolagem durante a busca |
| `CntTermText` | Conteúdo de texto do balão de `CntTermHelp` |
| `CntWebRefresh` | Gesto de atualizar |
| `showCntTermHelp` | Conteúdo de texto em `showCntRightDrawer` |
| `showCntTermsHelp` | Conteúdo de texto em `showCntRightDrawer` |

Fora delas, todo `Cnt*` público de `lib/core/widgets` tem história e as duas imagens.

### Padrões e telas no catálogo

O catálogo (`widgetbook/main.dart`) já tem os cinco grupos de `padroes.md` 7. O grupo Padrões cobre os seis itens pedidos.

| # | Item | Classe | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|
| DS-09 | "Primeira dobra" mostra o protótipo da direção, e não os componentes do produto | componente | `widgetbook/main.dart:238` usa `DirecaoCume`, com tema próprio | `padroes.md` 7: o catálogo lê o tema | Refazer com `CntPageScaffold`, `CntMetric.hero`, `CntStatStrip` e `CntSummitChart` |
| DS-10 | As "Telas" são montagens à parte, e não as páginas reais | componente | `_CatalogSectionBody`, em `catalog_fixtures.dart:233` | `padroes.md` 7: composições de `telas.md` com dados fictícios | Atualizar a montagem de cada área na onda dela |
| DS-11 | Nenhuma tela tem imagem de referência | componente | `test/golden` só tem as pranchas, a 800 px (`stories_golden_test.dart`) | `padroes.md` 8 só exige imagem de Componentes e Gráficos | Ver decisão 9 |
| DS-12 | O seletor de largura para em 1440 | largura | `ViewportAddon`, em `widgetbook/main.dart`: 320 a 1440 | Pedido novo | Acrescentar 1920 e 2560 |
| DS-13 | As telas só têm três estados | estados | `_screenStates`: populado, vazio e privacidade | `padroes.md` 2 | Os outros existem em "Estados de página", só para Explorar. Falta "sem conexão" nos dois |
| DS-14 | Exemplos do catálogo usam botão e campo do Material | componente | `design_system_preview.dart` (`FilledButton`, `OutlinedButton`, `TextField`). O verificador só lê `lib/features` | `padroes.md` 9 | Trocar por `CntButton` e `CntTextField` |

## 3. Literais

40 dos 67 estão no protótipo da direção, 13 no PDF do imposto e 14 no resto.

### Protótipo da direção (40)

| Arquivo em `lib/widgetbook` | Regra | Linhas |
|---|---|---|
| `direcao_cume.dart` | fontSize (2) | 547, 872 |
| `direcao_cume.dart` | color (2) | 1126, 1134 |
| `direcao_cume.dart` | edgeInsets (2) | 323, 942 |
| `direcao_cume.dart` | sizedBox (3) | 387, 458, 1193 |
| `direcao_cume.dart` | iconSize (6) | 303, 328, 500, 602, 842, 1176 |
| `direcao_cume_chart.dart` | radius (1) | 502 |
| `direcao_cume_chart.dart` | alpha (5) | 255, 332, 333, 475, 482 |
| `direcao_cume_chart.dart` | sizedBox (1) | 105 |
| `direcao_cume_theme.dart` | color (18) | 44 a 52 e 55 a 63 |

Pode ser removido: nenhuma tela do produto o usa. Quem o referencia:

- `widgetbook/main.dart:238`, na página "Primeira dobra" (DS-09).
- `test/widgetbook/direcao_cume_test.dart` e `test/widgetbook/direcao_cume_capture.dart`, que saem junto.
- `docs/design-system/pendencias.md:120`, na tarefa 9 da `marca-travessia`, que perde o objeto.
- Textos arquivados da `ds-cume` e da `marca-travessia`. Ficam como estão.

O protótipo compara as cores antigas com as novas e a moldura grafite com a clara. As duas escolhas já foram feitas.

### PDF do imposto (13)

`lib/features/explore_fire_tax/presentation/pages/tax_document.dart`:

| Regra | Linhas |
|---|---|
| fontSize (3) | 81, 189, 745 |
| radius (2) | 242, 733 |
| edgeInsets (8) | 88, 96, 106, 108, 127, 180, 729, 730 |

São medidas de papel, em pontos, com o pacote `pdf`. Os tokens da tela não descrevem uma folha. A regra `fontSize` conta qualquer `fontSize:`, mesmo com constante, e por isso não zera só com nomes. O caminho é isentar o arquivo no verificador, com o motivo escrito. Ver decisão 5.

### Resto (14)

| Regra | Arquivo e linha | Pode zerar? | Como |
|---|---|---|---|
| fontSize | `cnt_pin_chart.dart:82` | Sim | O texto fica em 12 px em toda largura. Ler o `caption` de computador por `CntTheme.textStylesFor`, como `CntDataGrid.style` já faz |
| radius | `cnt_chart_plot.dart:1025` | Sim | O valor já vem de `CntChartTheme.barRadius`. Usar `CntRadius.all(valor).topLeft` |
| edgeInsets | `cnt_stat_strip.dart:45` | Sim | Falso positivo: o `1` é de `columns - 1`. Calcular as condições antes |
| sizedBox | `cnt_area_skeleton.dart:224` | Sim | Alturas 18 e 22: constantes com nome no componente |
| sizedBox | `cnt_quote_tile.dart:167` | Sim | 56 por 20 é `CntSparklineSize.table` |
| sizedBox | `cnt_slider_field.dart:117` | Sim | 120: constante com nome no componente |
| duration | `lib/core/network/dio_client.dart:363` | Só com isenção | Espera entre tentativas de rede. Não é movimento |
| duration | `lib/core/presentation/bloc/market_search_bloc.dart:78` | Sim, com decisão | 350 ms. `CntMotion.debounce` é 300. Ver decisão 6 |
| duration | `features/market_news/presentation/widgets/quote_freshness.dart:51` | Só com isenção | Folga de 1 ms para a cotação vencer. Não é movimento |
| sizedBox | `lib/widgetbook/catalog_fixtures.dart:1034` | Sim | 220: constante com nome, ou sai com a revisão da montagem |
| sizedBox | `lib/widgetbook/chart_gallery.dart:573` | Sim | 132: constante com nome |
| sizedBox | `lib/widgetbook/loading_page_preview.dart:48` | Sim | 360: constante com nome |
| sizedBox | `lib/widgetbook/skeleton_preview.dart:100` | Sim | 256: constante com nome |
| sizedBox | `lib/widgetbook/skeleton_preview.dart:202` | Sim | Alturas 18 e 22: as mesmas constantes de `cnt_area_skeleton.dart` |

Conta: remover o protótipo leva a 27. Isentar o PDF, a 14. Os outros ajustes levam a zero, com duas isenções de tempo.

## 4. Largura

### De onde vem a faixa vazia

O teto está num só lugar: `cnt_page_scaffold.dart:92`. O conteúdo útil é a janela menos a moldura (252 aberta, 76 recolhida) e menos 64 de margem. O teto de 1680 só age acima destas janelas:

| Moldura | O teto começa a agir | Sobra em 1920 | Sobra em 2560 |
|---|---|---|---|
| Barra aberta | 1996 | 0 | 564 |
| Barra recolhida | 1820 | 100 | 740 |

Quatro telas não usam `CntPageScaffold` e já ocupam tudo: Meus ativos (`assets_page.dart:276`), Mercado (`live_market_page_layout.dart:150`), Notícias (`news_focus_page.dart:327`) e Simulador FIRE (`fire_simulator_page.dart:323`). As três últimas usam margem de 24 em janelas largas, e não 32. Para elas, o trabalho é refluir e acertar a margem, não tirar o teto.

O teto aparece também em:

| Onde | O que muda |
|---|---|
| `openspec/contracts/design-tokens.json:713` | Está no contrato publicado. Sai com a republicação |
| `test/core/widgets/cnt_page_scaffold_test.dart:38` | Espera `contentMax` numa janela de 2200. Passa a esperar 2136 |
| `test/features/journey/presentation/journey_tops_test.dart:202` | Usa 1680 como dado de entrada. Não quebra, mas deixa de representar uma janela de 2560 |
| `docs/design-system/padroes.md:15`, `componentes.md:578`, `tokens.md:340` | Texto a corrigir |
| `lib/widgetbook/stories/surface_stories.dart` | A regra da história diz "largura máxima" |

Nenhuma especificação em `openspec/specs` cita 1680 ou `contentMax`.

### Componente por componente

Largura útil sem o teto, com a barra aberta: 1604 em 1920 e 2244 em 2560.

| # | Item | Classe | Evidência | Sem o teto, em 1920 e 2560 | Correção proposta |
|---|---|---|---|---|---|
| DS-15 | `CntPageScaffold`, corpo | largura | `cnt_page_scaffold.dart:92` e `:174` | Uma coluna só. Em 2560, cada seção vai a 2244, ou a 1820 com coluna lateral | Tirar o teto. O corpo aceita seções lado a lado quando cada uma tem a largura mínima que declarou |
| DS-16 | `CntPageScaffold`, coluna lateral | largura | `asideMin` 320 e `asideMax` 392, `:50` e `:203` | Para em 392 a partir de 1352 de conteúdo. Em 2560 é 17% da área | Ver decisão 3 |
| DS-17 | `CntReadingWidth` | largura | `:242`, 680 | Correto: prosa não estica | Nenhuma. Conferir se toda prosa o usa |
| DS-18 | `CntEqualHeightRow` | largura | `cnt_primitives.dart:782` | Divide a largura pelos filhos que recebe. Não muda de coluna | Manter simples. A grade nova (DS-07) decide as colunas e usa esta linha por dentro |
| DS-19 | `CntStatStrip` | largura | `cnt_stat_strip.dart:29` | Uma linha quando cabe, sem máximo. Quatro indicadores ficam com 561 cada em 2560 | Aceitar um máximo por item e alinhar à esquerda, ou pôr a faixa ao lado do valor principal. O número é pergunta |
| DS-20 | `CntMetricGrid` | largura | `cnt_table.dart:365` | Nunca passa do número de filhos: espalha igual à faixa | A mesma regra de DS-19 |
| DS-21 | `CntDataGrid` | largura | `cnt_data_grid.dart:298` | Estica bem: a primeira coluna vai a 360, a sobra se divide entre as outras e colunas escondidas voltam | Nenhuma |
| DS-22 | `CntRecord` e `CntDataRow` | largura | `cnt_table.dart:345` | Nome à esquerda e valor à direita, na proporção 3 para 2. Em 2244, o olho atravessa a tela | Refluir a lista em colunas com a grade nova, ou virar tabela. Escolha de cada tela |
| DS-23 | `CntKeyValue` | largura | `cnt_key_value.dart:95` | O mesmo vão. A variante com linha pontilhada ajuda | Pôr o grupo em colunas com a grade nova |
| DS-24 | `CntChartFrame` | largura | `cnt_chart_theme.dart:132`: altura de 320 a partir de 720 de área | Em 2244 por 320, a proporção é de 7 para 1. Com o teto era de 5,25 | Primeiro, gráficos lado a lado. Um degrau de altura a mais é pergunta. Ver decisão 4 |
| DS-25 | `CntJourneyChart` | largura | `cnt_journey_chart.dart:69`: 440 a partir de 1200 de janela | 5,1 para 1 em 2244 | Conferir na onda da Travessia. Usa a janela, e não a área |
| DS-26 | Gráficos de coluna | largura | `barMaxWidth` 28 e, na cascata, `_maxBar` 72 | Barras finas com vãos grandes: 12 meses em 2244 dão faixas de cerca de 180 para barras de 28 | Não alargar a barra. Limitar a largura do cartão pela grade |
| DS-27 | `CntSmallMultiples` | largura | `cnt_small_multiples.dart:78`: até 3 colunas, 120 de altura | Três quadros de cerca de 730 por 120 | Permitir seis colunas quando couberem: são seis medidas e a largura mínima (208) já existe |
| DS-28 | `CntTreemap` | largura | `cnt_treemap.dart:183`, usa `heightFor` | Área achatada: mais células estreitas na altura | Segue a decisão 4 |
| DS-29 | `CntCorrelationMatrix` | largura | `_maxCell` 64, `:58` | Fica à esquerda e deixa o resto do cartão vazio | Cartão ao lado de outro, ou lista e matriz juntas |
| DS-30 | `CntHeatGrid` e `CntReturnsTable` | largura | `cnt_heat_grid.dart:161`, `cnt_returns_table.dart:125` | Esticam: a célula alarga e a altura não muda | Nenhuma |
| DS-31 | `CntYearRings` e `CntMeter` | largura | `maxSize` 380 e `size` fixo | Não crescem. Sobra espaço em volta | Nenhuma no componente. A tela põe a leitura ao lado |
| DS-32 | `CntRangeBar`, `CntDriftChart`, `CntContribution`, `CntPeriodReturns` e `CntMonthStrip` | largura | Usam a largura toda | Barras muito compridas, com o rótulo longe da ponta | Limitar pelo cartão, com a grade |
| DS-33 | `showCntRightDrawer` | largura | `app_theme.dart:26`: metade da janela, de 560 a 960 | 960 nas duas. Em 2560 é 37,5% da janela | Fora do pedido, que fala da área útil. Ver decisão 7 |
| DS-34 | Painel da Tabela | largura | `CntSize.benchPanel` 480 | 480 sempre. A tabela fica com a sobra | Nenhuma: `lentes.md` fixa 480 |
| DS-35 | Diálogos e folhas | largura | `dialog` 440, `dialogWide` 580, folha até 768 | Não mudam | Nenhuma. Uma decisão curta não ganha com largura |
| DS-36 | `CntEmptyState` e `CntEmptyPortfolioState` | largura | Máximo de 440, e de 600 ou 1040 | Ficam centrados | Nenhuma |

### O que muda no sistema para nenhuma tela escrever regra própria

1. `CntPageScaffold` perde o teto.
2. Entra a grade que reflui (DS-07). Quem usa declara a largura mínima do item e, se quiser, o máximo de colunas. A grade mede a área, e não a janela: com painel aberto ou barra recolhida ela acerta sozinha.
3. O corpo do `CntPageScaffold` usa essa grade para pôr seções lado a lado.
4. `CntStatStrip` e `CntMetricGrid` ganham um máximo por item.
5. `CntSmallMultiples` passa a aceitar seis colunas.
6. `JourneyTopsTab.columnsFor` passa a usar a grade, na onda da Travessia.

### Larguras conferidas hoje

| Conferência | Larguras |
|---|---|
| Imagens de referência | 800 |
| Histórias sem imagem (`story_boards_test.dart`) | 390 a 200% e 1200 compacta em alto contraste |
| Telas do catálogo (`catalog_section_states_test.dart`) | 1200 |
| História de `CntPageScaffold` | 390 e 1280 |
| Testes de tela em `test/features` | Sobretudo 320, 390, 1200 e 1440. Há casos em 360, 600, 768 e 1280 |
| Acima de 1440 | Poucos e avulsos: `CntPageScaffold` em 2200, o menu da conta e o painel lateral em 1920. A captura `onda10_bancada_capture.dart` tem uma em 1920, mas não roda como teste |

Nenhum teste monta uma tela inteira em 2560.

## 5. Estados e padrões

| Estado (`padroes.md` 2) | Componente | Pronto? |
|---|---|---|
| Carregando | `CntAreaSkeleton`, `CntShapedSkeleton`, `CntSkeleton`, `CntPending` | Sim, com a espera de 300 ms e o mínimo de 400 ms |
| Atualizando | `CntRefreshMark`, `CntTopProgress` | Sim |
| Vazio | `CntEmptyState`, com cinco tipos | Sim |
| Falha | `CntLoadFailure` | Sim |
| Dado antigo | `CntLoadFailure` com `stale` e `staleSince`, e `CntFreshness.stale` | Sim. O uso é desigual, ver DS-38 |
| Parcial | `CntBadge` "Parcial" e `CntBanner` | Sim |
| Valores ocultos | `CntMaskedValue` e a máscara de cada gráfico | Sim |
| Sem conexão | Nenhum | Não |

| # | Item | Classe | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|
| DS-37 | Não há aviso de "sem conexão" nem quem saiba que caiu | estados | Só há o texto `CntFailureCopy.offline` e o parâmetro `cause` de `CntLoadFailure` (`cnt_loading.dart:436`). O `pubspec.yaml` não tem pacote de conectividade. `ApiHealthCubit` mede a plataforma, e não a rede da pessoa | `padroes.md` 2: `CntNotice` no topo do conteúdo, com o que continua valendo | Aviso único na moldura, acima do conteúdo, com história. A origem do sinal é a decisão 10 |
| DS-38 | A hora do dado antigo quase nunca aparece | estados | Das chamadas com `stale: true`, só a Visão geral passa `staleSince` (`portfolio_overview_page.dart:388`). Nas outras sai "Exibindo os últimos dados disponíveis" | `padroes.md` 2: "O dado e de quando ele é" | Em parte é do componente compartilhado: `PortfolioReadFailure` (`lib/shared/portfolio/portfolio_read_status.dart:19`) não aceita a hora. Acrescentar o parâmetro, e cada onda passa a hora quando o estado a tem |
| DS-39 | Ação com mais de 4 s não diz o que está fazendo | estados | Nenhum temporizador de 4 s em `lib` | `padroes.md` 2, "Ação em andamento" | `CntActionBar` ou `CntButton` recebe a frase e a mostra depois de 4 s |
| DS-40 | "n/a" não existe no app | vocabulario | Nenhuma ocorrência de `n/a` nem de "não se aplica" em `lib` | `Voz` e `padroes.md` 4.1: "n/a" em `textTertiary`. `Assinatura`: "Não se aplica a holdings" | Constante em `CntFormat`, ao lado do travessão. Só usar onde o dado distingue "não se aplica" de "sem dado" |

## 6. Movimento e voz

Durações, esperas, as quatro curvas, a escala de 0,985 e a de 0,96, o aviso que sobe 8 px, os níveis de vibração e o aviso de 6 s dos momentos já estão no código com os valores das pranchas.

| # | Item | Classe | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|
| DS-41 | Curva do logotipo fora de `CntMotion` | movimento | `cnt_primitives.dart:443`: `Cubic(.32, 0, .35, 1)` | `Movimento`: exatamente essa curva, só no logotipo | Nenhuma obrigatória: é constante do componente, com nome |
| DS-42 | Curva própria na entrada | movimento | `auth_welcome_overlay.dart:33`: `Cubic(.22, 1, .36, 1)` | Nenhuma prancha a define | Trocar por `CntMotion.expressive` ou `enter`, na onda da entrada |
| DS-43 | Curvas do Flutter nos desenhos da marca e da escada | movimento | `easeOutBack` em `cnt_pin_marks.dart:38` e `cnt_journey_pin.dart:216`, `easeOut` e `easeInOut` em `cnt_income_stairs.dart:228` e `:710`, entre outras | `assinatura.md` pede `easeOutBack` na queda do alfinete. As da escada não estão em nenhuma referência | Manter as da marca. Trocar as da escada por `CntMotion` |
| DS-44 | Busca do mercado espera 350 ms | movimento | `market_search_bloc.dart:78` | `Movimento`: `debounce` de 300 ms | Decisão 6 |
| DS-45 | "Novo topo" sem o valor | vocabulario | `portfolio_overview_page.dart:134` não passa `amount`, que `CntMoment` já aceita | `Momentos`: "Novo topo: R$ 189.400", que some com valores ocultos | Origem na tela. Tirar o ponto final de `CntVoiceCopy.newSummit`, que quebraria a frase com o valor |
| DS-46 | "Importação concluída" não usa o aviso | movimento | `smart_import_tab.dart:174` mostra a arte dentro do painel | `Momentos`: os quatro são avisos flutuantes de 6 s | Decisão 11 |

O vocabulário das pranchas está em `cnt_terms.dart`, com o termo de mercado no rótulo e a ajuda à parte. `cnt_voice.dart` cobre os textos da Travessia nas duas versões. A frase do vazio na prancha `Componentes` é a versão descontraída, que o app já tem.

## Arquivos que a onda tocaria

- Tema e contrato: `lib/core/theme/cnt_tokens.dart`, `openspec/contracts/design-tokens.json` (gerado).
- Componentes: `cnt_page_scaffold.dart`, `cnt_stat_strip.dart`, `cnt_table.dart`, `cnt_small_multiples.dart`, `cnt_pin_chart.dart`, `cnt_chart_plot.dart`, `cnt_area_skeleton.dart`, `cnt_quote_tile.dart`, `cnt_slider_field.dart`, `cnt_button.dart` ou `cnt_actions.dart` (DS-39), a grade nova e o aviso de sem conexão.
- Texto: `lib/core/utils/cnt_format.dart`, `lib/core/copy/cnt_voice.dart`.
- Catálogo: `widgetbook/main.dart`, `lib/widgetbook/token_tables.dart`, `stories/surface_stories.dart`, `stories/navigation_stories.dart`, `stories/feedback_stories.dart`, `design_system_preview.dart`, e a remoção de `direcao_cume*.dart`.
- Verificadores: `literals_check.cjs`, `literals-baseline.json` e, conforme a decisão 8, `catalog_check.cjs`.
- Testes que mudam: `cnt_page_scaffold_test.dart`, `journey_tops_test.dart`. Saem `direcao_cume_test.dart` e `direcao_cume_capture.dart`. Nascem os da grade nova e casos em 1920 e 2560.
- Imagens novas: a grade, o aviso de sem conexão e a barra de comandos. As de `CntPageScaffold` só mudam se a história mudar: ela é desenhada em 390 e 1280, abaixo do teto.
- Documentos: `padroes.md`, `componentes.md`, `tokens.md` e `pendencias.md`, em `docs/design-system`.

## Decisões do responsável

| # | Pergunta | Opções | Recomendação |
|---|---|---|---|
| 1 | O que fazer com `contentMax`? | a) Retirar do tema e do contrato. b) Manter publicado e sem uso | a. Token sem uso engana quem lê o contrato |
| 2 | Criar uma faixa acima de 1441? | a) Não: refluir pela largura da área. b) Sim, com um número seu | a. Não pede valor novo e acerta com painel aberto |
| 3 | A coluna lateral cresce em tela grande? | a) Continua de 320 a 392, e o corpo se divide em colunas. b) Passa a 8 + 4 sem máximo, cerca de 730 em 2560 | a. O conteúdo dela é curto |
| 4 | Gráfico sozinho numa linha larga: qual altura? | a) Mantém 320 e nunca fica sozinho: divide a linha. b) Um degrau a mais, com altura e largura definidas por você | a, e b só onde o gráfico é o principal da tela |
| 5 | O PDF do imposto conta como literal? | a) Isentar no verificador, com o motivo. b) Levar as medidas para o tema | a. São pontos de papel |
| 6 | Busca do mercado: 350 ou 300 ms? | a) 300, como as outras. b) Manter e isentar | a. Pode aumentar um pouco as consultas |
| 7 | O painel lateral passa de 960 em tela grande? | a) Não. b) Sim, metade da janela sempre | a. O pedido é sobre a área útil |
| 8 | A barra de comandos entra no catálogo? | a) História, e o verificador passa a ler `lib/app`. b) Só a história. c) Fica fora | a |
| 9 | Telas ganham imagem de referência? | a) Não: teste de montagem em 390, 768, 1200, 1440, 1920 e 2560. b) Sim, em 390 e 2560 | a. A imagem de tela inteira muda a cada ajuste |
| 10 | Como saber que está sem conexão? | a) Pelas falhas de rede que o app já recebe (`NetworkFailure`). b) Pacote novo de conectividade | a. Não pede dependência. Só percebe a queda na próxima consulta |
| 11 | "Importação concluída" vira aviso flutuante? | a) Fica no painel, que já mostra importados e ignorados. b) Aviso, como na prancha | a, e registrar a exceção em `padroes.md` |
| 12 | Remover o protótipo da direção? | a) Sim, com a "Primeira dobra" refeita. b) Manter | a. Zera 40 dos 67 literais |

## Não verificado

- Nenhuma tela foi aberta em 1920 ou 2560. O que está na seção 4 é leitura de código e conta.
- `flutter analyze`, `flutter test` e a publicação dos tokens não foram executados, por regra da tarefa.
- As pranchas foram lidas pelo texto e pelos valores, não como imagem. Diferença de composição dentro de um componente pode ter escapado.
- Não comparei cada imagem de `test/golden` com a prancha correspondente.
- Se o contrato muda de versão ao perder `contentMax`: `publish_tokens.dart:46` traz "4.0.0" escrito à mão e não achei a regra de versão.
- Se a API distingue "não se aplica" de "sem dado" em cada indicador (DS-40).
