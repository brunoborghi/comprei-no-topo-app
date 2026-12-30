# Achados, Onda 1 (hover, pressionar, respiro e tema)

30/12/2026. Tarefas 1.1 a 1.13.

## Conferir

- **Texto mais estreito em linha clicável.** O lugar da seta (P-06) tira 22 px da linha. Na Visão geral, as manchetes quebram antes: a página cresceu 86 px em 1440, 29 px em 2560 e 72 px em 390. No toque a seta nunca aparece, e o lugar continua reservado. Está em [decisoes.md](../decisoes.md), Q-01.
- **O que mudou sem o ponteiro, além da seta.** Tudo por P-07 ou pelas correções 9 a 11 da auditoria:

| Onde | Mudança |
|---|---|
| `CntTermHelpButton` (ícone de ajuda) | 24 para 32 de largura. O ícone fica 4 px mais longe do rótulo |
| `CntSortHeading`, indicador com link, `CntBreadcrumbs`, Tesouro, anos da Travessia | Seta ou item a 8 do vizinho |
| Maior alta e maior queda, em Meus ativos | O texto foi para o meio da altura do alvo. Antes ficava no alto do realce |
| Tabela de dados do gráfico | Recuo de 4 para 12 |
| Legenda que rola de lado, abaixo da largura média | 4 px de folga nas duas pontas. O recorte da rolagem cortaria o realce |
| Extrato, `Data` e `Valor` | O cabeçalho e o subtotal do mês acompanham o lugar da seta |

- **Maiores altas e quedas.** `minInlineWidth` passou de 218 para 216. Com o lugar da seta, a linha ficou 1 px abaixo do limite em 1440, e o percentual descia para a segunda linha.

## Escolhas sem decisão escrita

- **1.3, cor dos botões.** Dos caminhos da seção 2 do desenho, `CntActionStyles.of` lê `CntMotion.of(context)`. O botão do Material sem estilo próprio recebe a duração por `CntTheme.withDensity`, que o `builder` do app já chamava. Nenhuma reconstrução a mais do tema. Os botões do calendário continuam com a duração comum: são da Onda 2 (2.4).
- **Vertical.** Os 8 px valem à esquerda e à direita. Na vertical o realce tem a altura do alvo e não encobre o vizinho. Q-02.
- **Faixa de aviso no celular.** Continua encolhendo. Não é card nem linha. Q-03.
- **Opção do `CntCombobox` e item de menu.** Já não encolhiam e ficaram assim. Q-04.
- **Manchete em Notícias e nome do ativo no comparador.** Não encolhem: são títulos dentro de um card, e não linhas.
- **Seleção.** O fundo e a barra da linha escolhida usam a mesma caixa do realce.

## 1.2, chamadas de `CntPressable`

O padrão passou de 0,985 para 1.

| Situação | Onde |
|---|---|
| Encolhia e continua | `CntCardSurface`, `CntLinkCard`, `CntQuoteTile`, opções de `CntEmptyPortfolioState`, linha da busca (`cnt_command_bar.dart`), faixa de `CntBanner` |
| Passou a encolher | Posição em Meus ativos (`assets_page.dart`), classe (`asset_class_row.dart`), resultado em Explorar em lista (`ExploreAssetIdentity.asRow`), "Próximos passos" (`journey_note_header.dart`), linha do detalhe da pendência |
| Deixou de encolher | Marca e conta da barra lateral, número de página, trilha, ícone de ajuda, indicador com ajuda, `CntProvenance.around`, `CntMetric` com toque, referência do gráfico, "Mais N colunas", maior alta e queda, compras não avaliadas, ano da Travessia, título do Tesouro |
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

`test/widgetbook/respiro_test.dart` percorre as histórias em 800 e o primeiro estado de cada tela em 390, 1440 e 2560. Uma exceção: `CntCrossingFrame`.

O teste não alcança as linhas de `CntContribution`, `CntDriftChart` e `CntDataGrid`, que não usam `CntPressable`, nem alvos sem véu (caixa, seletor), painéis abertos por toque e os outros estados das telas. A linha da contribuição tem teste próprio, e a do desvio usa a mesma medida (`cntChartRowBleed`).

## 1.13, as 27 imagens

Refeitas com os mesmos nomes e vistas uma a uma, em escuro. As 27 têm o respiro, uma seta só e nada cortado. Na `06` sobra o tique, sem a seta. A `12` é o fundo de seleção, que também ganhou os 12 px.

## Imagens de referência que mudam

Comparadas com a base, no Windows, sem gravar nenhuma. Precisam sair do CI Linux:

| Família | Histórias |
|---|---|
| Dados | `cnt_data_grid`, `cnt_data_row`, `cnt_key_value`, `cnt_kpi_card`, `cnt_metric`, `cnt_payout_bar`, `cnt_provenance`, `cnt_sort_heading`, `cnt_term_help`, `cnt_valuation_strip` |
| Entrada | `cnt_slider_field` |
| Navegação | `cnt_breadcrumbs`, `cnt_desktop_sidebar` |
| Gráficos | `cnt_annual_dividends_chart`, `cnt_chart_frame`, `cnt_dividend_ladder`, `cnt_fire_projection_chart`, `cnt_fundamentals_bar_chart`, `cnt_investor_flow_chart`, `cnt_monthly_comparison_bar_chart`, `cnt_stacked_dividends_chart` |

As maiores são a trilha (1,36%) e a linha de tabela (1,17%). Nas demais mudam até 0,22% dos pontos: posição do ícone de ajuda, da seta, ou o canto do conteúdo, que o recorte arredondado comia.

## Não conferido

- O app com o ponteiro de verdade, no Chrome com janela, no Android e no iOS. O respiro foi visto em imagens do teste, e a conferência na tela é da Onda 5 (5.4).
- As 27 imagens no tema claro e em alto contraste. A caixa do realce no claro tem teste.
