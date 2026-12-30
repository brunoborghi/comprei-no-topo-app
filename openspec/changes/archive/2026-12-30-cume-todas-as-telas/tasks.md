# Tarefas

Dezesseis ondas. A 1 e a 16 rodam sozinhas. As ondas 2 a 15 rodam em paralelo, cada uma numa sessão e num PR próprios, depois que a 1 estiver na `main`. As regras do paralelo estão em [design.md](design.md), seção 4. As decisões citadas (G, V, M, E) estão em [decisoes.md](decisoes.md). Os códigos de lacuna (DS, VG, AT, PE, RI, ME, EX, TM) apontam para [inventario/](inventario/README.md).

**Toda onda termina com** `flutter analyze`, `flutter test`, `node tool/design/literals_check.cjs`, `node tool/design/material_check.cjs`, `node tool/design/catalog_check.cjs` e `node tool/architecture/check.cjs`, tudo verde, e com as capturas de 1440, 1920 e 2560 nos dois temas no PR.

**Tarefa com "depende de"** segue a resposta registrada em [decisoes.md](decisoes.md). As decisões G, V, M e E foram respondidas em 29/12/2026, e nenhuma tarefa está parada por elas. Decisão por área que peça um número sem referência continua aberta: a onda entrega o resto e anota a tarefa.

**Como reverter uma onda:** `git revert` do merge do PR. As ondas 2 a 15 não deixam nada para trás, porque só ligam `fill: true` e mudam arquivos da própria área. A reversão da onda 1 exige reverter antes as ondas de área já integradas. A da 16 volta o token e o parâmetro, e o contrato é republicado.

## Onda 1. Fundamentos

Nenhuma tela muda. Todo parâmetro novo tem padrão que mantém o comportamento de hoje.

- **Arquivos:** `lib/core/widgets/cnt_page_scaffold.dart`, `cnt_flow_grid.dart` (novo), `cnt_offline_notice.dart` (novo), `cnt_stat_strip.dart`, `cnt_table.dart` (`CntMetricGrid`), `cnt_small_multiples.dart`, `cnt_data_grid.dart`, `cnt_primitives.dart` (`CntSectionCard`), `cnt_loading.dart` (`CntLoadFailure`), `cnt_pagination.dart`, `cnt_pin_chart.dart`, `cnt_chart_plot.dart`, `cnt_area_skeleton.dart`, `cnt_quote_tile.dart`, `cnt_slider_field.dart`, o componente de período (`CntDateRange`) e a barra de ações (`CntActionBar`); `lib/core/copy/cnt_terms.dart`; `lib/core/utils/cnt_format.dart`; `lib/core/contracts/` (sinal de conexão) e a ligação em `lib/app/`; `lib/shared/portfolio/portfolio_read_status.dart`; `lib/widgetbook/**` (histórias, `main.dart`, remoção de `direcao_cume*.dart`); `tool/design/*.cjs` e `literals-baseline.json`; `test/support/cume_widths.dart` (novo); `test/golden/**` dos componentes novos.
- **Requisitos:** "Refluxo pela largura da área", "Gráfico acompanhado em área larga", "Aviso de falta de conexão", "Telas reais no catálogo", "Telas conferidas em seis larguras" (o ajudante), "Literais fora do tema a zero", "Estados desenhados por região" (os componentes) e "Tabela sem maiúsculas forçadas".
- **Testes e imagens:** histórias e imagens clara e escura de `CntFlowGrid` e `CntOfflineNotice`. Variantes novas nas histórias de `CntPageScaffold`, `CntStatStrip`, `CntMetricGrid` e `CntSmallMultiples`, sem mudar as imagens que já existem. `CntDataGrid` muda de imagem (títulos sem maiúsculas). Saem `test/widgetbook/direcao_cume_test.dart` e `direcao_cume_capture.dart`. As imagens versionadas são as do artefato `golden-diff` do CI.
- **Prova de que nenhuma tela mudou:** os testes de tela de `test/features` e `test/app` passam sem alteração.

- [x] 1.1 `CntPageScaffold`: parâmetro `fill` (padrão `false`), que retira o teto de `contentMax`; `after`, seções na largura toda depois de `body` e `aside`; `notice`, no topo do conteúdo. História com as três variantes em 1280 e 2560. `cnt_page_scaffold_test.dart` ganha os casos de `fill` em 2200 e 2560 (DS-15, VG-01, VG-02).
- [x] 1.2 `CntFlowGrid`: `minItemWidth` obrigatório, `maxColumns` opcional, calha de `CntSpace`, medida por `LayoutBuilder`, `CntEqualHeightRow` por dentro, chave estável por filho para não remontar ao mudar de coluna. História, imagens e teste: 1, 2 e 3 colunas, mudança de largura sem perda de estado, texto a 200% (DS-07, DS-18).
- [x] 1.3 `CntSmallMultiples` aceita até seis colunas com o mínimo de 208 que já existe (DS-27).
- [x] 1.4 `CntStatStrip` e `CntMetricGrid`: `maxItemWidth` opcional, com os itens alinhados à esquerda. O falso positivo de `cnt_stat_strip.dart:45` sai junto (DS-19, DS-20, AT-19). **O valor usado pelas telas depende de G-02.**
- [x] 1.5 `CntFormat`: constante de "não se aplica" ("n/a") ao lado do travessão, e data curta (DS-40, TM). `CntSmallMultiples` troca "N/D" pelo travessão (AT-32). **Depende de V-09.**
- [x] 1.6 `cnt_terms.dart`: ROIC, margem líquida, dívida líquida/EBITDA e liquidez corrente, com ajuda (AT-31). Os nomes de queda, desvio da meta e ocultar valores **dependem de V-02, V-03 e V-04**.
- [x] 1.7 `CntOfflineNotice` e o contrato do sinal de conexão em `lib/core/contracts`, ligado em `lib/app` às falhas de rede. Região viva, sem deslocar a rolagem ao sair. História e imagens (DS-08, DS-37, TM-36). **Depende de G-06.**
- [x] 1.8 Estados nos componentes: `PortfolioReadFailure` aceita `staleSince` (DS-38); `CntLoadFailure` aceita segunda ação (TM); `CntActionBar` mostra a frase de espera depois de 4 s (DS-39); o paginador aceita cursor e `CntDateRange` mostra data inválida abaixo do campo (PE-22, PE-23); `CntSectionCard` aceita tom de destaque (RI) e empilha o título em área estreita (VG).
- [x] 1.9 `CntDataGrid`: títulos sem maiúsculas forçadas e foco no controle de colunas escondidas (AT-14, AT-15). História de `CntCommandBar`, e `catalog_check.cjs` e `material_check.cjs` passam a ler `lib/app` e `lib/widgetbook`; `design_system_preview.dart` troca os controles do Material (DS-05, DS-14). **A barra de comandos depende de G-11.**
- [x] 1.10 Literais: remover `lib/widgetbook/direcao_cume*.dart` e os dois testes, refazendo "Primeira dobra" com `CntPageScaffold`, `CntMetric.hero`, `CntStatStrip` e `CntSummitChart` (DS-09). Ajustar os 12 literais de `core` e `widgetbook` listados em [design-system.md](inventario/design-system.md), seção 3. Isentar `tax_document.dart`, `dio_client.dart:363` e `quote_freshness.dart:51` com o motivo. `--update` no inventário, que chega a zero. **Depende de G-09, G-10 e G-12.**
- [x] 1.11 Catálogo: 1920 e 2560 no seletor de largura (DS-12). Um arquivo de história por área em `lib/widgetbook/stories/screens/`, já registrado, com a lista vazia: `visao_geral`, `ativos`, `raio_x`, `registro`, `proventos_extrato`, `risco`, `mercado`, `panorama`, `explorar`, `independencia`, `imposto`, `travessia`, `entrada`, `moldura`.
- [x] 1.12 `test/support/cume_widths.dart`: as seis larguras e as três conferências (sem estouro, conteúdo até a margem direita, prosa até 680), nos dois temas, com e sem valores ocultos, e os casos de 1920 a 150% e 2560 a 200%. Um arquivo `test/features/<área>/cume_<área>_test.dart` por área, com o teste marcado como pendente (`skip`) e o motivo.
- [x] 1.13 Documentos: `padroes.md` 1.1 (sem "Conteúdo até 1680", com a regra do refluxo) e 2 (sem conexão), `componentes.md`, `tokens.md` e `.agents/rules/05-testing-and-quality.md` (seis larguras).
- [x] 1.14 Medir quadros na Web em 2560 nas cinco telas principais, antes de qualquer onda de área, e guardar em `evidencias/medidas.md`.

## Onda 2. Visão geral e Pendências

- **Arquivos:** `lib/features/portfolio/presentation/pages/portfolio_overview_page.dart`, `portfolio_issues_page.dart`; `widgets/overview_lens_blocks.dart`, `overview_lens_cards.dart`, `overview_sections*.dart`, `portfolio_issue_details.dart`, `portfolio_return_comparison.dart`, `management_returns_table.dart`; `lib/features/market_news/presentation/widgets/market_indices_and_news_row.dart`; a história `visao_geral`.
- **Fora:** `allocation_goals_card.dart` (onda 7) e `portfolio_filters.dart`.
- **Requisitos:** "Visão geral na largura toda", "Pendências com estados completos", "Largura total da área útil", "Refluxo pela largura da área".
- **Testes:** mudam `overview_lens_test.dart` (com pares, dois blocos têm o mesmo topo: a ordem passa a ser medida pela leitura), `overview_priorities_test.dart`, `portfolio_issues_test.dart`, `management_returns_table_test.dart`, `wealth_daily_overview_test.dart`, `market_overview_test.dart`. Nasce `cume_visao_geral_test.dart`.
- **Antes de começar:** esperar `patrimonio-diario` (tarefas 2.2 e 2.5 a 2.7) e `pendencias-da-carteira` (2.7 a 2.9) entrarem na `main`, como decidido em 29/12/2026.

- [x] 2.1 `fill: true` nas duas páginas. Blocos que hoje ficam ao lado da coluna lateral e passam dela vão para `after` (VG-01, VG-02).
- [x] 2.2 Valor principal fora de card e indicadores na mesma dobra, com `maxItemWidth` (VG, G-02).
- [x] 2.3 Blocos em pares com `CntFlowGrid`, na ordem de cada visão. **Depende de M-12.**
- [x] 2.4 Painel de mercado da coluna lateral empilha com texto ampliado (VG-09). Altura de gráfico e do mapa pela área, e não pela janela (VG-12, VG-13).
- [x] 2.5 Pendências: falha na área da página, hora do dado antigo, texto em `CntReadingWidth` (VG-15, VG-16).
- [x] 2.6 Pendências e o aviso da Visão geral com valores ocultos mostram a estrutura. **Depende de G-04.** Muda o teste "Privacidade não monta a carteira nem expõe detalhes".
- [x] 2.7 "Novo topo" passa o valor a `CntMoment` (DS-45). Demais lacunas VG de vocabulário, token e acessibilidade.
- [x] 2.8 História da tela nos sete estados e `cume_visao_geral_test.dart` ativo, com o caso de redimensionar de 1440 para 2560 mantendo período e sem repetir a entrada do gráfico.

## Onda 3. Meus ativos e Tabela

- **Arquivos:** `lib/features/assets/presentation/pages/assets_page.dart`; `widgets/asset_perspectives.dart`, `asset_class_row.dart`, `assets_bench.dart`; a história `ativos`.
- **Requisitos:** "Primeira dobra de Meus ativos", "Página com as margens do sistema", "Refluxo pela largura da área".
- **Testes:** conferir `assets_bench_test.dart`, `assets_pricing_filter_test.dart`, `bench_positions_test.dart`, `kpi_list_alignment_test.dart`, `ux_portfolio_wave_test.dart`, `empty_wallet_actions_test.dart`. Nasce `cume_ativos_test.dart`.

- [x] 3.1 Margem de `CntPageScaffold.marginFor` e refluxo dos blocos do topo com `CntFlowGrid`.
- [x] 3.2 Valor principal fora de card, uma vez, antes dos indicadores (AT-01).
- [x] 3.3 Lista por classe: título "% da carteira" alinhado ao valor (defeito de `pendencias.md`) e demais lacunas AT da lista.
- [x] 3.4 Estados da página: carregando, falha, dado antigo com a hora, vazio.
- [x] 3.5 Vocabulário e formato das colunas. **Os nomes de queda dependem de V-04.**
- [x] 3.6 Topo sobre a Tabela, painel ao lado e classes abertas. **Dependem de M-02, M-03 e M-13:** os três cards viram uma linha com o valor, o painel fica em 480 e as classes de "Por classe" abrem todas.
- [x] 3.7 História da tela e `cume_ativos_test.dart` ativo, com a Tabela em 1200, 1440, 1920 e 2560.

## Onda 4. Raio-X

- **Arquivos:** `lib/features/assets/presentation/widgets/security_raiox_pane*.dart` (`_layout`, `_body`, `_position`, `_business`, `_valuation`, `_income`), `position_price_view.dart`, `position_candles.dart`, `cvm_financials_section.dart`; a história `raio_x`.
- **Requisitos:** "Estados distintos no Raio-X", "Estados desenhados por região".
- **Testes:** conferir `security_raiox_lens_test.dart`, `security_raiox_bff_profiles_test.dart`, `cvm_financials_race_test.dart`, `position_summit_test.dart`, `purchase_crossings_test.dart`, `news_selic_raiox_drawer_test.dart`, `journey_links_test.dart`. Nasce `cume_raio_x_test.dart`.

- [x] 4.1 Preço e velas distinguem carregando, falha e ausência (AT-20, AT-23).
- [x] 4.2 Visão Técnica sem gráfico ao vivo mostra o indisponível com o motivo (AT-24).
- [x] 4.3 Com valores ocultos, checklist, nota, análise por IA e movimentações continuam, com máscara onde há dinheiro (AT-21). **Depende de G-04.** Mudam `security_raiox_lens_test.dart:300-303` e `security_raiox_bff_profiles_test.dart:354`.
- [x] 4.4 Detalhe da posição em colunas com `CntFlowGrid` dentro do painel de 960. Colunas em tela larga seguem a largura mínima do item (D8 do inventário).
- [x] 4.5 Travessão no lugar de "N/D", termos novos com ajuda, "Dívida líquida" com as mesmas casas dos outros quadros e a moeda da cotação de ação dos EUA (defeitos de `pendencias.md`). **Depende de V-09.**
- [x] 4.6 História do Raio-X nas duas visões e `cume_raio_x_test.dart` ativo, como painel em 1440, 1920 e 2560 e como página em 390.

## Onda 5. Registro e Produtos

- **Arquivos:** `lib/features/assets/presentation/widgets/quick_composer_sheet*.dart` (`_layout`, `_standard`, `_custom`), `custom_products_overlay.dart`; a história `registro`.
- **Requisitos:** "Falha de Produtos sem código", "Estados desenhados por região".
- **Testes:** conferir `asset_order_journey_test.dart`, `ux_phase_1_surfaces_test.dart`, `ux_phase_1_command_transfer_test.dart`. Nasce `cume_registro_test.dart`.

- [x] 5.1 Produtos sem código: falha com "Tentar de novo", distinta do vazio (AT-39).
- [x] 5.2 Formulário conforme `padroes.md` 3: uma coluna, rótulo acima, erro abaixo do campo, foco no primeiro inválido, frase de espera depois de 4 s.
- [x] 5.3 Demais lacunas AT do registro: vocabulário, formato e alvo de 44.
- [x] 5.4 História e `cume_registro_test.dart` ativo, como folha em 390 e diálogo em 1200 e 2560, com o teclado aberto em 320.

## Onda 6. Proventos e Extrato

- **Arquivos:** `lib/features/dividends/presentation/pages/dividends_ledger_page*.dart`, `ledger_panel.dart`; `widgets/statement_widgets.dart` e os demais widgets da pasta; a história `proventos_extrato`.
- **Requisitos:** "Proventos e Extrato na largura toda", "Extrato vazio com ação", "Valores do histórico pelos componentes do sistema".
- **Testes:** muda `portfolio_assets_dividends_depth_test.dart` (cobre quase toda a área), `ux_income_risk_wave_test.dart` (só os casos de proventos). Nasce `cume_proventos_extrato_test.dart`.

- [x] 6.1 `fill: true` nas duas rotas. Refluxo 4 + 8, 6 + 6 e 8 + 4 com `CntFlowGrid`, para o gráfico mensal não ficar sozinho (PE-01 a PE-04).
- [x] 6.2 Indicadores com `maxItemWidth` (G-02). A tabela "Realizados" estica até a margem.
- [x] 6.3 Extrato vazio com ação, de filtro e de primeiro uso (PE-15). Demais estados PE. A hora do dado antigo (PE-13) ficou aberta: ver `achados/onda-6.md`.
- [x] 6.4 Conferência e "Proventos de stocks" com valores ocultos (PE-12). **Depende de G-04.**
- [x] 6.5 Histórico e painel do registro com `CntAmount`, `CntDelta`, `CntDateRange` e o paginador por cursor (PE-20 a PE-25).
- [x] 6.6 Vocabulário. **"A receber" depende de V-01 e o botão do histórico, de V-07.**
- [x] 6.7 Colunas novas do Extrato em tela larga e lugar da conferência: seguem a recomendação do inventário (D3 e D4) se não houver resposta contrária.
- [x] 6.8 História nos sete estados e `cume_proventos_extrato_test.dart` ativo. Medir o quadro de 40 a 46 ms de `pendencias.md` em 2560.

## Onda 7. Risco e metas

- **Arquivos:** `lib/features/risk_cerrado/presentation/pages/risk_cerrado_page*.dart` e widgets; `lib/features/portfolio/presentation/widgets/allocation_goals_card.dart`; a história `risco`.
- **Requisitos:** "Carteira vazia em todas as abas de Risco e metas", "Nota identificada pelo ativo", "Risco e metas na largura toda".
- **Testes:** mudam ao menos seis arquivos, entre eles `risk_journey_test.dart` e `ux_income_risk_wave_test.dart` (só os casos de risco). Nasce `cume_risco_test.dart`.

- [x] 7.1 `fill: true`. Correlação divide a linha com outro bloco, e a legenda das metas mantém nome e valor juntos (RI-31, RI-32). O par segue a recomendação D2 do inventário.
- [x] 7.2 Carteira vazia: vazio de primeiro uso em todas as abas (RI-13).
- [x] 7.3 Nome acessível de cada nota com o ativo (RI-23). Falha, consulta e importação das notas como estado da região (RI-16).
- [x] 7.4 O realce ao passar o ponteiro numa meta fica isolado, sem reconstruir o editor (RI-25).
- [x] 7.5 A frase da Correlação respeita `CntReadings`. **O nome do desvio depende de V-02.**
- [x] 7.6 O que abre a aba Risco e a soma das metas presa: seguem D1 e D4 do inventário. A soma presa pede rodapé no andaime (RI-27), que só entra por um PR de fundamentos.
- [x] 7.7 História nas quatro abas e `cume_risco_test.dart` ativo.

## Onda 8. Mercado

- **Arquivos:** `lib/features/market_news/presentation/pages/live_market_page*.dart` e os widgets do Mercado, menos `market_indices_and_news_row.dart` (onda 2); a história `mercado`.
- **Requisitos:** "Atualização automática em tela cheia", "Nome do índice no título do Mercado", "Leitura das velas para leitor de tela", "Mercado e Panorama na largura toda" (a parte do Mercado).
- **Testes:** conferir os de `test/features/market_news` e `ux_market_planning_wave_test.dart` (só os casos de mercado). Nasce `cume_mercado_test.dart`.
- **Cuidado:** o tema das velas e "Opções do gráfico" são Categoria A. A página web das velas não ganha controle nem cor.

- [x] 8.1 Margem do sistema e refluxo. Cartões de referência e OHLCV com `maxItemWidth` (G-02).
- [x] 8.2 O temporizador de atualização é montado também na tela cheia do celular (ME-06). As velas não perdem altura nesse modo (ME-04).
- [x] 8.3 O título usa o nome de exibição do índice (ME-08). O preço da lista da carteira não encolhe (defeito de `pendencias.md`; o ajuste em `CntQuoteTile.row` vai por PR de fundamentos).
- [x] 8.4 Resumo acessível das velas (ME-19). Demais lacunas ME de acessibilidade e estados.
- [x] 8.5 Ordem da primeira dobra e altura das velas. **Dependem de M-04 e M-05:** só "Brasil no exterior" desce, e as velas ocupam a altura que sobra da janela, com mínimo de 460 e sem máximo em px.
- [x] 8.6 Roda do mouse e tela cheia sobre a moldura. **Dependem de M-06 e M-07.** Tocam a ponte das velas.
- [x] 8.7 História e `cume_mercado_test.dart` ativo. Conferir que as velas não são recriadas ao rolar.

## Onda 9. Panorama de mercado

- **Arquivos:** `lib/features/market_news/presentation/pages/news_focus_page.dart` (1.091 linhas) e os widgets do Panorama; a história `panorama`.
- **Fora:** `ai_market_briefing_card.dart` (onda 15).
- **Requisitos:** "Fluxo de investidores sem cor de ganho e perda", "Mercado e Panorama na largura toda" (a parte do Panorama).
- **Testes:** conferir `review_lists_market_insights_test.dart` e os de `test/features/market_news`. Nasce `cume_panorama_test.dart`.

- [x] 9.1 Margem do sistema. Notícias e blocos de apoio lado a lado em área larga, com a linha da notícia até 680. A divisão segue D6 do inventário.
- [x] 9.2 Fluxo de investidores com cor de série, sinal e rótulo (ME-30). Formato e nomes de `CntInvestorFlowChart` vão por PR de fundamentos.
- [x] 9.3 Estados por seção: Focus, calendário, Tesouro e fluxo com vazio, falha e dado antigo próprios.
- [x] 9.4 Nomes das fontes. **Depende de V-08.**
- [x] 9.5 Dividir a página em partes por seção, sem mudar comportamento, se isso reduzir o arquivo.
- [x] 9.6 História e `cume_panorama_test.dart` ativo.

## Onda 10. Explorar

- **Arquivos:** `lib/features/explore_fire_tax/presentation/pages/explore_page*.dart`; `widgets/asset_comparison.dart`, `explore_asset_list.dart`, `explore_filters.dart`, `explore_screener.dart`; `lib/widgetbook/explore_pilot.dart`; a história `explorar`.
- **Requisitos:** "Comparador com formato e ajuda do sistema", "Explorar, Independência e Imposto na largura toda" (a parte de Explorar).
- **Testes:** conferir `alert_confirmation_test.dart`, `asset_comparison_test.dart`, `explore_loading_and_roe_filter_test.dart`, `explore_pilot_test.dart`. Nasce `cume_explorar_test.dart`.

- [x] 10.1 `fill: true` e filtros, resultados e alertas em colunas com `CntFlowGrid`. As larguras mínimas seguem as que a tela já usa; número novo é pergunta (D7 do inventário).
- [x] 10.2 Comparador com `CntFormat` e ajuda de termo (EX-01, EX-04).
- [x] 10.3 Travessão para métrica ausente. **Depende de V-09.**
- [x] 10.4 Estados EX de Explorar. Formulário de alerta e vazio do comparador seguem D4 e D10 do inventário.
- [x] 10.5 História por aba e `cume_explorar_test.dart` ativo.

## Onda 11. Independência financeira

- **Arquivos:** `lib/features/explore_fire_tax/presentation/pages/fire_simulator_page*.dart`; `widgets/fire_answer.dart`; a história `independencia`.
- **Requisitos:** "Explorar, Independência e Imposto na largura toda" (a parte da Independência), "Estados desenhados por região".
- **Testes:** conferir `fire_assumptions_test.dart`, `fire_progress_unification_test.dart`. Nasce `cume_independencia_test.dart`.
- **Cuidado:** a tela "abre com a resposta" (Categoria A). A resposta continua sendo o primeiro elemento.

- [x] 11.1 Margem do sistema (EX-19).
- [x] 11.2 Andaime. **Depende de M-08:** o andaime próprio fica; a tarefa acerta a margem e o refluxo.
- [x] 11.3 Cards de Magic Number, resultado e renda em colunas com `CntFlowGrid`.
- [x] 11.4 Valores ocultos mostram a estrutura (EX-24). **Depende de G-04.**
- [x] 11.5 Nome da tela. **Depende de V-05.**
- [x] 11.6 Demais estados EX da Independência. A resposta visível no celular segue D5 do inventário.
- [x] 11.7 História e `cume_independencia_test.dart` ativo.

## Onda 12. Imposto de Renda

- **Arquivos:** `lib/features/explore_fire_tax/presentation/pages/tax_*.dart`, menos `tax_document.dart` (PDF, isento); `presentation/bloc/tax_report_bloc.dart`, só para 12.2; a história `imposto`.
- **Requisitos:** "Falha do Imposto preserva a escolha do ano", "Painéis do Imposto com rodapé e erro no campo", "Explorar, Independência e Imposto na largura toda" (a parte do Imposto).
- **Testes:** conferir `tax_assessment_test.dart`, `tax_report_bloc_test.dart`, `tax_copy_test.dart`, `tax_supplement_test.dart`, `tax_workspace_test.dart`. Nasce `cume_imposto_test.dart`.
- **Cuidado:** as três etapas são Categoria A. Nenhum cálculo nem decisão fiscal muda.

- [x] 12.1 A falha mantém o seletor do ano (EX-39).
- [x] 12.2 Uma consulta do mesmo ano mantém o relatório na tela (EX-40). Commit próprio, com teste de bloc. É o comportamento que a especificação já pede: nenhuma regra muda.
- [x] 12.3 Painéis com ações no rodapé, erro abaixo do campo e foco no primeiro inválido (EX-43, EX-44).
- [x] 12.4 `fill: true`. Meses, modalidades e cascatas em colunas com `CntFlowGrid`.
- [x] 12.5 Valores ocultos mostram a estrutura (EX-41). **Depende de G-04.**
- [x] 12.6 Título. **Depende de V-06.** O campo de hora segue D9 do inventário.
- [x] 12.7 História e `cume_imposto_test.dart` ativo.

## Onda 13. Travessia

- **Arquivos:** `lib/features/journey/presentation/widgets/journey_content.dart`, `journey_skeleton.dart`, `journey_header.dart`, `journey_line_tab.dart`, `journey_tops_tab.dart`, `journey_income_tab.dart`, `journey_habits_tab.dart`, `journey_retrospective_tab.dart`, `journey_closing_flow.dart`; a história `travessia`.
- **Requisitos:** "Travessia na largura toda".
- **Testes:** mudam os de `test/features/journey/presentation/` (content, habits, income_tab, tabs, tops, page) e `test/app/journey_closing_test.dart`. `journey_tops_test.dart:202` passa a usar a área de uma janela de 2560. Nasce `cume_travessia_test.dart`.
- **Cuidado:** grafismos e entrada única são Categoria A. Nenhum desenho muda.

- [x] 13.1 `fill: true`. Cada aba conferida em 1920 e 2560.
- [x] 13.2 `JourneyTopsTab.columnsFor` passa a usar `CntFlowGrid`, com o mínimo de 300 que já existe. **Passar de quatro colunas depende de M-09.**
- [x] 13.3 Esqueleto por aba, com a forma do conteúdo.
- [x] 13.4 Abas presas ao topo. **Depende de M-10.**
- [x] 13.5 Curvas da escada de renda por `CntMotion` (DS-43). As da marca ficam. Aberta: o arquivo é de `lib/core`. Ver `achados/onda-13.md`.
- [x] 13.6 Demais lacunas TM da Travessia. Teste de redimensionar de 1440 para 2560 sem repetir a entrada. TM-05 em parte: ver `achados/onda-13.md`.
- [x] 13.7 História e `cume_travessia_test.dart` ativo.

## Onda 14. Entrada e conta

- **Arquivos:** `lib/features/auth/presentation/widgets/auth_login_gate.dart`, `auth_welcome_overlay.dart`, `account_appearance.dart`, `account_portfolio.dart`; a história `entrada`.
- **Requisitos:** "Boas-vindas com o movimento do sistema".
- **Testes:** mudam `auth_login_gate_and_avatar_test.dart`, `account_a11y_menu_test.dart`, `first_access_layout_test.dart`. Nasce `cume_entrada_test.dart`.

- [x] 14.1 Boas-vindas: curva de `CntMotion` (DS-42) e saída por Esc, Enter e Espaço, com ação para o leitor de tela (TM-16).
- [x] 14.2 Nome do produto e proporção em 2560. **Depende de M-11:** fica como está, e a exceção vai para `padroes.md` na onda 16.
- [x] 14.3 Textos da conta. **"Ocultar valores" depende de V-03.**
- [x] 14.4 Demais lacunas TM da entrada e da conta.
- [x] 14.5 História e `cume_entrada_test.dart` ativo, com a entrada em 390, 1440 e 2560.

## Onda 15. Moldura, Arquivos, IA e Administração

- **Arquivos:** `lib/app/cnt_command_bar.dart`, `lib/app/router/missing_page.dart`; `lib/features/admin/presentation/pages/admin_panel_page.dart`; em `lib/features/ai_import_export/presentation/widgets/`: `smart_import_export_sheet.dart`, `smart_import_tab.dart`, `portfolio_reset_card.dart`, `ai_asset_analysis_card.dart`, `ai_market_briefing_card.dart`, `ai_report_loading.dart`; `lib/core/widgets/app_shell_header.dart` e `app_shell_sidebar.dart`, só com M-01; a história `moldura`.
- **Requisitos:** "Página com as margens do sistema", "Aviso de falta de conexão" (a ligação nas telas), "Texto da IA com limite de leitura", "Falha ao atualizar mantém a análise anterior".
- **Testes:** mudam `shell_command_keyboard_test.dart`, `shell_chrome_identity_test.dart`, `shell_semantics_test.dart`, `missing_page_test.dart`, `admin_panel_and_personal_actions_test.dart` e os de `test/features/ai_import_export/`. Nasce `cume_moldura_test.dart`.
- **É a única onda de área que escreve em `lib/app` e, com M-01, em `lib/core/widgets/app_shell*`.**

- [x] 15.1 Margem do cabeçalho igual à da página em toda largura, e divisor pelo componente (TM-21, TM-22). **Depende de M-01.**
- [x] 15.2 Texto da IA em `CntReadingWidth` (TM-32).
- [x] 15.3 Falha ao atualizar a análise mantém a anterior, marcada como dado antigo (TM-31).
- [x] 15.4 Barra de comandos: campo e textos do sistema. **O nome de ocultar valores depende de V-03.**
- [x] 15.5 Arquivos da carteira e Administração: lacunas TM de componente, estados e vocabulário. O tamanho do diálogo de Arquivos segue D-04 do inventário (vira constante do componente, com os 920 por 740 de hoje).
- [x] 15.6 Remover as duas telas técnicas sem rota. **Depende de G-13.**
- [x] 15.7 História e `cume_moldura_test.dart` ativo: aviso de conexão em todas as rotas, cabeçalho alinhado em 768, 1200 e 1439.

## Onda 15b. Fundamentos, segunda passada

Depois do PR 110. Fecha as tarefas que as ondas de área não podiam fechar por dependerem de `lib/core`, e aplica as respostas R-01 a R-09 de `decisoes.md`, seção 6. São três frentes em paralelo, cada uma com seus arquivos. O que uma frente precisar em arquivo de outra vira achado em `achados/onda-15b-<frente>.md`.

- **Requisitos:** os mesmos das ondas de origem. Nenhuma regra de negócio, rota, schema ou cálculo muda.
- **Imagens de referência:** são do CI Linux. Nenhuma frente regrava imagem no Windows: cada uma lista as histórias cuja imagem muda, e as imagens vêm do artefato `golden-diff` do CI.

### Frente A, núcleo

- **Arquivos:** `lib/core/widgets/**` e `lib/core/theme/**` (menos `cnt_offline_notice.dart`, da frente B), `lib/core/utils/**`, `lib/app/cnt_command_bar.dart`, `lib/features/risk_cerrado/presentation/**`, as histórias e os testes desses componentes, `test/features/layout/cume_moldura_test.dart`.

- [x] 15b.1 Travessão no lugar de "N/D" e "s/d" em `CntChartFrame`, `CntDividendLadder`, `CntDriftChart`, `CntMarketData`, `CntTreemap` e `CntFundamentalsBarChart` (V-09). Fecha 1.5.
- [x] 15b.2 "Dívida líquida" com as mesmas casas dos outros quadros do Raio-X. Com 15b.1, fecha 4.5.
- [x] 15b.3 `CntCorrelationMatrix`: sem célula em foco, a frase só aparece com `CntReadings` (RI-12). Fecha 7.5.
- [x] 15b.4 `CntPageScaffold`: rodapé preso opcional (RI-27), com história e imagens. A soma das metas de Risco e metas passa a usar o rodapé (D4). Fecha 7.6. As ações das notas (RI-18) ficam para 16.6.
- [x] 15b.5 `cnt_income_stairs.dart`: `CntMotion` no lugar de `Curves.easeOut` e `Curves.easeInOut` (DS-43). Fecha 13.5.
- [x] 15b.6 `CntSearchField`: variante sem borda, com o papel `command` de `CntTextStyles` (TM-25), com história e imagens. A barra de comandos volta ao campo liso (R-08).
- [x] 15b.7 `cume_moldura_test.dart`: aviso de conexão em todas as rotas, com tudo integrado. Fecha 15.7.
- [x] 15b.17 `CntFireProjectionChart` com `isMasked`: não escreve o ano da chegada nem desenha a meta (R-02). O componente está em `cnt_analytical_charts.dart`. A tela trocou `_MaskedProjection` pelo componente depois da junção (R-13).

### Frente B, estado da carteira

- **Arquivos:** `lib/shared/portfolio/**` (menos `portfolio_filters.dart`, da frente C), `lib/features/portfolio/presentation/bloc/**`, `lib/core/widgets/cnt_offline_notice.dart`, os avisos de dado antigo em Meus ativos, Extrato, Proventos e Travessia, e os testes desses arquivos. A tela da Independência é da frente C: o que ela precisar para mostrar a hora vira achado.

- [x] 15b.8 O estado da carteira guarda a hora da última leitura que deu certo, e o aviso de dado antigo mostra essa hora (PE-13, VG-16). Hoje só existe a hora das cotações.
- [x] 15b.9 Sem conexão e com leitura falha, aparece um aviso só, com uma nova tentativa (VG-17, R-02).
- [x] 15b.10 "Salvando…" preso em Produtos sem código (R-02): primeiro um teste do bloc que reproduz o defeito descrito em `achados/onda-5.md`. Se o teste não reproduzir, a tarefa fecha com o teste e a anotação, sem mudar o bloc.
- [x] 15b.11 "Metas de alocação salvas." passa a "Metas salvas" (D7, R-03).

### Frente C, telas

- **Arquivos:** `lib/features/auth/presentation/**`, `lib/features/explore_fire_tax/presentation/**` (e o serviço de domínio novo de 15b.16), `lib/features/assets/**`, `lib/features/market_news/presentation/**`, `lib/shared/portfolio/portfolio_filters.dart`, e os testes desses arquivos.

- [x] 15b.12 Boas-vindas não aparecem com movimento reduzido (R-04): volta `&& !reduceMotion` a `greet`, em `auth_login_gate.dart`, e o teste.
- [x] 15b.13 DY e valor de mercado com duas casas na lista, nos fundos, nos filtros e no comparador do Explorar (R-06).
- [x] 15b.14 Detalhe da posição no Raio-X: colunas por `CntStatStrip.itemMax`, como no painel de Meus ativos (R-07).
- [x] 15b.15 Velas do Mercado: altura mínima de 540 com RSI ou MACD ligados, 460 sem (R-09).
- [x] 15b.16 Projeção e Magic Number da Independência saem do `build` (R-02, regra 7 de `AGENTS.md`). O resultado não muda: um teste compara os números antes e depois.
- [x] 15b.18 Textos (R-03): "neste aparelho" em `account_preference_status.dart`; "Ativo" no menu Ordenar de Meus ativos (`position_insights.dart`); "Data-com" no filtro do calendário (`portfolio_filters.dart`).

## Onda 16. Fechamento

Só depois de as ondas 2 a 15 e a 15b estarem na `main`.

- **Arquivos:** `lib/core/widgets/cnt_page_scaffold.dart`, `lib/core/theme/cnt_tokens.dart`, `lib/widgetbook/token_tables.dart`, `openspec/contracts/design-tokens.json`, todas as chamadas com `fill: true`, `docs/design-system/*.md`, `AGENTS.md`, `.agents/rules/03` e `07`, `openspec/flutter-overrides.md`.
- **Requisitos:** "Largura total da área útil", "Telas conferidas em seis larguras", "Literais fora do tema a zero".

- [x] 16.1 Conferir que toda tela com rota tem `cume_<área>_test.dart` ativo e que nenhuma chamada de `CntPageScaffold` ficou sem `fill: true`.
- [x] 16.2 Largura total passa a ser o único comportamento: sai o parâmetro `fill`, sai `CntSize.contentMax` do tema e de `token_tables.dart`. **Depende de G-08.**
- [x] 16.3 Republicar o contrato com `flutter test tool/design/publish_tokens.dart`, com a versão maior incrementada, e atualizar a versão citada em `AGENTS.md`.
- [x] 16.4 Documentos: `tokens.md` (sem `contentMax`), `padroes.md` (exceções aprovadas), `componentes.md`, `pendencias.md` (o que esta mudança fechou e o que abriu) e `flutter-overrides.md` (o que o responsável decidiu em M-01 a M-13).
- [x] 16.5 Medir de novo os quadros na Web em 2560 nas cinco telas principais e comparar com 1.14.
- [x] 16.6 Acrescentar a esta mudança os `MODIFIED` aprovados em E-01 a E-05 e em V-01, com o texto completo de cada requisito, e validar com `openspec validate cume-todas-as-telas --strict`.
- [x] 16.7 Conferência do responsável nas capturas de 2560 de todas as telas. Depois, arquivar. **Em 30/12/2026 o responsável autorizou o merge e o arquivamento antes desta conferência. Ela continua aberta: as 635 capturas estão na galeria "Capturas do Cume em 2560", e o que ela achar entra em mudança nova.** **Conferida pelo responsável em 30/12/2026, depois do arquivamento: as capturas estão corretas.**
- [x] 16.8 Pré-carregador da Web com a tipografia da marca: `web/index.html` escreve a assinatura em Bricolage Grotesque e o estado em IBM Plex Sans, pelos arquivos de `assets/fonts`, com as medidas de `pageTitle` e `label`.

## Achados

As ondas anotam aqui o que faltou no sistema e ficou para um PR de fundamentos.

### Onda 1, 29/12/2026

Para as ondas de área:

- **Valor e indicadores na mesma linha (G-02 c):** não há componente. "Primeira dobra", no catálogo, mostra a composição. Se três telas a repetirem, ela vira componente num PR de fundamentos.
- **Limite por item:** `CntStatStrip.itemMax`, 392, o mesmo da coluna lateral.
- **Coluna lateral com texto acima de 130%:** desce, mas só com `fill: true`, para nenhuma tela de hoje mudar (VG-10).
- **Título de seção em área estreita:** `minInlineWidth` é opcional. Sem ele vale a regra de hoje, 840.
- **Telas sem `CntPageScaffold`:** põem `CntOfflineNotice` num `CntNoticeSliver`. O aviso não aparece em nenhuma tela até a onda dela.
- **Período do extrato e paginador (PE-22, PE-23):** os componentes estão prontos. A tela passa a usá-los na onda 6.
- **Foco em "Mais colunas" (AT-15):** o foco só existe quando a tela passa `onMore`.

Vocabulário para o responsável conferir:

- As ajudas de ROIC, margem líquida, dívida líquida/EBITDA, liquidez corrente, desvio da meta, ocultar valores e queda máxima por mês foram escritas aqui.
- `CntTerm.distanciaDoPico` passa a dizer "Do topo" (V-04). O nome no código não mudou. Com os títulos de grupo da Tabela sem maiúsculas, o travessão em `CntSmallMultiples` e a espera da busca de 350 para 300 ms (G-10), é o que muda nas telas já nesta onda.
- "N/D" continua em `CntChartFrame`, `CntDividendLadder`, `CntDriftChart`, `CntMarketData` e `CntTreemap`. A tarefa 1.5 citava só `CntSmallMultiples`, e V-09 vale para todos.

Dívida que os verificadores passaram a mostrar:

- `material_check.cjs` lê agora `lib/app` e `lib/widgetbook` e achou controles do Material que já existiam: 7 em `lib/app` e 37 no catálogo. O inventário foi regravado uma vez, maior, com eles. Os de `lib/app` (barra de comandos, `missing_page.dart`, `foundation_overview_page.dart`) cabem na onda 15.

Testes pendentes por área (1.12):

- O CI recusa teste pulado (`tool/contracts/check-reports.cjs`). Em vez de `skip`, `cumePending` confere que a área ainda não tem tela no catálogo e falha quando ela entra sem `testCume`. Um teste verde de `cumePending` não quer dizer tela conferida.

Imagens de referência:

- Cada componente tem uma só prancha. Variante nova muda a imagem que já existe, ao contrário do que o texto da onda previa. Mudaram nove pranchas: `CntActionBar`, `CntDataGrid`, `CntLoadFailure`, `CntMetricGrid`, `CntPageScaffold`, `CntPager`, `CntSectionCard`, `CntSmallMultiples` e `CntStatStrip`. As outras têm o mesmo desenho da base, comparadas no Windows.
