# Achados, Onda 1 (hover, pressionar, respiro e tema)

30/12/2026. Tarefas 1.1 a 1.13.

## Conferir

- **Texto mais estreito em linha clicável.** O lugar da seta (P-06) tira 22 px da linha. Na Visão geral, as manchetes quebram antes: a página cresceu 86 px em 1440, 29 px em 2560 e 72 px em 390. No toque a seta nunca aparece, e o lugar continua reservado. Aceito em [P-09](../decisoes.md).
- **O que mudou sem o ponteiro, além da seta.** Tudo por P-07 ou pelas correções 9 a 11 da auditoria. Quatro aguardam resposta em P-12:

| Onde | Mudança |
|---|---|
| `CntTermHelpButton` (ícone de ajuda) | 24 para 32 de largura. O ícone fica 4 px mais longe do rótulo |
| `CntSortHeading`, indicador com link, `CntBreadcrumbs`, Tesouro, anos da Travessia | Seta ou item a 8 do vizinho |
| Maior alta e maior queda, em Meus ativos | O texto foi para o meio da altura do alvo. Antes ficava no alto do realce |
| Tabela de dados do gráfico | Recuo de 4 para 12 |
| Legenda que rola de lado, abaixo da largura média | 4 px de folga nas duas pontas. O recorte da rolagem cortaria o realce |
| Extrato, `Data` e `Valor` | O cabeçalho e o subtotal do mês acompanham o lugar da seta |

- **Maiores altas e quedas.** O lugar da seta fazia o percentual descer para a segunda linha, o que não acontecia antes da mudança. Era real, e não do recorte da imagem `03`. A primeira correção (`minInlineWidth` de 218 para 216) resolveu 1440 e deixou de fora as janelas de 1344 a 1423, entre elas 1366. O limite agora é `218 - CntDataRow.arrowWidth`. Medido de 1284 a 1448, a cada 4 px, e em 360, 390, 1366, 1440, 1920 e 2560: sempre na linha do código. Com teste em 390, 1366, 1440 e 1920.

## Escolhas sem decisão escrita

- **1.3, cor dos botões.** Dos caminhos da seção 2 do desenho, `CntActionStyles.of` lê `CntMotion.of(context)`. O botão do Material sem estilo próprio recebe a duração por `CntTheme.withDensity`, que o `builder` do app já chamava. Nenhuma reconstrução a mais do tema. Os botões do calendário continuam com a duração comum: são da Onda 2 (2.4).
- **Manchete em Notícias e nome do ativo no comparador.** Não encolhem: são títulos dentro de um card, e não linhas.
- **Seleção.** O fundo e a barra da linha escolhida usam a mesma caixa do realce.

## 1.2, chamadas de `CntPressable`

O padrão passou de 0,985 para 1.

| Situação | Onde |
|---|---|
| Encolhia e continua | `CntCardSurface`, `CntLinkCard`, `CntQuoteTile`, opções de `CntEmptyPortfolioState`, linha da busca (`cnt_command_bar.dart`) |
| Passou a encolher | Posição em Meus ativos (`assets_page.dart`), classe (`asset_class_row.dart`), resultado em Explorar em lista (`ExploreAssetIdentity.asRow`), "Próximos passos" (`journey_note_header.dart`), linha do detalhe da pendência |
| Deixou de encolher | Faixa de `CntBanner` no celular (P-11), marca e conta da barra lateral, número de página, trilha, ícone de ajuda, indicador com ajuda, `CntProvenance.around`, `CntMetric` com toque, referência do gráfico, "Mais N colunas", maior alta e queda, compras não avaliadas, ano da Travessia, título do Tesouro |
| Já não encolhia | `CntDataRow`, `CntSortHeading`, `CntDisclosure`, `CntLegend`, menu, combobox, abas, manchete |

## 1.6 e 1.7, onde a sangria fica menor

`cntBleedRoom` limita a sangria pela borda do card e pelo recorte em volta. Nas histórias e no primeiro estado de cada tela, em 390, 1440 e 2560, nenhum alvo ficou com menos de 8 px por esse limite, depois da folga na legenda. Fora disso, o realce encosta no recorte enquanto o item está cortado pela rolagem.

`CntDisclosure` com ação à direita usa `x2` desse lado, para não entrar no botão.

## 1.8, seta

- A linha com sinal próprio usa `arrow: false`: Calendário, Focus, Pagadores, documentos da CVM, amostras do Risco e Extrato na tabela larga.
- Passaram a mostrar a seta, porque a linha não tinha nenhuma: proventos e movimentações do Raio-X, painéis do pagador e do mês, "Outros" do treemap, Extrato na lista estreita e a tabela de dados do gráfico.

### Quadros da Visão geral em 2560

Método de `onda-16-e.md` de `cume-todas-as-telas`: compilação `--release`, 2560 por 900, tema escuro, Chrome sem janela, ponteiro em x = 2200, versões intercaladas, um Chrome por execução, seis de cada.

| Versão | p95, em ms | Mediana do quadro, em ms | Maior quadro, em ms |
|---|---|---|---|
| Antes (`de9c309f`) | 6,1 · 6,3 · 5,8 · 6,1 · 6,2 · 6,0 | 3,6 a 4,0 | 6,5 · 7,3 · 6,8 · 8,5 · 6,5 · 6,4 |
| Depois | 5,7 · 5,1 · 5,7 · 5,9 · 5,4 · 5,9 | 3,9 a 4,1 | 7,2 · 6,1 · 7,4 · 6,9 · 6,5 · 7,0 |

O p95 não piorou. A diferença é pequena, e a máquina rodava testes de outras sessões. Só esta tela, esta largura e este navegador foram medidos.

## 1.12, teste de medida

`test/widgetbook/respiro_test.dart` mede os quatro lados, incluídos os botões do Material. Percorre as histórias em 800 e o primeiro estado de cada tela em 390, 1440 e 2560, na densidade confortável, e repete na compacta em 800, 390 e 1440. Uma exceção: `CntCrossingFrame`. A seta de `CntActionLink` tem 2 px de desconto (Q-06).

Item de menu, `CntContribution`, `CntDriftChart` e a linha de `CntDataGrid` têm teste próprio em `cnt_hover_press_test.dart`. Ficam de fora alvos sem véu (caixa, seletor), painéis abertos por toque, o número da página escolhida (corrigido por leitura) e os outros estados das telas.

## 1.13, as 27 imagens

Refeitas de novo com a P-10, com os mesmos nomes, e vistas uma a uma, em escuro. As 27 têm o respiro, uma seta só e nada cortado. Na `06` sobra o tique, sem a seta. A `12` é o fundo de seleção, que também ganhou os 12 px.

## Respiro na vertical (P-10)

A medida vai do limite do realce à caixa da fonte. Antes da correção, 369 de 1.633 alvos medidos tinham menos de 8 px. Depois, nenhum. Só entraram valores de `CntSpace`.

### Quanto cada alvo cresceu

Densidade confortável, em px. "Celular" é abaixo de 768.

| Alvo | Computador | Celular |
|---|---|---|
| Linha de tabela (`CntDataRow`) | Não muda (52 ou mais) | Não muda |
| Linha de posição em Meus ativos, em tabela | 56 para 60 | Não se aplica |
| Linha da Tabela (`CntDataGrid`) | 32 para 36 | Não se aplica |
| Linha com nome do ativo, em Explorar | 52 para 54 | 52 para 57 |
| Linha de `CntContribution`, com participação | 44 para 50 | 44 para 49 |
| Linha de `CntDriftChart` | Não muda | 55 para 59 |
| Linha de lista: posição, classe, pendência, `CntLinkCard` | Não muda | Não muda |
| Linha da busca | 46 para 54 | 49 para 57 |
| Opção de `CntCombobox` | 53 para 57 | Não medida |
| Sanfona (`CntDisclosure`) | Não muda (44 ou mais) | Não muda |
| Item de menu | Não muda (44) | Não muda (44) |
| Link de ação e botão `sm` | 32 para 34 | 32 para 35 |
| Cabeçalho que ordena | Não muda (32 e 36) | Não muda (44) |
| Ajuda do indicador | Não muda | Não muda |
| Aba segmentada e chip | 32 para 34 | 32 para 35 |
| `CntQuoteTile` em `chip` | 32 para 36 | 32 para 37 |
| Título do Tesouro na lista | Não muda | 27 para 39 |

Na densidade compacta a linha densa cresce mais: o preenchimento passou de 4 para 8.

### Quanto cada tela cresceu

Altura da página inteira, em px, só por P-10. A tela que não aparece não mudou. Uma página menor que a janela da captura (844, 900 ou 1440 de altura) não mostra o crescimento.

| Tela | 390 | 1440 | 2560 |
|---|---|---|---|
| Visão geral | 37 | 30 | 25 |
| Meus ativos, por classe | 0 | 38 | Cabe na janela |
| Meus ativos, lista | 0 | 36 | Cabe na janela |
| Explorar, busca | Cabe na janela | 18 | Cabe na janela |
| Explorar, fundos | 15 | Cabe na janela | Cabe na janela |
| Explorar, comparador | 15 (20 com quatro ativos) | 2 | 2 |
| Panorama, Tesouro | 52 | Cabe na janela | Cabe na janela |
| Risco e metas | 36 | 0 | Cabe na janela |
| Raio-X, Técnica | 20 | 0 | 0 |
| Proventos, mapa anual | 4 | 0 | Cabe na janela |
| Barra de comandos, lista inteira | 168 | Cabe na janela | Cabe na janela |

## Imagens de referência que mudam

Comparadas com a base (`origin/main`), no Windows, sem gravar nenhuma, por contagem de pontos. São 44 histórias, onda inteira. Precisam sair do CI Linux:

| Família | Histórias |
|---|---|
| Ações | `cnt_action_link`, `cnt_button` |
| Camadas | `cnt_command_bar` |
| Dados | `cnt_data_grid`, `cnt_data_row`, `cnt_freshness`, `cnt_key_value`, `cnt_kpi_card`, `cnt_metric`, `cnt_paged_list`, `cnt_payout_bar`, `cnt_period_returns`, `cnt_provenance`, `cnt_quote_tile`, `cnt_rolling_number`, `cnt_sort_heading`, `cnt_term_help`, `cnt_valuation_strip` |
| Entrada | `cnt_choice_chips`, `cnt_combobox`, `cnt_date_range`, `cnt_filter_bar`, `cnt_filter_chip`, `cnt_filter_menu`, `cnt_slider_field` |
| Gráficos | `cnt_annual_dividends_chart`, `cnt_chart_frame`, `cnt_chart_tabs`, `cnt_contribution`, `cnt_dividend_ladder`, `cnt_drift_chart`, `cnt_fire_projection_chart`, `cnt_fundamentals_bar_chart`, `cnt_investor_flow_chart`, `cnt_monthly_comparison_bar_chart`, `cnt_risk_return_scatter`, `cnt_stacked_dividends_chart`, `cnt_treemap` |
| Navegação | `cnt_breadcrumbs`, `cnt_desktop_sidebar`, `cnt_lens_switch`, `cnt_pager`, `cnt_segmented_tabs` |
| Superfície | `cnt_page_scaffold` |

Mudam também de tamanho: `cnt_action_link`, `cnt_contribution`, `cnt_drift_chart`, `cnt_period_returns`.

## Não conferido

- O app com o ponteiro de verdade, no Chrome com janela, no Android e no iOS. O respiro foi visto em imagens do teste, e a conferência na tela é da Onda 5 (5.4).
- As 27 imagens no tema claro e em alto contraste. A caixa do realce no claro tem teste.
