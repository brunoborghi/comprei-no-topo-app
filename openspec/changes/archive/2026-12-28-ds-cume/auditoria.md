# Auditoria do design system

Levantamento de 27/12/2026 em `feat/ux-proventos-risco`. Contagens feitas por busca textual em `lib/`. As capturas citadas estão em `openspec/changes/archive/2026-12-29-ux-experiencia-clara/evidencias/`.

## O que está bom e deve ser preservado

- Nenhuma cor literal em `lib/features`, `lib/app` e `lib/shared`. Toda cor vem de `context.cnt`.
- `CntChartFrame` já resolve teclado, leitor de tela, tabela de dados, ampliação, lacunas, máscara e escala de texto.
- Temas e estilos de texto são criados uma vez e guardados. Não há chamada de fonte em `build`.
- Alto contraste, densidade e movimento reduzido já são respeitados nos controles.
- Uma única sombra em todo o app.

## Achados

| # | Achado | Evidência | Onda |
|---|---|---|---|
| T1 | Dois conjuntos de cores com os mesmos valores | `lib/core/theme/app_semantic_colors.dart` repete `CntColors` de `cnt_theme.dart:194-281` | 1 |
| T2 | Tema claro sem hierarquia de superfície | `cnt_theme.dart:240-242`: `canvas`, `surface` e `card` em `#FFFFFF` | 1 |
| T3 | Um só nível de texto de apoio | Só `textSecondary`. Data, fonte e unidade pesam o mesmo que o rótulo | 1 |
| T4 | Sem tokens de espaço | 23 valores distintos em `SizedBox`, entre eles 5, 7, 9, 14 e 18 | 1 |
| T5 | Sem tokens de movimento | 13 durações (140 a 4800 ms) e 4 curvas escritas à mão | 1 |
| T6 | Raios fora da escala | `Radius.circular` literal em `features`: 12 (13 vezes), 24, 20, 999, 5, 3 | 1 |
| T7 | Tamanhos de fonte à mão | 139 ocorrências de `fontSize:`. 71 são `12`: falta um papel de legenda | 1 |
| T8 | Papéis tipográficos duplicados ou ausentes | `kpiValue` e `kpiValueSm` têm o mesmo tamanho (`cnt_theme.dart:494-509`). `heroAmount` existe no JSON e não existe em `CntTextStyles` | 1 |
| T9 | Tipografia herdada sem uso claro | `lib/core/theme/app_typography.dart` ("Legacy") | 1 |
| C1 | Classes de ativo pouco distinguíveis | `cnt_theme.dart:110-120`: Ações BR, BDRs, Stocks EUA e Renda Fixa entre violeta e azul | 1 |
| C2 | ETFs sem cor própria | `assetClassColor` devolve `primary` (`cnt_theme.dart:153-156`). Em `08-risco-1200.jpg`, ETFs, IVVB11 e WEGE3 têm o mesmo violeta | 1 |
| C3 | Violeta com três papéis | Marca, ação e série principal. Em `01-visao-geral-1440-claro.jpg` o item ativo do menu e o botão Registrar disputam atenção | 4 |
| C4 | Selo de estado decidido por texto | `CntStatusText` escolhe a cor comparando a palavra exibida (`cnt_primitives.dart:548-574`) | 3 |
| G1 | Grade tracejada e pesada | `cnt_chart_plot.dart:220-228`: traço `[3, 4]` em todas as linhas | 5 |
| G2 | Barras com gradiente para branco | `cnt_chart_plot.dart:476-487` | 5 |
| G3 | Só a série principal em % ganha rótulo final | `cnt_chart_plot.dart:205-218` | 5 |
| G4 | Tooltip igual a um card | `cnt_chart_frame.dart:726-734`: sem sombra e com raio de card | 5 |
| G5 | Sem estado de carregamento próprio | O gráfico usa blocos genéricos de `CntAreaSkeleton` | 5 |
| G6 | Dois minigráficos | `CntMicroSparkline` em `core` e `position_sparkline.dart` em `shared` | 5 |
| G7 | Escalas de calor só em violeta | `heatLevels` serve para intensidade. Correlação e variação precisam de escala divergente | 6 |
| G8 | TradingView fora dos tokens | `assets/charts/tv_chart.html:13` (`#12151C`) e `:312-317` (`#22C55E`, `#EF4444`). O tema usa `#34D399` e `#FB7185` | 7 |
| Q1 | Sem teste de imagem | Nenhum `matchesGoldenFile` em `test/`. `golden_toolkit`, citado no `AGENTS.md`, foi descontinuado | 2 |
| Q2 | Regras desatualizadas | `.agents/rules/03` descreve papel quente, raios 16 e 18 e `CntPrimaryButton`. `.agents/rules/06` manda usar Syncfusion. O código usa `fl_chart` | 1 |
| Q3 | Token publicado sem conferência completa | `design_tokens_identity_test.dart` confere raios e quatro cores. O restante do JSON não é comparado ao tema | 1 |

## Leitura das capturas

- **Visão geral, 1440, claro.** Quatro indicadores do mesmo tamanho. O patrimônio não se destaca dos demais. A linha do gráfico termina num ponto sem rótulo.
- **Risco, 1200, escuro.** As barras de exposição usam a cor da classe e quatro delas parecem iguais. Os desvios usam amarelo e violeta sem escala comum.
- **Mercado, 768, claro.** Onze controles acima do gráfico, com três estilos de botão e dois de aba na mesma faixa.
- **Raio-X, 390, escuro.** Card dentro de card com a mesma borda. O único indício de camada é a cor de fundo.

## Segundo levantamento (27/12/2026)

Quatro leituras completas do código: componentes compartilhados, telas de carteira e ativos, telas de proventos, risco e planejamento, e mercado com a moldura. Os achados abaixo se somam aos da tabela acima e são a base de [componentes.md](componentes.md) e [telas.md](telas.md).

### Componentes que faltam

| # | Achado | Evidência |
|---|---|---|
| F1 | Não existe widget de botão. 191 chamadas diretas a botões do Material. Sem tamanho e sem estado de espera | `cnt_action_styles.dart:7` |
| F2 | Não existe widget de campo de texto. 45 `TextField` e `TextFormField` soltos | `fire_simulator_page.dart:933`, `tax_settings.dart:97`, `ledger_panel.dart:422` |
| F3 | Barra de progresso feita à mão em oito lugares, com cinco alturas e cinco raios | `asset_class_row.dart:225`, `dividend_payers_card.dart:499`, `fire_answer.dart:137`, `tax_dashboard.dart:215` e outros |
| F4 | Sanfona feita à mão seis vezes e duas com `ExpansionTile` | `portfolio_issues_page.dart:427`, `account_portfolio.dart:311`, `payment_reconciliation_card.dart:56` |
| F5 | Linha de rótulo e valor feita à mão em nove lugares | `account_portfolio.dart:138`, `tax_balance.dart:224`, `live_market_page_panels.dart:182` |
| F6 | Três cartões de índice diferentes só no Mercado, mais um chip de cotação | `live_market_macro_strip.dart:309`, `brazil_market_strip.dart:142`, `market_indices_and_news_row.dart:179` |
| F7 | Faixa de indicadores com divisores feita à mão quatro vezes | `dividends_ledger_page_income.dart:150`, `statement_widgets.dart:116`, `overview_sections_risk.dart:97` |
| F8 | Aviso com ação feito à mão quatro vezes | `overview_sections.dart:40`, `portfolio_overview_page.dart:104`, `portfolio_pricing_gaps.dart:61` |
| F9 | Deslizante com rótulo e valor feito à mão três vezes | `fire_simulator_page.dart:1254`, `explore_filters.dart:168`, `risk_cerrado_page_holdings.dart:113` |
| F10 | Não há vazio genérico. Vazios são texto solto ou caixas com borda feitas à mão | `cvm_financials_section.dart:122`, `custom_products_overlay.dart:495` |
| F11 | Não há lista de sugestões ancorada. A busca do Mercado desenha a sua, o registro outra, o comparador abre um diálogo cru | `live_market_page_quote.dart:63`, `explore_page_asset_picker.dart:6` |
| F12 | Selo, contador, legenda, passo numerado e seletor de valor repetidos em cada tela | Ver [componentes.md](componentes.md), campo "Substitui" |
| F13 | Não existe `showCntDialog`. Nove `showDialog` diretos, com raios 18, 20 e 24 | `smart_import_export_sheet.dart:75`, `quick_composer_sheet.dart:88` |

### Estados e consistência

| # | Achado | Evidência |
|---|---|---|
| E1 | O foco é desenhado de oito formas | `cnt_primitives.dart:148`, `cnt_fields.dart:157`, `cnt_filter_bar.dart:80`, `cnt_chart_frame.dart:686` |
| E2 | `CntPressable` desabilitado não muda de aparência | `cnt_primitives.dart:50` |
| E3 | Falha de notícias e do Focus aparece como lista vazia | `market_indices_and_news_row.dart`, `dataOrNull ?? const []` |
| E4 | O Imposto de Renda só tem esqueleto no card do período, e a falha é feita à mão | `tax_report_page.dart:342` |
| E5 | Explorar não tem nenhum vazio desenhado | `explore_page_screener.dart:75`, `explore_page_funds.dart:148` |
| E6 | 277 ícones com 16 tamanhos, 40 sem tamanho | Contagem em `lib` |
| E7 | 80 divisores com nove alturas | Contagem em `lib` |
| E8 | Larguras de painel escritas à mão: 504, 520, 540, 560 e 700 | `auth_account_button.dart`, `dividends_ledger_page_details.dart:207`, `ledger_panel.dart:63` |
| E9 | A análise com IA usa `Theme.textTheme`, não `cntText` | `ai_asset_analysis_card.dart` |
| E10 | O estado recolhido da barra lateral não é lembrado | `app_shell.dart:88` |
| E11 | 14 componentes compartilhados não têm história no catálogo | Ver [padroes.md](padroes.md) 7 |

### Gráficos e mercado

| # | Achado | Evidência |
|---|---|---|
| M1 | A página do TradingView tem 30 cores escritas. Nenhuma coincide com um token | `tv_chart.html:13` a `:421` |
| M2 | Os pontos da legenda de indicadores não batem com as linhas desenhadas. EMA 9 e EMA 21 estão trocadas | `cnt_theme.dart:182` contra `tv_chart.html:363` |
| M3 | A fonte do eixo não é carregada pela página | `tv_chart.html:14`, sem `@font-face` |
| M4 | Ligar um indicador recria o gráfico e perde o zoom | `tv_chart.html:234` |
| M5 | A página usa desfoque no contador da vela | `tv_chart.html:46` |
| M6 | A matriz de correlação usa cinza em quatro intensidades e não distingue correlação positiva de negativa | `risk_cerrado_page_exposure.dart:220` |
| M7 | O Raio-X mostra os resultados de cinco anos só em texto | `security_raiox_pane_indicators.dart` |
| M8 | A paleta de classes falha no critério de distinção em cinco pares no escuro e quatro no claro | Medição com o roteiro da tarefa 1.4 |
| M9 | Dez cores de índice de mercado, várias iguais às de classe | `cnt_theme.dart:136` a `:148` |

### Código sem uso

Oito itens sem referência fora do próprio arquivo, do catálogo ou de testes. Lista em [telas.md](telas.md).
