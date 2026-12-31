# Auditoria das animações do Cume

Base: ramo `claude/cume-16-fechamento`, commit `7be17361`. Só leitura de código. Nenhum teste foi executado e nenhuma tela foi aberta. As seções 1 a 8 descrevem o app antes da mudança; o estado final está na [seção 9](#9-estado-final).

Caminhos sem prefixo: `W/` = `lib/core/widgets/`, `F/` = `lib/features/`, `T/` = `test/core/widgets/`. `material_ui` = pacote 1.14.0 usado pelo app.

## 1. Resposta curta

Sim, na maior parte. Das 18 situações, 12 estão como descritas, 3 têm diferença e 3 estão certas no componente, mas há telas que não o seguem. Nenhuma situação inteira ficou sem implementação. Há partes sem movimento dentro de situações parciais (seção 2).

| Estado | Total | Situações |
|---|---|---|
| (a) Como descrito | 12 | Foco, painel lateral, folha inferior, sanfona, recolher a barra, trocar de seção, aviso, valor, barra de progresso, lista, página empilhada, momento |
| (b) Com diferença | 3 | Hover, pressionar, menu/tooltip/popover |
| (c) Não implementado | 0 | |
| (d) Telas contornam | 3 | Trocar de aba, diálogo, gráfico que monta |

O maior problema não está na tabela: a preferência "movimento reduzido" do app não alcança as animações prontas do Material (seção 4).

## 2. As 18 situações

| # | Situação | Componente | Estado | Prova | Diferença |
|---|---|---|---|---|---|
| 1 | Hover | `CntPressable`, `CntTapTarget`, `CntCardSurface`, botões | b | `W/cnt_primitives.dart:131-135` e `:181-185`; `W/cnt_card.dart:144-153`; `lib/core/theme/cnt_action_styles.dart:214` | Só os botões do Material levam 90 ms. Linhas, cards e itens do menu trocam de cor na hora (0 ms). Chips e campos usam `fast`, 140 ms (`W/cnt_chips.dart:62-64`, `W/cnt_fields.dart:150-152`) |
| 2 | Pressionar | `CntPressable` | b | `W/cnt_primitives.dart:84`, `:140-145` | Escala em `fast` e `standard`: certa. A cor troca na hora. A escala está nos alvos errados: ver 2.1 |
| 3 | Foco | `CntFocusRing`, `CntFocusBorder` | a | `lib/core/theme/cnt_focus_ring.dart:68-81` | O anel aparece sem transição (0 ms). A tabela diz "aparece", então conta como igual |
| 4 | Trocar de aba | `CntSlidingMark`, em `CntUnderlineTabs` e `CntSegmentedTabs` | d | `W/cnt_sliding_mark.dart:52-58`, `:84`; `W/cnt_tabs.dart:181-187` | Indicador certo: `base`, `standard`. Importar/Exportar usa `TabBarView` do Material: o conteúdo desliza 300 ms (`F/ai_import_export/presentation/widgets/smart_import_export_sheet.dart:83`, `:178`, `:182`; `material_ui` `constants.dart:51`). Na Travessia o conteúdo sobe em `slow` (`F/journey/presentation/widgets/journey_content.dart:123-129`), por decisão aprovada, ver seção 3 |
| 5 | Menu, tooltip, popover | `openCntMenu`, `CntPopover`, `CntTooltip`, `CntCombobox` | b | Menu: `W/cnt_menu.dart:76-77`, `:270-274`, `:380-384`. Popover: `W/cnt_popover.dart:93-97`, `:114-118`, `:258-265` | Menu e popover certos. Tooltip é o do Material: só esmaece, 150 ms na entrada e 75 na saída, em `fastOutSlowIn` (`W/cnt_popover.dart:28`; `material_ui` `tooltip.dart:622`; Flutter `raw_tooltip.dart:28-30`). A lista de sugestões do `CntCombobox` abre e fecha sem movimento (`W/cnt_combobox.dart:165-169`) |
| 6 | Painel lateral | `showCntRightDrawer` | a | `W/cnt_layers.dart:157-158`, `:209-220`; curvas em `:87-91` | O véu usa a curva padrão do Flutter (`Curves.ease`), não `enter`. A duração é a mesma. O Raio-X ao lado da Tabela é uma variante: desliza 32 px e esmaece, com as durações certas (`F/assets/presentation/widgets/assets_bench.dart:827-867`) |
| 7 | Folha inferior | `showCntSheet`, `_Sheet` | a | `W/cnt_layers.dart:157`, `:211-215`; arraste em `:239-271` | Se a pessoa solta a folha no meio, a volta usa o tempo do Material |
| 8 | Diálogo | `showCntDialog` | d | `W/cnt_layers.dart:621-622`, `:630-638` | Componente certo. O calendário usa `showDatePicker`: só esmaece, 150 ms, `easeOut`, sem escala (`W/cnt_calendar.dart:18`; `material_ui` `dialog.dart:1857-1886`). Abre em `W/cnt_dates.dart:178` e `F/dividends/presentation/widgets/ledger_date_range.dart:150` |
| 9 | Sanfona | `CntDisclosureBody`, `CntDisclosureArrow` | a | `W/cnt_disclosure.dart:212-216`, `:244-257`, `:273-297` | Usada também em filtros (`W/cnt_filter_bar.dart:246`), linhas de tabela (`W/cnt_table.dart:276`) e Meus ativos (`F/assets/presentation/pages/assets_page.dart:913`) |
| 10 | Recolher a barra lateral | `CntDesktopSidebar` | a | `W/app_shell_sidebar.dart:60-72`; rótulos em `:142-143`, `:208-209`, `:264-265` | Os rótulos chegam a zero com 200 px de largura, antes dos 76 px finais. Nesse ponto a barra troca de arranjo de uma vez |
| 11 | Trocar de seção | `CntSlidingMark` na barra lateral e na inferior; `_LazyBranchStack` | a | `W/app_shell_sidebar.dart:120-124`; `W/app_shell_header.dart:244-247`; `lib/app/router/app_router.dart:346-357` | Nenhuma. A página troca direto |
| 12 | Aviso flutuante | `CntToast` | a | `W/cnt_feedback.dart:383-388`, `:438-442`, `:521-530` | Nenhuma |
| 13 | Valor muda | `CntRollingNumber`, `CntAmount(rolling: true)` | a | `W/cnt_numbers.dart:579-617`, `:677-678`, `:727-745` | O realce de fundo dura o tempo da rolagem, e não `deliberate`, como pede `componentes.md:292` (`W/cnt_numbers.dart:704-708`). Uso certo: patrimônio (`F/portfolio/presentation/widgets/overview_sections.dart:297`), preço no Mercado (`F/market_news/presentation/pages/live_market_page_quote.dart:212`) e cartões de índice (`W/cnt_quote_tile.dart:150`) |
| 14 | Gráfico monta | `CntChartFrame`, rosca, `CntEntrance` | d | `W/cnt_chart_frame.dart:338-349`; `W/cnt_chart_plot.dart:1089-1133`; `W/charts/cnt_allocation_donut_chart.dart:298-303` | Componente certo. Duas telas refazem a entrada a cada troca, e 17 desenhos próprios não têm entrada: ver 2.2 |
| 15 | Barra de progresso | `CntProgress`, `CntProgressRing` | a | `W/cnt_progress.dart:118-122`; `W/cnt_progress_ring.dart:87-90` | Nenhuma. Atualização anda em `base` |
| 16 | Lista carrega | `CntAreaSkeleton`, `CntPending` | a | `W/cnt_area_skeleton.dart:86-92`, `:160-169`; pulso único em `W/cnt_loading.dart:154-208` | Nenhuma. Na Linha da Travessia só os alfinetes entram em sequência; as linhas aparecem juntas (`W/cnt_journey_timeline.dart:72`, `:203`) |
| 17 | Página empilhada | `MaterialPageRoute` | a | `F/assets/presentation/widgets/open_portfolio_position.dart:32-33` | Nenhuma no movimento. Não respeita a preferência do app, ver seção 4 |
| 18 | Momento de destaque | `CntMomentArt`, `CntChartFrame.celebrate`, `CntEndDot` | a | `W/cnt_moment.dart:62-94`; `W/cnt_chart_frame.dart:351-358`; `W/cnt_pin_marks.dart:174-180` | A onda começa depois de `base`, com o aviso já no lugar |

### 2.1 Pressionar: onde a escala está trocada

`componentes.md:11` diz: escala só em cards e linhas clicáveis, nunca em botões. `CntPressable` encolhe por padrão, e quem não quer precisa pedir `pressedScale: 1`.

Linhas que deveriam encolher e não encolhem:

- `W/cnt_table.dart:231` (linha de tabela)
- `F/assets/presentation/pages/assets_page.dart:903` (posição em Meus ativos)
- `F/assets/presentation/widgets/asset_class_row.dart:120`
- `F/explore_fire_tax/presentation/widgets/explore_asset_list.dart:234`
- `F/portfolio/presentation/widgets/portfolio_issue_details.dart:89`

Alvos que não são card nem linha e encolhem:

- `W/app_shell_sidebar.dart:188` (marca) e `:239` (conta)
- `W/cnt_pagination.dart:259` (número da página)
- `W/cnt_controls.dart:113` (trilha de navegação)
- `W/cnt_chart_controls.dart:61` (controle de série)
- `W/cnt_term_help.dart:122` (ícone de ajuda)
- `W/cnt_provenance.dart:196` (origem do dado)
- `W/cnt_data_grid.dart:438` ("Mais N colunas")
- `F/journey/presentation/widgets/journey_year_picker.dart:69` (ano)
- `F/journey/presentation/widgets/journey_tops_tab.dart:239` (ajuda)

### 2.2 Gráfico: entrada repetida e entrada ausente

Entrada repetida. `graficos.md:118` diz que trocar de período não reanima. Uma chave nova recria o gráfico e a entrada recomeça:

- Projeção da Independência, ao trocar 10, 20, 30 ou 40 anos: `F/explore_fire_tax/presentation/pages/fire_simulator_page_projection.dart:39`, `key: ValueKey(years)`.
- Histórico do Focus, ao trocar o ano: `F/market_news/presentation/widgets/focus_charts.dart:84` e `:152`. Trocar de indicador também recria, mas aí o gráfico é outro.

A Visão geral faz certo: mensal e diário usam a mesma chave (`F/portfolio/presentation/widgets/overview_wealth_card.dart:247-267`).

Sem entrada (nenhuma animação no arquivo, e todos em uso em telas): `CntTreemap`, `CntWaterfall`, `CntDistribution`, `CntContribution`, `CntDriftChart`, `CntRiskReturnScatter`, `CntAllocationBar`, `CntHeatGrid`, `CntMonthStrip`, `CntSmallMultiples`, `CntDividendLadder`, `CntValuationStrip`, `CntCorrelationMatrix`, `CntMeter`, `CntPeriodReturns`, `CntRangeBar`, `CntReturnsTable`. `CntSparkline` também não tem. A tabela diz "Gráfico monta: revelação única", mas `graficos.md:118` só descreve linha, barras e rosca. O documento não diz se estes devem entrar animados.

## 3. Os cinco princípios

| Princípio | Resultado |
|---|---|
| 1. Explica uma mudança | Não se mede por código |
| 2. Resposta em até 140 ms | Hover, pressão, chip, campo e interruptor cumprem. Aba (220), menu (220) e painel (320) passam de 140, mas a própria tabela pede. Fora da tabela: a volta ao alto no Mercado leva 480 ms depois de um toque (`F/market_news/presentation/pages/live_market_page_layout.dart:123-127`), as abas de importação levam 300, e a troca de tela do palco da Travessia, 320 (`W/cnt_story_stage.dart:70-77`) |
| 3. Dado não dança | Valor não anima na primeira exibição nem em aba escondida (`W/cnt_numbers.dart:580-585`). `fl_chart` fica com duração zero na rosca. Exceções: os dois gráficos de 2.2. O ponto "ao vivo" faz uma onda a cada cotação (`W/cnt_freshness.dart:56-60`, `F/market_news/presentation/widgets/quote_freshness.dart:73`), de propósito e com teste (`T/cnt_quote_tile_test.dart:175`) |
| 4. Nada em laço | Dois laços fora de esqueleto e espera: o halo da escada da renda (`W/charts/cnt_income_stairs.dart:679-682`) e o ponto de hoje na Linha (`W/charts/cnt_journey_chart.dart:641-644`) |
| 5. Movimento reduzido | Cumprido no que é do app. Falha no que vem do Material, ver seção 4 |

Os dois laços, o conteúdo da aba que sobe e os alfinetes em sequência foram decididos em `openspec/changes/archive/2026-12-29-travessia-1-motor-e-retrospectiva/direcao-visual.md:103-105`. `padroes.md:155` não registra a exceção. Os outros laços são de espera: esqueleto, barra do topo, marca (`W/cnt_primitives.dart:342`), `CntSpinner` (`W/cnt_button.dart:324`), barra sem percentual e a abertura da Web.

Contradição entre documentos: `tokens.md` (seção 11) e o comentário de `lib/core/theme/cnt_tokens.dart:249` põem o diálogo em `slow`. `padroes.md:169`, `componentes.md:709` e o código usam `base`.

## 4. Movimento reduzido

A preferência do app e a do sistema se juntam em `lib/app/app.dart:260-261` e chegam por `MediaQuery` (`:283`). `CntMotion.of` lê dali e zera tudo.

**Respeitam.** Todos os `AnimationController`, `TweenAnimationBuilder`, `Animated*` e `AnimatedSwitcher` escritos em `lib/` leem `CntMotion.of(context)` ou `disableAnimationsOf`. As leituras diretas de `CntMotion.regular` em `CntMoment`, `CntPinChart`, login e boas-vindas têm a checagem ao lado. O aviso flutuante usa `regular` (`W/cnt_feedback.dart:383`), mas não desenha o movimento (`:520`). As velas recebem a preferência (`F/market_news/presentation/widgets/tradingview/cnt_tradingview_bridge.dart:74`), e a abertura da Web também (`web/index.html:141-162`).

**Não respeitam a preferência do app.** O Material e o Flutter não leem o `MediaQuery`. Só encurtam para 5% quando o próprio sistema pede (`animation_controller.dart:651`). Com a chave ligada só no app, continuam animando:

| Onde | O que anima | Prova |
|---|---|---|
| Página empilhada | Transição da plataforma, em seis lugares | `lib/app/cnt_command_bar.dart:68`, `lib/app/journey_asset.dart:90`, `F/assets/presentation/widgets/open_portfolio_position.dart:33`, `F/dividends/presentation/pages/dividends_ledger_page_details.dart:170`, `F/explore_fire_tax/presentation/pages/explore_page.dart:244`, `F/journey/presentation/widgets/journey_closing_flow.dart:62` |
| Abas Importar/Exportar | Deslize de 300 ms. O controlador é `unbounded`, que ignora até o pedido do sistema | `F/ai_import_export/presentation/widgets/smart_import_export_sheet.dart:83`; `material_ui` `tab_controller.dart:130` |
| Calendário | Esmaecer de 150 ms e passagem de mês de 200 ms | `W/cnt_calendar.dart:18`; `material_ui` `calendar_date_picker.dart:29` |
| Tooltip | Esmaecer de 150 e 75 ms | `W/cnt_popover.dart:28` |
| Botões | Cor em 90 ms fixos | `lib/core/theme/cnt_action_styles.dart:214` |
| Folha solta no meio | Volta ao lugar | `W/cnt_layers.dart:240` |
| Puxar para recarregar | Indicador do Material (é espera) | `W/cnt_web_refresh.dart:47` |

**Durações e curvas soltas.** Não há `Duration` de movimento escrita à mão fora de `cnt_tokens.dart`; as demais são de rede, relógio, leitura ou data. Curvas do Flutter em vez dos tokens: `Curves.easeOutBack` (`W/cnt_pin_marks.dart:38`, `W/cnt_journey_pin.dart:216`), que `componentes.md:736` pede; `Curves.easeOutCubic` na onda (`W/cnt_pin_marks.dart:80`); `Curves.easeInOut` no pulso do esqueleto (`W/cnt_loading.dart:42`); e as três da ilustração (`W/cnt_pin_story.dart:60-73`). Sem curva declarada, ou seja, linear: `W/cnt_asset_logo.dart:245-248`, `W/cnt_pin_marks.dart:115-117`, o esmaecer de `CntLensFade` (`W/cnt_lens_switch.dart:50-58`) e o divisor do painel (`W/cnt_layers.dart:522-524`).

**AT-27, com uma correção.** O `AnimatedSwitcher` está no corpo do Raio-X (`F/assets/presentation/widgets/security_raiox_pane_body.dart:93-113`), e não na lista de Meus ativos. A Tabela já usa `CntLensFade` (`F/assets/presentation/widgets/assets_bench.dart:746`), e a Visão geral também (`F/portfolio/presentation/widgets/overview_lens_blocks.dart:148`). O do Raio-X usa os tokens e respeita o movimento reduzido. O problema é outro: durante 220 ms as duas versões ficam na tela, e as abas são recriadas. A chave inclui o ticker, então trocar de ativo também anima.

## 5. Cobertura por tela

Não há `Hero`, `PageRouteBuilder` nem transição própria do `go_router`.

| Área | Animação própria | Usa os tokens | Segue a tabela |
|---|---|---|---|
| Moldura e rotas (`lib/app`) | Nenhuma | — | Sim |
| Visão geral | Nenhuma; usa componentes | Sim | Sim |
| Meus ativos e Raio-X | Rolagem até a linha (`assets_page.dart:117-124`), painel ao lado, `AnimatedSwitcher` | Sim | Sim, menos AT-27 e a escala das linhas |
| Proventos | Nenhuma | Sim | Sim, menos o calendário do Extrato |
| Risco | Nenhuma | Sim | Sim; gráficos sem entrada |
| Mercado e Panorama | Rolagem ao alto em 480 ms | Sim | Focus reanima ao trocar o ano |
| Explorar, Independência e Imposto | Nenhuma | Sim | Projeção reanima ao trocar o prazo |
| Travessia | Conteúdo da aba, palco, entrada dos grafismos, dois laços | Sim | Exceções aprovadas na mudança dela |
| Entrada e boas-vindas | Esmaecer de tela em `slow`, narrativa em `story` | Sim | Fora da tabela, coerente com os tokens |
| Importar e exportar | `TabBarView` | Não | Não |

## 6. Testes

| Situação | Teste do movimento | Teste com movimento reduzido |
|---|---|---|
| Hover | Só que o véu aparece (`T/cnt_panel_interactions_test.dart:151`) | Não |
| Pressionar | Nenhum teste da escala | Não |
| Foco | Presença do anel (mesmo teste) | Não se aplica |
| Trocar de aba | `T/cnt_navigation_test.dart:107` | Sim, o mesmo |
| Menu, popover, tooltip | Não. O teste do menu só mede a posição | Não |
| Painel e folha | Não. Só o painel da Tabela (`test/features/assets/assets_bench_test.dart:337`) | Não, só leiaute |
| Diálogo | Não | Não |
| Sanfona | Meio do caminho (`T/cnt_disclosure_test.dart:46-52`) | Sim (`:98`) |
| Recolher a barra | Só que nada estoura (`T/privacy_mask_text_and_shell_test.dart:191`) | Sim, duração zero (`T/navigation_phase4_test.dart:174`) |
| Trocar de seção | `T/shell_chrome_identity_test.dart:247` | Só pelo componente |
| Aviso flutuante | Tempo na tela e troca, não o movimento (`T/cnt_feedback_test.dart:135-166`) | Não |
| Valor muda | `T/cnt_numbers_test.dart:338` e `:355`; `test/features/rolling_number_scope_test.dart` | Sim (`:390`) |
| Gráfico monta | `T/cnt_chart_grammar_test.dart:401` e `:417`. Rosca não | Sim (`:438`). Rosca não |
| Barra de progresso | `T/cnt_progress_test.dart:22` | Sim (`:60`, e `cnt_progress_ring_test.dart:71`) |
| Lista carrega | `T/loading_host_test.dart:238` | Sim (`:311`) |
| Página empilhada | Não | Não |
| Momento | `T/cnt_moment_test.dart:78`, `T/cnt_pin_marks_test.dart:71` | Sim |

O teste dos tokens (`test/core/theme/cnt_tokens_test.dart:21`) confere que o movimento reduzido zera as durações. Quase nenhum teste confere a duração exata: em geral olham um ponto no meio. Nenhum confere que a saída é mais rápida que a entrada. Nenhum pega a entrada repetida de 2.2.

## 7. O que o código não responde

- Se a animação é fluida. `pendencias.md:29-31` já registra o gráfico de velas vazio enquanto o painel da Tabela desliza e quadros de 109 a 150 ms ao abrir o Raio-X. Não medi de novo.
- Se as curvas e a escala de 0,985 parecem certas, ou sequer se notam.
- Se a troca de arranjo da barra lateral aos 200 px dá um salto visível.
- Se 0 ms ou 90 ms no hover faz diferença para quem usa.
- Se o navegador repassa ao Flutter o pedido de movimento reduzido do sistema.
- Se algum gráfico refaz a entrada ao voltar à tela depois de rolar uma lista preguiçosa. `CntEntrance` se protege disso (`W/cnt_entrance.dart:26-28`); `CntChartFrame` não tem essa proteção.
- Se a arrastada da folha acompanha bem o dedo no aparelho.

## 8. Correções sugeridas, por impacto

| # | Correção | Tamanho | Decisão do responsável |
|---|---|---|---|
| 1 | Fazer a preferência "movimento reduzido" valer para página empilhada, abas de importação, calendário, tooltip e botões | Médio | Não |
| 2 | Tirar a chave que refaz a entrada na projeção da Independência e no histórico do Focus, com teste | Pequeno | Não |
| 3 | Importar/Exportar: trocar o conteúdo direto, sem deslizar | Pequeno | Só se quiser manter o gesto de arrastar entre as abas |
| 4 | Pressionar: pôr a escala nas linhas e tirá-la dos alvos que não são card nem linha. Melhor inverter o padrão de `CntPressable` | Médio | Sim: linhas de tabela encolhem mesmo, ou o texto muda? |
| 5 | Raio-X: usar `CntLensFade` (AT-27) | Pequeno a médio | Não |
| 6 | Tooltip com crescimento de 0,96 e os tempos do sistema; lista do `CntCombobox` com o mesmo movimento | Médio | Não |
| 7 | Dizer se os 17 desenhos próprios e o `CntSparkline` ganham entrada, ou registrar que não | Pequeno se for só texto, grande se for animar | Sim |
| 8 | Testes de menu, popover, painel, folha, diálogo, aviso, rosca e escala, com duração e movimento reduzido | Médio | Não |
| 9 | Registrar em `padroes.md` as exceções da Travessia (dois laços, conteúdo que sobe, alfinetes em sequência) | Pequeno | Sim: manter as exceções? |
| 10 | Calendário com a abertura do diálogo do sistema | Médio | Não |
| 11 | Hover com `instant` em linhas, cards e menu, ou mudar a tabela para "na hora" | Pequeno | Sim |
| 12 | Volta ao alto no Mercado mais curta | Pequeno | Não |
| 13 | Corrigir `tokens.md` e `cnt_tokens.dart:249`: diálogo em `base` | Pequeno | Não |
| 14 | Realce do número em `deliberate`; véu com `enter`; curva dos esmaecimentos lineares | Pequeno | Não |

## 9. Estado final

30/12/2026, depois das cinco ondas. As 18 situações seguem a tabela de `padroes.md` 5.2. O que ficou sem correção está em [pendencias.md](../../../../docs/design-system/pendencias.md).

"Teste" quer dizer teste do movimento e, onde se aplica, do movimento reduzido. "Chrome" quer dizer vista na conferência da onda 5, no navegador sem janela ([achados](achados/onda-5.md)).

| # | Situação | Antes | Agora | O que fechou | Teste | Chrome |
|---|---|---|---|---|---|---|
| 1 | Hover | b | a | `instant` em todo alvo, com sangria (1.1, 1.6) | Sim | Sim |
| 2 | Pressionar | b | a | Escala só em cards e linhas de lista (1.2) | Sim | Uma linha |
| 3 | Foco | a | a | O anel usa a caixa do realce (1.6) | Presença | Não |
| 4 | Trocar de aba | d | a | Importar/Exportar troca direto (2.5). A Travessia é exceção registrada (5.2) | Sim | Importar/Exportar |
| 5 | Menu, tooltip, popover | b | a | Tooltip e combobox com o movimento do sistema (2.2, 2.3), inclusive no botão de ícone (5.8). Os botões internos do calendário são exceção registrada (P-25) | Sim | Tooltip e combobox |
| 6 | Painel lateral | a | a | Véu com `enter` (2.6). Curva no divisor do cabeçalho (5.7) | Sim | Aberto, sem filmar |
| 7 | Folha inferior | a | a | Volta da folha solta no meio (2.6) | Sim | Não |
| 8 | Diálogo | d | a | Calendário por `showCntDialog` (2.4). Os dois movimentos de 200 ms são exceção registrada (P-17) | Sim | Calendário |
| 9 | Sanfona | a | a | — | Sim | Só o realce |
| 10 | Recolher a barra lateral | a | a | O salto aos 200 px, anterior à mudança (5.11) | Sim | Sim |
| 11 | Trocar de seção | a | a | — | Sim | Não filmada |
| 12 | Aviso flutuante | a | a | — | Sim (5.1) | Não |
| 13 | Valor muda | a | a | Realce em `deliberate` (4.3), com curva (5.7) | Sim | Não |
| 14 | Gráfico monta | d | a | Sem entrada repetida (3.1, 3.5). Mapa, cascata e desvio entram (3.3). Os demais aparecem prontos, por decisão (P-03) | Sim | Mapa, cascata e desvio |
| 15 | Barra de progresso | a | a | — | Sim | Não |
| 16 | Lista carrega | a | a | — | Sim | Não |
| 17 | Página empilhada | a | a | `CntPageRoute` respeita a preferência do app (2.1), inclusive ao soltar o gesto do iPhone (5.9) | Sim | Não |
| 18 | Momento de destaque | a | a | Curva na onda, no alfinete e nos demais esmaecimentos (4.4, 5.7, 5.12) | Sim | Não |

**Movimento reduzido (seção 4).** Página empilhada, abas de importação, abertura do calendário e passagem de mês, tooltip, botões e folha solta no meio passaram a respeitar a preferência do app. Continuam fora: os dois movimentos aceitos do calendário (P-17), o tooltip dos botões internos dele (P-25) e o indicador de puxar para recarregar, que é espera.

**O que a seção 7 perguntava.** O navegador repassa o pedido de movimento reduzido ao Flutter. A barra lateral saltava, e foi corrigida (5.11). As medidas de hover e escala estão certas na tela. A rosca e os gráficos refaziam a entrada ao voltar, e foram protegidos. A folha no aparelho e a percepção de quem usa continuam sem resposta.
