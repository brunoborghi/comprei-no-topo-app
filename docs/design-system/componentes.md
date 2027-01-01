# Componentes

Especificação de cada componente compartilhado: o que é, como se compõe, quais variantes e estados tem, que tokens usa, como se comporta e o que substitui no código de hoje. Os valores vêm de [tokens.md](tokens.md). As evidências (`arquivo:linha`) são do levantamento de 27/12/2026 sobre a árvore de trabalho.

**Como ler.** "Substitui" lista o que existe hoje e passa a usar o componente. "Onda" indica quando ele é criado (3 ou 4) e quando as telas o adotam (8). Um componente marcado **Novo** não existe hoje. **Refino** mantém nome e assinatura, com parâmetros novos opcionais.

**Regras que valem para todos**

1. Estados obrigatórios de qualquer controle: repouso, hover, foco, pressionado, desabilitado. Onde fizer sentido: selecionado, carregando, erro.
2. Foco: um só desenho. Anel de 2 px em `focus`, afastado 2 px, com o raio do controle mais 2. O desenho vive em `CntFocusRing` e todo componente o usa. Hoje há oito desenhos diferentes (`cnt_primitives.dart:148`, `cnt_action_styles.dart:98`, `cnt_fields.dart:157`, `cnt_filter_bar.dart:80` e `:234`, `cnt_primitives.dart:771` e `:1201`, `cnt_chart_frame.dart:686`).
3. Hover e pressão: véu `hover` e `pressed` sobre a superfície, ou a cor própria do botão cheio. O hover entra e sai em `instant`, em todo alvo; a cor da pressão é imediata. Pressão reduz a escala para 0,985, em `fast`, só em card e em linha de lista. [Quem encolhe](#quem-encolhe-ao-pressionar) e [quanto respiro o realce tem](#respiro-do-realce-e-das-setas) estão abaixo.
4. Desabilitado: opacidade 0,4 no conteúdo, sem véu, cursor padrão, fora da ordem de foco. `CntPressable` hoje não esmaece quando desabilitado.
5. Alvo de toque de 44 por 44, mesmo quando o desenho é menor. A diferença é margem invisível.
6. Texto nunca é cortado sem alternativa: ou quebra, ou tem tooltip com o texto inteiro.
7. Toda história do Widgetbook mostra os estados lado a lado e tem uma imagem de referência em escuro, claro, alto contraste e compacta.
8. Nenhum componente lê `Theme.of(context).textTheme` nem escreve cor, raio, espaço ou duração à mão.

### Quem encolhe ao pressionar

| Alvo | Ao pressionar |
|---|---|
| Card clicável (`CntCardSurface`, `CntLinkCard`, `CntQuoteTile`) | Cor ou borda, e escala 0,985 |
| Linha de lista: linha clicável fora de `CntDataRow` e de `CntDataGrid` (`CntLinkCard` com `flat`, posição e classe em Meus ativos, pendência, resultado da busca) | Cor e escala 0,985 |
| Linha de tabela densa (`CntDataRow`, `CntDataGrid`, a Tabela) | Só cor |
| O resto: botão, página, trilha, ajuda, origem do dado, controle de série, marca, conta, ano, item de menu, opção de combobox, faixa de aviso no celular | Só cor |

`CntPressable` não encolhe por padrão. Card e linha de lista pedem `pressedScale: CntPressable.pressScale`.

### Respiro do realce e das setas

| Medida | Mínimo |
|---|---|
| Do conteúdo à borda do realce, dos quatro lados | `x2` (8) |
| Da seta ao texto vizinho | `x2` (8) |
| Da seta à borda do realce | `x3` (12) |
| Do realce do nome de coluna, ou da ajuda depois de um rótulo, ao texto vizinho | `x2` (8) |
| Setas numa linha | Uma |

- **Sangria.** O alvo sem preenchimento próprio usa `bleed` em `CntPressable`: o véu, a pressão e o anel de foco passam da caixa do alvo. O layout, a área de toque e o alinhamento do texto não mudam. Linha, sanfona e card plano usam `x3`. Indicador e texto solto usam `x2`.
- **Limite.** A sangria para na borda do card e no recorte da rolagem. Onde o espaço é menor que ela, ocupa o que houver. Uma faixa que rola precisa de preenchimento próprio nas pontas.
- **Na vertical** o realce tem a altura do alvo e não encobre o vizinho. O alvo baixo cresce: `x2` acima e abaixo da linha do texto, com a altura de `CntSize` ou da densidade como mínimo. Não há sangria vertical sobre a linha vizinha.
- **O que se mede.** Do limite do realce à caixa da fonte, ou ao desenho do ícone. A seta de `CntActionLink` anda 2 px no hover e para a 10 da borda.
- **Nome de coluna.** Em `CntSortHeading` sem ajuda, o realce passa do texto só do lado alinhado aos dados. Do outro, os 8 ficam dentro da coluna, e ele não chega à coluna vizinha.
- **Ajuda depois de um rótulo.** `CntTermHelpButton` fica a 8 do rótulo. No cabeçalho de coluna usa `beside: false`: a coluna tem largura fixa, e o realce encosta no próprio nome.
- **Seta do hover.** `CntDataRow` reserva o lugar da seta (`CntDataRow.arrowWidth`), e só a opacidade muda. O cabeçalho das colunas usa `arrow: true` para acompanhar. A linha com seta ou sinal próprio usa `arrow: false`.

`test/widgetbook/respiro_test.dart` mede a regra com o ponteiro em cada alvo das histórias. Exceções, na mesma lista do teste:

| Exceção | Motivo |
|---|---|
| `CntCrossingFrame` | A ilustração ocupa a moldura de borda a borda |

## Índice

| Família | Componentes |
|---|---|
| [A. Ações](#a-ações) | `CntButton`, `CntIconButton`, `CntActionLink`, `CntActionMenu`, `CntActionBar`, `CntKbd` |
| [B. Entrada](#b-entrada) | `CntTextField`, `CntNumberField`, `CntSearchField`, `CntCombobox`, `CntSelectField`, `CntDateField`, `CntDateRange`, `CntSliderField`, `CntCheckbox`, `CntRadio`, `CntSwitch`, `CntChoiceChips`, `CntFilterChip`, `CntFilterMenu`, `CntFilterBar`, `CntFileDrop` |
| [C. Navegação](#c-navegação) | `CntUnderlineTabs`, `CntSegmentedTabs`, `CntPager`, `CntStepHeading`, `CntBreadcrumbs`, `CntPathList`, item da barra lateral, item da barra inferior, barra de comandos |
| [D. Dados](#d-dados) | `CntLeadLine`, `CntAmount`, `CntDelta`, `CntRollingNumber`, `CntMetric`, `CntStatStrip`, `CntKeyValue`, tabela, `CntAssetCell`, `CntAssetLogo`, `CntBadge`, `CntCount`, `CntProgress`, `CntSplitBar`, `CntLegend`, `CntQuoteTile`, `CntPeriodReturns`, `CntValuationStrip`, `CntPayoutBar`, `CntMagicNumber`, `CntProvenance`, `CntDataGrid`, `CntPurchaseLabel`, `CntFreshness`, `CntMaskedValue`, `CntUserAvatar` |
| [E. Superfície](#e-superfície) | `CntCardSurface`, `CntSectionCard`, `CntStage`, `CntJourneyScope`, `CntLinkCard`, `CntDisclosure`, `CntDivider`, `CntFlowGrid`, `CntPageScaffold` |
| [F. Retorno](#f-retorno) | `CntNotice`, `CntOfflineNotice`, `CntBanner`, aviso flutuante, `CntEmptyState`, `CntLoadFailure`, esqueletos, `CntTopProgress`, `CntSpinner`, `CntMoment` |
| [G. Camadas](#g-camadas) | painel lateral, `showCntDialog`, folha inferior, `CntTooltip`, `CntPopover`, calendário |
| [H. Marca](#h-marca) | `CntPin`, `CntEndDot`, `CntPinArt`, `CntPinChart`, `CntTrekScene`, `CntHiker`, `CntBrandMark`, `CntIcon` |

## A. Ações

### CntButton — Novo

Hoje não há widget de botão. As telas chamam `FilledButton`, `OutlinedButton` e `TextButton` do Material (191 chamadas em `lib`) e dependem do tema. Três variantes precisam ser passadas à mão (`quiet`, `shortcut`, `danger`) e não existe tamanho nem estado de espera.

| | |
|---|---|
| Anatomia | Ícone opcional à esquerda (16), rótulo, ícone opcional à direita. Raio `control` |
| Variantes | `primary` (cheio violeta), `secondary` (contorno `borderControl` sobre transparente), `ghost` (sem fundo, texto `primary`), `quiet` (sem fundo, texto `textSecondary`), `danger` (cheio `dangerButtonBg`), `dangerGhost` (texto `negative`) |
| Tamanhos | `sm` 34 (35 no celular), `md` 40, `lg` 48 de altura. Em `sm`, a linha do texto com `x2` acima e abaixo. Preenchimento horizontal 12, 16 e 20. Texto `labelStrong` em `sm`, `bodyStrong` em `md` e `lg`. No celular, o padrão é `lg` para a ação principal da tela |
| Largura | Natural, ou `expand: true` para ocupar a linha |
| Estados | Hover: `primaryButtonHover` no cheio, véu `hover` nos demais. Pressionado: `primaryButtonPressed` ou véu `pressed`. Foco: anel. Desabilitado: 0,4. **Carregando**: o ícone dá lugar ao `CntSpinner` de 14, o rótulo pode mudar ("Salvando…"), a largura é a maior entre os dois rótulos e o botão não aceita toque |
| Detalhe | O `primary` tem um realce interno de 1 px no topo em branco 14%, só no escuro. Nenhum botão tem sombra |
| Movimento | Cor em `instant`. Sem escala |
| Acessibilidade | Papel de botão. Em espera, anuncia o rótulo de espera como região viva. `tooltip` obrigatório quando só há ícone |
| API | `CntButton({required label, onPressed, kind = primary, size = md, icon, trailingIcon, loading = false, loadingLabel, expand = false})` e os atalhos `CntButton.secondary`, `.ghost`, `.quiet`, `.danger` |
| Substitui | `CntActionStyles.of` continua como o tema dos botões do Material durante a adoção. `CntCancelButton` vira `CntButton.quiet`. Os rótulos de espera feitos à mão ("Salvando…", "Calculando…", "Gerando…", "Registrando…") passam a `loading` |
| Regra de uso | Um `primary` por região visível. Na página, o `primary` do cabeçalho é Registrar e nenhuma seção repete um violeta cheio: a ação de uma seção é `secondary` ou `ghost` |

### CntIconButton — Novo

| | |
|---|---|
| Anatomia | Ícone centralizado num quadrado de raio `control` |
| Tamanhos | `sm` 32 com ícone 16, `md` 40 com ícone 18, `lg` 44 com ícone 20. Alvo sempre 44 |
| Variantes | `ghost` (padrão), `outlined`, `filled` (fundo `elevated`), `selected` (fundo `primarySoft`, ícone `primary`) |
| Extras | `badge` opcional (ver `CntCount`), `tooltip` obrigatório, por `CntTooltip` |
| Substitui | `IconButton` (49 chamadas), `_HeaderControlButton` (`app_shell_actions.dart:177`, raio 12 fora da escala), `_ContributeButton` (`risk_cerrado_page_holdings.dart:264`), `_PositionLaunchButton` (`asset_perspectives.dart:1034`), `CntTermHelpButton` |

### CntActionLink — Refino

Texto `labelStrong` em `primary` com seta de 16 à direita. A seta anda 2 px no hover. Ganha `onTap` opcional (hoje é obrigatório, então não há estado desabilitado) e a variante `external`, com o ícone de saída, para os links da Receita em `tax_report_page.dart:313`.

### CntActionMenu — Refino

| | |
|---|---|
| Anatomia | Gatilho (`CntIconButton` ou `CntButton`) e lista em camada `raised`, raio `panel`, largura de 200 a 320 |
| Item | Altura 40 (44 no toque), ícone 16, rótulo `body`, atalho opcional em `CntKbd` à direita |
| Novidades | Item destrutivo (texto e ícone `negative`), divisor entre grupos, rótulo de grupo em `overline`, item marcado com tique |
| Teclado | Setas, Home, End, letra inicial, Enter, Esc. Foco volta ao gatilho ao fechar |
| Movimento | Abre com `base` e `enter`, com escala de 0,96 a 1 a partir do gatilho. Fecha em `fast` |
| Substitui | `PopupMenuButton` em `brazil_market_strip.dart:55`, `PositionOrderMenu` (`asset_perspectives.dart:340`) |

### CntActionBar e CntActionGroup — Refino

Mantêm o empilhamento atual. Passam a montar `CntButton` e a ordem fica fixa: ação principal à direita no computador e no topo da pilha no celular, cancelar sempre por último na leitura. Rodapé de painel e de diálogo usa `CntActionBar` sobre uma faixa com divisor `borderFaint`.

`busyMessage` diz o que a ação em andamento está fazendo. A frase aparece em `caption`, acima dos botões, depois de 4 s, e é anunciada pelo leitor de tela.

### CntKbd — Novo

Tecla em `kbd`, altura 20, preenchimento horizontal 6, raio `tag`, fundo `elevated`, borda `borderSubtle`. Substitui o chip de `app_shell_header.dart:100` (raio 5) e `_ShortcutHint` da barra de comandos. Mostra "⌘K" no macOS e "Ctrl K" nos demais.

## B. Entrada

### CntTextField — Novo

Hoje há 45 `TextField` e `TextFormField` soltos, cada um montando `CntFieldWell.innerDecoration` ou um `InputDecoration` próprio (`fire_simulator_page.dart:933`, `tax_settings.dart:97`, `tax_forms.dart:348`, `ledger_panel.dart:422`, `ledger_date_range.dart:117`).

| | |
|---|---|
| Anatomia | Rótulo acima (`label`), poço de altura `controlLg` no celular e `controlMd` no computador, prefixo e sufixo opcionais em `textTertiary`, texto de ajuda ou de erro abaixo (`caption`) |
| Superfície | Fundo `fieldWell`, borda `borderStrong`, raio `control` |
| Estados | Hover: borda `borderControl`. Foco: borda `primary` de 2 px e halo `primarySoft` de 3 px, sem deslocar o conteúdo. Erro: borda `negative` de 1,5 px, ícone de alerta e mensagem. Somente leitura: cadeado e fundo `elevated`. Desabilitado: 0,4. Preenchido válido não ganha verde |
| Ações internas | Limpar (X) quando há texto e `clearable`. Mostrar e ocultar em campo sensível |
| Regras | O rótulo nunca é só o texto de exemplo. O erro diz o que fazer ("Informe um valor maior que zero"). A mensagem ocupa a mesma linha da ajuda, sem empurrar o formulário |
| API | `CntTextField({required label, controller, hint, helper, error, prefix, suffix, clearable, readOnly, enabled, keyboardType, inputFormatters, onChanged, onSubmitted, autofillHints})` |
| Compatibilidade | `CntFieldWell` continua como a base e mantém a assinatura |

### CntNumberField — Novo

`CntTextField` para dinheiro, percentual e quantidade.

| | |
|---|---|
| Tipos | `money` (prefixo "R$" ou "US$", duas casas por padrão, configuráveis, milhar com ponto), `percent` (sufixo "%"), `quantity` (até oito casas, para cripto), `integer` |
| Comportamento | Alinhado à direita, com algarismos tabulares. Formata ao sair do campo. A vírgula é o decimal. Com duas casas, o ponto digitado separa o milhar; com mais casas, o ponto de um valor colado vale como decimal. O meio centavo arredonda para o par. Seta para cima e para baixo somam um passo, com Shift somam dez |
| Passo | Botões − e + opcionais (`stepper: true`), de 32, dentro do poço à direita |
| Substitui | Campos de preço, quantidade e taxa em `quick_composer_sheet_standard.dart:218`, `tax_scenario.dart:140`, `allocation_goals_card.dart:221`, "Aporte simulado" em `risk_cerrado_page_notes.dart`, "Preço-alvo" em `explore_page_alerts.dart` |

### CntSearchField — Novo

Campo com lupa à esquerda, limpar à direita e, opcionalmente, o atalho em `CntKbd`. Espera de digitação de 300 ms (`CntMotion.debounce`). A busca de ativos do Mercado usa os 350 ms do próprio bloc. Substitui `cntSearchDecoration` aplicado à mão (`live_market_page_quote.dart:4`, `portfolio_issue_details.dart`, `statement_widgets.dart:135`).

`CntSearchField.command` é a busca sem poço nem borda, para o topo de uma camada que já é a moldura do campo: altura mínima de 52, lupa de `iconLg` e texto no papel `command` (17 px). Só a barra de comandos usa.

### CntCombobox — Novo

Campo de busca com lista de sugestões ancorada, em camada `raised`. Não existe hoje: a busca do Mercado desenha um `Container` com `ListTile` (`live_market_page_quote.dart:63`), o registro tem lista própria (`quick_composer_sheet_standard.dart:86`) e o comparador abre um diálogo cru (`explore_page_asset_picker.dart:6`).

| | |
|---|---|
| Linha de sugestão | `CntAssetCell` à esquerda, bolsa e classe em `caption`, preço e variação à direita quando houver |
| Estados da lista | Buscando (três linhas de esqueleto), sem resultado ("Nada encontrado para X" e a ação "Buscar no mercado"), falha (texto e "Tentar de novo") |
| Teclado | Setas percorrem, Enter escolhe, Esc fecha e mantém o texto. `aria-activedescendant` equivalente por `Semantics` |
| Movimento | O de menu e popover: esmaece e cresce de 0,96 a partir do campo em `base`, sai em `fast`. Ao sair, mantém o que mostrava, e `onOpenChanged` já avisou |
| Implementação | `OverlayPortal`, sem pacote novo. Largura igual à do campo, altura máxima de 360. `onOpenChanged` avisa que a lista abriu, para o gráfico soltar o ponteiro na Web, e `onSubmitted` recebe o código digitado |

### CntSelectField e CntDropdown — Refino

Poço igual ao do `CntTextField`, com seta de 16. A lista abre em camada `raised`, raio `panel`, item de 40, item escolhido com tique e `primarySoft`. Ganha `enabled`, `placeholder` e agrupamento. `CntDropdown` hoje tem `focusColor` transparente e depende do poço em volta: passa a desenhar o próprio anel.

### CntDateField e CntDateRange — Refino e Novo

`CntDateField` existe e não é usado por nenhuma tela. `LedgerDateRange` (`ledger_date_range.dart:9`) foi feito à mão.

| | |
|---|---|
| `CntDateField` | Campo com máscara `dd/mm/aaaa`, ícone de calendário que abre `showCntCalendar`. Aceita digitação e colagem |
| `CntDateRange` | Atalhos em `CntSegmentedTabs` (Este mês, Mês anterior, Ano, Tudo) e dois `CntDateField` "De" e "Até". Lado a lado a partir de 324 px. Erro quando o fim é anterior ao início. `onValidityChanged` avisa quando uma das datas não vale: não aplique o período enquanto for falso |
| Calendário | Ver [Calendário](#calendário--novo) |

### CntSliderField — Novo

O deslizante com rótulo, termo de ajuda e valor foi feito à mão três vezes: `_FireSliderControl` (`fire_simulator_page.dart:1254`), `_ExploreMetricSlider` (`explore_filters.dart:168`) e `_CerradoSlider` (`risk_cerrado_page_holdings.dart:113`).

| | |
|---|---|
| Anatomia | Linha superior com rótulo (`label`, com `CntTermHelp` opcional) e valor à direita (`bodyStrong`, tabular). Abaixo, o `CntSlider`. Opcional: mínimo e máximo em `caption` nas pontas |
| `CntSlider` | Trilho de 4 px em `borderControl`, com 3:1 sobre qualquer fundo, e parte ativa em `primary`. Em alto contraste, o trecho livre é só o contorno. Polegar de 16 com contorno de 2 px em `card`. Marca opcional de referência (um traço de 2 por 10) |
| Estados | Hover: polegar cresce para 18. Arrastando: halo `primarySoft` de 8 px e valor em destaque. Foco: anel. Desabilitado: 0,4 |
| Comportamento | O valor do rótulo muda durante o arraste. O cálculo só roda em `onChangeEnd` (lei de desempenho 3). Setas movem um passo, Page Up e Page Down dez |
| Variante | `editable: true` transforma o valor num `CntNumberField` curto, para digitar o número exato |

### CntCheckbox, CntRadio, CntSwitch — Novo, Novo e Refino

Hoje só existem como tema do Material, e o chip múltiplo imita uma caixa.

| | |
|---|---|
| `CntCheckbox` | Caixa de 18, raio `tag`, borda `borderControl`. Marcada: fundo `primaryButtonBg` e tique branco de 2 px, desenhado em `fast`. Estado indeterminado com traço. Rótulo `body` à direita, área de toque na linha inteira |
| `CntRadio` | Círculo de 18, borda `borderControl`. Escolhido: borda `primary` de 2 px e miolo de 8. Grupo com setas |
| `CntSwitch` | Trilho de 36 por 20, polegar de 16. Ligado: trilho `primaryButtonBg`. O polegar desliza em `fast`. `CntPreferenceSwitch` continua sendo a linha com título, subtítulo e ícone, e passa a usar o `CntSwitch` |

### CntChoiceChips — Novo

Escolha única entre poucas opções curtas, quando a escolha é um valor e não uma visão. Difere do `CntSegmentedTabs`, que troca a visão. Substitui o seletor de rendimento desejado de Bazin (`security_raiox_pane_valuation.dart:49`, raio 6), o seletor de tipo de curva (`security_raiox_pane_valuation_editor.dart:101`), os cenários de estresse e os retornos pré-definidos do simulador (`fire_simulator_page.dart:1134`).

Chip de altura 34 (35 no celular), raio `control`, borda `borderSubtle`. Escolhido: `primarySoft`, texto `primary`, sem borda colorida. Grupo com papel de grupo de opções e setas.

### CntFilterChip — Refino

| | |
|---|---|
| Altura | 34 visual (35 no celular), 44 de toque |
| Variantes | Simples, múltiplo (tique à esquerda no lugar do ícone de caixa), com ponto de cor (classe), removível (X à direita, que é um alvo próprio), com contagem |
| Estados | Selecionado: `primarySoft` e texto `primary`, sem borda. Ganha `enabled` |
| Regra | Chips aplicados ficam numa faixa com "Limpar filtros" (`CntButton.quiet`) no fim |

### CntFilterMenu e CntFilterBar — Refino

`CntFilterMenu` passa a ser um `CntButton.secondary` de tamanho `sm` com seta, mostra o valor escolhido no próprio rótulo ("Ordenar: Saldo") e abre um `CntActionMenu`. Ganha `enabled`. `CntFilterBar` mantém o comportamento e passa a usar `CntSearchField`, `CntCount` na contagem de filtros (hoje um círculo de 21 feito à mão em `cnt_filter_bar.dart:257`) e `CntDisclosure` para abrir o painel. "Aplicar filtros" confirma antes o número que ainda está no campo.

### CntFileDrop — Novo

| | |
|---|---|
| Anatomia | Área de raio `card` com borda tracejada `borderControl`, título ("Solte o arquivo aqui"), formatos aceitos em `caption` e o botão "Escolher arquivo" |
| Estados | Repouso, arrastando sobre (borda `primary`, fundo `primarySoft`), lendo (barra de progresso e nome do arquivo), pronto (nome, tamanho e "Trocar"), erro (motivo e "Tentar outro arquivo") |
| Plataforma | No celular não há arraste: mostra só o botão |
| Substitui | A seleção de arquivo em `smart_import_export_sheet.dart:290`, `tax_forms.dart:42` e `tax_settings.dart:63` |

## C. Navegação

### CntUnderlineTabs — Refino

| | |
|---|---|
| Anatomia | Rótulos em `bodyStrong` (escolhido) e `body` em `textSecondary` (demais), linha de base `borderFaint`, indicador de 2 px em `primary` |
| Movimento | O indicador desliza e muda de largura até a aba escolhida em `base` com `standard`. O conteúdo troca sem transição |
| Contagem | `CntCount` ao lado do rótulo, no lugar do selo de 11 px feito em `cnt_tabs.dart:129` |
| Novidades | Aba desabilitada, ícone opcional, rolagem horizontal com esmaecimento nas bordas quando não cabe |
| Teclado | Setas mudam a aba em foco, Enter ou espaço ativam. Home e End |

### CntSegmentedTabs — Refino

Trilho `elevated` de raio `panel` com preenchimento de 2. Polegar `card` com borda `borderSubtle` e raio `control`, que desliza em `base`. Altura 36 (32 na compacta), toque de 44. Texto `labelStrong` no escolhido e `label` nos demais. Ganha item desabilitado. Uso: trocar a visão do mesmo dado (período, Anual e Mensal, Velas e Linha). Mais de cinco opções ou largura insuficiente vira `CntFilterMenu`, por escolha da tela, como já faz a página de Proventos. O trilho ganha borda `borderSubtle` fora de card, onde o tom não basta.

### CntPager — Refino

Página atual em `primarySoft`. Ganha reticências e salto para a primeira e a última quando há mais de sete páginas. "Itens por página" em `CntSelectField` de tamanho `sm`. O paginador feito à mão em `ledger_panel.dart:390` e o de `brazil_market_strip.dart:101` passam a usar o componente, na variante compacta ("2 de 5" com duas setas). `CntPager.cursor` mostra só "Página 2", para a consulta que não sabe quantas páginas há.

### CntStepHeading — Novo

Passo numerado de um roteiro. Feito à mão em `tax_dashboard.dart:141` e nos círculos de 22 de `portfolio_issues_page.dart:345`.

Círculo de 24 com o número em `labelStrong`. Estados: a fazer (borda `borderControl`), atual (fundo `primaryButtonBg`, número branco), feito (fundo `positiveSoft`, tique `positive`). Título em `sectionTitle`, resumo opcional em `caption`. Linha vertical `borderFaint` liga os passos quando empilhados.

### CntBreadcrumbs — Refino

Existe e não é usado. Passa a ser usado na página cheia do Raio-X no celular e nas subpáginas abertas por rota. Separador de 14, a 8 dos nomes, último item em `textPrimary` sem ação, itens do meio viram reticências quando não cabem.

### CntPathList — Novo (telas-que-conversam)

Os caminhos de uma tela: texto e seta, uma linha por caminho, com divisor acima de cada uma. É o desenho dos próximos passos da Travessia, que também o usa.

| | |
|---|---|
| Anatomia | Título em `label`. Linha de no mínimo `touch`, com `x3` acima e abaixo, texto em `bodyStrong` e `arrowRight` em `iconMd` e `primary` |
| Conteúdo | Até três, do mais ao menos importante. O texto vem de `cnt_paths.dart` |
| Destino | `CntPathTarget`: outra tela com a aba (`destination`), o Raio-X de um ativo (`asset`) ou outro ponto da mesma tela (`here`) |
| Quem abre | `CntPathOpener`, fornecido uma vez em `lib/app`. Sem ele, só aparece o caminho na mesma tela |
| Lugar | Logo depois dos indicadores, em `CntReadingWidth`. No Mercado, a partir de 1200 px, o caminho é um `CntActionLink` ao lado da busca. Dê chave ao que vem depois: o bloco entra e sai com os dados |
| Vazia | Não ocupa espaço. Numa lista de seções, use `CntPathList.optional`, que devolve nulo e evita o intervalo |
| Acessibilidade | Título é cabeçalho e cada linha é um botão |

### Item da barra lateral — Refino (onda 4)

| | |
|---|---|
| Medidas | Altura 40, raio `control`, ícone 18, rótulo `label` (14 no rótulo ativo, em peso 600) |
| Repouso | Texto e ícone `chromeMuted` |
| Hover | Véu `hover`, texto `chromeText` |
| Ativo | Fundo `chromeActiveBg`, texto `chromeText`, ícone `primary` com traço `iconActive`, barra de 2 por 20 em `chromeActiveBar` encostada à esquerda, com raio `pill`. A barra desliza entre itens em `base` |
| Recolhido | Só ícone, centralizado em 44. A barra ativa continua. Tooltip com o rótulo |
| Grupo | Rótulo em `overline`, `chromeFaint`, 16 acima e 6 abaixo. Recolhido, vira um divisor `chromeBorder` |
| Alerta | `CntCount` na variante ponto, à direita do rótulo ou sobre o ícone quando recolhido |
| Rodapé | Cartão da conta: `CntUserAvatar` de 32, nome em `labelStrong`, "Conta conectada" em `caption`. Sem preenchimento, com borda `chromeBorder` |
| Estado recolhido | Passa a ser lembrado em `shared_preferences`. Hoje é só memória (`app_shell.dart:88`) |

### Item da barra inferior — Refino (onda 4)

Altura de 64. Ícone de 22 e rótulo `caption`. Ativo: traço de 2 px por 16 acima do ícone, em `primary`, ícone e rótulo em `chromeText` com peso 600. Inativo: `chromeMuted`. O ponto desliza entre itens em `base`. Sai a borda inferior de 2 px de `cnt_tabs.dart:4`.

### Barra de comandos — Refino (onda 4)

| | |
|---|---|
| Camada | `floating`, raio `overlay`, largura `dialogWide`, a 12% do topo da janela. No celular, tela cheia |
| Campo | `CntSearchField.command`: sem borda, altura 52, papel `command` (17), lupa à esquerda. `CntKbd` "Esc" à direita |
| Grupos | Rótulo em `overline`. Ações rápidas, Minha carteira, Ir para, Mercado |
| Linha | Altura mínima 44, com `x2` acima e abaixo (54 com apoio). Ícone 18 num quadrado de 32 com fundo `elevated` e raio `control`, ou `CntAssetLogo`. Título `bodyStrong`, apoio `caption`. À direita, atalho em `CntKbd` ou seta de retorno na linha ativa |
| Linha ativa | `primarySoft`, sem borda |
| Vazio | "Nada encontrado para X" e a ação "Buscar X no mercado" |
| Rodapé | Dicas em `CntKbd`: ↑↓ navegar, ↵ abrir, Esc fechar. Só no computador |
| Remoção | O segundo caminho "Ir para seção" (`app_shell.dart:194`) sai |

## D. Dados

### CntLeadLine — Novo (telas-que-conversam)

A frase que abre a página, calculada pelos dados dela.

| | |
|---|---|
| Anatomia | Frase em `lead`, o papel da nota da Travessia. Rótulo opcional acima, em `label`, como "Gerado por IA" |
| Lugar | Primeiro item de `lead` em `CntPageScaffold`. A ordem da abertura é aviso, abas, frase, número principal e indicadores, busca e filtros, conteúdo |
| Texto | Um `CntReadout` de `cnt_leads.dart`. Um texto novo entra lá, com teste |
| Largura | A da área, com quebra de linha só quando não cabe. Um número não se separa da unidade nem do que ele conta ("8 compras", "2 a receber", "9 de 12 meses"), nem o dia do mês. Uma palavra de até duas letras no começo de uma oração vai com a seguinte ("Em travessia"), e a última linha não fica com uma palavra só. Sem animação |
| Carregando | `CntLeadLine.waiting()`: uma barra na altura de uma linha da frase |
| Quando aparece | Sempre. Não depende de `CntReadings` |
| Sem frase | Não ocupa espaço. Numa lista de seções, use `CntLeadLine.optional`, que devolve nulo e evita o intervalo |
| Acessibilidade | Um cabeçalho só, com o rótulo e a frase. "p.p." é lido por extenso |

### CntAmount — Novo

Valor monetário com hierarquia interna.

| | |
|---|---|
| Anatomia | Sinal opcional, símbolo ("R$", "US$"), parte inteira, vírgula e centavos. Símbolo e centavos a 62% do tamanho, em `textSecondary`, alinhados pela linha de base. Entre o símbolo e o número, um espaço fino |
| Tamanhos | `posterXl`, `posterSm`, `figure`, `hero`, `kpi`, `kpiSm`, `body` e `caption`. Em `body` e `caption` o símbolo e os centavos mantêm o tamanho e só mudam de cor |
| Opções | `compact` ("R$ 184,2 mil", "R$ 1,24 mi") para eixos e espaços estreitos. `showCents: false`. `signed` para mostrar "+" em valor positivo. `tone` para colorir pelo sinal |
| Máscara | Lê `PrivacyCubit`. Com valores ocultos, mostra "R$ •••••" no mesmo tamanho e não revela a ordem de grandeza: o número de pontos é fixo |
| Ausente | "—" em `textTertiary`. Nulo durante a carga vira esqueleto da largura esperada |
| Leitor de tela | Lê o valor por extenso num só nó: "184 mil 213 reais e 56 centavos". Com máscara, "valor oculto" |
| Quebra | Nunca quebra entre o símbolo e o número. Se não couber, troca sozinho para `compact` e põe o valor completo no tooltip |
| API | `CntAmount(value, {currency = brl, size = kpi, compact, showCents, signed, tone, masked})` |
| Substitui | `CntMaskedValue` com `CntFormat.brl` (87 usos) nos lugares em que o valor é o dado principal. `CntMaskedValue` continua para texto mascarado genérico |

### CntDelta — Novo

| | |
|---|---|
| Anatomia | Seta desenhada (cima ou baixo), sinal, número e unidade. "▲ +2,14%", "▼ −0,82%". Em zero não há seta nem traço: "0,00%" |
| Variantes | `text` (só o texto colorido), `pill` (fundo `*Soft`, raio `tag`, preenchimento 6 por 2), `inline` (sem seta, para tabelas densas, com o sinal obrigatório) |
| Unidades | Percentual, pontos percentuais ("p.p."), valor em dinheiro, ou os dois ("+R$ 1.240,00 · +2,14%") |
| Cores | `positive`, `negative` e `textSecondary` para zero. `neutral: true` usa `textSecondary` sempre, para quando subir não é bom nem ruim (peso de uma classe, por exemplo) |
| Segundo sinal | A seta e o sinal existem para quem não distingue as cores. Nunca são omitidos juntos |
| Período | `period` opcional acrescenta "hoje", "no mês", "em 12 meses" em `caption` |
| Leitor de tela | "Alta de 2,14 por cento hoje" |
| Substitui | `CntMetricChange` (8 usos) e os percentuais coloridos à mão em `live_market_page_chart.dart:98`, `live_market_portfolio_chips.dart:308`, `brazil_market_strip.dart:233`, `allocation_goals_card.dart:599` |

### CntRollingNumber — Novo

| | |
|---|---|
| Comportamento | Cada algarismo que muda rola na vertical: para cima se o valor subiu, para baixo se caiu. Os que não mudam ficam parados. Duração `base`, curva `expressive`, com atraso de 20 ms por casa, da direita para a esquerda |
| Quando anima | Só quando o valor muda com a tela já montada. Nunca na primeira exibição, ao voltar para a aba ou ao revelar valores ocultos |
| Realce | Opcional (`flash: true`): o fundo pisca em `positiveSoft` ou `negativeSoft` por `deliberate`, mais que a rolagem. Substitui o `TweenAnimationBuilder` de 420 ms em `live_market_macro_strip.dart:344` |
| Desempenho | Um `RepaintBoundary` por número. Largura fixa por algarismo tabular, então nada ao lado se move |
| Movimento reduzido | Troca direta |
| Uso | Patrimônio na Visão geral, preço no Mercado e nos cartões de índice. Em nenhuma tabela |

### CntMetric e CntKpiCard — Refino

| | |
|---|---|
| Anatomia | Rótulo (`label`, com `CntTermHelp` opcional), valor, variação (`CntDelta`), legenda (`caption`). Ícone opcional só no tom `featured` |
| Tons | `plain` (sem superfície), `inset` (fundo `elevated`, sem borda, raio `panel`), `featured` (borda `primaryBorder`, sem ornamento), `hero` **novo** (valor em `hero`, sem superfície, um por tela) |
| Valor | Aceita `CntAmount`, texto ou widget. No tom `hero`, só `CntAmount` ou percentual |
| Espaço | Rótulo a `labelGap` do valor. Legenda a 4 |
| Carregando | Esqueleto com a largura do valor esperado. O rótulo já aparece |
| Sem dado | "—" e, na legenda, o motivo ("Sem cotação") |
| Clicável | Quando leva a uma tela, mostra seta de 14 em `textTertiary` a 8 do rótulo e ganha hover, com sangria `x2` |
| Remoção | `valueColor` deixa de aceitar cor livre e passa a `tone`. O véu violeta de 6,5% do `featured` sai |

### CntStatStrip — Novo

Faixa de indicadores separados por divisores, feita à mão quatro vezes: `_dividendGrid` (`dividends_ledger_page_income.dart:150`), `StatementSummary` (`statement_widgets.dart:116`), a grade de risco (`overview_sections_risk.dart:97`) e a tira de posição do Raio-X (`security_raiox_pane_position.dart:28`).

Uma linha de `CntMetric` no tom `plain`, com divisor vertical `borderFaint` entre eles e preenchimento horizontal de 20. Quando não cabe, vira grade de duas colunas com divisores horizontais, e depois uma coluna. A regra de quebra é por largura mínima do item (`minItemWidth`, padrão 160). Com três ou mais colunas, todas têm a mesma área útil. Em alto contraste, cada item ganha borda. `maxItemWidth` limita o item em área larga e mantém a faixa à esquerda: use `CntStatStrip.itemMax` (392). `CntMetricGrid` tem o mesmo parâmetro.

### CntKeyValue — Novo

Linha de rótulo e valor, feita à mão em pelo menos nove lugares (`_StatusLine` em `account_portfolio.dart:138`, `ComposerSummary`, `PositionDetails.field`, `fire_simulator_page.dart:568`, `tax_balance.dart:224`, `tax_export.dart:32`, `live_market_page_panels.dart:182`, `treasury_flow_tab.dart:460`, `management_returns_table.dart`).

| | |
|---|---|
| Anatomia | Rótulo em `label` à esquerda, valor em `bodyStrong` à direita, alinhado à direita e tabular |
| Variantes | `row` (lado a lado, com pontilhado opcional de ligação), `stacked` (valor abaixo), `emphasis` (linha de total: divisor acima, rótulo `bodyStrong`, valor `kpiSm`) |
| Grupo | `CntKeyValueList` aplica divisor `borderFaint` entre linhas e cuida do alinhamento |
| Extras | Termo de ajuda no rótulo, botão de copiar no valor, `CntDelta` como valor |

### Tabela: CntTableHeader, CntSortHeading, CntDataRow, CntRecord, CntPagedList — Refino

| | |
|---|---|
| Cabeçalho | Texto em `caption`, `textTertiary`, sem maiúsculas forçadas. Altura 36 (32 na compacta). Sem fundo: só o divisor `borderSubtle` abaixo. Fixo no topo ao rolar listas com mais de 12 linhas |
| Ordenação | Seta de 12 a 8 do rótulo na coluna ativa, que fica em `textPrimary`. Sai o sublinhado de 2 px. Clique alterna crescente e decrescente |
| Linha | Altura `rowMinHeight`. Divisor `borderFaint`. Sem zebra (hoje 2,5%). Hover: `hover`. Selecionada: `primarySoft` e barra de 2 px à esquerda. Clicável: seta de 14 à direita no hover, em lugar reservado, a 8 do conteúdo e 12 da borda do realce. `arrow: false` quando a linha já tem seta ou sinal. O realce e a seleção passam 12 do conteúdo |
| Alinhamento | Texto à esquerda, número à direita, estado no centro só se for ícone |
| Primeira coluna | `CntAssetCell`. Fica presa à esquerda em rolagem horizontal |
| Densidade de número | Valor em `bodyStrong`, apoio abaixo em `caption` (por exemplo, saldo e, embaixo, a variação) |
| Linha que abre | Seta à esquerda gira 90° em `fast`. O detalhe abre com `CntDisclosure` e fundo `elevated` |
| Total | Linha final em `CntKeyValue.emphasis`, presa ao rodapé em listas longas |
| Estados da lista | Carregando (linhas de esqueleto com a forma das colunas), vazia (`CntEmptyState` compacto), filtro sem resultado ("Nenhum resultado" e "Limpar filtros"), falha (`CntLoadFailure` compacto). `CntPagedList` passa a aceitar `loading` e `error` |
| Celular | A tabela vira lista de `CntRecord`: título e apoio à esquerda, valor e variação à direita, e o resto no detalhe |

### CntAssetCell e CntAssetLogo — Novo e Refino

`CntAssetCell`: logo, código em `bodyStrong`, nome em `caption` com corte e tooltip. Variantes `sm` (logo 24, uma linha), `md` (logo 32, duas linhas) e `lg` (logo 44, para o cabeçalho do Raio-X). Substitui `_identity` (`explore_screener.dart:255`) e as montagens de monograma e texto espalhadas.

`CntAssetLogo`: quadrado de raio `control`. A imagem fica sobre branco nos dois temas, com borda `borderSubtle`, porque os logotipos são feitos para fundo claro. Sem logo, mostra o monograma de até quatro letras em `caption` de peso 600, na cor da classe sobre a mesma cor a 14%, em fundo `elevated`. A imagem que chega da rede entra com esmaecimento em `fast`, curva `enter`. `CntAssetMonogram` passa a ser um apelido.

### CntBadge — Novo

| | |
|---|---|
| Anatomia | Ponto ou ícone opcional (12) e rótulo em `caption` de peso 600. Altura 20, preenchimento 6, raio `tag` |
| Tons | `neutral`, `brand`, `positive`, `negative`, `warning`, `info` |
| Variantes | `soft` (fundo `*Soft`, texto na cor; no `neutral`, o véu `pressed`, que aparece sobre qualquer fundo), `outline` (borda na cor a 40%), `dot` (só ponto de 8 e texto em `textSecondary`) |
| Regras | No máximo três palavras. Estado se escreve por extenso ("Confirmado", "A receber", "Vencida"). O provento ainda não pago tem um só estado, `expected`. A cor nunca é a única diferença: `dot` e `soft` sempre têm texto |
| Substitui | `CntStatusText` (escolhe cor por palavra em português, `cnt_primitives.dart:548`, sem nenhum uso), `QuoteStatusText`, o selo de curva (`security_raiox_pane_layout.dart:221`), o selo "n destaques" (`explore_page_comparison_cards.dart:137`), "Usar" (`quick_composer_sheet_standard.dart:389`), "Sem diferença" (`tax_ledger.dart:379`), a situação no extrato (`statement_widgets.dart:445`), "Salvo" (`risk_cerrado_page_notes.dart:104`) |

Mapa de estados do domínio para tom:

| Estado | Tom | Variante |
|---|---|---|
| Confirmado, Recebido, Em dia, Conferido, Salvo | `positive` | `dot` |
| A receber, Estimado | `info` | `outline` |
| Pendente, A conferir, Parcial, Desatualizado | `warning` | `soft` |
| Vencida, Falhou, Divergente | `negative` | `soft` |
| Mercado fechado, Sem dado, Fora da carteira | `neutral` | `dot` |
| Novo, Destaque | `brand` | `soft` |

### CntCount — Novo

Contador numérico. Círculo ou cápsula de altura 18, `caption` de peso 600, mínimo de 18 de largura, "99+" acima de 99. Tons `neutral` (fundo `pressed`), `brand` e `alert` (fundo `negative`, texto sobre ele). Variante `dot` de 8 para "há algo aqui". Substitui `_AlertCount` (`app_shell_actions.dart:6`), a contagem de aba (`cnt_tabs.dart:129`), a de filtros (`cnt_filter_bar.dart:257`) e a cápsula de contagem por classe (`asset_class_row.dart:154`, raio 12).

### CntProgress — Novo

Barras de progresso e de peso foram feitas à mão em oito lugares, com alturas 4, 5, 7, 8 e 10 e raios 2, 3, 4, 5 e 999.

| | |
|---|---|
| Anatomia | Trilho `elevated` de altura 6 e raio `pill`, com contorno `borderControl`, que tem 3:1 sobre qualquer fundo. O trilho cheio nesse tom apagaria as classes mais claras, como Outros. Preenchimento na cor do tom |
| Variantes | `progress` (de 0 a 100%, com marca opcional de meta: traço de 2 por 12 em `textPrimary`), `weight` (largura relativa ao maior item da lista, para comparar linhas), `mini` (altura 4, para dentro de tabela) |
| Tons | `brand`, `positive`, `warning`, `negative`, `neutral`, ou a cor de uma classe |
| Rótulo | Opcional acima: texto à esquerda e valor à direita ("R$ 184 mil de R$ 1,2 mi · 15%") |
| Acima de 100% | O preenchimento para em 100% e a marca de meta fica visível. O rótulo mostra o número real |
| Movimento | O preenchimento cresce do zero em `deliberate` na montagem. Atualização anda em `base` |
| Acessibilidade | Papel de barra de progresso com valor, mínimo e máximo. Na variante `weight`, o valor é lido como texto ("12,4% da carteira") |
| Máscara | Com valores ocultos, as barras `weight` e `progress` em percentual continuam, com o número. Só dinheiro e quantidade são cobertos. A exceção é a barra que revelaria uma quantidade, como a de `CntMagicNumber` |
| Substitui | `overview_sections_operations.dart:117`, `asset_class_row.dart:225`, `dividend_payers_card.dart:499`, `risk_cerrado_page_exposure.dart:74`, `fire_simulator_page.dart:775`, `fire_answer.dart:137`, `_Meter` em `tax_dashboard.dart:215`, `_ReviewProgress` em `tax_dashboard.dart:172` |

### CntSplitBar — Novo

Barra única dividida em duas a quatro partes que somam 100%. Feita à mão em `position_income_summary.dart:66` (posições atuais e fora da carteira), `risk_cerrado_page_stress.dart:205` (restante e perda) e `asset_perspectives.dart:223` (altas, estáveis e quedas).

Altura 8, raio `pill` nas pontas, vão de 2 px entre partes. Abaixo, `CntLegend` em linha com ponto, rótulo e valor. Parte menor que 2% é desenhada com 2% para continuar visível, e o número real fica na legenda. Para mais de quatro partes usa-se `CntAllocationBar` ([graficos.md](graficos.md)).

### CntLegend — Novo

| | |
|---|---|
| Item | Marca (ponto de 8, traço de 14 por 2 com o mesmo tracejado da série, ou quadrado de 10 com o mesmo padrão da área), rótulo em `label`, valor opcional em `bodyStrong`, percentual opcional em `caption` |
| Disposição | `inline` (em linha, com quebra), `list` (uma por linha, valor à direita), `scale` (faixa contínua com "Menor" e "Maior" nas pontas, para as escalas) |
| Interação | Opcional: clicar isola a série, clicar de novo restaura. Hover destaca a série no gráfico. Item desligado fica a 0,4 com a marca vazada |
| Substitui | A legenda da rosca (`dividends_ledger_page_details.dart:52`), a escala do mapa (`dividends_ledger_page_heatmap.dart:121`), o ponto dos indicadores (`live_market_page_panels.dart:35`), a legenda colorida por texto de `asset_perspectives.dart:244`, `CntChartReference` |

### CntQuoteTile — Novo

Cartão de cotação de um índice ou ativo. Hoje há três versões diferentes: `_MacroStripTile` (`live_market_macro_strip.dart:309`), `_ReferenceTile` (`brazil_market_strip.dart:142`) e `_IndexMiniTile` (`market_indices_and_news_row.dart:179`), mais `_QuoteChip` (`live_market_portfolio_chips.dart:253`).

| | |
|---|---|
| Anatomia | Rótulo (`labelStrong`) e apoio (`caption`), preço em `kpiSm` com `CntRollingNumber`, `CntDelta` na variante `text`, `CntSparkline` opcional de 56 por 20, `CntFreshness` quando o dado não é do momento |
| Variantes | `tile` (card `inset`, largura mínima de 168), `row` (linha de lista), `chip` (código e variação, altura 36, ou 37 no celular) |
| Preço longo | Em `row`, o preço mede o que precisa, em `kpiSm`, e o nome cede o espaço com reticências. Só encolhe se não deixar 64 px para o código. Em `tile`, encolhe para caber no card |
| Estados | Carregando (esqueleto no preço), sem dado ("Indisponível" em `textTertiary`), anterior (preço normal, `CntBadge` "Anterior" no lugar da variação), escolhido (`primarySoft`) |

### CntPeriodReturns — Novo (onda 10)

**Pergunta:** fui melhor que o CDI e a bolsa em cada janela?

| | |
|---|---|
| Anatomia | Uma linha por janela: 1 mês, 3, 6, 12 meses e "Desde a primeira compra". Colunas: o ativo, CDI, Ibovespa e a diferença para o CDI em p.p. Os três retornos em `CntDelta`; a diferença, em `CntDelta` com uma barra de 4 px abaixo, que parte do centro para o lado do sinal |
| Escala da barra | A mesma nas cinco linhas: a maior diferença absoluta ocupa meia largura |
| Frase | "Em 12 meses, 5,8 p.p. acima do CDI." A janela da frase é a mais longa com dado, até 12 meses |
| Carregando | Os rótulos das janelas já aparecem, com esqueleto nas quatro colunas |
| Sem dado | "—" na coluna e o motivo na legenda da linha: "Faltam 2 meses fechados", "Sem dado em dez/2026: Sem preço de fechamento". Índice indisponível some da tabela inteira, com aviso no rodapé, em vez de cinco traços. O aviso só aparece quando alguma janela tem o retorno do ativo |
| Valores ocultos | Nada some: são percentuais |
| Celular | Cada janela vira um `CntRecord`: a janela e a diferença na primeira linha, os três retornos no apoio |
| Acessibilidade | Tabela com cabeçalho. A barra fica fora da árvore de leitura: o número diz o mesmo |

### CntValuationStrip — Novo (onda 10)

**Pergunta:** qual é o valuation?

| | |
|---|---|
| Anatomia | `CntStatStrip` com `CntMetric.withProvenance`: P/L, P/VP, EV/EBITDA, rendimento em 12 meses e valor de mercado, nesta ordem. Cada rótulo com `CntTermHelp` e o ponto de `CntProvenance` |
| Formato | Múltiplo com uma casa e "x" ("8,4x"), P/VP com duas ("0,96x"), rendimento em percentual, valor de mercado com magnitude por extenso |
| Fundo imobiliário | P/VP, vacância física, vacância financeira (só quando o gestor a informa), rendimento do FFO e rendimento em 12 meses |
| Sem dado | "—" e o motivo no popover. P/L de empresa com prejuízo é "—" com "Prejuízo nos últimos 12 meses", nunca um número negativo sem explicação |
| Carregando | Rótulos já visíveis, esqueleto no valor |
| Cor | Nenhuma. O produto não diz se um múltiplo é bom ou ruim |
| Rodapé | `CntFreshness` com a data da coleta |
| Quebra | A regra do `CntStatStrip`, com `minItemWidth` 140 |

### CntPayoutBar — Novo (onda 10)

**Pergunta:** quanto do lucro vira provento?

| | |
|---|---|
| Anatomia | Rótulo "Parte do lucro distribuída", o percentual em `kpiSm` e um `CntSplitBar` de duas partes: distribuído em `primary` e retido em `borderStrong`, com `CntLegend` em linha |
| Acima de 100% | A barra fica cheia, com uma marca vertical de 2 px em `textPrimary` onde o lucro acaba. A legenda diz "Distribuiu 124% do lucro, com reservas de anos anteriores ou caixa" |
| Prejuízo | Sem barra. "—" e "Prejuízo no período" |
| Sem dado | "—" e o motivo no popover de `CntProvenance` |
| Acessibilidade | Lido como uma frase: "Distribuiu 62% do lucro e reteve 38%" |

### CntMagicNumber — Novo (onda 10)

**Pergunta:** quanto falta para a renda se reinvestir sozinha?

| | |
|---|---|
| Anatomia | Cotas necessárias e quantas faltam, em `CntStatStrip`; `CntProgress` com as cotas que o investidor tem sobre as necessárias; abaixo, em `caption`, a conta: preço da cota e provento médio por mês |
| Frase, com a leitura ligada | "Faltam 38 cotas para o rendimento comprar uma cota por mês." |
| Alcançado | "O rendimento já compra uma cota por mês." Barra cheia, sem cor de sucesso |
| Sem histórico | "Faltam N meses de proventos para calcular." Sem barra |
| Fora da carteira | Só as cotas necessárias. Sem barra |
| Valores ocultos | A quantidade que falta fica coberta. A barra e "67% do caminho" ficam cobertos: o total necessário sai de dados públicos, e a proporção revelaria quantas cotas a pessoa tem |
| Acessibilidade | A barra é lida como "67% do caminho" |

### CntProvenance — Novo (onda 10)

**Pergunta:** de onde vem este número?

| | |
|---|---|
| Anatomia | Ponto de 6 px a 6 px do rótulo. Alvo de toque de 44 (32 no computador), sem mudar a altura da linha |
| Cor e forma | Atual: `positive`, cheio. Defasado: `warning`, cheio. Estimado ou de referência: `textTertiary`, vazado com 1,5 px. Indisponível: `textTertiary`, traço. A forma é o segundo sinal |
| Ao tocar, passar ou focar | `CntPopover` com `CntKeyValueList`: situação, fonte, período de referência, publicação, fórmula e, quando houver, "Abrir documento na CVM" |
| Indisponível | O popover abre com o motivo, em `body` |
| Campo ausente | A linha não aparece. O popover nunca mostra "—" |
| Acessibilidade | Botão com o nome "Origem de P/L: atual, CVM, 3º trimestre de 2026". Esc fecha e devolve o foco |

### CntDataGrid — Novo (onda 10)

A Tabela de Meus ativos, "bancada" no código. A tarefa 10.1 recusou o pacote de rolagem em dois eixos ([medidas](../../openspec/changes/archive/2026-12-28-ds-cume/evidencias/medidas.md)): não há coluna presa e a rolagem é só vertical.

| | |
|---|---|
| Técnica | `ListView.builder` com altura fixa de linha (`CntDataGrid.rowExtent`: o texto ou o logo, com `x2` acima e abaixo; 36 no texto padrão), cabeçalho e rodapé fora da lista. Colunas de largura calculada uma vez por mudança de largura da área, não por linha |
| Colunas | As que cabem, na ordem da visão. As demais ficam no seletor de colunas, com o aviso "Mais 3 colunas" no cabeçalho, que recebe foco e abre o seletor. Nunca rolagem horizontal |
| Cabeçalho | 32 px, com o grupo ("Preço", "Posição", "Fundamentos") em `overline` acima, sem maiúsculas forçadas. `CntSortHeading` na coluna |
| Célula | `label` 13 tabular, à direita. Ativo à esquerda, com logo de 20 |
| Micro-barra | Peso e rendimento: 2 px sob o número, em `primary` a 40%, relativa ao maior da coluna |
| Linha em foco | Fundo `hover`, contorno de foco de 2 px para dentro. A coluna sob o cursor ganha uma régua de 1 px em `borderSubtle` |
| Rodapé | Total do saldo e médias ponderadas pelo peso, em `bodyStrong`. Presa |
| Teclado | A tabela de [lentes.md](../../openspec/changes/archive/2026-12-28-ds-cume/lentes.md) 4.2. Um só ponto de tabulação para a tabela; as setas andam por dentro |
| Estados | Os da tabela comum. Esqueleto com a forma das colunas |
| Valores ocultos | Dinheiro e quantidade em cinco pontos. Percentual e cotação continuam |
| Acessibilidade | Cada linha é um item com o ativo primeiro e as colunas visíveis em ordem. A ordenação é anunciada |

### CntPurchaseLabel — Novo (onda 10)

A etiqueta de um alfinete, no gráfico da posição e nas velas.

| | |
|---|---|
| Anatomia | "Você comprou aqui" em `labelStrong` (só perto da máxima e com o tom descontraído); movimento e data em `caption`; quantidade e preço em `tableValue`; `CntDelta` "desde então" |
| Grupo | "3 compras · 02/03/2026 a 28/03/2026", quantidade somada, preço médio ponderado e quantas foram perto da máxima |
| Caixa | Nas velas: camada `raised`, raio `control`, 12 px acima do ponto; vai para baixo quando não cabe. No gráfico da posição, faz parte do tooltip |
| Fecha | Quando o ponteiro sai do marcador, com um toque ou com Esc |
| Valores ocultos | Quantidade e preço em cinco pontos. Data e variação ficam |
| Acessibilidade | Uma frase: "Compra em 14/03/2026, 100 a R$ 9,38, +12,4% desde então, perto da máxima de 52 semanas" |

### CntFreshness — Novo

Diz de quando é o dado. Reúne `_QuoteTime` (`portfolio_overview_page.dart:440`), `QuoteStatusText`, "Preço em… / Consultado em…" e os rótulos de procedência de `bcb_macro_section.dart:189`.

Ícone de relógio de 14 e texto em `caption`: "Agora", "Há 3 min", "Fechamento de 26/12", "Cotação de ontem". Tons: `live` (ponto `positive` que pulsa uma vez a cada atualização), `delayed` (`textTertiary`), `stale` (`warning`, com o texto "Desatualizado desde 14:02"), `closed` (`textTertiary`, "Mercado fechado"). O tooltip traz a fonte e o horário exato.

### CntMaskedValue — Refino

Passa a ter largura estável: a máscara são cinco pontos na largura de cinco algarismos do mesmo estilo, sempre, para a tela não saltar ao ocultar. Ao revelar, o valor aparece com esmaecimento em `fast`. Texto de leitor de tela: "valor oculto".

### CntUserAvatar — Refino

Círculo com foto, iniciais ou ícone. Tamanhos `avatarSm` e `avatarMd`. Iniciais em `labelStrong` sobre `primarySoft`. Borda `borderFaint`.

### CntTermHelp — Refino

O termo ganha um sublinhado pontilhado em `borderControl` no lugar do ícone solto, quando está dentro de um rótulo. No computador, abre um `CntPopover` ancorado no termo. No celular, abre a folha inferior, como hoje. O conteúdo tem título, uma frase e, opcionalmente, "Como calculamos".

## E. Superfície

### CntCardSurface — Refino

| Tom | Superfície | Borda | Raio | Uso |
|---|---|---|---|---|
| `standard` | `card` | `borderSubtle` | `card` | Seção |
| `inset` | `elevated` | nenhuma | `panel` | Card dentro de card |
| `featured` | `card` | `primaryBorder` | `card` | O destaque da tela, só pela borda |
| `outline` **novo** | transparente | `borderSubtle` | `card` | Agrupamento leve, sem peso |
| `danger` **novo** | `card` | `negative` a 40% | `card` | Zona de risco (apagar carteira) |

Ganha `onTap` e `selected`: card clicável com hover (borda `borderStrong`), pressão em 0,985 e seleção (borda `primary` de 2 px, sem mudar o tamanho). Nunca há borda dentro de borda: card dentro de card é sempre `inset`.

### CntSectionCard — Refino

| | |
|---|---|
| Cabeçalho | Título em `sectionTitle`, subtítulo em `caption`, ações à direita (no máximo duas visíveis, o resto em `CntActionMenu`). `CntCount` opcional junto ao título |
| Espaço | Preenchimento `cardPadding`. Cabeçalho a `titleGap` do conteúdo |
| Variantes | `standard`, `embedded` (sem superfície, só cabeçalho e conteúdo), `collapsible` **novo** (o cabeçalho abre e fecha o conteúdo, com `CntDisclosure`) |
| Tom | `tone`, de `CntCardTone`. Um só destaque (`featured`) por grupo |
| Título em área estreita | A ação desce abaixo de `minInlineWidth`, medido no card e com o tamanho do texto. Sem valor, desce abaixo de 840 |
| Rodapé | Opcional: faixa com divisor `borderFaint` para "Ver todos" ou o total |
| Carregando | O cabeçalho aparece e o conteúdo é o esqueleto da forma certa |
| Substitui | `heading()` em `focus_charts.dart:102`, `_SectionHeading` em `portfolio_issues_page.dart:253`, `_RiskDetails` em `risk_cerrado_page_holdings.dart:52` |

### CntStage e CntJourneyScope — Novo (travessia-imersao)

| | |
|---|---|
| `CntStage` | O palco: o bloco principal de uma aba da Travessia, em gradiente violeta nos dois temas. Raio `card`, margem de card |
| `CntJourneyScope` | Dá à página e ao cabeçalho as cores da Travessia. `ground` pinta o fundo |
| Regras | Só na Travessia. Um palco por aba. Lista e bloco de apoio são cards comuns |
| Cores dentro do palco | De `context.cnt`, no contexto recebido por `builder`. `primary` é branco |
| Alto contraste | O escopo não muda nada, e o palco é um `CntCardSurface` |

### CntLinkCard — Novo

Card ou linha que leva a outro lugar: ícone num quadrado de 32 (`elevated`, raio `control`), título `bodyStrong`, apoio `caption`, valor opcional à direita e seta. Substitui `_TriadCard` (`overview_sections_operations.dart:264`), `_ToolRow` (`account_portfolio.dart:238`), `_DestinationRow` da folha "Mais", a telha de alerta (`explore_page_alerts.dart:259`) e `_DetailAction` (`returns_audit.dart:324`).

### CntDisclosure — Novo

Sanfona. Feita à mão seis vezes (`portfolio_issues_page.dart:427`, `account_portfolio.dart:311`, `management_returns_table.dart:282`, `statement_widgets.dart:236`, `risk_cerrado_page_holdings.dart:52`) e duas vezes com `ExpansionTile` do Material (`payment_reconciliation_card.dart:56`, `stock_income_card.dart:33`).

| | |
|---|---|
| Cabeçalho | Seta de 16 que gira 90°, título `bodyStrong`, resumo à direita (contagem ou total) que continua visível quando fechado |
| Movimento | Altura e opacidade em `base` com `standard`. Com movimento reduzido, troca direta |
| Estado | Controlado ou não. Pode lembrar o estado por chave |
| Acessibilidade | Botão com estado expandido. O conteúdo fechado sai da árvore de leitura |
| Grupo | `CntDisclosureGroup` com `single: true` fecha os outros |
| Antes do botão | `leading`, da largura de um alvo e no meio da altura do cabeçalho, como a marca de conferido. O conteúdo aberto começa depois dele |

### CntDivider — Novo

Há 80 `Divider` com alturas 22, 26, 29, 30, 32, 36, 40, 41 e 48. Passa a existir um só: 1 px em `borderFaint`, com `gap` em tokens (`x4`, `x6` ou `x8`) e a variante vertical. Divisor com rótulo no meio (`overline`) para separar grupos num formulário.

### CntFlowGrid — Novo

| | |
|---|---|
| Uso | Blocos lado a lado, em tantas colunas quantas couberem na área |
| Medidas | `minItemWidth` obrigatório, que cresce com o texto. `maxColumns` opcional. Calha de 24 e `sectionGap` entre linhas |
| Última linha | Mantém a coluna. Com `fillLastRow`, o que sobra divide a linha toda |
| Altura | Igual em cada linha (`CntEqualHeightRow`) |
| Estado | Mudar de coluna não remonta os filhos. Lista que muda de ordem pede uma chave por filho |

### CntPageScaffold — Novo

| | |
|---|---|
| Margens | 16 abaixo de 680, 24 de 680 a 1439, 32 a partir de 1440 |
| Largura | De margem a margem, em qualquer largura. Só a leitura longa para em `readingMax` |
| Ritmo | `sectionGap` entre filhos diretos. Nenhuma tela escreve `SizedBox` entre seções |
| Regiões | `lead` (o valor principal e os indicadores, sem card), `arrange` e `blocks` (os blocos da tela, na ordem da pessoa; os de região lateral formam uma coluna de 320 a 392 a partir de 1200 e, com texto acima de 130%, descem), `body` (o conteúdo de uma tela sem blocos), `tail` (a lista fixa no fim), `notice` (`CntOfflineNotice` ou `PortfolioReadNotice`, no topo) |
| Rodapé | `footer`, opcional: preso ao pé, fora da rolagem, com divisor. Para o que se confere e confirma durante uma edição. Toma no máximo 40% da altura e rola por dentro quando passa disso. Some quando um estado troca as seções |
| Rolagem | Uma só por página. Cabeçalho de abas da página fica preso ao topo |
| Estados da página | `loading`, `empty`, `error`, `masked`: recebe o widget de cada estado e garante que ocupam a mesma área, sem salto |

## F. Retorno

### CntNotice — Refino

| | |
|---|---|
| Anatomia | Faixa de 3 px na cor do tipo à esquerda, ícone de 18, título opcional em `bodyStrong`, mensagem em `body`, ação opcional (`CntButton.ghost` de tamanho `sm`), fechar opcional |
| Superfície | Fundo `*Soft`, sem borda colorida, raio `panel` |
| Tipos | `info`, `success`, `warning`, `error`. Ícones: informação, tique em círculo, triângulo, círculo com X |
| Tamanhos | `md` e `sm` (uma linha, sem título, para dentro de card) |
| Largura | A da área. O texto só quebra quando a linha acaba |
| Texto | O que aconteceu e o que fazer. "Não conseguimos atualizar as cotações. Mostrando os valores das 14:02." |
| Acessibilidade | `error` e `warning` são região viva assertiva. Os demais, educada |
| Substitui | O aviso de erro da entrada (`auth_login_gate.dart:289`), a dica de desenho (`live_market_page_layout.dart:68`), o erro feito à mão do Imposto de Renda (`tax_report_page.dart:342`) |

### CntBanner — Novo

Aviso que pede uma ação e ocupa a largura da região. Feito à mão em `OverviewReviewLink` (`overview_sections.dart:40`), na recuperação de dados antigos (`portfolio_overview_page.dart:104`), em `portfolio_pricing_gaps.dart:61` e na cobertura parcial (`dividends_ledger_page_layout.dart:109`).

Linha única: ícone, frase e ação à direita ("Conferir"). Fundo `*Soft`, raio `panel`, sem faixa lateral. No celular (abaixo de 480), vira uma linha em texto de rótulo, com altura de toque, que se toca inteira: a seta fica no lugar do botão e o nome da ação vai na leitura de tela, para não disputar com o valor principal. No máximo um por tela: se houver dois motivos, o segundo vira contagem ("e mais 2 pendências").

### Aviso flutuante — Refino

`cntSnackBar` continua sendo a função. Aparência: camada `raised`, raio `panel`, fundo `overlay`, ícone do tipo, mensagem `body`, ação à direita. Entra de baixo em `base`, sai em `fast`. No computador fica no canto inferior esquerdo do conteúdo, com largura de até 420. No celular, acima da barra inferior. Dura 5 s, ou 8 s com ação ou erro. Um por vez: o novo substitui o anterior. Passar o mouse ou focar pausa o tempo.

Quando usar cada retorno:

| Situação | Componente |
|---|---|
| Resultado de uma ação que o usuário acabou de fazer | Aviso flutuante |
| Condição da tela que continua valendo | `CntNotice` |
| Condição que pede uma ação | `CntBanner` |
| Erro num campo | Mensagem do campo |
| Decisão que não tem volta | `CntActionDialog` |
| Conquista (um dos quatro momentos) | `CntMoment` |

### CntEmptyState — Novo

Não há um vazio genérico. Os vazios de hoje são textos soltos ou caixas com borda feitas à mão (`cvm_financials_section.dart:122`, `security_raiox_pane_indicators.dart:211`, `custom_products_overlay.dart:495`, `_RankingEmpty`, `_StatusCard` em `portfolio_issues_page.dart:524`).

| | |
|---|---|
| Anatomia | `CntPinArt`, título, uma frase e uma ação principal. Ação secundária opcional como link |
| Tamanhos | `page` (arte de 160, título em `display`), `section` (arte de 96, título em `sectionTitle`), `inline` (sem arte, ícone de 18 e uma linha, para dentro de tabela e de card pequeno) |
| Tipos | `first` (ainda não há dados: convida a começar), `filtered` (o filtro escondeu tudo: "Limpar filtros"), `done` (nada pendente: tique e sem ação), `unavailable` (a fonte não tem esse dado), `masked` (valores ocultos: "Mostrar valores") |
| Texto | Título diz o estado ("Nenhum provento neste período"). A frase diz o próximo passo |
| Compatibilidade | `CntEmptyPortfolioState`, `CntClosedPortfolioState` e `CntPagedEmptyState` passam a ser montados sobre ele |

### CntLoadFailure — Refino

Três tamanhos como o vazio. `CntPinArt` na variante `queda`. Título "Não foi possível carregar X", a causa em uma frase quando conhecida (sem conexão, tempo esgotado, serviço fora) e "Tentar de novo" com estado de espera. A variante `stale` é um `CntNotice` de aviso com a hora do último dado. `secondary` oferece outra saída ao lado de "Tentar de novo", e `title` troca o título quando a falha não é de leitura. A falha da carteira usa `PortfolioReadFailure`, que preenche a causa quando falta conexão. Ela não aceita tamanho: a tela que precisa de `page` usa `CntLoadFailure` direto.

### CntOfflineNotice — Novo

Falta de conexão, igual em toda tela. Aparece e some sozinho, pelo `ConnectionScope` ligado em `lib/app`. Diz o que continua valendo e, quando a tela sabe repetir a consulta, oferece "Tentar de novo". Vai em `notice` de `CntPageScaffold` ou num `CntNoticeSliver`, que não ocupa espaço vazio e não move o que está à vista. `stillValid` troca a frase, e `CntOfflineNotice.stamp` escreve a data e a hora dela ("28/12/2026 14:02").

**`PortfolioReadNotice`** (`lib/shared/portfolio/portfolio_read_status.dart`) vai no lugar dele nas telas da carteira. Junta falta de conexão e leitura que falhou num aviso só, com a hora da última leitura e uma nova tentativa. Sem nada a avisar, não ocupa espaço.

### Esqueletos — Refino

| | |
|---|---|
| Aparência | Blocos um degrau acima do fundo: `overlay` sobre `canvas` e sobre `inset`, `elevated` sobre `surface`. O fundo vem de `CntGround`, que cards e camadas declaram. Raio `tag` em linhas de texto e o raio do componente em blocos. Um só pulso, compartilhado por toda a tela, de opacidade 1 a 0,55 em `skeleton` (1600 ms). Sai o ciclo de 4800 ms |
| Forma | O esqueleto tem a forma do conteúdo: linhas com a largura dos valores, colunas da tabela, curva do gráfico, anel da rosca |
| Regra dos 300 ms | Carga mais rápida que 300 ms não mostra esqueleto. A partir daí, ele fica no mínimo 400 ms, para não piscar |
| Atualização | Recarregar dados já exibidos não volta ao esqueleto: mostra `CntRefreshMark` e mantém o conteúdo |
| Acessibilidade | Um só anúncio por região ("Carregando proventos"), não um por bloco |
| Movimento reduzido | Blocos estáticos |

### CntTopProgress e CntSpinner — Refino e Novo

`CntTopProgress`: 2 px em `primary`, no topo do conteúdo. Sem mudança de comportamento.

`CntSpinner`: arco de 270° com traço de 2, em 14, 16 ou 20, girando em 800 ms. Só dentro de botão em espera e do campo de busca. Em nenhum outro lugar: carga de conteúdo usa esqueleto.

### CntMoment — Novo

O destaque dos quatro momentos (novo Topo, meta de independência atingida, importação concluída, primeiro registro).

Aviso flutuante maior: `CntPinArt` `novoTopo` no tamanho `inline`, com a onda única do ponto de chegada (de 5 a 35 px, em `ripple`), título em `sectionTitle` e uma frase opcional. No novo topo, o texto inteiro vai no título: "Novo topo. Desta vez ele é seu."

A importação concluída é a exceção: aparece dentro da tela de conclusão, com a arte `novoTopo`, e não como aviso flutuante, que ficaria atrás do véu do painel. A onda toca uma vez por arquivo enviado. O primeiro registro espera o aviso "Compra de … registrada" fechar, para não levar o "Desfazer". Dura 6 s. Aparece uma vez por evento, com registro em `shared_preferences` para não repetir. Com valores ocultos, o título não traz o número. Com movimento reduzido, não pulsa. Sem som e sem confete.

## G. Camadas

### Painel lateral (`showCntRightDrawer`) — Refino

| | |
|---|---|
| Camada | `floating`, raio `overlay` no lado esquerdo, borda `borderStrong` |
| Largura | Metade da janela, de 560 a 960. Três tamanhos nomeados servem de largura mínima: `sm` 560, `md` 640, `lg` 720 (`CntPanelSize`). As larguras que as telas passam à mão saem na onda 8 |
| Cabeçalho | Título em `pageTitle`, subtítulo em `caption`, fechar (`CntIconButton`). Preso ao topo, com divisor que só aparece quando o conteúdo rola |
| Corpo | Preenchimento 24, ou 16 na folha. Rolagem própria |
| Rodapé | `CntActionBar` presa embaixo, com divisor |
| Movimento | Entra da direita em `slow` com `enter`. O véu esmaece junto, também com `enter`. Sai em `base` com `exit` |
| Foco | Preso dentro do painel. Volta para quem abriu ao fechar. Esc, o véu e o fechar perguntam antes quando há alteração não salva, informada em `unsaved` |
| Celular | Folha inferior, ver abaixo |
| Empilhamento | No máximo dois níveis. O segundo painel cobre o primeiro, sem outro véu, e tem "Voltar" no lugar de fechar |

### showCntDialog e CntActionDialog — Novo e Refino

Não existe `showCntDialog`: nove lugares chamam `showDialog` direto, com raios 18, 20 e 24.

| | |
|---|---|
| Camada | `floating`, raio `overlay`, largura `dialog` (440) ou `dialogWide` (580), margem mínima de 24 |
| Anatomia | Ícone opcional num quadrado de 40 (`*Soft`), título em `pageTitle`, texto em `body`, rodapé com `CntActionBar` |
| Destrutivo | Botão `danger`. Para apagar a carteira, exige digitar a palavra de confirmação, como já faz `smart_import_export_sheet.dart:900` |
| Movimento | Esmaece e cresce de 0,96 a 1 em `base`. Sai em `fast` |
| Regra | Diálogo é para decidir ou confirmar. Formulário com mais de três campos vai para o painel lateral |

### Folha inferior — Refino

Camada `floating`, raio `overlay` no topo, alça de 36 por 4 em `borderControl`. Altura pelo conteúdo, até 90% da tela. Arrastar para baixo fecha. Solta antes da metade, volta em `slow` com `enter`, na proporção do que falta. Com o teclado aberto, a ação principal fica presa acima dele. A folha "Mais" e a do registro (hoje com raio 24 e 18 escritos à mão) passam a usar `showCntSheet`. Detalhe e formulário usam `showCntRightDrawer`, que já vira folha abaixo de 768.

### CntTooltip e CntPopover — Novo

`CntTooltip`: camada `raised`, raio `control`, texto `caption` em `textPrimary`, largura máxima de 280, espera de 380 ms. Só texto. Aparece também no foco por teclado, mas não quando o foco volta ao gatilho depois de um clique. Esmaece e cresce de 0,96 a partir do gatilho em `base`, sai em `fast`.

`CntPopover`: camada `raised`, raio `panel`, conteúdo livre, ancorado a um gatilho, com seta opcional. Fecha com clique fora, com Esc e quando o foco sai dele. Não é uma rota: sobre o gráfico do TradingView na Web, a tela avisa o iframe por `onOpenChanged`. Usado por `CntTermHelp`, pelo seletor de colunas e pelo menu de comparação de índices.

### Calendário — Novo

`showCntCalendar`: escolha de um dia, num diálogo do sistema, em qualquer largura. O campo aceita a data digitada, e o calendário não tem modo de digitação.

| | |
|---|---|
| Camada | `showCntDialog`, com a largura de sete células mais a margem |
| Anatomia | Título em `pageTitle`, dia escolhido por extenso em `bodyStrong`, mês em `sectionTitle` com a seta da lista de anos, duas setas de mês, iniciais dos dias em `label`, grade a partir do domingo, Cancelar e Selecionar |
| Célula | 44 no toque, sem vão. 36 com ponteiro, com vão de `x1_5`. Raio `control`. Cresce com o tamanho do texto. O realce é da célula inteira, e o número fica a 8 ou mais da borda dela |
| Estados | Escolhido em `primaryButtonBg`. Hoje, e o ano corrente na lista, com contorno `primary`. Fora do período, opacidade 0,4 e sem foco. Os dias do mês vizinho ficam em branco |
| Altura | A mesma em todo mês e na lista de anos |
| Movimento | A grade desliza de lado em `base` com `standard` e acompanha o dedo. A lista de anos troca direto. Com movimento reduzido, tudo é imediato |
| Teclado | A grade é uma parada do Tab. Setas: dia e semana. Page Up e Page Down: mês. Home e End: primeiro e último dia da semana, dentro do mês. Enter e Espaço escolhem sem fechar. Esc cancela. Na lista de anos, as setas andam entre os anos |
| Leitor de tela | Cada dia é um botão com a data por extenso, e diz se é hoje, se está escolhido e se está indisponível. A troca de mês é anunciada |

Não use o seletor de data do Material: `material_check.cjs` recusa.

### CntPageRoute — Novo

A rota de toda página empilhada, como o Raio-X no celular. Entra e sai com a transição da plataforma. Com movimento reduzido, no app ou no sistema, troca na hora, também quando a pessoa solta a página no meio do gesto de voltar do iPhone. Não use `MaterialPageRoute`: ele não lê a preferência do app, e `material_check.cjs` recusa.

## H. Marca

### CntPin e CntEndDot — Novo

As duas marcas da gramática do alfinete, extraídas de `cnt_pin_chart.dart` para uso em qualquer pintor. São funções de desenho (`paintPin`, `paintEndDot`, `paintTopLevel`) em `lib/core/widgets/cnt_pin_marks.dart` e dois widgets finos para uso fora de gráfico.

| | `CntPin` | `CntEndDot` |
|---|---|---|
| Desenho | Círculo de raio 5 e halo de raio 11 a 18% | Círculo de raio 4,5 com contorno de 2 px na cor da superfície |
| Cor | `pin` (compra perto da máxima) ou `textPrimary` (demais compras) | A cor da série |
| Movimento | Cai 22 px com `easeOutBack` ao aparecer e esmaece com `enter`, em `base` | `ripple()`: uma onda de 5 a 35 px, 1,5 px de traço, que some |
| Usos permitidos | Marcar uma compra num gráfico ou na ilustração | Fim da série principal, chegada da projeção, estado `live` de `CntFreshness` |

Em nenhum outro lugar. Card, menu, título e navegação não levam alfinete.

### CntPinArt — Novo

| | |
|---|---|
| O que é | Um recorte da história de `CntPinChart`, desenhado sobre a mesma série (`_Story`, que passa a ser pública em `cnt_pin_story.dart`). Sem eixo, sem código, sem número |
| Variantes | `inicio` (de 0 a 30% da série: a linha começa a subir; vazio de primeiro uso), `queda` (de 18% a 56%: alfinete no topo, queda e fim tracejado; falha), `paciencia` (de 40% a 80%: o vale, com o nível do topo acima; sem conexão, nada encontrado, aguardando), `novoTopo` (de 50% a 100%: a linha cruza o nível; sucesso e conclusão) |
| Tamanhos | `inline` 96 por 48, `section` 160 por 80, `page` 240 por 120 |
| Cores | Linha em `primary`; alfinete em `pin`; nível em `topLevel`, réguas em `textPrimary` a 5%. Em alto contraste, linha em `textPrimary` |
| Regras | Estática. Nunca atrás de número ou tabela. Fora da árvore de leitura. Um recorte por região |
| Desempenho | Pintada uma vez, dentro de `RepaintBoundary`. Provado em [prova/prova.png](../../openspec/changes/archive/2026-12-28-ds-cume/prova/prova.png) |

### CntPinChart — A história do nome

A ilustração completa e animada das boas-vindas. A entrada conta a mesma história em outra cena, guiada pela rolagem (`entrada-travessia`). O ritmo não muda. O desenho fala a língua dos gráficos do app e do logotipo: a linha, o alfinete na compra, o topo antigo tracejado com o rótulo "TOPO" e o vale hachurado até a linha voltar a passar por ele. Lê `CntStroke`, `CntMotion`, `paintHatchLines` e as funções de `cnt_pin_marks.dart`, para a ilustração e os gráficos reais nunca divergirem.

| | |
|---|---|
| Momentos | A história tem cinco momentos, em `CntPinStory.moments`: Euforia, Topo, Arrependimento, Paciência e Novo topo. Com `moments`, as réguas ficam onde um termina e o outro começa, o momento sob o cursor acende e o cursor diz a frase dele. Quem chama dá nome a eles sob a ilustração |
| Cursor | `scrub` é a posição do cursor, de 0 a 1 da série. Com ele, quem chama move ou acompanha o cursor |
| Fim | A área sob a linha se apaga antes do último ponto: depois dele não há linha |
| Regras | Sem eixo, sem código, sem número. Não representa a posição de ninguém. Uma revelação só, sem laço; pronta no primeiro quadro com movimento reduzido |

### CntTrekScene — Novo (entrada-travessia)

A cena da entrada: o caminhante percorre a linha do patrimônio sob um céu que muda com ela. Usa a série de `CntPinStory`, a câmera de `CntTrek` e as marcas de `cnt_pin_marks.dart`.

| | |
|---|---|
| Entradas | `progress`, de 0 a 6, e `pointer`, de −1 a 1. Nada mais: os mesmos valores pintam a mesma imagem. Com os dois parados, nenhum quadro é pintado |
| Camadas | Céu, estrelas, sol, clarão da euforia, três cadeias de montanhas e véus de leitura. Depois: o que falta andar, nível do topo, vale, linha andada, proventos, acampamento, marcos, alfinete, ponto de chegada, faíscas e caminhante |
| Cores | As do tema escuro nos dois temas (`graphite`), e `CntAurora` para céu, sol e clarão. As opacidades do sol e do clarão já estão no token |
| Medidas | As de `CntTrekView`. Abaixo de 768 px de largura, as do celular |
| Movimento | Só o da rolagem e o do ponteiro. Com movimento reduzido, ignora o ponteiro e o passo não muda |
| Leitura | Fora da árvore. Quem usa descreve a ilustração uma vez, como `LandingScene` |
| Regras | Só na entrada, na janela inteira. Sem eixo, sem código, sem número. O texto sobre ela mantém contraste AA nas sete paradas: `landing_scene_test.dart` mede |

### CntHiker — Novo (entrada-travessia)

O caminhante da entrada, a traço, com o alfinete como cajado. Na cena, quem o desenha é `paintHiker`; o widget serve ao catálogo.

| | |
|---|---|
| Tamanhos | `tall`, 58 px, e `small`, 44 px no celular. As outras medidas são partes da altura |
| Pose | `CntHikerPose`: fase do passo, sentado, cabisbaixo, feliz e com o cajado. `CntHikerPose.at` dá a pose de uma posição da linha |
| Passo | Vem da distância andada, nunca do relógio. Parado na rolagem, parado na tela |
| Cores | Traço em `chromeText`, mochila em `primaryButtonBg`, cajado em `pin` |
| Regras | Sem nome e sem roupa. Sem rosto até a Chegada, onde sorri. Não aparece dentro do app: lá, a Travessia não comemora |

### CntBrandMark — Logotipo Travessia

O símbolo Travessia: a linha sobe, o alfinete marca a compra, o preço cai e a linha termina acima do topo antigo. A definição completa está em [marca/README.md](marca/README.md). O nome do produto usa a fonte de display em peso 650.

| | |
|---|---|
| Anatomia | Linha, alfinete, topo antigo tracejado e, no maior tamanho, o vale hachurado. Sem quadrado de fundo |
| Tamanhos | O peso do traço vem de `size`: micro abaixo de 22, pequeno de 22 a 27, padrão de 28 a 95 e vitrine de 96 em diante |
| Cores | Linha em `primary`, alfinete e hachura em `pin`, topo antigo em `textTertiary`. `colors` recebe as cores da superfície quando ela não é a do tema, como o painel grafite da entrada |
| Movimento | `animate` toca uma vez e `loop` repete, em 36 quadros (`CntMotion.brandMark`). Parado com movimento reduzido |
| Regras | Fora da árvore de leitura: o nome ao lado é quem fala. Nunca dentro de quadrado, com sombra ou com gradiente |

### CntIcon — Novo

Ícone Lucide com tamanho de `CntSize` e traço de `CntStroke`. Hoje há 277 `Icon(` com 16 tamanhos diferentes, e 40 sem tamanho. `CntIcon(icon, {size = md, tone})` com `xs` 14, `sm` 16, `md` 18, `lg` 20 e `xl` 24. A cor padrão é a do texto em volta.

Vocabulário fixo de ícones, para o mesmo conceito ter sempre o mesmo desenho:

| Conceito | Ícone |
|---|---|
| Registrar | `plus` |
| Editar | `pencil` |
| Apagar | `trash2` |
| Buscar | `search` |
| Filtrar | `slidersHorizontal` |
| Ordenar | `arrowUpDown` |
| Atualizar | `refreshCw` |
| Ocultar e mostrar valores | `eyeOff` e `eye` |
| Ajuda de termo | `circleHelp` |
| Abrir em outro lugar | `arrowUpRight` |
| Seguir adiante | `arrowRight` |
| Abrir e fechar | `chevronRight` (gira) |
| Fechar | `x` |
| Mais ações | `ellipsis` |
| Baixar e exportar | `download` |
| Importar | `upload` |
| Copiar | `copy` |
| Data | `calendar` |
| Horário do dado | `clock` |
| Aviso, erro, sucesso, informação | `triangleAlert`, `circleX`, `circleCheck`, `info` |
| Alta, baixa, estável | `arrowUp`, `arrowDown`, `minus` |
