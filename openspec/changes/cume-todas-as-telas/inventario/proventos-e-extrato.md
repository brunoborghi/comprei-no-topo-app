# Inventário e lacunas: Proventos e Extrato

Abreviações de caminho: `pages/` e `widgets/` ficam em `lib/features/dividends/presentation/`. `page` é `pages/dividends_ledger_page.dart` e `page_x` é `pages/dividends_ledger_page_x.dart`. `core/` é `lib/core/widgets/`.

## Superfícies

Todas as telas estão na Categoria A pela regra geral de `openspec/flutter-overrides.md` (pastas `pages/` e `widgets/`). Nenhum item específico da lista cita Proventos ou Extrato, a não ser a máscara (só dinheiro e quantidade), as abas (`cnt_tabs.dart`) e a assinatura (`CntAmount`, `CntDelta`). A coluna marca "geral" ou o item específico.

Imagem: nenhuma tela da área tem imagem em `test/golden` nem história de tela no Widgetbook. Há imagem dos componentes. As capturas de `openspec/changes/archive/2026-12-28-ds-cume/evidencias/onda8/8.3/` são evidência antiga, com títulos anteriores a `termos-de-mercado`, e não são comparadas por teste.

| Superfície | Rota | Arquivo | Componentes Cnt | Imagem/história | Categoria A |
|---|---|---|---|---|---|
| Proventos, aba Análise | `/proventos` | `page_layout:82` | `CntPageScaffold`, `CntUnderlineTabs`, `CntSegmentedTabs` ou `CntFilterMenu` (ano) | Não | Geral, abas |
| Valor principal e indicadores | `/proventos` | `page_income:3` | `CntMetric.hero`, `CntAmount`, `CntDelta`, `CntStatStrip`, `CntMaskedValue` | Só componentes | Geral, assinatura |
| Próximo degrau da renda | `/proventos` | `lib/app/router/app_router.dart:195` (`AppJourneyNextStep`) | Da área Travessia | Não verificado aqui | Geral |
| Conferência com o arquivo importado (sanfona) | `/proventos` | `widgets/payment_reconciliation_card.dart` | `CntSectionCard`, `CntDisclosure`, `CntFilterChip`, `CntDataRow`, `CntRecord`, `CntBadge`, `CntEmptyState` | Só componentes | Geral, máscara |
| Proventos mensais | `/proventos` | `page_income:111` | `CntSectionCard`, `CntStackedDividendsChart` | Só componente | Geral |
| Proventos anuais e comparativo mensal | `/proventos` | `page_income:155` | `CntUnderlineTabs`, `CntFilterMenu`, `CntAnnualDividendsChart`, `CntMonthlyComparisonBarChart` | Só componentes | Geral |
| Proventos por classe | `/proventos` | `page_details:4` | `CntAllocationDonutChart`, `CntLegend` | Só componentes | Geral |
| Maiores pagadores | `/proventos` | `widgets/dividend_payers_card.dart` | `CntPagedList`, `CntTableHeader`, `CntSortHeading`, `CntAssetCell`, `CntMonthStrip`, `CntProgress`, `CntSegmentedTabs`, `CntFilterMenu` | Só componentes | Geral |
| Proventos de stocks (sanfona) | `/proventos` | `widgets/stock_income_card.dart` | `CntDisclosure`, `CntKeyValueList`, `CntAmount` | Só componentes | Geral, máscara |
| Proventos, aba Mapa anual | `/proventos?tab=mapa` (aceita `ticker`) | `page_heatmap:31` | `CntSectionCard`, `CntPager`, `CntPending` | Só componentes | Geral |
| Resumo do mapa | `/proventos?tab=mapa` | `widgets/position_income_summary.dart` | `CntStatStrip`, `CntSplitBar` | Só componentes | Geral |
| Controles do mapa | `/proventos?tab=mapa` | `page_statement:137` | `CntSearchField`, `CntFilterMenu`, `CntSegmentedTabs` | Só componentes | Geral |
| Grade e "Frequência e média por mês" | `/proventos?tab=mapa` | `widgets/income_heatmap.dart` | `CntHeatGrid`, `CntSectionCard` recolhível, `CntDataRow`, `CntAssetCell` | Só componentes | Geral |
| Extrato | `/extrato` (aceita `month`, `q`, `ticker`) | `page_statement:4` | `CntSearchRegion`, `CntSearchField`, `CntFilterMenu`, `CntFilterChip` | Só componentes | Geral |
| Cabeçalho do Extrato (contagem e período) | `/extrato` | `page_navigation:4` | Texto em `sectionTitle`, `CntButton.ghost` ou `CntIconButton` | Não | Geral |
| Resumo do Extrato | `/extrato` | `widgets/statement_widgets.dart:37` | `CntStatStrip`, `CntMetric` | Só componentes | Geral |
| Previstos (sanfona) | `/extrato` | `widgets/statement_widgets.dart:182` | `CntDisclosure`, `CntAmount` | Só componentes | Geral |
| Realizados (tabela ou lista) | `/extrato` | `widgets/statement_widgets.dart:215` | `CntPagedList`, `CntTableHeader`, `CntSortHeading`, `CntDataRow`, `CntRecord`, `CntBadge`, `CntAssetCell` | Só componentes | Geral |
| Painel do pagador | Painel `sm` | `page_details:82` | `showCntRightDrawer`, `CntAmount`, `StatementRecord` | Só componente | Geral |
| Painel "Proventos do mês" (célula do mapa) | Painel `sm` | `page_heatmap:149`, `widgets/monthly_income_summary.dart` | `CntStatStrip`, `CntNotice`, `CntEmptyState`, `CntDataRow`, `CntRecord` | `MonthlyIncomeSummary` em `portfolio_journey_preview.dart:84` | Geral |
| Painel do registro | Painel `sm` | `page_details:161` | `CntKeyValueList`, `CntAmount`, `CntButton.secondary` | Só componente | Geral, máscara |
| Raio-X a partir do registro | Painel; página empilhada abaixo de 768 | `page_details:115` | Da área Raio-X | Da área Raio-X | Geral |
| Painel "Histórico da carteira" (Movimentos, Renda, Direitos) | Painel `lg` | `pages/ledger_panel.dart` | `CntUnderlineTabs`, `CntFilterBar`, `CntDataRow`, `CntRecord`, `CntNotice`, `CntRefreshMark` | Não | Geral |
| Filtros do histórico, período e calendário | Dentro do painel | `pages/ledger_panel.dart:263`, `widgets/ledger_date_range.dart` | `CntTextField`, `CntSegmentedTabs`, `showCntCalendar` | `LedgerDateRange` em `analysis_preview.dart:70` | Geral |
| Menus de ano, comparação, grupo, classe, ordem, posições | As duas rotas | Vários | `CntFilterMenu` | Só componente | Geral |

**Agenda.** Não existe tela nem painel de agenda nesta pasta. A próxima data aparece só como legenda de "A receber" (`page_income:67`) e em "Previstos". A Visão geral é outra área.

**Estados que existem**

| Estado | Análise | Mapa anual | Extrato | Histórico |
|---|---|---|---|---|
| Carregando | Esqueleto por bloco | Esqueleto só na grade (PE-14) | Esqueleto de resumo e tabela | `CntAreaSkeleton` |
| Atualizando | `CntRefreshMark` (`page_layout:79`) | Idem | Idem | `CntRefreshMark` |
| Vazio | `CntEmptyPortfolioState` (`page_layout:50`) | Idem, mais "Sem recebimentos" e filtro | Primeiro uso sem ação (PE-15) e filtro | Só "filtros" (PE-16) |
| Falha | `PortfolioReadFailure` (`page_layout:28`) | Idem | Idem | `CntNotice` de erro com nova tentativa |
| Dado antigo | Aviso sem hora (PE-13) | Idem | Idem | Não se aplica |
| Parcial | `CntNotice` de informação (`page_layout:128`) | Idem, e "N/D" na célula | Idem | `CntNotice` de aviso |
| Sem conexão | Sem estado próprio (PE-18) | Idem | Idem | Idem |
| Valores ocultos | Dois blocos somem (PE-12) | Mascarado, sem ordem e escala | Mascarado, sem ordem por valor | Mascarado, sem CSV |

## Lacunas

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|---|
| PE-01 | Todas | largura | DS | `core/cnt_page_scaffold.dart:92`, `lib/core/theme/cnt_tokens.dart:144` | Pedido do responsável: 100% da largura útil | Retirar o teto no scaffold (onda de fundamentos). Atualizar padroes.md 1.1 e componentes.md, linha "Largura" |
| PE-02 | Todas | largura | DS | `lib/core/theme/cnt_tokens.dart:149` (`wide(1441)` é a última faixa) | padroes.md 1.1 só define grade até 1440 | Falta uma faixa acima de `wide` para a grade refluir. O número é pergunta (D1) |
| PE-03 | Análise, valor principal e indicadores | largura | TELA | `page_income:103` empilha `hero` e uma faixa de três; `core/cnt_stat_strip.dart:29` divide a largura por igual, sem limite | padroes.md 1.2: valor principal, depois apoio | Na faixa nova, valor principal e faixa na mesma linha, em 4 + 8. A ordem de leitura não muda |
| PE-04 | Proventos mensais, anuais e por classe | largura | TELA | `page_layout:163` usa a largura toda; altura fixa em 320 (`lib/core/theme/cnt_chart_theme.dart:126`) e barra de até 28 (`:82`) | padroes.md 1.1: divisões 6 + 6 e 4 + 8; graficos.md: altura de 300 a 340 a partir de 720 | Na faixa nova: mensais e anuais em 6 + 6; por classe e maiores pagadores em 4 + 8. Sem mudar a altura do gráfico |
| PE-05 | Proventos por classe | largura | TELA | `page_details:43` centraliza a rosca de 208 e põe a lista sempre embaixo | Prancha Graficos, "Alocação": rosca com a lista ao lado | Usar `showList` do próprio `CntAllocationDonutChart`, que já põe a lista ao lado a partir de 480 e empilha antes. Conferir a interação de filtro, que hoje vem de `CntLegend.onIsolate` |
| PE-06 | Extrato e Mapa, busca | largura | TELA | `widgets/statement_widgets.dart:173` e `page_statement:189`: campo em `Expanded` sem limite | `CntFilterBar` já limita o campo a 460 (`core/cnt_filter_bar.dart:218`) | Mesmo limite do `CntFilterBar`, que deve virar constante nomeada e única, com os menus ao lado |
| PE-07 | Extrato, tabela | largura | TELA | `widgets/statement_widgets.dart:461`: seis colunas por proporção; a observação fica espremida sob o tipo (`:547`) | telas.md §7 define as colunas, não a largura acima de 1440 | A tabela estica. A observação passa a coluna própria na faixa nova. Outras colunas são pergunta (D3) |
| PE-08 | Extrato, resumo | largura | TELA | `widgets/statement_widgets.dart:99`; no print, três indicadores | padroes.md 1.2 e telas.md §7 | Na faixa nova, resumo e "Previstos" lado a lado, em 8 + 4. Depende de D2 |
| PE-09 | Textos corridos dos blocos | largura | TELA | `widgets/payment_reconciliation_card.dart:84`, `:89`, `:124`; `widgets/stock_income_card.dart:58`, `:75`; `page_heatmap:116` | padroes.md e `CntSize.readingMax` (680) para prosa | Envolver em `CntReadingWidth`, que existe (`core/cnt_page_scaffold.dart:233`) |
| PE-10 | Conferência, stocks e "Frequência e média" | largura | TELA | `widgets/payment_reconciliation_card.dart:173` (selo na ponta oposta); `widgets/stock_income_card.dart:45` e `:62`; `widgets/income_heatmap.dart:133` (três colunas por proporção) | padroes.md 1.1: divisões permitidas | Conferência e stocks em 6 + 6 quando os dois existem. "Frequência e média" ao lado da grade, em 8 + 4, em vez de abaixo |
| PE-11 | Análise | hierarquia | TELA | `page_layout:156`: a conferência vem antes de "Proventos mensais" | padroes.md 1.2: depois dos indicadores vem o gráfico. `ux-experiencia-clara` design.md, Proventos: gráfico depois do apoio. telas.md §6 lista a conferência por último | Mover a conferência para depois de "Maiores pagadores". Com pendência, só o selo "a conferir" chama a atenção: ver D4 |
| PE-12 | Conferência e stocks com valores ocultos | estados | TELA | `page_layout:156` e `:180`; `widgets/stock_income_card.dart:23` | padroes.md 2: mostrar a estrutura com máscaras e não mudar de tamanho. pendencias.md já registra o defeito dos stocks | Mostrar os dois com dinheiro mascarado e contagens visíveis. Precisa de D5, porque tasks.md da `ds-cume` deixou a cobertura "a confirmar" |
| PE-13 | Falha ao atualizar | estados | TELA | `page_layout:109` e `:111` sem `staleSince`; `lib/shared/portfolio/portfolio_read_status.dart:26` também não passa. Nenhum `CntFreshness` na área | padroes.md 2: o dado e de quando ele é | Passar `staleSince`, que `CntLoadFailure` já aceita (`core/cnt_loading.dart:422`), se a hora estiver no estado (ver Não verificado) |
| PE-14 | Mapa anual, carregando | estados | TELA | `page_heatmap:22`: o resumo só existe com `summary` pronto | padroes.md 2: a forma do que vem; telas.md, regra 5 | `CntMetric` com valor nulo mostra o esqueleto. Reservar o resumo e a barra durante a carga |
| PE-15 | Extrato vazio | estados | TELA | `page_statement:105`: sem `onAction` | padroes.md 2: por que está vazio e o que fazer. Prancha Componentes, "Vazio": botão "Registrar movimentação" | Ações "Registrar" e importar de `PortfolioEntryActions` (`core/cnt_empty_portfolio_state.dart:14`) |
| PE-16 | Histórico vazio | estados | TELA | `pages/ledger_panel.dart:356`: sempre "filtros selecionados", mesmo sem filtro, e sem ação | padroes.md 2: tipo certo de vazio | Com filtro: `filtered` com "Limpar filtros". Sem filtro: `unavailable` ou `first`, conforme a cobertura |
| PE-17 | Extrato, "Limpar filtros" | estados | TELA | `page_statement:66`: limpa grupo e mês, e a busca fica. A ação do vazio (`:21`) limpa tudo | padroes.md 4.2: o botão diz o que acontece | Usar a mesma função `clear` nos dois |
| PE-18 | Todas | estados | DS | Nenhum estado de conexão chega à página; em `lib/core/widgets` a frase só existe em comentário (`core/cnt_loading.dart:436`) | padroes.md 2: `CntNotice` no topo do conteúdo | Resolver uma vez na moldura, não aqui. Encaminhar à onda da moldura |
| PE-19 | Falha total em Proventos | estados | TELA | `page_layout:28`: `CntPageScaffold` sem `tabs` nem `controls` | `core/cnt_page_scaffold.dart:44`: o estado troca só o que está abaixo das abas | Passar as abas também no estado de falha |
| PE-20 | Histórico, resultado da consulta | componente | TELA | `pages/ledger_panel.dart:312` a `:331` e `:365`: quatro a cinco `Text` sem papel tipográfico | telas.md, regra 2; componentes.md: `CntKeyValue` e `CntStatStrip` | Registros conhecidos e soma em `CntStatStrip`; base e cobertura em `caption`. Tirar o texto "Filtros aplicados", que repete as etiquetas do `CntFilterBar` |
| PE-21 | Histórico, valores | componente | TELA | `pages/ledger_panel.dart:195`, `:216`, `:352`: dinheiro em `Text`, máscara sem "R$" | padroes.md 4.1 e componentes.md: dinheiro em `CntAmount` | `CntAmount` nas linhas e nos totais. "Sem cobertura" só quando o valor é nulo |
| PE-22 | Histórico, período | componente | DS | `widgets/ledger_date_range.dart:11` repete `CntDateRange` (`core/cnt_dates.dart:195`) | componentes.md: `CntDateRange` substitui `LedgerDateRange`. tasks.md da `ds-cume` adiou: o componente não avisa data inválida | Dar a `CntDateRange` um aviso de validade, migrar a tela e apagar `LedgerDateRange` e a sua história |
| PE-23 | Histórico, paginação | componente | DS | `pages/ledger_panel.dart:404`: `_CursorPager` feito à mão | telas.md §7: "Paginador do componente no lugar do feito à mão". `CntPager` exige `totalPages` (`core/cnt_pagination.dart:46`) | Variante por cursor em `CntPager` ("Página 2", sem total), com história e imagem |
| PE-24 | Histórico, filtros de Classe, Origem e Situação | componente | TELA | `pages/ledger_panel.dart:276`: texto livre, e o valor tem de ser digitado como a API grava ("Pago", `:120`) | componentes.md: `CntSelectField` para valor de lista | Classe em `CntSelectField`. Origem e Situação só se houver lista: o contrato declara texto livre (D6) |
| PE-25 | Painel do registro | componente | TELA | `page_details:171`, `:244` a `:253`: máscaras "•••••" e moeda montadas à mão, em `Text` | padroes.md 2: máscara na largura do valor | `CntAmount` com `currency` no dinheiro em real e dólar, `CntMaskedValue` no restante |
| PE-26 | Pagadores, classe e resumo do mapa | componente | TELA | `widgets/dividend_payers_card.dart:153`, `page_details:64`, `widgets/position_income_summary.dart:33`: "R$ •••••" escrito três vezes | padroes.md 2 e a máscara única do sistema | Usar `CntChartFrame.maskedAmount` ou uma constante pública de `cnt_mask.dart` |
| PE-27 | Todas | vocabulario | TELA | "A receber" (`page_income:60`), "Anunciado" (`widgets/dividend_payers_card.dart:232`, `core/cnt_analytical_charts.dart:255`), "Previsto" (`core/cnt_analytical_charts.dart:371`, `widgets/statement_widgets.dart:198`) para o mesmo dinheiro na mesma tela | `CntTerm.proventosAnunciados` ("A receber"); prancha Graficos e graficos.md 3.4 e 3.5 dizem "Previsto" | Uma palavra por conceito. A escolha é D7, porque a especificação da área exige `Anunciado` |
| PE-28 | Maiores pagadores, colunas DY e YoC | vocabulario | TELA | `widgets/dividend_payers_card.dart:29` e `:338`: rótulo e ajuda escritos à mão | padroes.md 4.2: texto de `CntTerm`, com ajuda na primeira ocorrência | `CntSortHeading.term`, que existe (`core/cnt_table.dart:83`), com `rendimento12m` e `rendimentoSobreCusto`. Mesmo cuidado na legenda "DY" (`page_income:98`) |
| PE-29 | Meses | vocabulario | TELA | `widgets/income_heatmap.dart:39` ("Jan"), usado em `page_navigation:7`, `page_statement:60`, `page_heatmap:161`; o cabeçalho de mês já usa "dez/2026" | padroes.md 4.1: três letras minúsculas | Uma fonte só, em `CntFormat`, em minúsculas |
| PE-30 | Extrato e histórico | vocabulario | TELA | `page_navigation:43` e `pages/ledger_panel.dart:98`: "Escolher período" abre "Histórico da carteira", cujos filtros não alteram o extrato (`:69`); a exportação em CSV fica escondida ali | padroes.md 4.2: o botão diz o que acontece. `ux-experiencia-clara` nomeou "Escolher período" | Alinhar o nome do botão e o do painel. Decisão D8 |
| PE-31 | Histórico | vocabulario | TELA | `pages/ledger_panel.dart:146`: "Status"; a tabela diz "Situação" (`widgets/statement_widgets.dart:310`) | padroes.md 4.2: um nome por conceito | "Situação" nos dois |
| PE-32 | Mapa e detalhe | vocabulario | TELA | `widgets/income_heatmap.dart:95`: "N/D" em toda célula vazia com cobertura incompleta; também `widgets/position_income_summary.dart:31` e `page_details:173` | padroes.md 4.1 e graficos.md 4.5: travessão. A especificação da área proíbe repetir "N/D" em cada célula vazia no celular | Travessão na célula. O aviso de cobertura, que já existe no topo, e a nota da grade explicam a falta. Ajustar a nota (`page_heatmap:119`) |
| PE-33 | Extrato, cabeçalho de mês | hierarquia | TELA | `widgets/statement_widgets.dart:348`: rola com a lista; só o nome das colunas fica preso (`core/cnt_pagination.dart:477`) | telas.md §7: "cabeçalho preso e subtotal". tasks.md da `ds-cume`: "Confirmar" | Decisão D9. Se for para prender, o `CntPagedList` precisa aceitar grupos |
| PE-34 | Extrato | hierarquia | TELA | `page_navigation:22` e `widgets/statement_widgets.dart:99`: a tela abre com contagem e faixa, sem valor em `hero` | padroes.md 1.2 e telas.md, regra 2, pedem um valor principal; telas.md §7 não o define | Não inventar. Decisão D2 |
| PE-35 | Limiares e medidas locais | token | TELA | Larguras escritas à mão: `page_layout:104` (680), `page_income:217` (1040), `page_statement:141` e `:185` (620, 930), `page_navigation:16` (285, 348), `widgets/statement_widgets.dart:131` e `:300` (520, 800), `widgets/position_income_summary.dart:97` (935), `page_details:120` (768). Vão "12": `widgets/ledger_date_range.dart:94`, `pages/ledger_panel.dart:275`. O verificador de literais não os vê | padroes.md 9 e `CntBreakpoint`, `CntSpace` | `CntBreakpoint.tablet.min` no 768 e `CntSpace.x3` no 12. Os limiares de conteúdo viram constantes com nome no arquivo, sem mudar o valor |
| PE-36 | Todas | responsivo | TELA | Nenhuma história de tela no Widgetbook nem imagem; os testes vão até 1440 (`test/features/portfolio_assets_dividends_depth_test.dart:1190`) | padroes.md 7: telas em 390, 768, 1200 e 1440 | História das composições com dados de exemplo e teste sem estouro em 1920 e 2560 |

Movimento: nenhuma lacuna encontrada. A área não tem duração nem curva própria; só `CntMotion.debounce` (`widgets/statement_widgets.dart:143`). Acessibilidade: nenhuma lacuna confirmada só pela leitura. Os alvos vêm dos componentes, os títulos têm `header` e a falta de prova está em Não verificado. Violeta cheio: nenhum botão principal nas duas telas, o que respeita a regra.

Já decidido ou sem dado, e por isso fora da lista: divisão por classe em "Proventos mensais", sinal de entrada e saída, intervalo de datas na página do Extrato, total só para registros do mesmo tipo, crescimento sem o ano em andamento (`pendencias.md`).

## Largura acima de 1440

Largura útil hoje, com margem de 32: janela de 1920 com barra aberta (252) dá 1604, abaixo do teto; com trilho (76) dá 1780, e o teto corta 100. Em 2560, dá 2244 com barra aberta e 2420 com trilho: sobram de 564 a 740. A 1920 com barra aberta, retirar o teto não muda nada.

**Análise**
- Estica bem: "Maiores pagadores". A faixa de meses e a barra de participação já têm limite (160 e 132, `widgets/dividend_payers_card.dart:452` e `:480`).
- Precisa refluir: valor principal e indicadores (PE-03), gráficos (PE-04), rosca (PE-05), sanfonas (PE-10), textos (PE-09). Em 2244, cada um dos três indicadores teria 748 e o gráfico mensal ficaria com proporção perto de 7 para 1.
- Cuidado: "Maiores pagadores" só vira tabela com 800 a 984 de área interna (`:162`). Em 8 de 12 colunas isso cabe em 2560, mas não em toda janela acima de 1440. A faixa de D1 tem de garantir essa largura.

**Mapa anual**
- Estica bem: `CntHeatGrid` divide a sobra entre os 12 meses (`core/cnt_heat_grid.dart:160`). Em 2244, cada célula teria perto de 164 de largura por 44 de altura.
- Precisa refluir: "Frequência e média por mês" ao lado da grade (PE-10), o que também reduz a célula. Resumo já fica em duas colunas a partir de 935 e continua. Busca limitada (PE-06).

**Extrato**
- Estica bem: a tabela, por proporção. O valor continua alinhado à direita.
- Precisa refluir: busca (PE-06), resumo e "Previstos" (PE-08), observação em coluna própria (PE-07).
- Precisa de decisão: colunas novas (D3) e valor principal (D2).

**Painéis**
- Metade da janela, de 560 a 960. Não dependem do teto e não mudam.

## Arquivos que a onda tocaria

Tela:
- `lib/features/dividends/presentation/pages/dividends_ledger_page.dart` e as partes `_layout`, `_income`, `_details`, `_heatmap`, `_statement`, `_navigation`
- `lib/features/dividends/presentation/pages/ledger_panel.dart`
- `lib/features/dividends/presentation/widgets/`: `statement_widgets.dart`, `dividend_payers_card.dart`, `income_heatmap.dart`, `position_income_summary.dart`, `payment_reconciliation_card.dart`, `stock_income_card.dart`, `ledger_date_range.dart` (sai), `monthly_income_summary.dart` (só conferência)
- `lib/widgetbook/analysis_preview.dart` (usa `LedgerDateRange`) e uma história nova de tela

Fundamentos, antes desta onda e compartilhado com outras áreas:
- `lib/core/theme/cnt_tokens.dart`, `lib/core/widgets/cnt_page_scaffold.dart`, `lib/widgetbook/token_tables.dart` (cita `contentMax`), `openspec/contracts/design-tokens.json` (republicado)
- `lib/core/widgets/cnt_pagination.dart` (cursor), `lib/core/widgets/cnt_dates.dart` (validade), `lib/core/widgets/cnt_filter_bar.dart` (largura da busca)
- `lib/core/widgets/cnt_analytical_charts.dart`, só se D7 mudar a legenda. O gráfico mensal também é usado na Visão geral (`lib/features/portfolio/presentation/widgets/overview_lens_cards.dart`)
- `lib/shared/portfolio/portfolio_read_status.dart` (hora do dado, PE-13), usado por várias telas

Testes que cobrem a área:
- `test/features/portfolio_assets_dividends_depth_test.dart` (o principal: larguras, estados, extrato, mapa)
- `test/features/dividends/`: `dividend_payers_card_test.dart`, `statement_visibility_test.dart`, `payment_reconciliation_test.dart`, `stock_income_test.dart`, `ledger_scope_test.dart`
- `test/ledger_panel_test.dart`, `test/features/ux_income_risk_wave_test.dart`, `test/features/ux_honest_states_test.dart`, `test/features/privacy/personal_figures_mask_test.dart`, `test/app/journey_slots_test.dart`, `test/core/widgets/filter_controls_test.dart`
- `test/core/widgets/cnt_page_scaffold_test.dart` (cita `contentMax`)
- Imagens que mudam: `test/golden/navegacao/cnt_pager`, `test/golden/entrada/cnt_date_range`, `test/golden/superficie/cnt_page_scaffold`
- Nascem: teste em 1920 e 2560 das três telas; teste de valores ocultos com a conferência e os stocks à vista

Reversão: a onda não toca domínio, bloc nem rota. Reverter o PR da tela basta. O teto de 1680 é revertido no PR de fundamentos.

## Decisões do responsável

| # | Pergunta | Opções | Recomendação |
|---|---|---|---|
| D1 | A partir de que largura a grade reflui para telas grandes? Vale para todas as áreas | a) Uma faixa nova em `CntBreakpoint`, com um número escolhido por você. b) Sem faixa: cada bloco reflui pela própria largura | a), medida pela área útil e não pela janela, porque a barra lateral muda 176. O número precisa ser seu |
| D2 | O Extrato deve ter um valor principal? | a) Não: segue telas.md §7, só a faixa. b) Sim, e qual: proventos recebidos ou aportes menos retiradas | a). Somar o extrato não tem leitura, e o valor mudaria com o filtro |
| D3 | A tabela do Extrato ganha colunas em telas grandes? Quantidade, valor unitário e taxas já existem no registro e hoje só aparecem no painel | a) Só a observação. b) Observação, quantidade e valor unitário. c) Nada | b), com quantidade e valor unitário mascarados quando os valores estão ocultos |
| D4 | Conferência com o arquivo: onde fica? | a) Depois de "Maiores pagadores". b) No topo só quando há algo a conferir. c) Como está | a). Se preferir b), com pendência ela vira aviso curto no topo e a lista fica embaixo |
| D5 | Conferência e "Proventos de stocks" com valores ocultos | a) Mostrar com máscara. b) Continuar escondendo | a), que é a regra de padroes.md 2 |
| D6 | Situação e Origem no histórico: há lista fechada de valores? | a) A API publica a lista. b) Continua texto livre | b) agora, com exemplo no campo. a) depende da API e fica fora desta mudança |
| D7 | Palavra única para o que ainda não foi pago | a) "A receber". b) "Previsto". c) Manter as três | a), que é o termo de `CntTerm` e diz que já foi anunciado. Exige MODIFIED em `dividends-and-ledger`, que hoje escreve `Anunciado`, e revê a legenda "Previsto" de graficos.md |
| D8 | Botão "Escolher período" abre "Histórico da carteira" | a) Botão "Histórico e exportação". b) Painel passa a se chamar "Escolher período". c) Manter | a). O nome atual foi decidido em `ux-experiencia-clara`, por isso é pergunta |
| D9 | Cabeçalho de mês do Extrato preso ao rolar | a) Prender junto com as colunas. b) Manter como está | b). A página padrão é curta, e prender exige grupos no `CntPagedList` |

## Não verificado

- O app não foi aberto. O comportamento em 1920 e 2560 vem da leitura do código e de conta, não de imagem. O print do responsável foi usado só pela descrição da tarefa.
- Que hora usar em `staleSince` (PE-13). `lib/features/portfolio/application/portfolio_view.dart:22` tem `lastQuotesUpdatedAt`, que é a hora das cotações, e não a da carteira nem a dos proventos.
- Contraste, ordem de foco, texto a 200% e leitor de tela nas telas montadas. `tasks.md` da `ds-cume` diz que painéis, histórico, conferência e estados de carga só têm teste, sem conferência visual.
- Densidade compacta nas três telas: sem imagem nem teste encontrado.
- O cartão `AppJourneyNextStep`, que é da área Travessia, e a sua largura acima de 1440.
- Os valores que a API devolve em `status` e `source` do histórico: o contrato os declara como texto.
