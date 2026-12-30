# Inventário e lacunas: Travessia, entrada e moldura

Três ondas saem daqui: **T** (Travessia), **E** (entrada e conta) e **M** (moldura e superfícies globais). Cada tabela é dividida nessa ordem.

Referências: `telas.md` está em `openspec/changes/archive/2026-12-28-ds-cume/`. `padroes.md`, `componentes.md`, `tokens.md` e `pendencias.md` estão em `docs/design-system/`. As pranchas são da direção visual. "Spec" é `openspec/specs/<capability>/spec.md`.

Abreviações de caminho: `J/` = `lib/features/journey/presentation/`, `A/` = `lib/features/auth/presentation/widgets/`, `I/` = `lib/features/ai_import_export/presentation/widgets/`, `W/` = `lib/core/widgets/`.

Categoria A: "específica" quer dizer item nomeado em `openspec/flutter-overrides.md`. "Genérica" quer dizer que só vale a regra 6 do arquivo, que cobre toda `presentation/pages`, `presentation/widgets`, `app_shell.dart` e `core/theme`.

Nenhuma tela inteira tem imagem de referência. `test/golden` cobre só componentes. A coluna "Imagem/história" diz o que existe.

## Superfícies

### T. Travessia

| Superfície | Rota | Arquivo | Componentes Cnt | Imagem/história | Categoria A |
|---|---|---|---|---|---|
| Página, pronta | `/travessia` | `J/pages/journey_page.dart`, `J/widgets/journey_content.dart` | CntPageScaffold, CntUnderlineTabs, CntNotice | Prévia `journey_prototype.dart`. Sem imagem | Genérica. Abas: específica |
| Página carregando | `/travessia` | `J/widgets/journey_skeleton.dart` | Esqueletos | Não | Genérica |
| Página, falha | `/travessia` | `J/widgets/journey_content.dart` | PortfolioReadFailure | Imagem só do componente | Genérica |
| Página, vazia | `/travessia` | `J/widgets/journey_content.dart` | CntEmptyPortfolioState.start | Imagem só do componente | Genérica |
| Página, dado antigo e parcial | `/travessia` | `J/pages/journey_page.dart`, `J/widgets/journey_live_sources.dart` | CntNotice | Imagem só do componente | Genérica |
| Aba Linha | `?tab=linha` | `J/widgets/journey_line_tab.dart` | CntJourneyChart, CntJourneyTimeline | Imagem dos dois componentes | Específica |
| Aba Topos | `?tab=topos` | `J/widgets/journey_tops_tab.dart`, `journey_tops_host.dart` | CntCrossingFrame | Imagem do componente. Prévia `journey_topos.dart` | Específica |
| Aba Renda | `?tab=renda` | `J/widgets/journey_income_tab.dart` | CntIncomeStairs, CntProgressRing, CntAmount | Imagem dos componentes. Prévia `journey_renda.dart` | Genérica |
| Aba Hábitos | `?tab=habitos` | `J/widgets/journey_habits_tab.dart` | CntYearRings, CntStepRail, CntLegend, CntEmptyState, CntButton | Imagem dos componentes. Prévia `journey_habitos_prototype.dart` | Específica (entrada única) |
| Aba Retrospectiva | `?tab=retrospectiva` | `J/widgets/journey_retrospective_tab.dart`, `journey_slides.dart`, `journey_index.dart` | CntStoryStage, CntMiniBars, CntMonthDots, CntJourneyTimeline | Imagem dos componentes, sem CntStoryStage | Específica |
| Aba carregando, vazia, sem resposta e com falha | cada `?tab=` | `J/widgets/journey_content.dart:300-316` | Esqueletos, CntEmptyState, CntLoadFailure | Imagem só do componente | Genérica |
| Popover "compras não avaliadas" | Topos | `J/widgets/journey_tops_tab.dart` | CntPopover | Imagem do componente | Genérica |
| Fechamento do mês, painel | sem rota | `J/widgets/journey_closing_flow.dart` | showCntRightDrawer, CntStepRail, CntDriftChart, CntKeyValueList, CntReadingWidth, CntNotice | Não | Genérica |
| Fechamento do mês, página abaixo de 1200 | sem rota | `J/widgets/journey_closing_flow.dart:65-90` | CntIconButton, cabeçalho próprio | Não | Genérica |
| Painel "Editar degraus" (pronto, oculto, falha, limite) | sem rota | `J/widgets/journey_income_editor.dart` | showCntRightDrawer, CntNumberField, CntActionBar, CntEmptyState, CntNotice | Não | Genérica |
| Nota da Travessia por IA | na Retrospectiva | `J/widgets/journey_note_header.dart`, `I/ai_journey_note.dart` | CntPressable, CntReadingWidth, CntDivider. Faixa com a medida de CntNotice | Prévia `journey_nota.dart` | Genérica |
| Linha de lembrança | `/visao-geral` | `J/widgets/journey_recall_line.dart`, `journey_recall_slot.dart` | CntCardSurface, CntJourneyHead, CntIconButton | Não | Genérica |
| Card do próximo degrau | `/proventos` | `J/widgets/journey_next_step_card.dart`, `journey_next_step_slot.dart` | CntCardSurface | Não | Genérica |
| Imagem para compartilhar | gerada | `J/widgets/journey_share_card.dart`, `journey_share_image.dart` | CntBrandMark, CntJourneyPin | Não | Genérica |
| Raio-X aberto da Travessia | painel ≥ 768, página abaixo | `lib/app/journey_asset.dart:81` | showCntRightDrawer | Não | Genérica |

### E. Entrada e conta

| Superfície | Rota | Arquivo | Componentes Cnt | Imagem/história | Categoria A |
|---|---|---|---|---|---|
| Carregador de abertura e checagem da sessão | antes das rotas | `A/auth_login_gate.dart` | CntStartupLoader | Imagem do componente | Genérica |
| Entrada, ≥ 768 (marca + cartão) | antes das rotas | `A/auth_login_gate.dart` | CntPinChart, CntBrandMark, CntButton | Prévia `catalog_auth.dart`. Imagem de CntPinChart | Específica (CntPinChart) |
| Entrada, celular (marca + folha) | antes das rotas | `A/auth_login_gate.dart` | Idem | Idem | Idem |
| Entrada, erro e em espera | antes das rotas | `A/auth_login_gate.dart` | CntNotice, CntButton | Não | Genérica |
| Acesso restrito | antes das rotas | `A/auth_login_gate.dart` | CntStateLayout, CntPinArt, CntBadge | Prévia `catalog_auth.dart` | Genérica |
| Boas-vindas | sobre a primeira tela | `A/auth_welcome_overlay.dart` | CntPinChart | Prévia `catalog_auth.dart` | Genérica |
| Conta, aba Preferências | painel | `A/auth_account_button.dart`, `A/account_appearance.dart`, `A/account_preference_status.dart` | CntCardSurface, CntSegmentedTabs, CntPreferenceSwitch | Não | Genérica |
| Conta, aba Carteira (com estado da conexão) | painel | `A/account_portfolio.dart` | CntNotice, CntLinkCard, CntDisclosure, CntKeyValueList | Não | Genérica |

### M. Moldura e superfícies globais

| Superfície | Rota | Arquivo | Componentes Cnt | Imagem/história | Categoria A |
|---|---|---|---|---|---|
| Barra lateral 252 e trilho 76 | todas ≥ 768 | `W/app_shell_sidebar.dart` | CntDesktopSidebar | Imagem | Específica |
| Cabeçalho 64/56 | todas | `W/app_shell_header.dart` | CntIconButton, CntButton, CntKbd | Junto da barra lateral | Específica |
| Barra inferior 64 | todas < 768 | `W/app_shell.dart` | Peça da moldura | Junto da barra lateral | Específica |
| Folha "Mais" | < 768 | `W/app_shell_actions.dart:102` | showCntSheet, CntLinkCard | História da folha em `layer_stories.dart` | Específica |
| Grade da página | todas | `W/cnt_page_scaffold.dart` | CntPageScaffold | Imagem | Não |
| Painel lateral e folha adaptável | todas | `W/cnt_layers.dart` | showCntRightDrawer, showCntAdaptivePanel, showCntSheet | Imagem de cada um | Não |
| Barra de comandos (diálogo e tela cheia, com vazio e resultados) | Ctrl/⌘ K | `lib/app/cnt_command_bar.dart` | showCntDialog, CntKbd, CntPressable, CntAssetLogo | Não | Não |
| Consulta e calendário abertos pela barra | rota empilhada, sem moldura | `lib/app/cnt_command_bar.dart:63-91` | Nenhum no cabeçalho | Não | Não |
| Página não encontrada | erro de rota | `lib/app/router/missing_page.dart` | Nenhum. Texto de CntVoiceCopy | Não | Não |
| Administração (checando, restrita, no ar, fora do ar) | `/admin` | `lib/features/admin/presentation/pages/admin_panel_page.dart` | CntPageScaffold, CntSectionCard, CntStatStrip, CntBadge, CntEmptyState | Não | Genérica |
| Arquivos da carteira, importar (escolher, lendo, IA, revisar, gravando, concluído, vazio, falha, falha da IA) | sem rota | `I/smart_import_export_sheet.dart`, `I/smart_import_tab.dart` | CntUnderlineTabs, CntFileDrop, CntStepHeading, CntProgress, CntStatStrip, CntPagedList, CntFilterMenu, CntStateLayout, CntMomentArt | Não | Genérica |
| Arquivos da carteira, exportar | sem rota | `I/transfer_export_tab.dart` | CntLinkCard | Não | Genérica |
| Zona de risco | dentro de Arquivos | `I/portfolio_reset_card.dart` | CntCardSurface danger | Não | Genérica |
| Diálogo "Descartar a revisão?" | dentro de Arquivos | `I/smart_import_export_sheet.dart` | CntActionDialog | Imagem do componente | Genérica |
| Análise do ativo por IA (pedir, gerando, pronta, falha) | no Raio-X | `I/ai_asset_analysis_card.dart` | CntSectionCard, CntLoadFailure | Não | Genérica |
| Resumo do dia por IA (idem e dado antigo) | `/noticias` | `I/ai_market_briefing_card.dart` | CntCardSurface, CntPopover, CntLoadFailure | Não | Genérica |
| Espera da IA | nas duas acima | `I/ai_report_loading.dart` | Esqueletos | Não | Genérica |
| Telas técnicas sem rota | nenhuma | `lib/app/pages/foundation_overview_page.dart`, `section_placeholder_page.dart` | Nenhum | Não | Não |

## Lacunas

### T. Travessia

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|---|
| TM-01 | Página carregando | estados | TELA | `J/widgets/journey_skeleton.dart:35-65` desenha palco e índice de 7. A aba inicial é a Linha (`J/models/journey_tabs.dart:148`) | Esqueleto com a forma do que vem (padroes.md §2, componentes.md "Esqueletos") | Esqueleto com a faixa de abas e a forma da aba pedida no endereço. Sem aba, a Linha |
| TM-02 | Aba carregando | estados | TELA | `J/widgets/journey_content.dart:300-316`, um só esqueleto para todas | Idem | Uma forma por aba: curva, grade de molduras, escada, anéis, palco |
| TM-03 | Abas da página | responsivo | TELA | `J/widgets/journey_content.dart:124-132`, dentro de `body` | "Presas ao topo ao rolar" (padroes.md §1.3) | Usar `CntPageScaffold.tabs`, que já prende. Depende de D-05, porque o cabeçalho da página sai de cima das abas |
| TM-04 | Fechamento do mês | componente | TELA | `J/widgets/journey_closing_flow.dart:197-220`, ações num Wrap | Rodapé preso na camada (componentes.md G) | Usar o `footer` do painel com `CntActionBar` |
| TM-05 | Fechamento do mês, página | componente | DS | `J/widgets/journey_closing_flow.dart:74-90`, cabeçalho feito à mão. O rótulo de fechar difere do painel | Camada com cabeçalho e fechar iguais (componentes.md G) | Cabeçalho comum para camada em página cheia. Serve também a TM-24 |
| TM-06 | Cabeçalho da página e Topos | componente | TELA | `J/widgets/journey_header.dart:30`, `J/widgets/journey_tops_tab.dart:187` | Número com rótulo em `CntMetric` ou `CntStatStrip` (padroes.md §1.2) | Trocar os dois blocos |
| TM-07 | Retrospectiva e Hábitos | hierarquia | TELA | "Compartilhar" sólido em `journey_retrospective_tab.dart:69`. "Fechar {mês}" sólido `lg` em `journey_habits_tab.dart:270`. A moldura já tem "Registrar" sólido | "Só um elemento da dobra é violeta cheio" (padroes.md §1.2) | "Compartilhar" passa a `secondary`. "Fechar" depende de D-07 |
| TM-08 | Linha e Retrospectiva | vocabulario | DS | Data "12 mar" montada à mão em `journey_line_tab.dart:221-223` e `journey_retrospective_tab.dart:125-127`. `CntFormat` só tem `dateBr` e `month` | "Data curta: dd/mm ou 12 mar", e `CntFormat` é o único lugar que formata (padroes.md §4, prancha Voz) | Método de data curta em `CntFormat`, e as duas telas usam |
| TM-09 | Renda | vocabulario | DS | Máscara escrita em `journey_income_tab.dart:75`. A mesma sequência está em mais de dez arquivos de `W/`, como `cnt_primitives.dart:732` e `cnt_chart_frame.dart:226` | Máscara de largura fixa por papel (spec shell, "Numerais de precisão") | Uma constante pública. A tela para de escrever a máscara |
| TM-10 | Hábitos | a11y | TELA | Títulos sem papel de cabeçalho em `journey_habits_tab.dart:175`, `:247` e `:380` | Título navegável no leitor de tela (padroes.md §6) | `Semantics(header: true)` nos títulos de seção |
| TM-11 | Hábitos, Retrospectiva, Proventos, Linha | componente | DS | Desenhos locais: faixa de 12 traços `journey_habits_tab.dart:387-401`, `_ShareBar` `journey_slides.dart:197`, `_StepLinePainter` `journey_next_step_card.dart:55`, `_GlyphPainter` `journey_line_tab.dart:298` | "Padrões repetidos vêm do sistema" (spec shell) | Conferir primeiro se `CntMonthStrip` e `CntSplitBar` servem aos dois primeiros. Os outros dois só sobem ao catálogo se houver segundo uso |

### E. Entrada e conta

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|---|
| TM-12 | Entrada | token | TELA | Medidas locais em `A/auth_login_gate.dart`: título 32/38/54 (`:481-484`), coluna de acesso 42% entre 336 e 560 (`:236`), cartão 400 (`:278`), apoio 520 (`:581`), marca 34/40 (`:504`), gráfico 96/200 (`:518`), limites de altura (`:320-323`) | "Saem os cinco fontSize" (telas.md §16). Os tamanhos por `atSize` foram aceitos na 1.8 da ds-cume | Manter os tamanhos do título. Nomear as medidas de layout num só lugar do arquivo. Usar `readingMax` no apoio |
| TM-13 | Entrada | hierarquia | TELA | Nome do produto em `sectionTitle` (`A/auth_login_gate.dart:508`). A frase é que está em `display` | "Nome do produto em display" (telas.md §16) | Decisão D-06. O logotipo Travessia veio depois |
| TM-14 | Entrada | vocabulario | TELA | "Proventos & IA" (`A/auth_login_gate.dart:470`) | Título é substantivo curto, em português (prancha Voz) | "Proventos e IA" |
| TM-15 | Boas-vindas | movimento | TELA | `Cubic(.22, 1, .36, 1)` em `A/auth_welcome_overlay.dart:33` e `Curves.easeInOutCubic` em `:199` | Curvas de `CntMotion` (padroes.md §5) | `CntMotion.expressive` nas duas. É a curva de destaque do tema |
| TM-16 | Boas-vindas | a11y | TELA | Pular só por toque em `GestureDetector` (`A/auth_welcome_overlay.dart:115-117`) | "Teclado: tudo o que o mouse faz" (prancha Acesso, padroes.md §6) | Aceitar Esc, Enter e Espaço, com ação para o leitor de tela |
| TM-17 | Conta, cabeçalho e barra de comandos | vocabulario | TELA | Três nomes: "Modo de privacidade" (`A/account_appearance.dart:124`), "Ocultar valores pessoais" (cabeçalho), "Ocultar ou mostrar valores" (`lib/app/cnt_command_bar.dart:262`) | "Uma ação, um nome" (spec shell) | Um nome só. Decisão D-08 |
| TM-18 | Conta, Preferências | vocabulario | TELA | Visão, leitura dos gráficos e tom são só do aparelho (pendencias.md). Só a Tabela diz isso (`A/account_appearance.dart:84-88`, `:130-142`) | "Estados independentes da conta" (spec shell) | "Neste aparelho" nas quatro |
| TM-19 | Conta, Carteira | vocabulario | TELA | "Livro", "Projeção" e "Sem versão" (`A/account_portfolio.dart:212-223`) | Texto de produto na situação da nuvem (spec shell, "User-Friendly Product Copy in Navigation and Cloud Status") | Trocar por nomes que a pessoa conhece: "Movimentações", "Posições", "Ainda não sincronizado" |

### M. Moldura e superfícies globais

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|---|
| TM-20 | Todas as páginas | largura | DS | `W/cnt_page_scaffold.dart:92` corta em `CntSize.contentMax`, 1680 (`lib/core/theme/cnt_tokens.dart:144`). A sobra fica toda à direita (`:93-96`) | Conteúdo até a largura disponível acima de 1440 (spec shell, linha 28; regra 03, linha 73). O pedido do responsável é 100% | Tirar o teto. Detalhe em "Largura acima de 1440" |
| TM-21 | Cabeçalho | responsivo | TELA | `W/app_shell_header.dart:123-127` usa 32 a partir de 1024 da própria caixa. A página usa a janela: 24 até 1439 (`W/cnt_page_scaffold.dart:52`) | Margem 24 de 768 a 1439 e 32 a partir de 1440 (padroes.md §1.1) | O cabeçalho usa `CntPageScaffold.marginFor` com a janela. Hoje desalinha de cerca de 1276 a 1439 com a barra, de 1100 a 1439 com o trilho e de 680 a 767 |
| TM-22 | Barra lateral recolhida | componente | DS | `Divider` do Material em `W/app_shell_sidebar.dart:131` | "O único divisor" é `CntDivider` (componentes.md), que não aceita a cor da moldura | `CntDivider` com variante para a moldura. O desenho não muda |
| TM-23 | Barra de comandos | vocabulario | TELA | "Lançar compra, venda, aporte ou provento" (`lib/app/cnt_command_bar.dart:232`) | "Registrar" no lugar de "Lançar" (`flutter-overrides.md`, item 7) | "Registrar compra, venda, aporte ou provento" |
| TM-24 | Consulta e calendário pela barra | componente | DS | `AppBar` do Material e título escrito "Explorar ativos" (`lib/app/cnt_command_bar.dart:63-91`), sem a moldura | Zero Material genérico (AGENTS.md §4.5) e retorno à origem (spec shell, "Busca transversal com retorno à origem") | Mesmo cabeçalho de camada de TM-05, com o nome vindo de `AppDestination` |
| TM-25 | Barra de comandos | componente | DS | `TextField` cru (`:573`), `Divider` (`:441`, `:493`), altura 560 (`:551`) e campo 52 (`:552`) | Campo e divisor do sistema (spec shell, "Botão e campo como componentes do sistema") | `CntDivider` já serve. Para o campo, variante sem borda de `CntSearchField`, com história |
| TM-26 | Página não encontrada | componente | TELA | `FilledButton` (`lib/app/router/missing_page.dart:35`), espaços 24, 8 e 20 (`:16`, `:28`, `:34`) | Vazio e falha por componente (padroes.md §2) | `CntEmptyState` de tamanho `page`, com o texto de `CntVoice` e o mesmo destino |
| TM-27 | Arquivos da carteira | componente | DS | `Dialog` do Material com 920 por 740 e `ClipRRect` (`I/smart_import_export_sheet.dart:86-91`) | Diálogo do sistema (componentes.md G). Os tokens têm só 440 e 580 | Tamanho de diálogo para tarefa longa. O valor depende de D-04 |
| TM-28 | Importação, falha | componente | DS | `_failure` feito à mão (`I/smart_import_tab.dart:221-234`). O comentário diz que `CntLoadFailure` tem título fixo e uma só ação | `CntLoadFailure` com "Tentar de novo" ou "Importar sem IA" (telas.md §15) | Ação secundária e título opcional em `CntLoadFailure`, como `CntEmptyState` já tem |
| TM-29 | Importação, revisão | componente | TELA | `CntFilterMenu` por linha (`I/smart_import_tab.dart:667`) | `CntSelectField` `sm` (telas.md §15) | Trocar |
| TM-30 | Zona de risco | vocabulario | TELA | "reset exige uma cópia recuperável e retenção autorizada" e "Sem prévia válida" (`I/portfolio_reset_card.dart:94`) | O que aconteceu e o que fazer (padroes.md §4, prancha Voz) | Reescrever sem "reset", "prévia" e "retenção" |
| TM-31 | Análise do ativo por IA | estados | TELA | Falha ao atualizar esconde a análise anterior (`I/ai_asset_analysis_card.dart:80-85`) | "O conteúdo não some" (padroes.md §2) | Mostrar a análise com o aviso `stale`, como o Resumo do dia já faz |
| TM-32 | Textos da IA | largura | TELA | Parágrafos sem limite em `I/ai_market_briefing_card.dart:224`, `:240` e `I/ai_asset_analysis_card.dart:84`, `:149`, `:165` | Texto corrido até `readingMax` (padroes.md §1.1, tokens.md) | `CntReadingWidth` no texto. Obrigatório antes de tirar o teto |
| TM-33 | Espera da IA | vocabulario | TELA | "Carregando briefing" (`I/ai_report_loading.dart:13`). A tela chama de "Resumo do dia" | Um nome por coisa (spec shell, "Uma ação, um nome") | "Carregando o resumo do dia" |
| TM-34 | Administração | hierarquia | TELA | Subtítulo em frase (`admin_panel_page.dart:52-54`) | Subtítulo só com período, base ou fonte (prancha Voz, padroes.md §4.2) | Remover |
| TM-35 | Administração, fora do ar | estados | TELA | Só o selo muda, sem causa nem próximo passo (`admin_panel_page.dart`) | Falha diz o que houve e como tentar (padroes.md §2) | `CntNotice` de aviso com a ação "Verificar conexão" |
| TM-36 | Todas as páginas | estados | DS | Não há aviso geral de falta de conexão. O estado só aparece na Conta e na Administração (`ApiHealthCubit` em `A/account_portfolio.dart` e `admin_panel_page.dart`) | "Sem conexão: `CntNotice` no topo do conteúdo" (padroes.md §2) | Ponto único na moldura ou em `CntPageScaffold`, que hoje não tem lugar para aviso (`status` só diz a situação da página). Decisão D-09 |
| TM-37 | Verificador de Material | componente | DS | `tool/design/material_check.cjs:67` só varre `lib/features` e conta 0, mas `lib/app` e `W/` ainda usam `FilledButton`, `TextField` e `Divider` (TM-22, TM-25, TM-26) | O inventário só diminui (padroes.md §9) | Incluir `lib/app` na varredura depois de TM-24 a TM-26, para já nascer em zero |
| TM-38 | Telas técnicas sem rota | componente | TELA | Só se citam entre si e em `test/core/copy/displayed_copy_test.dart:34`. Usam `Card`, `FilledButton` e `OutlinedButton` | Zero Material genérico (AGENTS.md §4.5) | Remover, com D-10 |

O verificador de literais não tem nenhuma ocorrência nesta área. As medidas de TM-12, TM-25 e TM-27 passam porque ele não lê largura e altura.

## Largura acima de 1440

### Como a largura é calculada hoje

1. A moldura entrega à página a janela menos a barra: 252 aberta, 76 recolhida.
2. A margem vem da **janela**: 16 abaixo de 680, 24 até 1439, 32 a partir de 1440 (`W/cnt_page_scaffold.dart:52`, `:80-81`).
3. Largura = o menor entre a caixa menos duas margens e `CntSize.contentMax` (`:92`).
4. O conteúdo começa na margem esquerda. Tudo o que sobra vai para a direita (`:93-96`). Cabeçalho preso, abas, corpo e slivers usam a mesma conta.
5. A coluna lateral aparece com janela a partir de 1200. Ela tem 29% da largura, entre 320 e 392 (`:50`, `:202`), e chega a 392 com cerca de 1352 de conteúdo.

| Janela | Barra | Disponível | Usado hoje | Vazio à direita, além da margem |
|---|---|---|---|---|
| 1440 | 252 | 1124 | 1124 | 0 |
| 1440 | 76 | 1300 | 1300 | 0 |
| 1920 | 252 | 1604 | 1604 | 0 |
| 1920 | 76 | 1780 | 1680 | 100 |
| 2560 | 252 | 2244 | 1680 | 564 |
| 2560 | 76 | 2420 | 1680 | 740 |

O corte começa em janela de 1996 com a barra aberta e de 1820 com o trilho. A 1920 com a barra aberta não há corte: se o print do responsável foi feito assim, a sobra vem de dentro da tela, e não do teto.

### Quem lê o teto

| Onde | O quê |
|---|---|
| `W/cnt_page_scaffold.dart:92` | Único uso no app |
| `lib/core/theme/cnt_tokens.dart:144` | Definição |
| `lib/widgetbook/token_tables.dart:156` | Mapa `sizeTokens` |
| `tool/design/publish_tokens.dart:81-82` | Não cita o nome. Publica o mapa inteiro em `size` |
| `openspec/contracts/design-tokens.json:713` | `"contentMax": 1680`. Está no contrato, então remover pede republicar com `flutter test tool/design/publish_tokens.dart` |
| `componentes.md:578`, `tokens.md:340`, `padroes.md:15` | Texto |

`marginFor` também é lido por `assets_page.dart:278`, `explore_page_selection.dart:36` e `journey_closing_flow.dart:65`. `asideMin` é lido por `journey_habits_tab.dart:104`. Nenhum depende do teto.

Testes que fixam o valor: `test/core/widgets/cnt_page_scaffold_test.dart:31-55` (o caso de 2200 espera 1680, o de 1440 espera 1376) e `test/features/journey/presentation/journey_tops_test.dart:202` (par 2560 e 1680, quatro colunas). Os outros testes não passam de 1440, a não ser `account_a11y_menu_test.dart:366`, em 1920.

`CntBreakpoint.wide` começa em 1441 e a margem muda em 1440. Quem mexer na grade deve evitar usar os dois na mesma conta.

### Painel da direita

Largura = metade da janela, entre 560 e 960, sem passar da janela menos 76 (`W/cnt_layers.dart`).

| Janela | Painel | Parte da janela |
|---|---|---|
| 1440 | 720 | 50% |
| 1920 | 960 | 50% |
| 2560 | 960 | 37,5% |

De 1440 em diante, `sm`, `md` e `lg` dão a mesma largura, porque a metade já passa de 720. Os tamanhos só diferem abaixo disso. A Conta é exceção e fica em 560 (`A/auth_account_button.dart:64`). O teto de 960 é outro token (`drawerMax`) e não acompanha a mudança da página. Ver D-02. `test/widgetbook/adaptive_drawer_test.dart` fixa 960 em 2560.

### Por tela

| Tela | Estica bem | Precisa refluir | Precisa de decisão |
|---|---|---|---|
| Linha | O gráfico e a lista por ano ocupam tudo | A data fica a mais de 1.500 px do título do marco (`W/cnt_journey_timeline.dart`, `Expanded` antes da data). Aproximar a data do texto | Gráfico com 440 de altura fixa (`W/charts/cnt_journey_chart.dart:69`) em 2244 de largura: D-03 |
| Topos | Molduras com altura de gráfico fixa em 148 | O resumo é jogado para as duas pontas (`J/widgets/journey_tops_tab.dart:199`) | Teto de 4 colunas (`:33-41`): cada moldura passa de cerca de 408 para 549. D-03 |
| Renda | A escada divide a largura entre até 8 degraus | O título e o total vão para pontas opostas (`J/widgets/journey_income_tab.dart:109-153`). Com um ou dois ativos, os cards de "bola de neve" ficam enormes (`:212-221`) | Não |
| Hábitos | A coluna lateral entra em 1200. Os anéis param em 380 | Três cards de sequência com cerca de 740 cada (`J/widgets/journey_habits_tab.dart:346-352`). Usar a coluna lateral ou uma `CntStatStrip` | Não |
| Retrospectiva | O índice cabe em uma linha com até 9 cards | O palco limita o texto a 680 e o gráfico a 580 (`W/cnt_story_stage.dart`). Em 2244 sobra a maior parte do cartão, só com a marca d'água | Pôr o gráfico ao lado do número: D-03, porque `CntStoryStage` é Categoria A |
| Fechamento do mês | Não | Conteúdo de 680 num painel de 960 (`J/widgets/journey_closing_flow.dart:184`), com 280 vazios à direita | Junto de D-02 |
| Entrada | O gráfico da marca ocupa o lado esquerdo | Não | Em 2560 a coluna de acesso para em 560 e o lado da marca fica com 2000. D-06 |
| Acesso restrito e página não encontrada | Conteúdo de 440 centralizado | Não | Não |
| Boas-vindas | Cobre a janela | Não | Não |
| Administração | Não | Três indicadores em 2244 ficam com cerca de 750 cada | Não. `CntStatStrip` já divide por igual: aceitar ou limitar a seção é escolha da onda |
| Arquivos da carteira | Não depende da página | Não | D-04 |
| Resumo do dia e análise por IA | Títulos e ações | Texto em `CntReadingWidth` (TM-32) | O que vai ao lado do texto é da área Mercado |
| Cabeçalho | Já ocupa 100% | Não | Não |
| Aviso flutuante | Até 420, à esquerda | Não | Não |

## Arquivos que a onda tocaria

### T. Travessia

- `lib/features/journey/presentation/widgets/`: `journey_content.dart`, `journey_skeleton.dart`, `journey_header.dart`, `journey_line_tab.dart`, `journey_tops_tab.dart`, `journey_income_tab.dart`, `journey_habits_tab.dart`, `journey_retrospective_tab.dart`, `journey_closing_flow.dart`.
- Testes que mudam: `test/features/journey/presentation/` (content, habits, income_tab, tabs, tops, page) e `test/app/journey_closing_test.dart`.
- Testes que nascem: esqueleto por aba e casos de 1920 e 2560 por aba.

### E. Entrada e conta

- `lib/features/auth/presentation/widgets/`: `auth_login_gate.dart`, `auth_welcome_overlay.dart`, `account_appearance.dart`, `account_portfolio.dart`.
- Testes que mudam: `auth_login_gate_and_avatar_test.dart` e `account_a11y_menu_test.dart` em `test/features/auth/presentation/widgets/`, e `test/core/widgets/first_access_layout_test.dart`.
- Teste que nasce: pular as boas-vindas pelo teclado.

### M. Moldura e superfícies globais

- Fundamentos (onda 1): `lib/core/theme/cnt_tokens.dart`, `lib/widgetbook/token_tables.dart`, `lib/core/widgets/cnt_page_scaffold.dart`, `cnt_divider.dart`, `cnt_loading.dart` (`CntLoadFailure`), `cnt_layers.dart`, `cnt_text_fields.dart`, `lib/core/utils/cnt_format.dart`, `openspec/contracts/design-tokens.json` republicado, `componentes.md`, `tokens.md` e `padroes.md`.
- Moldura: `lib/core/widgets/app_shell_header.dart`, `app_shell_sidebar.dart`, `lib/app/cnt_command_bar.dart`, `lib/app/router/missing_page.dart`.
- Superfícies: `lib/features/admin/presentation/pages/admin_panel_page.dart` e, em `lib/features/ai_import_export/presentation/widgets/`, `smart_import_export_sheet.dart`, `smart_import_tab.dart`, `portfolio_reset_card.dart`, `ai_asset_analysis_card.dart`, `ai_market_briefing_card.dart`, `ai_report_loading.dart`.
- Verificador: `tool/design/material_check.cjs`.
- Testes que mudam: `cnt_page_scaffold_test.dart`, `cnt_layers_test.dart`, `shell_command_keyboard_test.dart`, `shell_chrome_identity_test.dart` e `shell_semantics_test.dart` em `test/core/widgets/`, `journey_tops_test.dart`, `test/app/missing_page_test.dart`, `test/features/admin/admin_panel_and_personal_actions_test.dart`, `test/features/ai_import_export/` e `displayed_copy_test.dart` (com D-10).
- Imagens que mudam: `retorno/cnt_load_failure`, `superficie/cnt_divider`, `superficie/cnt_page_scaffold`, `camadas/show_cnt_dialog` e `entrada/cnt_search_field`, só se ganharem variante.

Conflito entre ondas: a remoção do teto e os componentes ficam na onda 1. As três ondas daqui não dividem arquivos de `lib/`. O nome único de TM-17 toca E e M: definir o texto na onda 1.

## Decisões do responsável

| # | Pergunta | Opções | Recomendação |
|---|---|---|---|
| D-01 | O que fazer com o token `contentMax`? | a) Remover do tema, do catálogo, do contrato e dos documentos. b) Manter publicado, sem uso | a. Token sem uso confunde. É mudança que quebra o contrato: subir a versão de `design-tokens.json` |
| D-02 | O painel da direita segue limitado a 960 em telas acima de 1920? | a) Manter 960. b) Metade da janela sempre (1280 em 2560) | a. O painel tem formulário e leitura, que não ganham com mais largura |
| D-03 | Em telas largas, a Travessia pode crescer além dos limites de hoje? Vale para mais de 4 colunas em Topos, gráfico da Linha mais alto que 440 e gráfico ao lado do número no palco. São grafismos de Categoria A | a) Só esticar. b) Liberar colunas a mais em Topos, com o mínimo de 300 já existente, e o resto fica. c) Redesenhar os três | b. Não inventa medida e não mexe no palco nem no gráfico. O palco com espaço vazio fica aceito |
| D-04 | Qual o tamanho do diálogo de Arquivos da carteira? | a) Virar token com os 920 por 740 atuais. b) Virar painel da direita | a. Preserva o que existe e o fluxo é longo demais para dividir a tela |
| D-05 | As abas da Travessia ficam presas ao topo? Hoje o cabeçalho com o número vem antes delas | a) Prender e pôr o cabeçalho abaixo das abas. b) Deixar como está e registrar a exceção em padroes.md §1.3 | a. Segue a regra das outras telas |
| D-06 | Entrada: o nome do produto vai para `display`, como pede telas.md §16, e a composição muda em 2560? O gráfico é Categoria A | a) Manter como está. b) Trocar os papéis do nome e da frase. c) Mudar também a proporção das colunas em telas largas | a. O logotipo Travessia, que é posterior, já faz o papel do nome. Registrar a exceção |
| D-07 | O "Registrar" do cabeçalho conta como o único violeta cheio da dobra? Vale para todas as telas | a) Conta: nenhuma tela tem outro botão sólido. b) Não conta: a página pode ter um | b. O cabeçalho é moldura. A página fica com um só |
| D-08 | Qual o nome único para esconder valores? | a) "Ocultar valores". b) "Modo de privacidade" | a. Começa com verbo e diz o que acontece. "Privacidade" continua como termo de busca |
| D-09 | Onde aparece o aviso de falta de conexão? | a) Na moldura, em todas as telas (Categoria A). b) Em `CntPageScaffold`, com um lugar novo para o aviso no topo do conteúdo. c) Não fazer agora | b. Não mexe em `app_shell.dart`. O estado já existe em `ApiHealthCubit` |
| D-10 | Remover `foundation_overview_page.dart` e `section_placeholder_page.dart`? | a) Remover. b) Manter | a. Nenhuma rota chega a elas |

A correção de margem do cabeçalho (TM-21) e a do divisor (TM-22) tocam a moldura, que é Categoria A. Elas não mudam o desenho, só o alinhamento e o componente. Se o responsável preferir não tocar em `app_shell*`, as duas saem da onda.

## Não verificado

- Nada foi visto em tela. Os números de 1920 e 2560 vêm da conta no código, não de captura. Os prints do responsável não estavam disponíveis para esta área.
- Contraste, corte a 200% e densidade compacta não foram medidos. Os testes existentes não foram executados.
- Se os itens de TM-11 cabem em `CntMonthStrip` e `CntSplitBar`.
- A altura de `CntIncomeStairs` com poucos degraus em 2244 e a proporção do gráfico da marca em 2000.
- Se a aba da Travessia fora de `CntPageScaffold.tabs` foi escolha das mudanças arquivadas. A busca nos `design.md` e `tasks.md` de `travessia-1` a `travessia-5` não achou a decisão.
- A prancha Acesso é sobre acessibilidade, não sobre a tela de entrada. Não há prancha da entrada, da Administração nem de Arquivos da carteira. Vale só telas.md §15 a §17.
- A prancha Momentos define só quatro momentos. Se eles aparecem todos no app não foi conferido aqui.
- Os recursos nativos de abertura (`web/index.html`, Android e iOS) não foram comparados com telas.md §16.
