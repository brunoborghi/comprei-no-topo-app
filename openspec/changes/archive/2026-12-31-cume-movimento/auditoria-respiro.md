# Auditoria: respiro do realce e das setas

Base: `origin/claude/cume-16-fechamento`, commit `0adaa53c`. Nada foi alterado no repositório.

## Resumo

- As duas queixas se confirmam. **O problema é do núcleo, não de telas soltas.**
- `CntPressable` pinta o realce exatamente na caixa do filho (`lib/core/widgets/cnt_primitives.dart:75-200`). Ele não tem respiro próprio. Quem chama precisa dar. Muitos não dão.
- **Problema 1, realce sem respiro: 46 pontos** com 0 px de um lado ou dos dois. Desses, 39 vêm de 10 componentes do núcleo e 7 são de tela. Há mais 7 pontos com 4 a 6 px, abaixo dos pares.
- **Problema 2, setas: 32 pontos.** São 7 coladas no conteúdo, 22 coladas na borda do realce e 3 padrões do núcleo com 4 px onde os pares usam 8.
- Os 22 da borda são quase todos o mesmo defeito do problema 1. Corrigir o realce corrige a seta.
- Não existe regra escrita para nenhum dos dois casos.

### Como foi medido

- Telas e peças do catálogo, com fontes reais, tema escuro, em 390, 1440 e 2560 px. Peças do núcleo em 800 px.
- Medida: distância entre a borda do realce e o primeiro pixel de caixa do conteúdo, em px.
- Um ponto é um lugar do código que usa a peça. Um componente usado em 15 lugares conta 15. A exceção é a ajuda do termo, que conta 1 (ver A.4).
- **A distância das setas é entre caixas.** O desenho da seta ocupa só o meio da caixa. Por isso 0 px de caixa parece cerca de 5 px na tela.
- As imagens são recortes em 3x, com o ponteiro parado sobre o alvo. As largas juntam a ponta esquerda e a direita, com uma faixa no meio. A faixa não existe na tela.
- As 27 imagens foram vistas uma a uma.

### O que está escrito hoje

| Documento | O que diz |
|---|---|
| `docs/design-system/componentes.md:11` | O realce é um véu sobre a superfície. Não fala de respiro |
| `docs/design-system/componentes.md:333` | Linha clicável tem seta de 14 à direita no hover. Não diz a distância |
| `docs/design-system/tokens.md`, seção 6 | `x2` (8): entre ícone e texto. `x3` (12): preenchimento de controle |
| `docs/design-system/padroes.md` | Nada |

## A. Realce sem respiro

"Respiro hoje" é esquerda / direita. O caminho parte de `lib/`.

### A.1 `CntDataRow` com recuo 0: 9 pontos

Causa: `inset = 0` é o padrão (`core/widgets/cnt_table.dart:165-285`). Pares com recuo certo: 12 (Visão geral, notícias, calendário, Focus) e 16 (Meus ativos).

| Onde | arquivo:linha | O que o realce cobre | Hoje | Pares | Imagem |
|---|---|---|---|---|---|
| Extrato, lista | `features/dividends/presentation/widgets/statement_widgets.dart:401` | A linha toda | 0 / 0 | 12 | `08` |
| Raio-X, Proventos e Movimentações | `features/assets/presentation/widgets/security_raiox_pane_income.dart:47` | A linha toda | 0 / 0 | 12 | `09` |
| Risco, amostras | `features/risk_cerrado/presentation/pages/risk_cerrado_page_stress.dart:104` | A linha toda | 0 / 0 | 12 | `11` |
| Proventos, painel do pagador | `features/dividends/presentation/pages/dividends_ledger_page_details.dart:139` | A linha toda | 0 / 0 | 12 | `10` |
| Proventos, painel do mês | `features/dividends/presentation/pages/dividends_ledger_page_heatmap.dart:196` | A linha toda | 0 / 0 (código) | 12 | |
| Proventos, pagadores no celular | `features/dividends/presentation/widgets/dividend_payers_card.dart:215` | A linha toda | 0 / 0 | 12 | |
| Treemap, painel "Outros" | `core/widgets/cnt_treemap.dart:565` | A linha toda | 0 / 0 (código) | 12 | |
| Documentos da CVM | `features/assets/presentation/widgets/cvm_financials_section.dart:330` | A linha toda | 0 / 0 (código) | 12 | |
| Metas de alocação | `features/portfolio/presentation/widgets/allocation_goals_card.dart:336` | Fundo de seleção no hover | 0 / 0. O texto encosta na barra de 2 px | 12 | `12` |

### A.2 `CntDisclosure`: 15 pontos

Causa: o cabeçalho só tem respiro vertical (`core/widgets/cnt_disclosure.dart:118`). A seta encosta à esquerda e o valor encosta à direita. Hoje 0 / 0 em todos. Pares: 12. Imagens `13` e `14`.

| Tela | arquivo:linha |
|---|---|
| Extrato, "A receber" | `features/dividends/presentation/widgets/statement_widgets.dart:245` |
| Proventos, conferência | `features/dividends/presentation/widgets/payment_reconciliation_card.dart:86` |
| Proventos, stocks | `features/dividends/presentation/widgets/stock_income_card.dart:38` |
| Proventos, mapa de renda | `features/dividends/presentation/widgets/income_heatmap.dart:166` |
| Imposto, apuração | `features/explore_fire_tax/presentation/pages/tax_balance.dart:364` e `:392` |
| Imposto, registros | `features/explore_fire_tax/presentation/pages/tax_ledger.dart:381` |
| Explorar, comparador | `features/explore_fire_tax/presentation/widgets/asset_comparison.dart:172` |
| Pendências | `features/portfolio/presentation/pages/portfolio_issues_page.dart:214`, `:270` e `:309` |
| Risco, amostras | `features/risk_cerrado/presentation/pages/risk_cerrado_page_stress.dart:134` |
| Conta, sincronização | `features/auth/presentation/widgets/account_portfolio.dart:180` |
| Extrato da previdência | `features/ai_import_export/presentation/widgets/plan_statement_review.dart:125` e `:138` |

### A.3 `CntLinkCard` com `flat`: 3 pontos

Causa: só respiro vertical (`core/widgets/cnt_card.dart:255`). O quadrado do ícone encosta à esquerda e a seta à direita. Hoje 0 / 0. O mesmo card sem `flat` usa 12.

| Onde | arquivo:linha | Imagem |
|---|---|---|
| Visão geral, Boletim Focus | `features/market_news/presentation/widgets/market_indices_and_news_row.dart:213` | `15` |
| Menu "Mais" do celular | `core/widgets/app_shell_actions.dart:147` | `16` |
| Explorar, alertas | `features/explore_fire_tax/presentation/pages/explore_page_alerts.dart:355` | |

### A.4 Indicador que abre explicação ou origem: 3 pontos do núcleo

O realce cobre o indicador inteiro, com 0 nos quatro lados. Pares: `CntKpiCard`, 12 ou mais.

| Onde | arquivo:linha | Alcance | Imagem |
|---|---|---|---|
| `CntTermHelp` | `core/widgets/cnt_term_help.dart:182` | Todo indicador com `term` fora de card próprio. É o defeito mais espalhado: apareceu em 61 estados de tela | `07` |
| `CntProvenance.around` | `core/widgets/cnt_provenance.dart:196` | Indicadores do Raio-X | `18` |
| `CntMetric` com toque | `core/widgets/cnt_card.dart:544` | Só vi no catálogo | `19` |

O código registra que o canto é pequeno porque o indicador não tem respiro. A causa era conhecida.

### A.5 Cabeçalho e linhas do próprio núcleo: 9 pontos

| Peça | arquivo:linha | Usos | Hoje | Pares | Imagem |
|---|---|---|---|---|---|
| `CntSortHeading` | `core/widgets/cnt_table.dart:106` | 4: `asset_perspectives.dart:690`, `assets_bench.dart:748`, `dividend_payers_card.dart:367`, `statement_widgets.dart:344` | 0 do lado do texto | 8 (Explorar, `explore_asset_list.dart:353`) | `17` |
| `CntDataGrid`, "Mais N colunas" | `core/widgets/cnt_data_grid.dart:438` | 1: Tabela de Meus ativos | 0 nos quatro (código) | 8 | |
| `CntContribution` | `core/widgets/cnt_contribution.dart:222-245` | 1: `overview_lens_cards.dart:254` | 0 / 0 | 12 | `20` |
| `CntDriftChart` | `core/widgets/cnt_drift_chart.dart:169-175` | 3: `allocation_goals_card.dart:439`, `risk_cerrado_page_layout.dart:281`, `journey_closing_flow.dart:290` | 0 / 0 | 12 | `21` |

### A.6 Só de uma tela: 7 pontos

| Onde | arquivo:linha | Hoje | Pares | Imagem |
|---|---|---|---|---|
| Panorama, nome do título do Tesouro | `features/market_news/presentation/widgets/treasury_flow_tab.dart:463` | 0 na esquerda, 0 a 1 na vertical. O canto do realce corta a letra T | 12 | `01` |
| Panorama, manchete | `features/market_news/presentation/pages/news_focus_page_news.dart:158` | 0 na esquerda | 12 | `22` |
| Travessia, "Próximos passos" | `features/journey/presentation/widgets/journey_note_header.dart:113` | 0 / 0 | 12 | `23` |
| Travessia, compras não avaliadas | `features/journey/presentation/widgets/journey_tops_tab.dart:239` | 0 / 0 | 8 | `24` |
| Meus ativos, maior alta e maior queda | `features/assets/presentation/widgets/asset_perspectives.dart:298` | 0 / 0, e o texto fica no alto do realce | 8 | `25` |
| Explorar, nome do ativo | `features/explore_fire_tax/presentation/widgets/explore_asset_list.dart:232` | 0 na esquerda, com o logotipo na borda | 8 | `26` |
| Barra lateral, marca | `core/widgets/app_shell_sidebar.dart:188` | 0 na direita | 12 (itens do menu) | `27` |

### A.7 Abaixo dos pares, mas sem encostar: 7 pontos

Todos com 4 a 6 px. Pares: 8 a 12. Não são defeito claro.

| Onde | arquivo:linha | Hoje |
|---|---|---|
| `CntLegend` | `core/widgets/cnt_legend.dart:224` | 4 |
| `CntBreadcrumbs` | `core/widgets/cnt_controls.dart:113` | 4 |
| Tabela de dados do gráfico | `core/widgets/cnt_chart_reading.dart:456` | 4 |
| Referência do gráfico (CDI) | `core/widgets/cnt_chart_controls.dart:61` | 6 |
| Travessia, anos | `features/journey/presentation/widgets/journey_year_picker.dart:69` | 4 |
| Pendências, linha do detalhe | `features/portfolio/presentation/widgets/portfolio_issue_details.dart:87` | 4 |
| Rentabilidade da gestão, celular | `features/portfolio/presentation/widgets/management_returns_table.dart:273` | 4 |

## B. Setas

### Medida da maioria, por padrão

| Padrão | Até o conteúdo | Até a borda | Situação |
|---|---|---|---|
| Linha com seta à direita | 8 a 12 | 12 | Há exceções, abaixo |
| Abre e fecha, seta à esquerda | 8 | 12 a 16 | `CntDisclosure` tem 0 na borda |
| Seletor e lista suspensa | 8 | 12 a 16 | Uniforme (31 medidos em 8) |
| Link "Ver ..." | 8 | 12 | Uniforme |
| Paginação e calendário | Botão de ícone, centrado | | Sem problema |
| Trilha de navegação | 4 | 4 | Igual em todo lugar |
| Cabeçalho que ordena | 4 | 0 | Igual em todo lugar |
| Indicador que leva a outra tela | 4 | | Único caso com 4 entre os links |

### B.1 Seta colada no conteúdo: 7 pontos

| Onde | arquivo:linha | Hoje | Pares | Imagem |
|---|---|---|---|---|
| Panorama, Tesouro | `features/market_news/presentation/widgets/treasury_flow_tab.dart:519` | 0. A `Row` não tem espaço | 8 | `01` |
| Visão geral, maiores altas e quedas | `features/portfolio/presentation/widgets/overview_sections_ranking.dart:238` | -2. A caixa da seta invade o valor | 8 | `03` |
| Visão geral, maiores posições | `features/portfolio/presentation/widgets/overview_sections_ranking.dart:275` | -2 | 8 | `04` |
| Visão geral, últimas notícias | `features/market_news/presentation/widgets/market_indices_and_news_row.dart:300` | -2 | 8 | |
| Panorama, calendário | `features/market_news/presentation/pages/news_focus_page_calendar.dart:115` | -2 e **duas setas** | 8, uma seta | `05` |
| Proventos, pagadores em tela larga | `features/dividends/presentation/widgets/dividend_payers_card.dart:215` | -6 e **duas setas** | 8, uma seta | `02` |
| Panorama, Focus | `features/market_news/presentation/pages/news_focus_page_focus.dart:96` | -2, ao lado do tique ou do ícone de gráfico | 8 | `06` |

Seis dos sete vêm do mesmo lugar: a seta que `CntDataRow` desenha no hover (`core/widgets/cnt_table.dart:235-258`). Ela tem 14 px, fica colada à direita e usa o recuo da linha. O recuo é de 8 ou 12, menor que a seta. Ela também não sabe que a linha já tem seta própria.

### B.2 Seta colada na borda do realce: 22 pontos

Todas com 0 px até a borda. Pares: 12.

| Onde | arquivo:linha | Imagem |
|---|---|---|
| `CntDisclosure`, 15 usos | os da seção A.2 | `13`, `14` |
| `CntLinkCard` com `flat`, 3 usos | os da seção A.3 | `15`, `16` |
| Extrato | `statement_widgets.dart:666` | `08` |
| Pagadores no celular | `dividend_payers_card.dart:443-539` | |
| Risco, amostras | `risk_cerrado_page_stress.dart:167` | `11` |
| Travessia, "Próximos passos" | `journey_note_header.dart:126` | `23` |

### B.3 Distância de 4 px: 3 padrões do núcleo

| Onde | arquivo:linha | Pares |
|---|---|---|
| Indicador com link | `core/widgets/cnt_card.dart:439` | 8 |
| Cabeçalho que ordena | `core/widgets/cnt_table.dart:96` | 8 |
| Trilha de navegação | `core/widgets/cnt_controls.dart:160` | 8 |

São coerentes entre si e a seta é menor. Pode ser escolha. Não chamo de erro.

## C. Imagens

Pasta `imagens`, 27 arquivos. O número no nome é o citado nas tabelas. 01 a 06 mostram o problema da seta. 07 a 27 mostram o realce. A 08, 11, 13, 14, 15, 16 e 23 mostram também a seta na borda.

Não têm imagem, só medida ou código: painel do mês, painel "Outros" do treemap, documentos da CVM, "Mais N colunas", pagadores no celular (o balão cobria a linha) e desvio na Travessia.

## D. O que está certo e o que não dá para afirmar

### Sem o problema

- Botões e links de ação: 12 a 20 de respiro, seta a 8.
- Botões de ícone, paginação e setas do calendário.
- Itens de menu e da barra lateral: 12.
- Abas, chips, busca por comando e sugestões de campo: 8 a 12.
- Seletores e listas suspensas: seta a 8, borda a 12 ou 16.
- `CntKpiCard`, `CntQuoteTile`, `CntBanner` e `CntLinkCard` sem `flat`: 12 ou mais.
- Linhas de Meus ativos em tabela e da Tabela densa: 16.
- Cabeçalho de Explorar: 8. Já passa o recuo certo.

### Não dá para afirmar sem navegador

- O contraste do véu e a transição como o olho percebe.
- Os controles dentro do gráfico do TradingView.
- A sensação do toque no celular.
- Se um realce que cresce para fora seria cortado pela borda de um card ou lista.
- Os três pontos marcados "(código)" em A.1 e o de A.5: lidos no código, não medidos.
- O foco pelo teclado: o anel usa a mesma caixa, pelo código. Não capturei imagem dele.
- O tema claro: usa as mesmas medidas, pelo código. Não capturei.

## Correções sugeridas

Tamanho: pequeno é um arquivo e poucas linhas. Médio mexe em alinhamento de várias telas e em imagens de referência.

| # | Causa e correção | Resolve | Tamanho | Medida | Decisão do dono |
|---|---|---|---|---|---|
| 1 | `CntDataRow` clicável ou selecionável sem recuo. Dar recuo mínimo, com o cabeçalho da tabela no mesmo recuo | 9 realces, 3 setas | Médio | `x3` | Sim, decisão 1 |
| 2 | Seta do hover em `CntDataRow`. Reservar lugar para ela e não desenhar se a linha já tem sinal próprio | 6 setas | Médio | `x2` até o conteúdo, `x3` até a borda | Sim, decisão 2 |
| 3 | `CntDisclosure` sem respiro lateral | 15 realces, 15 setas | Médio | `x3` | Decisão 1 |
| 4 | `CntLinkCard` com `flat` sem respiro lateral | 3 realces, 3 setas | Pequeno | `x3` | Decisão 1 |
| 5 | Indicador com explicação, origem ou toque. O realce passa a crescer para fora do texto | 3 peças, dezenas de indicadores | Médio | `x2` | Decisão 1 |
| 6 | `CntSortHeading` com recuo 0. Alinhar com as células | 4 realces | Médio | `x2` ou o recuo da linha | Não, segue a 1 |
| 7 | `CntContribution` e `CntDriftChart` pintam o realce sem respiro | 4 realces | Pequeno | `x2` | Não |
| 8 | "Mais N colunas" | 1 realce | Pequeno | `x2` | Não |
| 9 | Tesouro: espaço antes da seta e respiro no realce | 1 realce, 1 seta | Pequeno | `x2` nos dois | Não |
| 10 | Os outros seis casos de tela da seção A.6 | 6 realces, 1 seta | Pequeno cada | `x2` ou `x3` | Não |
| 11 | Os casos de 4 a 6 px (A.7 e B.3) | 7 realces, 3 setas | Pequeno | `x2` | Sim, decisão 3 |
| 12 | Escrever a regra em `componentes.md` e cobrir com teste de medida | Evita voltar | Pequeno | `x2` mínimo no realce, `x2` seta e texto, `x3` seta e borda | Sim, a regra é nova |

Começar por 1 a 5 resolve 30 dos 46 realces e 27 das 32 setas.

O item 2 mexe na mesma seta da tarefa 3.7 da mudança `cume-movimento`. Convém fazer os dois juntos.

### Decisões

1. **Para onde vai o respiro.** O realce pode crescer para fora, e o texto continua alinhado ao título do card. Ou o texto entra 12 px, e o realce fica do tamanho de hoje. Recomendo crescer para fora: o alinhamento das telas não muda. O risco é o corte na borda do card, a conferir no navegador.
2. **A seta do hover.** Pode ficar com lugar reservado, ou sair das linhas que já têm sinal. Recomendo os dois.
3. **Os casos de 4 px.** Recomendo manter. São peças pequenas e coerentes entre si.
