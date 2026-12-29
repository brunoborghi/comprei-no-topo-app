# Inventário e lacunas: Visão geral e Pendências

Caminhos abreviados: `P/` = `lib/features/portfolio/presentation/`, `W/` = `lib/core/widgets/`, `M/` = `lib/features/market_news/presentation/widgets/`, `S/` = `lib/shared/portfolio/`.

Categoria A: `openspec/flutter-overrides.md` protege de modo geral páginas e widgets das features. A coluna abaixo diz só o que tem item próprio na lista.

## Superfícies

| Superfície | Rota | Arquivo | Componentes Cnt | Imagem/história | Categoria A |
|---|---|---|---|---|---|
| Visão geral, página | `/visao-geral` | `P/pages/portfolio_overview_page.dart`, composta em `lib/app/portfolio_overview.dart` | `CntPageScaffold` (lead, body, aside) | Sem imagem de tela. Capturas fora do conjunto padrão em `test/widgetbook/onda10_visao_geral_capture.dart` (390, 800, 1440). Sem história da tela | Sim: ordem dos blocos por visão |
| Lembrança da Travessia | idem | `lib/features/journey/presentation/widgets/journey_recall_line.dart` | `CntCardSurface`, `CntJourneyHead`, `CntButton.ghost`, `CntIconButton` | Sem imagem da linha na tela | Área da Travessia |
| Aviso de conferência | idem | `P/widgets/overview_sections.dart:53` | `CntBanner` | Só a do componente | Não |
| Valor principal e faixa de indicadores | idem | `P/widgets/overview_sections.dart:77` | `CntMetric.hero`, `CntAmount`, `CntFreshness`, `CntLensSwitch`, `CntStatStrip`, `CntDelta` | Imagem de `cnt_stat_strip`. A faixa vazia aparece em `loading_page_preview.dart` | Sim: seletor de visão, topo e numerais |
| Nota das cores de classe | idem | `P/widgets/class_colors_note.dart` | `CntNotice` | Só a do componente | Texto de `CntVoice` |
| Evolução do patrimônio, mensal e por dia | idem | `P/widgets/overview_wealth_card.dart`, `overview_history.dart` | `CntSectionCard`, `CntChartTabs`, `CntSummitChart`, `CntStatStrip` | Imagem de `cnt_summit_chart` | Sim: topo e alfinetes |
| Próximos proventos, Progresso FIRE, Alertas monitorados | idem | `P/widgets/overview_sections_operations.dart` | `CntLinkCard`, `CntProgress`, `CntCardSurface` | Imagem de `cnt_link_card` | Não |
| Mercado hoje, Boletim Focus e Últimas notícias | idem | `M/market_indices_and_news_row.dart` | `CntSectionCard`, `CntQuoteTile`, `CntLinkCard`, `CntDataRow` | Só as dos componentes | Não |
| Rentabilidade contra índices | idem | `P/widgets/overview_lens_cards.dart:82`, `portfolio_return_comparison.dart` | `CntSectionCard`, `CntBenchmarkReturnChart`, `CntChartReference` | Só as dos componentes | Ordem |
| Rentabilidade mensal | idem | `P/widgets/overview_lens_cards.dart:152` | `CntReturnsTable` | Imagem de `cnt_returns_table` | Ordem |
| Risco × retorno por classe | idem | `P/widgets/overview_lens_cards.dart:179` | `CntRiskReturnScatter` | Só a do componente | Ordem |
| Atribuição de resultado por classe | idem | `P/widgets/overview_lens_cards.dart:223` | `CntContribution`, `CntStatStrip` | Só a do componente | Ordem |
| Alocação por classe e Metas por classe | idem | `P/widgets/overview_lens_cards.dart:260`, `allocation_goals_card.dart:314` | `CntAllocationBar`, `CntDriftChart`, `CntEqualHeightRow` | Só as dos componentes | Ordem |
| Proventos mensais | idem | `P/widgets/overview_lens_cards.dart:330` | `CntStackedDividendsChart` | Só a do componente | Ordem |
| Renda passiva | idem | `P/widgets/overview_lens_cards.dart:398` | `CntStatStrip` | Só a do componente | Ordem |
| Maiores altas e quedas, 5 maiores posições | idem | `P/widgets/overview_sections_ranking.dart` | `CntTableHeader`, `CntDataRow`, `CntRecord`, `CntAssetLogo`, `CntSparkline` | Só as dos componentes | Ordem |
| Mapa de posições (segunda visão) | idem | `P/widgets/overview_sections_ranking.dart:31` | `CntTreemap`, `CntSegmentedTabs` | Imagem de `cnt_treemap` | Não |
| Risco (resumo) | idem | `P/widgets/overview_sections_risk.dart` | `CntStatStrip`, `CntMetric` | Só a do componente | Ordem |
| Visão geral: carregando | idem | esqueleto de cada bloco com `summary == null` | `CntAreaSkeleton`, `CntPending` | Só a faixa, em `loading_page_preview.dart` | Não |
| Visão geral: falha sem dado | idem | `P/pages/portfolio_overview_page.dart:177` | `CntLoadFailure` `page` | Só a do componente | Não |
| Visão geral: dado antigo | idem | `P/pages/portfolio_overview_page.dart:384` | `CntLoadFailure(stale)` com hora | Só a do componente | Não |
| Visão geral: parcial | idem | `P/widgets/overview_sections.dart:285` | texto e `CntActionLink` "Ver quais" | Não | Não |
| Visão geral: valores ocultos | idem | todos os blocos | `CntAmount`, `CntMaskedValue` | Capturas `*-oculto` | Sim: máscara |
| Visão geral: vazio, primeira vez | idem | `W/cnt_empty_portfolio_state.dart:42` | `CntEmptyState`, `CntPressable` | Imagem de `cnt_empty_portfolio_state` | Texto de `CntVoice` |
| Guia de começo (diálogo) | sobre a tela | `W/cnt_empty_portfolio_state.dart:66` | `CntDialog` `wide` | Mesma peça | Não |
| Visão geral: sem posição aberta | idem | `W/cnt_empty_portfolio_state.dart:281` | `CntEmptyState` | Imagem de `cnt_closed_portfolio_state` | Não |
| Aviso flutuante "Novo topo" | idem | `P/pages/portfolio_overview_page.dart:124` | `showCntMoment` | Só a do componente | Texto de `CntVoice` |
| Folha de detalhe do mapa, no celular | não alcançada | `W/cnt_treemap.dart` | folha do componente | Não | A tela só oferece o mapa a partir de 1040 |
| Pendências, página | `/pendencias` | `P/pages/portfolio_issues_page.dart` | `CntPageScaffold`, `CntCount`, `CntCardSurface` | Sem imagem de tela | Não |
| Cartão "A conferir" | idem | `P/pages/portfolio_issues_page.dart:207` | `CntDisclosure`, `CntStepHeading`, `CntButton`, `CntActionLink` | Só as dos componentes | Não |
| Lista longa de uma pendência, com busca e páginas | idem | `P/widgets/portfolio_issue_details.dart:129` | `CntSearchField`, `CntPager`, `CntDivider` | Só as dos componentes | Não |
| Atualizações automáticas | idem | `P/pages/portfolio_issues_page.dart:173` | `CntSectionCard`, `CntDisclosureGroup` | Só as dos componentes | Não |
| Histórico de rentabilidade (sanfona) | idem | `P/widgets/management_returns_table.dart` | `CntUnderlineTabs`, `CntTableHeader`, `CntDataRow`, `CntDelta`, `CntKeyValueList` | Não | Abas |
| Metodologia (popover) | idem | `P/widgets/management_returns_table.dart:105` | `CntPopover` | Não | Não |
| Pendências: carregando | idem | `IssuesLoading`, `:26` | `CntAreaSkeleton.custom` | História em `loading_page_preview.dart` | Não |
| Pendências: tudo em dia, vazia, falha | idem | `:155` a `:172`, `:190` | `CntEmptyState`, `PortfolioReadFailure` | Só as dos componentes | Não |
| Pendências: valores ocultos | idem | `:53` | `CntEmptyState` `masked` | Não | Ver decisão 6 |
| Editor de metas por classe | `/risco?tab=metas` | `P/widgets/allocation_goals_card.dart:31` | `CntAllocationBar.withTarget`, `CntSliderField`, `CntNumberField` | Fica na pasta desta área e aparece só em Risco | Tratar na onda de Risco |
| Filtros da carteira | Meus ativos, Notícias, Calendário | `S/portfolio_filters.dart` | `CntFilterBar`, `CntFilterChip` | História em `portfolio_filter_preview.dart` | Não aparece na Visão geral |

Não há painel lateral próprio, menu nem folha inferior nas duas telas.

Código sem uso visto no caminho: `lib/app/pages/foundation_overview_page.dart` e `section_placeholder_page.dart` (nenhuma referência em `lib` nem em `test`). `OverviewHistory.balances` e `OverviewHistory.coverage` (`P/widgets/overview_history.dart:199` e `:238`) não são chamados em `lib`.

## Lacunas

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|---|
| VG-01 | As duas telas | largura | DS | `W/cnt_page_scaffold.dart:92`, `lib/core/theme/cnt_tokens.dart:144` | Pedido do responsável: 100% da largura útil | Retirar o teto de 1680. Atualizar `padroes.md` 1.1, `componentes.md` e `tokens.md` |
| VG-02 | Visão geral | largura | DS | `P/pages/portfolio_overview_page.dart:414` a `:417` põe os nove blocos no `body`, ao lado do `aside`. `W/cnt_page_scaffold.dart:215` alinha as colunas no topo | `telas.md` 1: só o gráfico divide a linha com os três cartões. Os blocos vêm abaixo, na largura toda | O `aside` termina muito antes do `body` e deixa uma faixa vazia de até 392 até o fim da página, já em 1200. Criar no scaffold uma região depois do par `body` + `aside`, na largura toda, e passar os blocos para ela. Abaixo de 1200, manter a ordem de hoje: gráfico, cartões, blocos, mercado |
| VG-03 | Visão geral, blocos | largura | TELA | `P/widgets/overview_lens_blocks.dart:89` empilha tudo numa coluna | `padroes.md` 1.1 permite 6 + 6 | Pares de gráficos vizinhos lado a lado, sem mudar a ordem. Ver decisão 1 |
| VG-04 | Coluna lateral | largura | DS | `W/cnt_page_scaffold.dart:50` e `:202`: 29% da largura, preso entre 320 e 392 | `padroes.md` 1.1: as larguras de 29% migram para 8 + 4 ou 7 + 5 | Decidir a regra acima de 1440. Ver decisão 2 |
| VG-05 | Faixas de indicadores | largura | DS | `W/cnt_stat_strip.dart:29`: divide a largura toda pelo número de itens, sem máximo. Faixas de dois itens em `P/widgets/overview_lens_cards.dart:251`, `overview_wealth_card.dart:182` e `W/cnt_returns_table.dart:79` | Nenhuma fonte define. A prancha Main põe o valor principal e três indicadores na mesma linha | Em 2244 px, quatro itens ficam com 561 cada e dois, com mais de 1000. Ver decisão 3 |
| VG-06 | Gráficos da tela | largura | DS | `lib/core/theme/cnt_chart_theme.dart:122` a `:138`: a altura para em 320 a partir de 720 de largura | `graficos.md` 2.7: 300 a 340 a partir de 720. Nada acima disso | Resolver primeiro pela divisão em pares. Para o que ficar sozinho na linha, ver decisão 4 |
| VG-07 | Mapa de posições | largura | DS | `W/cnt_treemap.dart:184` usa a mesma altura máxima de 320 | `telas.md` 1 só pede o mapa a partir de 1040 | Numa linha de 2244 a proporção passa de 6 para 1 e as células viram tiras. Mesma decisão 4 |
| VG-08 | Pendências, cartões | largura | TELA | `P/pages/portfolio_issues_page.dart:244`, `:262`, `:293`, `:295`: texto sem limite | `componentes.md`, `CntPageScaffold`: texto corrido até `readingMax` (680) | Já passa de 680 em 1440. Envolver efeito e passos em `CntReadingWidth`. O cartão continua na largura toda |
| VG-09 | Visão geral, coluna lateral com texto grande | responsivo | TELA | `P/pages/portfolio_overview_page.dart:222`, `:293` e `:417` | `componentes.md`: `aside` é uma coluna de 320 a 392 | Com texto acima de 130%, `beside` fica falso, e o painel de mercado recebe `isWide` verdadeiro se `scaledWidth >= 1040`. Só que o `aside` continua na lateral, porque o scaffold olha apenas a janela. Índices e notícias são desenhados em 5:7 dentro de 392 px. Ocorre em 1920 com 150% e em 2560 com 200%. Decidir a forma pela largura do próprio painel |
| VG-10 | Coluna lateral das duas telas | a11y | DS | `W/cnt_page_scaffold.dart:184` ignora a escala do texto. `P/pages/portfolio_issues_page.dart:185` também | `padroes.md` 6: a 200%, linhas empilham | O scaffold passa a considerar a escala do texto ao abrir o `aside`. As telas deixam de repetir a conta |
| VG-11 | Títulos de card com períodos | responsivo | DS | `W/cnt_primitives.dart`, `stackHeader`: empilha a ação se o card tiver menos de 840 | `telas.md` 1 e prancha Main: título e períodos na mesma linha em 1440 | Em 1440, com a barra aberta, o card tem 766 px e o período desce. Empilhar só quando título e ação não couberem, sem limite fixo |
| VG-12 | Altura dos gráficos de linha | token | TELA | `P/pages/portfolio_overview_page.dart:246` a `:250`: 320, 280 ou 210 pela janela | `graficos.md` 2.7: altura pela largura da área, 260 de 420 a 719 e de 300 a 340 a partir de 720 | O valor 280 não existe na regra. Tirar as três alturas e deixar `CntChartTheme.heightFor` decidir |
| VG-13 | Altura dos gráficos com texto a 200% | a11y | TELA | Mesma linha: a altura passada vence a conta em `W/cnt_chart_frame.dart:477` | `graficos.md` 2.7: a 200%, a altura cresce 20% | Some junto com VG-12 |
| VG-14 | Pendências, ação do primeiro cartão | hierarquia | TELA | `P/pages/portfolio_issues_page.dart:273` e `P/widgets/portfolio_issue_details.dart:117`: `CntButton` cheio. "Registrar" cheio em `W/app_shell_header.dart:105` e `:112` | `componentes.md`, `CntButton`: nenhuma seção repete o violeta cheio do cabeçalho | Usar `CntButton.secondary`. O cartão em destaque já marca a prioridade |
| VG-15 | Pendências, falha sem dado | estados | TELA | `P/pages/portfolio_issues_page.dart:155` e `:190`: aviso no `lead`, tamanho `section`, corpo vazio | `telas.md`, regra 5: o estado ocupa a área do conteúdo. A Visão geral já usa `CntPageStatus.error` | Usar `status: error` com tamanho `page`. `PortfolioReadFailure` precisa aceitar o tamanho |
| VG-16 | Pendências, dado antigo | estados | TELA | `S/portfolio_read_status.dart:22`: não passa `staleSince` | `padroes.md` 2: o dado e de quando ele é | Passar a hora de `lastQuotesUpdatedAt`, como a Visão geral faz em `:388`. Vale para Meus ativos, Extrato e Travessia, que usam a mesma peça |
| VG-17 | As duas telas, sem conexão | estados | TELA | `P/pages/portfolio_overview_page.dart:181` e `:385`, `S/portfolio_read_status.dart:22`: nenhum passa `cause`, que existe em `W/cnt_loading.dart:437` | `padroes.md` 2: dizer que está sem conexão e o que continua valendo | Informar a causa quando o estado a trouxer. Ver "Não verificado" |
| VG-18 | Alocação, carregando | estados | TELA | `P/widgets/overview_lens_cards.dart:288` a `:293`: sem dado, só "Metas por classe" existe | `padroes.md` 2: a forma do que vem | Mostrar também o card de alocação em esqueleto. Hoje a linha passa de um card para dois ao carregar |
| VG-19 | Pendências, carregando | estados | TELA | `P/pages/portfolio_issues_page.dart:82`: `IssuesLoading` entra como conteúdo comum | `componentes.md`: o scaffold recebe o estado e garante a mesma área | Usar `CntPageStatus.loading` |
| VG-20 | Vazio e sem posição aberta | componente | TELA | `P/pages/portfolio_overview_page.dart:195` e `:198` saem sem `CntPageScaffold` | `telas.md`, regra 1: toda página é um `CntPageScaffold` | Usar `CntPageStatus.empty`, com a margem e a rolagem do scaffold |
| VG-21 | Opções do vazio | componente | DS | `W/cnt_empty_portfolio_state.dart`, `_EmptyAction`: card, marcador e seta feitos à mão, com `16`, `10`, `12` e `4` escritos no código | `componentes.md`: `CntLinkCard` leva a outro lugar com ícone, título, apoio e seta | Usar `CntLinkCard`. Conferir se o destaque da primeira opção cabe no tom `featured` |
| VG-22 | Altas, quedas e maiores posições | componente | TELA | `P/widgets/overview_sections_ranking.dart:246` e `:287`: `CntRecord` e `CntAssetLogo` montados à mão. `:252` usa `CntSize.controlSm` como tamanho de logo | `componentes.md`: `CntAssetCell` é a célula de ativo | Adotar `CntAssetCell` onde couber setor e peso. Se não couber, manter `CntRecord` e trocar o tamanho por `CntSize.logoMd` |
| VG-23 | Tela inteira | componente | DS | Nenhuma história monta `PortfolioOverviewPage` ou `IssuesView`. `lib/widgetbook/loading_page_preview.dart` só traz pedaços de espera | `padroes.md` 7: grupo Telas em 390, 768, 1200 e 1440 | Criar as duas histórias com dados fictícios e incluir uma largura grande |
| VG-24 | Mapa de posições | vocabulario | TELA | `P/widgets/overview_sections_ranking.dart:64`: "cor: variação do dia" fixo. `W/cnt_treemap.dart:248` permite trocar a cor para Classe | `padroes.md` 4.2: o subtítulo traz a base | Deixar só "Tamanho: % da carteira · variação do dia" ou acompanhar o modo escolhido |
| VG-25 | Distância do topo | vocabulario | DS | `W/charts/cnt_summit_chart.dart`, `CntSummitMetric`: rótulo escrito no componente, sem `CntTerm` | `padroes.md` 4.2: rótulo de `CntTerm`, com ajuda na primeira ocorrência | Criar o termo com ajuda. O texto da ajuda precisa de aprovação |
| VG-26 | Mercado hoje | vocabulario | TELA | `M/market_indices_and_news_row.dart:188` "Mercado hoje e Boletim Focus" e `:172` "IBOVESPA" | `telas.md` 1 e a especificação dizem "Mercado hoje". `padroes.md` 4.2: sem maiúsculas forçadas | "Mercado hoje" e "Ibovespa". O Focus já tem título na própria linha |
| VG-27 | Percentuais e dinheiro | vocabulario | TELA | `P/widgets/overview_sections.dart:200`, `:205`, `:233`, `:256`, `portfolio_return_comparison.dart:164`, `management_returns_table.dart:190`, `overview_sections_operations.dart:87` usam `AppFormatters` | `padroes.md` 4.1: `CntFormat` é o único lugar que formata | Trocar pela chamada direta. O texto na tela não muda, porque `AppFormatters` só repassa |
| VG-28 | Filtros da carteira | token | TELA | `S/portfolio_filters.dart`: `spacing: 8`, `runSpacing: 2`, `SizedBox` de 4, 16 e 32, `maxWidth: 400` | `tokens.md`: espaço por `CntSpace` | Trocar os espaços pelos tokens de mesmo valor. O verificador aceita números da escala e por isso não acusa. Executar na onda de Meus ativos ou Mercado, donas das telas |
| VG-29 | Limites de largura das telas | token | TELA | `P/widgets/overview_sections_ranking.dart:175` usa 640, fora de `CntBreakpoint`. O mesmo 640 está em `CntSectionCard` (`W/cnt_primitives.dart`) | `padroes.md` 1.1: faixas 600, 768, 1200 e 1440 | Usar o preenchimento padrão do card, sem repetir a conta na tela. O limite passa a ter um só dono |

Sem lacuna encontrada: cor, fonte, raio e duração escritos à mão (`literals_check.cjs` não acusa nenhum arquivo desta área), Material genérico (`material_check.cjs` em zero), movimento fora de `CntMotion`, sinal de menos (`CntFormat`) e máscara de dinheiro nos blocos lidos.

Diferenças da prancha que não são lacunas, porque decisão posterior vale mais: abas Patrimônio e Rentabilidade num card só, Alocação na coluna lateral, variação do dia da carteira (o domínio não a tem) e resultado como selo do valor principal. As fontes são `telas.md` 1, `lentes.md` 3 e `pendencias.md`.

## Largura acima de 1440

Contas pelo código, com barra lateral de 252 aberta, margem 32 e densidade confortável (vão de 32):

| Janela | Conteúdo hoje | Sobra à direita, sem a margem | Conteúdo sem o teto | Coluna principal | Coluna lateral |
|---|---|---|---|---|---|
| 1440 | 1124 | 0 | 1124 | 766 | 326 |
| 1920 | 1604 | 0 | 1604 | 1180 | 392 |
| 1920, barra recolhida | 1680 | 100 | 1780 | 1356 | 392 |
| 2560 | 1680 | 564 | 2244 | 1820 | 392 |

Há dois vazios diferentes. O primeiro é o teto de 1680 (VG-01). O segundo é a área abaixo da coluna lateral (VG-02), que existe em qualquer janela a partir de 1200. A captura `negocio-1440-claro.png` da `ds-cume` mostra: a coluna termina perto de 1330 px e a página segue até cerca de 5350. Retirar só o teto não resolve o segundo.

### Visão geral

- **Estica bem:** valor principal, aviso, gráfico de linha ao lado da coluna lateral, linhas de Mercado.
- **Precisa refluir:**
  - Os nove blocos saem de baixo da coluna lateral e usam a largura toda.
  - Gráficos vizinhos formam pares 6 + 6. O limite pode sair de tokens que já existem: cada card precisa de ao menos `CntChartTheme.wideWidth` (720) de área útil. Com o preenchimento de 20 e o vão de 32, dá par a partir de 1552 de conteúdo: um por linha em 1440, dois em 1920 e em 2560.
  - Pares possíveis sem mudar a ordem. Em Fundamentos: rentabilidade com risco × retorno, e rentabilidade mensal com atribuição. Em Técnica: rentabilidade com rentabilidade mensal, e risco × retorno com atribuição.
  - Renda passiva, Risco, Alocação com Metas e Maiores posições ficam sozinhos na linha. Os três primeiros são baixos ou já se dividem. Posições já passa a três colunas com 1000 de área.
- **Precisa de decisão:** faixa de indicadores com itens afastados, largura da coluna lateral, altura do que fica sozinho (evolução do patrimônio, proventos mensais e mapa), distância entre nome e valor na legenda da alocação.
- **Cuidado:** rentabilidade guarda período, índices e a consulta do histórico no próprio estado. Mudar de uma para duas colunas não pode remontar o bloco. O comentário em `portfolio_overview_page.dart:415` explica por que hoje tudo fica montado.

### Pendências

- **Estica bem:** Histórico de rentabilidade (quatro colunas iguais) e a lista com busca e páginas.
- **Precisa refluir:** o texto dos cartões fica em 680. Com atualizações automáticas, a coluna lateral continua. Sem elas, o cartão usa a largura toda.
- **Precisa de decisão:** dois cartões "A conferir" por linha em telas grandes. Ver decisão 5.

### Vazio e sem posição aberta

O vazio fica centralizado, com 1040 no máximo (`W/cnt_empty_portfolio_state.dart`). Ver decisão 7.

## Arquivos que a onda tocaria

Na onda de fundamentos (DS):
- `lib/core/widgets/cnt_page_scaffold.dart`, `lib/core/theme/cnt_tokens.dart`, `openspec/contracts/design-tokens.json` (republicado, se `contentMax` sair)
- `lib/core/widgets/cnt_stat_strip.dart`, `cnt_primitives.dart` (`CntSectionCard`), `cnt_treemap.dart`, `cnt_empty_portfolio_state.dart`
- `lib/core/theme/cnt_chart_theme.dart`, se a decisão 4 mudar a altura
- `lib/core/copy/cnt_terms.dart`, `lib/core/widgets/charts/cnt_summit_chart.dart`
- `lib/widgetbook/token_tables.dart` e as histórias

Na onda da área:
- `P/pages/portfolio_overview_page.dart`, `P/pages/portfolio_issues_page.dart`
- `P/widgets/overview_lens_blocks.dart`, `overview_lens_cards.dart`, `overview_sections.dart`, `overview_sections_operations.dart`, `overview_sections_ranking.dart`, `portfolio_issue_details.dart`, `portfolio_return_comparison.dart`, `management_returns_table.dart`
- `lib/shared/portfolio/portfolio_read_status.dart` (também usado por Meus ativos, Extrato e Travessia)
- `lib/features/market_news/presentation/widgets/market_indices_and_news_row.dart` (só a Visão geral o usa em `lib`)

Fora desta onda: `allocation_goals_card.dart`, classe `AllocationGoalsCard` (Risco), e `lib/shared/portfolio/portfolio_filters.dart` (Meus ativos ou Mercado).

Testes que mudam:
- `test/core/widgets/cnt_page_scaffold_test.dart` (`:38` espera 1680 em 2200)
- `test/features/journey/presentation/journey_tops_test.dart` (`:202` espera 1680 em 2560)
- `test/features/portfolio/overview_lens_test.dart` (ordem medida pelo topo de cada bloco: com pares, dois blocos têm o mesmo topo)
- `test/features/portfolio/overview_priorities_test.dart`, `portfolio_issues_test.dart`, `management_returns_table_test.dart`
- `test/features/portfolio/wealth_daily/wealth_daily_overview_test.dart`
- `test/features/market_news/market_overview_test.dart`, `test/features/mobile_ux_layout_and_data_polish_test.dart`
- Imagens em `test/golden/superficie/cnt_page_scaffold`, `dados/cnt_stat_strip`, `retorno/cnt_empty_portfolio_state` e as dos demais componentes alterados

Testes que nascem:
- Visão geral em 1920 e 2560, nas duas visões: sem faixa vazia, ordem de leitura e estado mantido ao redimensionar
- Visão geral em 1920 a 150% e 2560 a 200% (VG-09). Hoje o teste a 200% só cobre 320 e 1200
- Pendências em 2560: texto até 680, falha em página inteira, hora do dado antigo

Especificação a revisar em `openspec/specs/portfolio-overview/spec.md`:
- "Indicadores com sinais opostos" manda ocultar os percentuais com valores ocultos. Contraria `flutter-overrides.md`, que os mantém visíveis.
- "Evolução Patrimonial sem o botão Recalcular" descreve as abas Patrimônio e Retorno e o botão Rebalancear, que não existem mais. Contraria "Visão geral ordenada pela lente".

A mudança ativa `patrimonio-diario` tem abertas as tarefas 2.2 e 2.5 a 2.7, no mesmo card. A `pendencias-da-carteira` tem abertas as tarefas 2.7 a 2.9, que mexem no conteúdo de Pendências. Combinar a ordem para evitar conflito.

## Decisões do responsável

1. **Blocos em pares em telas grandes.** A ordem dos blocos é Categoria A. Opções: (a) uma coluna, cada bloco na largura toda; (b) pares só entre gráficos vizinhos, lidos da esquerda para a direita, na ordem de hoje; (c) grade livre. Recomendação: (b), a partir da largura em que cada card tem 720 de área útil.
2. **Coluna lateral acima de 1440.** Opções: (a) manter o teto de 392; (b) um terço da largura, a divisão 8 + 4 de `padroes.md`. Recomendação: (a). Com os blocos fora dela, a coluna só traz cartões curtos e o gráfico ganha o espaço.
3. **Faixa de indicadores em telas grandes.** Opções: (a) dividir a largura toda, como hoje; (b) largura máxima por item, alinhados à esquerda; (c) valor principal e indicadores na mesma linha, como na prancha Main. Recomendação: (c) para o topo da Visão geral e (b) dentro dos cards. A opção (b) precisa de um número, que nenhuma referência define.
4. **Altura de gráfico sozinho na linha.** Opções: (a) manter 320; (b) usar o topo da faixa escrita, 340; (c) criar uma faixa nova de altura para áreas muito largas. Recomendação: (c), com o número definido por você depois de ver a história em 2560.
5. **Cartões de Pendências em telas grandes.** Opções: (a) um por linha, com o texto em 680; (b) dois por linha, com o primeiro em destaque na largura toda. Recomendação: (a). A ordem de conferência fica mais clara.
6. **Pendências com valores ocultos.** Hoje a tela troca tudo por uma frase, e o aviso da Visão geral some (`portfolio_overview_page.dart:300`), o que desloca o conteúdo. `padroes.md` 2 pede a estrutura com máscaras. `pendencias.md` registra a cobertura como decisão ainda não revista. Opções: (a) manter; (b) mostrar a tela, já que ela não escreve dinheiro nem quantidade. Recomendação: (b). Muda o teste "Privacidade não monta a carteira nem expõe detalhes".
7. **Vazio em telas grandes.** Opções: (a) bloco centralizado de até 1040, como hoje; (b) alinhado à esquerda na largura toda. Recomendação: (a). É uma mensagem, e não dado.

## Não verificado

- A tela em execução em 1920 e 2560. As larguras vêm de contas sobre o código. Os prints do responsável não foram vistos, só a descrição deles.
- As capturas em `evidencias/onda10/10c-visao-geral` são de antes de `termos-de-mercado` e `patrimonio-diario`, e sem a moldura do app. Servem para a estrutura, e não para os textos.
- Se o estado da carteira distingue falta de conexão de outras falhas (VG-17). Se não distinguir, a lacuna depende de mudança fora da apresentação.
- O que aparece quando só as cotações falham e a carteira foi lida. A tela mostra a última hora, sem tom de dado antigo.
- Os sete períodos do patrimônio em 390 px. O encaixe depende de `CntSegmentedTabs`, que não foi lido.
- Leitor de tela, ordem de foco e contraste em uso. Só o código foi lido.
- Se `CntAssetCell` aceita setor e peso sem mudança (VG-22) e se `CntLinkCard` `featured` equivale ao destaque do vazio (VG-21).
