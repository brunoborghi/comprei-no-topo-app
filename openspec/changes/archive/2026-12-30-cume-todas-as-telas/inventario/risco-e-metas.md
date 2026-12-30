# Inventário e lacunas: Risco e metas

Abreviações: `page` = `lib/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart`; `layout`, `exposure`, `stress`, `holdings` e `notes` são as partes `risk_cerrado_page_<nome>.dart` da mesma pasta; `goals` = `lib/features/portfolio/presentation/widgets/allocation_goals_card.dart`. "Prancha" é `Risco.dc.html`. `telas.md` é o da mudança `ds-cume`.

Categoria A "geral" quer dizer: arquivo coberto pela regra ampla de páginas e widgets de apresentação de `flutter-overrides.md`, sem item próprio. "Específica" aponta o item.

## Superfícies

| Superfície | Rota | Arquivo | Componentes Cnt | Imagem/história | Categoria A |
|---|---|---|---|---|---|
| R01. Página e abas (Risco, Metas, Notas por ativo, Simulações) | `/risco` | `layout:93`, `page:75`; composição em `lib/app/risk_cerrado.dart` | `CntPageScaffold`, `CntUnderlineTabs`, `CntAmount`, `CntPortfolioBackLinks` (só fora do `AppShell`) | Sem imagem nem história da página. Só os componentes | Específica: abas |
| R02. Aba Risco: indicadores (Concentração, Volatilidade, Retorno ajustado ao risco) | `/risco` | `page:82` (`RiskKpiStrip`) | `CntSectionCard`, `CntMeter`, `CntTermHelpButton`, `CntMetric`, `CntStatStrip`, `CntEqualHeightRow`, `CntDivider`, `CntBadge` | História de tela: `lib/widgetbook/catalog_fixtures.dart:420`. Imagem só de `cnt_meter`, `cnt_metric` e `cnt_stat_strip` | Geral |
| R03. Aba Risco: Maiores exposições | `/risco` | `exposure:18` | `CntSectionCard`, `CntDataRow`, `CntAssetCell`, `CntAmount`, `CntProgress.weight` | Só componentes | Geral |
| R04. Aba Risco: Diferença da meta | `/risco` | `layout:211` | `CntSectionCard`, `CntDriftChart`, `CntButton.quiet` | Só `cnt_drift_chart` | Geral |
| R05. Aba Risco: Correlação entre classes (grade ou lista) | `/risco` | `exposure:82` | `CntSectionCard`, `CntCorrelationMatrix` | Só `cnt_correlation_matrix` | Geral |
| R06. Correlação sem pares | `/risco` | `exposure:104` | `CntEmptyState` inline | Só `cnt_empty_state` | Geral |
| R07. Aba Risco: Amostras por classe e ativo (sanfona) | `/risco` | `stress:3` | `CntSectionCard` `collapsible`, `CntDataRow`, `CntRecord`, `CntIcon` | Só componentes | Geral |
| R08. Painel da amostra (folha inferior no celular) | painel de `/risco` | `stress:46` | `showCntRightDrawer`, `CntDataRow`, `CntRecord` | Só `show_cnt_right_drawer` | Geral |
| R09. Aba Metas: editor de metas | `/risco?tab=metas` | `goals:31`, montado em `layout:78` | `CntSectionCard`, `CntAllocationBar.withTarget`, `CntNumberField`, `CntTableHeader`, `CntDataRow`, `CntSliderField`, `CntDelta`, `CntAmount`, `CntBadge`, `CntActionBar` | Só componentes | Geral |
| R10. Metas: soma fora de 100%, salvando, erro ao salvar, salvo | `/risco?tab=metas` | `goals:173`, `goals:216`, `goals:249` | `CntBadge`, `CntButton`, `CntNotice` | Sem | Geral |
| R11. Metas sem resumo da carteira | `/risco?tab=metas` | `layout:121` | `CntEmptyState` | Sem | Geral |
| R12. Aba Notas por ativo: Diagrama do Cerrado (tabela a partir de 860, lista abaixo) | `/risco` | `notes:3`, `holdings:29` | `CntSectionCard`, `CntNumberField`, `CntSearchField`, `CntPagedList`, `CntTableHeader`, `CntDataRow`, `CntAssetCell`, `CntSliderField`, `CntProgress`, `CntDelta`, `CntAmount`, `CntIconButton` | Só componentes | Geral |
| R13. Notas: consultando, indisponível, notas locais a importar, edição, salvando, salvo, falha | `/risco` | `notes:62`, `notes:73`, `notes:149` | `CntButton`, `CntBadge`, `CntNotice` | Sem | Geral |
| R14. Notas: carteira vazia e busca sem resultado | `/risco` | `notes:179`, `notes:184` | `CntEmptyState` | Sem | Geral |
| R15. Registrar compra a partir da nota | camada do Registro | `holdings:87` | `CntIconButton` (abre superfície da área Registro) | Ver Registro | Geral |
| R16. Aba Simulações: queda de mercado | `/risco` | `stress:124` | `CntSectionCard`, `CntChoiceChips`, `CntStatStrip`, `CntMetric`, `CntAmount`, `CntSplitBar` | Só componentes | Geral |
| R17. Aba Simulações: Selic +2 p.p. (duração, cobertura e títulos) | `/risco` | `stress:173`, `stress:232` | `CntSliderField`, `CntKeyValueList`, `CntDataRow`, `CntRecord` | Sem | Geral |
| R18. Simulação sem posições afetadas | `/risco` | `stress:195` | `CntEmptyState` inline | Sem | Geral |
| R19. Primeira carga da aba Risco | `/risco` | `page:127`, `layout:241` | `CntMeter(loading)`, `CntShapedSkeleton` | História: `lib/widgetbook/loading_page_preview.dart:45` (só os indicadores) | Geral |
| R20. Primeira carga das outras três abas | `/risco` | `layout:154` | `CntSectionCard`, `CntShapedSkeleton.table` | Sem | Geral |
| R21. Atualizando | `/risco` | `layout:119` | `CntRefreshMark` | Só componente | Geral |
| R22. Falha sem dado | `/risco` | `layout:45` | `CntLoadFailure` | Só `cnt_load_failure` | Geral |
| R23. Dado antigo | `/risco` | `layout:117` | `CntLoadFailure(stale)` | Só componente | Geral |
| R24. Carteira vazia e carteira encerrada (só na aba Risco) | `/risco` | `layout:135` | `CntEmptyPortfolioState`, `CntClosedPortfolioState` | Só componentes | Geral |
| R25. Valores ocultos (indicadores, Metas, Notas e Simulações) | `/risco` | `goals:154`, `notes:122`, `CntAmount` | `CntFieldWell`, `CntMaskedValue`, `CntAmount` | Captura manual em `test/widgetbook/onda8_ocultos_capture.dart`, sem imagem versionada | Específica: valores ocultos |
| R26. Ajuda dos termos | camada | `page:121` e `CntMetric.term` | `CntTermHelp`, `CntTermHelpButton` | Só `cnt_term_help` | Específica: linguagem |

Não há diálogo nem menu próprio nesta área. O resumo `AllocationGaps` (`goals:314`) aparece só na Visão geral e pertence àquela onda.

## Lacunas

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
|---|---|---|---|---|---|---|
| RI-01 | R02 | hierarquia | TELA | `page:152` e `page:252`: Concentração usa o card padrão e divide a linha em partes iguais com as leituras | Prancha: o card do medidor tem borda violeta (`featured`) e ocupa 1 parte, contra 2 das leituras. `telas.md`, regra 3: um `featured` por tela | `flexes: [1, 2]` (4 + 8, divisão de `padroes.md` 1.1) e tom `featured`. Depende de RI-02 |
| RI-02 | R02 | componente | DS | `cnt_primitives.dart:575` e `:640`: `CntSectionCard` não aceita tom e cria sempre um `CntCardSurface` padrão | Prancha: seção com título em destaque | Expor `tone` em `CntSectionCard`, repassado a `CntCardSurface`. História e imagens clara e escura |
| RI-03 | R01 | hierarquia | TELA | `layout:101`: "Patrimônio" ocupa `controls`, em tamanho `body`, preso ao topo em todas as abas. A página não tem `CntMetric.hero` | `padroes.md` 1.3: à direita das abas ficam controles (período, ano). `padroes.md` 1.2: valor principal sem card. A prancha não mostra patrimônio nem valor principal | Tirar o valor da faixa de controles. O que abre a tela depende da decisão D1 |
| RI-04 | R05, R16 | hierarquia | TELA | `layout:258`: Correlação ocupa a linha inteira sozinha | Prancha: Correlação e "Simulação de queda" lado a lado. `telas.md` §8 põe a simulação em aba própria | Dar par à Correlação. O par depende da decisão D2 |
| RI-05 | R16 | hierarquia | TELA | `stress:186`: a ordem é exposto, impacto, patrimônio. O impacto não traz percentual. O percentual só aparece na legenda da barra (`stress:215`) | Prancha: primeiro "Carteira depois", depois a perda em reais com "−11,6%" embaixo | Reordenar e pôr o percentual, já calculado em `fraction`, como apoio do impacto. "Saldo exposto" fica por último |
| RI-06 | R03, R12 | hierarquia | TELA | `exposure:43` e `holdings:52` passam a classe como `name`. `CerradoAssetAllocation.name` existe e a busca filtra por ele (`notes:50`) | Prancha: "ITSA4" e "Itaúsa PN". O campo promete "Buscar ativo ou empresa" (`notes:142`) | Mostrar `row.name`. A classe continua na cor e no rótulo do leitor de tela |
| RI-07 | R03 | vocabulario | TELA | `exposure:26` diz "% da carteira", mas `exposure:68` usa a maior posição como barra cheia | Prancha: "Peso de cada posição em relação à maior". Especificação `risk-and-cerrado`: "cinco maiores posições com escala explícita" | Trocar o subtítulo pelo da prancha, sem ponto final |
| RI-08 | R04, R09, R12 | vocabulario | DS e TELA | A mesma medida tem três nomes: "Diferença da meta" (`layout:212`), "Desvio" (`goals:276`, `goals:482`, `holdings:128`, `notes:204`) e "Distância da meta" (`cnt_drift_chart.dart:47`). A tabela do gráfico diz "Diferença" (`cnt_drift_chart.dart:135`) | Prancha e `telas.md` §8: "Desvio por classe". Especificação `shell-and-design-system`: um conceito, um nome | Um nome só, depois da decisão D5. Vale também para a Visão geral (`goals:362`) |
| RI-09 | R07, R08 | vocabulario | TELA | `stress:30`, `:50`, `:84` e `:97` escrevem "Beta", "Sharpe" e "Volatilidade anual" à mão | `padroes.md` 4.2 e "Vocabulário único de indicadores": o texto vem de `CntTerm` | Usar `CntTerm.reacaoBolsa`, `retornoPeloRisco` e `oscilacao`, com ajuda na primeira ocorrência |
| RI-10 | R16 | vocabulario | TELA | `page:65`: "Queda −10%" repete a direção na palavra e no sinal | Prancha: "Queda de 10%", "Queda de 20%", "Crise de 30%" | Trocar os três rótulos |
| RI-11 | R07 | vocabulario | TELA | `stress:108`: a tela mostra "Revisão · <identificador>", um código interno | `padroes.md` 4.2: texto sem código técnico | Retirar da tela. Se o suporte precisa dele, ver D6 |
| RI-12 | R05 | vocabulario | DS | `cnt_correlation_matrix.dart:369` mostra sempre a frase do maior par, e `exposure:103` repete o mesmo par no subtítulo | `padroes.md` 4.2: a frase só aparece com "Mostrar leitura dos gráficos" (`CntReadings`), sem espaço reservado. `graficos.md` 4.4 pede a frase na célula em foco | No componente: sem foco, a frase obedece a `CntReadings`; com foco, continua. O subtítulo fica. Conferir a altura reservada (`:325`) |
| RI-13 | R24, R16, R09, R12 | estados | TELA | `layout:135` só trata a carteira vazia na aba Risco. Em Simulações, `layout:166` monta o card com total zero, e saem R$ 0,00 nos três indicadores | "Estado único por superfície": carteira vazia explica o vazio e "nenhum indicador aparece com zero" | Aplicar `CntEmptyPortfolioState` ou `CntClosedPortfolioState` às quatro abas. Teste novo por aba |
| RI-14 | R18 | estados | TELA | `stress:183` e `stress:195`: os três indicadores e o vazio "Sem posições nas classes afetadas" aparecem juntos | "Estado único por superfície": o estado sem dado substitui os indicadores que dependem dele | Sem exposição, mostrar só o vazio, com os cenários acima |
| RI-15 | R07 | estados | TELA | `stress:77`: sem relatório, a seção é um card com título, subtítulo e corpo vazio | `padroes.md` 2: vazio usa `CntEmptyState`, nunca texto solto | `CntEmptyState` `unavailable`, inline |
| RI-16 | R13 | estados | TELA | `notes:62`: falha, espera e importação são ditas no subtítulo do card, em `caption`. A ação fica solta no cabeçalho (`notes:78`) | `padroes.md` 2: falha em `CntLoadFailure` com "Tentar de novo"; pedido de ação em `CntBanner` | Falha: `CntLoadFailure` inline. Notas locais: `CntBanner` com "Importar notas locais". Consulta: `CntRefreshMark`. O subtítulo volta a ser fixo |
| RI-17 | R13 | componente | TELA | `notes:101`: "Salvar notas" troca rótulo e ícone (relógio) e fica desabilitado. Metas já usa `loading` e `loadingLabel` (`goals:228`) | `padroes.md` 2: o botão entra em espera e mantém a largura | `CntButton(loading:, loadingLabel: 'Salvando…')` |
| RI-18 | R13 | componente | TELA | `notes:73`: o cabeçalho chega a ter "Redefinir", "Cancelar" e "Salvar" juntos | `CntSectionCard.action`: "no máximo duas ações à vista" (`cnt_primitives.dart:599`). `telas.md`, regra 6: ação principal ao alcance do polegar | Levar "Cancelar edição" e "Salvar notas" a um `CntActionBar` no rodapé do card, como em Metas. O cenário "Edição de notas no mobile" da especificação cita o cabeçalho e precisa de `MODIFIED` |
| RI-19 | R10 | estados | TELA | `goals:251` mostra "Metas de alocação salvas." dentro do card. `lib/app/app.dart:218` mostra o mesmo texto em aviso flutuante e logo limpa a mensagem (`app.dart:228`): o aviso do card entra e sai, e o conteúdo salta | `padroes.md` 2: ao terminar, aviso flutuante. `padroes.md` 4.2: "Metas salvas" | Retirar o aviso do card. O texto vem de `portfolio_commands.dart:417`, fora da apresentação: ver D7 |
| RI-20 | R20 | estados | TELA | `layout:161`: Metas, Notas e Simulações usam o mesmo esqueleto de tabela com três colunas | `padroes.md` 2: "a forma do que vem". `telas.md`, regra 5: o estado ocupa a mesma área | Um esqueleto por aba: barra e linhas em Metas, linhas em Notas, indicadores e barra em Simulações |
| RI-21 | R19 | estados | TELA | `layout:241`: na carga, "Maiores exposições" ocupa a linha inteira e não há lugar para "Diferença da meta" nem "Amostras". Com dado, a primeira divide a linha (`layout:231`) | `telas.md`, regra 5 | Repetir a grade final no esqueleto |
| RI-22 | R23 | estados | TELA | `layout:30`: o aviso de dado antigo não diz a hora. `lastQuotesUpdatedAt` existe e a Visão geral passa `staleSince` (`portfolio_overview_page.dart:388`) | `padroes.md` 2: "o dado e de quando ele é" | Passar `staleSince` do mesmo jeito que a Visão geral |
| RI-23 | R12 | a11y | TELA | `holdings:55`: todo deslizante se chama só "Nota". Nenhum `Semantics` acima traz o ativo. Em Metas há (`goals:433`) | `padroes.md` 6 e `acessibilidade.md`: o controle diz a que se refere | Envolver em `Semantics(container: true, label: item.ticker)`, como em Metas |
| RI-24 | R10 | a11y | TELA | `goals:173`: a soma muda sem região viva. `acessibilidade.md`, seção Risco e metas, registra "Não" na conferência automática | `acessibilidade.md`: "A falta para 100% é anunciada" | Região viva na soma, com teste de semântica |
| RI-25 | R09 | componente | TELA | `goals:282`: passar o mouse numa linha chama `setState` do editor inteiro e recalcula o rebalanceamento (`goals:131`) | Regra 07, Lei P3: hover isolado por `ValueNotifier` | Guardar `_selected` em `ValueNotifier` e reconstruir só a barra e a linha |
| RI-26 | R09 | responsivo | TELA | `goals:205`: a soma fica no fim do card. No celular são nove classes empilhadas (`goals:469`), e a soma some enquanto se ajusta | `telas.md` §8: "Indicador fixo no rodapé do card" | Decisão D4 define se "fixo" é preso à tela. Se for, falta apoio no DS (RI-27) |
| RI-27 | R09, R12 | componente | DS | `cnt_page_scaffold.dart:12` não tem rodapé preso. `CntActionBar.footer` (`cnt_actions.dart:73`) só serve a painel e diálogo | `telas.md`, regra 6 | Só se D4 pedir: rodapé preso opcional em `CntPageScaffold` |
| RI-28 | R16, R17 | largura | TELA | `stress:224`: a Metodologia não tem limite de leitura. Já passa de 680 em 1440 | `CntSize.readingMax` e `CntReadingWidth` | Envolver em `CntReadingWidth` |
| RI-29 | R12, R07 | largura | TELA | `notes:175` e `stress:83`: texto de apoio na largura toda | Idem | `CntReadingWidth` |
| RI-30 | R02 | largura | TELA | `page:129`: medidor fixo em 176 dentro de um card que passa de 1.100 em 2560 | Prancha: card do medidor estreito | Resolvido pela divisão 4 + 8 de RI-01 |
| RI-31 | R05 | largura | DS e TELA | `cnt_correlation_matrix.dart:58` limita a célula a 64. Com nove classes o desenho mede cerca de 670, e o card teria 2.244 em 2560 | Pedido novo; prancha: Correlação em meia linha | Não esticar a célula. Dar vizinhos ao card (RI-04) |
| RI-32 | R09 | largura | DS e TELA | `goals:257` e `cnt_legend.dart:201`: na legenda em lista, o nome fica à esquerda e o valor na outra ponta do card | Pedido novo. Nenhuma referência define a legenda larga | Barra e legenda à esquerda, tabela à direita, em 5 + 7, quando a coluna da tabela mantiver os 860 que ela já exige (`goals:244`) |
| RI-33 | R07 | largura | TELA | `stress:87`: lista de uma coluna, com a seta na ponta oposta do nome | `telas.md`, regra 6: só no celular a tabela vira lista | A partir da largura de tabela, colunas: série, volatilidade, Sharpe, Beta e meses. Os dados já estão em `RiskRow` |
| RI-34 | R16, R17 | largura | TELA | `stress:163`: tudo em uma coluna. Três indicadores (`stress:183`) se espalham por 2.200 px | `padroes.md` 1.1: divisão 8 + 4 | Resultado em 8 e Metodologia com cobertura em 4. Abaixo disso, empilha |
| RI-35 | R01 a R25 | componente | TELA | Não há história de Metas, Notas nem Simulações no Widgetbook. `catalog_fixtures.dart:420` traz só os indicadores, sem correlação nem posições | Regra do pedido: história e imagem de referência | Ampliar o cenário de Risco com as quatro abas. Imagem de tela inteira só se a mudança adotar isso para todas as áreas |

Classes sem lacuna encontrada: `token` (busca por cor, tamanho de fonte, duração e preenchimento literais nos arquivos da área sem resultado; `literals_check.cjs` só dá totais) e `movimento` (nenhuma animação própria nos arquivos da área).

## Largura acima de 1440

Contas com a barra lateral aberta (252) e margem de 32: o conteúdo tem 1.124 em 1440, 1.604 em 1920 e 2.244 em 2560. O teto de 1.680 só aparece em 1920 com a barra recolhida e em 2560.

**Aba Risco**
- Estica bem: `CntDriftChart` (a barra usa o espaço), `CntStatStrip` das leituras, linhas de exposição.
- Reflui: indicadores de 1 + 1 para 4 + 8 (RI-01). Exposições e Diferença da meta ficam em 6 + 6 até 1920.
- Em 2560, a linha pode virar 4 + 4 + 4 com a Correlação: cada coluna teria cerca de 730, e a grade cheia mede cerca de 670 mais o preenchimento. Os dois cabem. A largura em que isso começa é medida pelo próprio desenho, não por número novo.
- Em 1920, a Correlação precisa de um par em 6 + 6 (D2).
- Amostras: lista vira tabela (RI-33).

**Aba Metas**
- Estica bem: a tabela de metas, que usa proporções (`goals:387`).
- Reflui: barra e legenda ao lado da tabela, 5 + 7. Em 1440 a coluna de 7 não chega a 860, e a tela continua empilhada. Em 1920 chega por pouco: conferir com a barra de rolagem.
- O campo "Aporte planejado" já tem teto de 240 (`goals:262`).

**Aba Notas por ativo**
- Estica bem: a tabela usa proporções (`holdings:16`). O deslizante de dez passos chega a cerca de 530 em 2560: aceitável, sem referência que o limite.
- Campos com teto próprio (`notes:162`, `notes:169`): em 2560 ficam nas duas pontas da linha. Alinhar os dois à esquerda.
- Texto de apoio pede limite de leitura (RI-29).

**Aba Simulações**
- Reflui para 8 + 4 (RI-34). A `CntSplitBar` tem altura 8 e pode esticar.

## Arquivos que a onda tocaria

Tela:
- `lib/features/risk_cerrado/presentation/pages/risk_cerrado_page.dart` e as cinco partes
- `lib/features/portfolio/presentation/widgets/allocation_goals_card.dart` (também usado pela Visão geral em `AllocationGaps`: coordenar)
- `lib/widgetbook/catalog_fixtures.dart` e `lib/widgetbook/loading_page_preview.dart`
- `lib/app/risk_cerrado.dart`: sem mudança prevista

Fundamentos (onda 1):
- `lib/core/widgets/cnt_primitives.dart` (`CntSectionCard.tone`), com história e imagens em `test/golden/superficie/cnt_section_card`
- `lib/core/widgets/cnt_correlation_matrix.dart`, com imagens em `test/golden/graficos/cnt_correlation_matrix`
- `lib/core/widgets/cnt_drift_chart.dart` (nome da medida)
- `lib/core/widgets/cnt_page_scaffold.dart` (teto de largura; rodapé preso só se D4 pedir)

Testes que mudam:
- `test/features/risk_cerrado/risk_journey_test.dart` (textos, cenários, "Salvando…", `rev-1`)
- `test/features/ux_income_risk_wave_test.dart` (indicadores)
- `test/features/ux_honest_states_test.dart` (vazio nas quatro abas)
- `test/features/portfolio/presentation/widgets/allocation_goals_card_test.dart`
- `test/features/ux_portfolio_wave_test.dart` (nome do desvio)
- `test/features/review_lists_market_insights_test.dart` (indicadores lado a lado em 800)
- `test/features/layout/news_selic_raiox_drawer_test.dart` (só se D3 mudar a tela)
- `test/features/privacy/personal_figures_mask_test.dart`, `test/features/market_news/loading_layouts_test.dart` e `test/features/portfolio/wealth_daily/wealth_daily_overview_test.dart`: conferir

Testes que nascem: as quatro abas em 390, 768, 1200, 1440, 1920 e 2560; semântica da nota com o nome do ativo; soma anunciada; hover sem recalcular o editor.

## Decisões do responsável

**D1. O que abre a aba Risco?** `padroes.md` pede um valor principal sem card. A prancha abre direto no medidor.
- a) Seguir a prancha: o medidor em destaque é a resposta. Sai o patrimônio da faixa de abas.
- b) Pôr o patrimônio como valor principal.
- Recomendação: a. O patrimônio é a resposta da Visão geral.

**D2. O que fica ao lado da Correlação em telas largas?**
- a) A simulação de queda, como na prancha, e a aba Simulações passa a ser só a versão completa.
- b) Exposições, Diferença da meta e Correlação em 4 + 4 + 4 quando couber, e Correlação com Amostras em 6 + 6 antes disso.
- c) Mover a simulação para a aba Risco e retirar a aba. Mexe nas abas, que são Categoria A.
- Recomendação: b. Não duplica conteúdo e não mexe em abas.

**D3. A taxa de referência do Sharpe aparece na tela?** A especificação `risk-and-cerrado` manda mostrar a Selic ou o CDI. A tela não mostra, e o teste "Risco exige CDI mensal e ignora Selic pontual" confere que ela não aparece.
- a) Ajustar a especificação: a referência é o CDI mensal do relatório, e a ajuda diz isso sem taxa.
- b) Mostrar a taxa.
- Recomendação: a. Mostrar a Selic do dia sugeriria um cálculo que não é feito.

**D4. A soma das metas fica presa à tela?** `telas.md` diz "fixo no rodapé do card".
- a) Fica no fim do card, como hoje.
- b) Fica presa ao pé da tela enquanto há edição, com "Salvar metas". Exige rodapé preso no DS (RI-27).
- Recomendação: b, também para Notas.

**D5. Nome da medida de distância até a meta.**
- a) "Desvio da meta". b) "Diferença da meta". c) "Distância da meta".
- Recomendação: a. É o nome da prancha, de `telas.md` e das duas tabelas.

**D6. O identificador da revisão do relatório é usado no suporte?**
- a) Retirar. b) Levar para o diagnóstico.
- Recomendação: a.

**D7. Texto "Metas de alocação salvas."** Vem do bloco da carteira, fora da apresentação.
- a) Trocar por "Metas salvas" nesta onda, só o texto. b) Manter.
- Recomendação: a.

**D8. Leitura em palavras com valores ocultos.** A especificação `risk-and-cerrado` manda esconder "Diversificada" e a comparação com o Ibovespa. O código mostra (`page:128`, `private: false`), o teste de `ux_income_risk_wave_test.dart` confere os índices à vista, e `flutter-overrides.md` diz que a máscara cobre só dinheiro e quantidade.
- a) Corrigir a especificação com `MODIFIED`. b) Voltar a esconder.
- Recomendação: a. A decisão da `ds-cume` é posterior e está protegida.

**D9. Escala do medidor.** Já listada em `pendencias.md` sem revisão. O código usa 0 a 10.000, com faixas em 1.500 e 2.500: as duas primeiras ocupam um quarto do arco. A prancha mostra 68 de 100, "Equilibrada".
- a) Manter. b) Nova nota de 0 a 100, que exige cálculo novo.
- Recomendação: a. A opção b está fora do escopo.

**D10. Indicadores da prancha sem dado confirmado.** "Pior mês", "Rentabilidade" contra o CDI, "recuperada em 4 meses" e "abaixo do IBOV, 19,8%". `pendencias.md` diz que a API não entrega a volatilidade do Ibovespa nem o tempo de recuperação.
- a) Deixar fora desta mudança. b) Abrir pedido à API.
- Recomendação: a agora, b em mudança própria.

## Não verificado

- Nada foi executado: nem `flutter`, nem Widgetbook, nem navegador. As larguras vêm de conta sobre o código.
- As capturas de tela que o responsável anexou não chegaram a este levantamento.
- Se "Pior mês" e "Rentabilidade" contra o CDI podem sair do `returnReport` sem cálculo novo.
- Salto visual de RI-19: deduzido da ordem dos eventos, não visto na tela.
- Texto a 200% e contraste nas composições da área. Os componentes têm teste próprio; a página, não.
- Leitor de tela real (TalkBack e VoiceOver): tarefa 9.5 de `pendencias.md`.
- Comportamento sem conexão, distinto de falha: a tela não tem ramo próprio, e não foi confirmado se a moldura avisa.
