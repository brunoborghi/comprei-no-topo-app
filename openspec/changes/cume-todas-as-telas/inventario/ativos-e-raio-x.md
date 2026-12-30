# Inventário e lacunas: Meus ativos, Tabela, Raio-X e Registro

Abreviações de caminho: `P` = `lib/features/assets/presentation/pages/assets_page.dart`; `W/` = `lib/features/assets/presentation/widgets/`; `DS/` = `lib/core/widgets/`.

Nenhuma tela desta área tem história no Widgetbook nem imagem em `test/golden`: há só componentes. As telas aparecem em roteiros de captura (`test/widgetbook/onda10_bancada_capture.dart`, `onda10_raiox_capture.dart`, `onda10_topo_capture.dart`, `onda8_ocultos_capture.dart`) e em PNGs de `openspec/changes/archive/2026-12-28-ds-cume/evidencias/`. A coluna "Imagem/história" diz "captura" quando existe esse roteiro.

## Superfícies

| Superfície | Rota | Arquivo | Componentes Cnt | Imagem/história | Categoria A |
| :-- | :-- | :-- | :-- | :-- | :-- |
| 1. Meus ativos (moldura e abas) | `/ativos` (`/assets` redireciona) | `P` | CntUnderlineTabs, PortfolioFilters, CntDivider, CntRefreshMark | captura | Sim (página e abas) |
| 2. Topo: valor, alocação, pregão | `/ativos` | `W/asset_perspectives.dart:101-287` | CntMetric, CntAmount, CntStatStrip, CntSummitMetric, CntFreshness, CntAllocationBar, CntSplitBar, CntDelta, CntEqualHeightRow | captura | Sim (topo da carteira) |
| 3. Aba "Por classe" | `/ativos` | `W/asset_class_row.dart` | CntPressable, CntDisclosureBody, CntAmount, CntDelta | captura | Sim (abas) |
| 4. Aba "Lista", linha larga e compacta | `/ativos` | `P:743-1031` | CntTableHeader, CntDataRow, CntAssetCell, CntRecord | captura | Sim (abas) |
| 5. Detalhe aberto da posição | `/ativos` | `W/asset_perspectives.dart:338-463` | CntDisclosureBody, CntDelta | não | Não |
| 6. Menu Ordenar | `/ativos` | `P` | CntFilterMenu | não | Não |
| 7. Painel de filtros | `/ativos` | `lib/shared/portfolio/portfolio_filters.dart` | PortfolioFilters | prévia `portfolio_filter_preview.dart` | Não |
| 8. Guia "Como começar sua carteira" | `/ativos` | `W/asset_perspectives.dart:160` | CntEmptyPortfolioState.showGuide | não | Não |
| 9. Carregando | `/ativos` | `P:491`, `P:773-801` | esqueletos | não | Não |
| 10. Carteira vazia | `/ativos` | `P:312` | CntEmptyPortfolioState.start | componente | Não |
| 11. Carteira encerrada | `/ativos` | `P:310` | CntClosedPortfolioState | não | Não |
| 12. Falha de leitura | `/ativos` | `P:306` | PortfolioReadFailure | não | Não |
| 13. Dado antigo | `/ativos` | `P:548`, `P:590` | PortfolioReadFailure(stale) | não | Não |
| 14. Filtro sem resultado | `/ativos` | `P:465-473` | CntEmptyState | não | Não |
| 15. Parcial: sem preço, sem custo, sincronizando | `/ativos` | `P:893-896`, `P:1001` | CntDataRow | não | Não |
| 16. Valores ocultos em Meus ativos | `/ativos` | `P`, `W/asset_perspectives.dart` | CntAmount, CntMaskedValue | captura | Sim (máscara) |
| 17. Tabela (a partir de 1200) | `/ativos` | `W/assets_bench.dart` | CntDataGrid | captura | Sim |
| 18. Popover Colunas | `/ativos` | `W/assets_bench.dart:893-947` | popover, caixas de seleção | não | Sim (Tabela) |
| 19. Popover Atalhos | `/ativos` | `W/assets_bench.dart:618-658` | popover | não | Sim (Tabela) |
| 20. Tabela: esqueleto e vazio | `/ativos` | `W/assets_bench.dart` | CntDataGrid, CntEmptyState | não | Sim (Tabela) |
| 21. Painel ao lado (a partir de 1440) | `/ativos` | `W/assets_bench.dart:801-890` | SecurityRaioXPane | captura | Sim |
| 22. Raio-X em painel lateral (a partir de 768) | sem rota própria | `W/open_portfolio_position.dart`, `W/security_raiox_pane_layout.dart` | painel `lg`, CntCardSurface, CntMetric, CntStatStrip | captura | Sim (ordem por visão) |
| 23. Raio-X em página cheia (abaixo de 768) | MaterialPageRoute | `W/open_portfolio_position.dart:24` | CntBreadcrumbs | captura | Sim (ordem por visão) |
| 24. Raio-X como consulta de mercado (`marketOnly`) | aberto por Explorar | `W/security_raiox_pane_layout.dart:86-93` | os mesmos | teste, sem imagem | Sim (ordem por visão) |
| 25. Ações do ativo e menu | Raio-X | `W/security_raiox_pane_layout.dart:153-218` | CntButton, CntActionMenu | captura | Não |
| 26. Minha posição (listado; renda fixa e Tesouro) | Raio-X | `W/security_raiox_pane_position.dart` | CntStatStrip, CntMetric, CntAmount | captura | Não |
| 27. Aba Técnica | Raio-X | `W/position_price_view.dart`, `position_candles.dart`, `position_summit.dart`, `purchase_crossings.dart` | CntPeriodReturns, CntReturnsTable, CntDistribution, CntSummitChart | captura | Sim (ordem) |
| 28. Aba Fundamentos | Raio-X | `W/security_raiox_pane_business.dart`, `_valuation.dart`, `_checklist.dart` | CntRangeBar, CntSmallMultiples, CntSectionCard | captura | Sim (ordem) |
| 29. DRE, Balanço, Caixa, Qualidade, Documentos | Raio-X | `W/cvm_financials_section.dart` | sub-abas, CntStatStrip, CntDataTable | captura parcial | Não |
| 30. Análise por IA | Raio-X | `AssetAnalysisBuilder` (`lib/app/portfolio_scope.dart`) | ver área de IA | não | Não |
| 31. Aba Proventos | Raio-X | `W/security_raiox_pane_income.dart` | CntSectionCard, CntRecord | não | Sim (ordem) |
| 32. Aba Movimentações | Raio-X | `W/security_raiox_pane_income.dart` | CntSectionCard, CntRecord | não | Sim (ordem) |
| 33. Raio-X: perfil carregando, perfil com falha, sem velas, sem mês fechado | Raio-X | `W/security_raiox_pane_layout.dart:105-114`, `position_candles.dart:121-140`, `position_price_view.dart:203-209` | CntNotice, CntPending, CntEmptyState | não | Não |
| 34. Raio-X com valores ocultos | Raio-X | `W/security_raiox_pane_income.dart:22-31`, `_layout.dart:28-35` | CntEmptyState.masked | captura | Sim (máscara) |
| 35. Painel "Configurar curva" / "Informar saldo" | painel `sm` | `W/security_raiox_pane_valuation_editor.dart` | showCntRightDrawer, CntNumberField | não | Não |
| 36. Registro: Bolsa e cripto | diálogo a partir de 768, folha abaixo | `W/quick_composer_sheet*.dart`, `composer_summary.dart` | showCntAdaptivePanel, CntCombobox, CntNumberField, CntDateField | não | Não |
| 37. Registro: Previdência e outros | o mesmo | `W/quick_composer_sheet_custom.dart` | CntTextField, CntNumberField | não | Não |
| 38. Registro: revisão da venda | o mesmo | `W/quick_composer_sheet_layout.dart` | CntStepHeading | não | Não |
| 39. Registro: "Descartar alterações?" | diálogo | `W/quick_composer_sheet.dart` | CntActionDialog | não | Não |
| 40. Registro: registrando, falha, resultado incerto, conta alterada | o mesmo | `W/quick_composer_sheet_layout.dart` | CntNotice, CntButton(loading) | não | Não |
| 41. Aviso de registro com "Desfazer" e primeiro registro | sobre a tela | `lib/app/app.dart:308-366` | cntSnackBar, showCntMoment | componente | Não |
| 42. Produtos sem código | painel `md` | `W/custom_products_overlay.dart` | CntSectionCard, CntTextField, CntAreaSkeleton, CntEmptyState | não | Não |

O Raio-X também é aberto por Explorar (`explore_page.dart:200`), Proventos e Extrato (`dividends_ledger_page_details.dart:132`) e Travessia (`lib/app/journey_asset.dart:71`). O Registro é aberto ainda por Risco, FIRE, Mercado, Travessia, busca rápida e cabeçalho.

## Lacunas

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
| :-- | :-- | :-- | :-- | :-- | :-- | :-- |
| AT-01 | Topo | hierarquia | TELA | `W/asset_perspectives.dart:127-130`, `243-271`: três cards de mesmo peso, valor dentro de um deles | Prancha Ativos e `padroes.md` 1.2: valor solto no topo, alocação e pregão como apoio | Tirar o valor do card; alocação e pregão descem um nível. Papel tipográfico: decisão D4 |
| AT-02 | Dado antigo | hierarquia | TELA | No computador o aviso vem depois do resumo (`P:584-597`); no celular, antes (`P:548`) | `padroes.md` 1.2: aviso antes do conteúdo | Mesma posição nas duas larguras, antes do valor |
| AT-03 | Topo carregando | estados | TELA | `W/asset_perspectives.dart:175`: `if (d == null) return balance;`. O `loading` da alocação (`:163-165`) nunca aparece | Esqueleto com a forma do conteúdo, sem salto | Desenhar as três áreas em esqueleto |
| AT-04 | Topo sem pregão | estados | TELA | `W/asset_perspectives.dart:199-203`: card inteiro só com uma frase | Ausência explicada sem ocupar o lugar de um bloco | Frase curta junto da alocação, sem card próprio |
| AT-05 | Por classe | responsivo | TELA | `W/asset_class_row.dart:71`, `93`, `149-180`: título "% da carteira" à direita, número à esquerda, após a barra | Título alinhado ao valor. Defeito conhecido em `pendencias.md` | Alinhar título e número pela mesma borda |
| AT-06 | Por classe | hierarquia | TELA | Colunas da classe (`W/asset_class_row.dart:70-74`) e das posições (`W/asset_perspectives.dart:601-613`) são grades diferentes | Prancha Ativos: classe e posição na mesma grade | Uma só definição de colunas para as duas linhas |
| AT-07 | Por classe | componente | TELA | `W/asset_class_row.dart:117-121`, `184-197`: linha e ponto de cor montados à mão | Linha do catálogo e `CntSize.dot` | Usar CntDataRow e o tamanho do tema |
| AT-08 | Detalhe da posição | componente | TELA | `W/asset_perspectives.dart:363`, `404`: `'R$ •••••'` escrito e lido por `contains('•')` | CntAmount e CntMaskedValue, com semântica de "valor oculto" | Trocar pelo componente |
| AT-09 | Meus ativos | vocabulario | TELA | `AppFormatters` em `W/asset_perspectives.dart:295-297`, `465`, `486`; "p.p." montado à mão em `:56-57`; hora "às 15h00" em `:67-71` | CntFormat e CntDelta.points; `padroes.md` 4.1 pede "14:02" | Usar CntFormat e o formato de hora do guia |
| AT-10 | Meus ativos e Tabela | token | TELA | Limiares sem nome: `P:436`, `938-940`, `962`, `968`, `992`; `W/asset_perspectives.dart:154`, `236`, `267`, `529`, `591-593`, `604-609`; `W/asset_class_row.dart:52`, `181`; `W/assets_bench.dart:564` | `padroes.md` 10: valor único vira constante com nome | Constantes nomeadas no arquivo, sem mudar o número |
| AT-11 | Meus ativos | responsivo | TELA | `P:281`, `589`: respiro fixo `x6`/`x4` | Densidade compacta muda o respiro (`cntDensity.sectionGap`) | Ler o respiro da densidade |
| AT-12 | Maior alta e maior queda | a11y | TELA | `W/asset_perspectives.dart:181`: altura mínima `controlSm` (32) | Alvo de 44 | Aumentar a área de toque sem mudar o desenho |
| AT-13 | Meus ativos em janela baixa | a11y | TELA | Rolagens dentro da rolagem: `.40` em `P:585-588`, `.24` em `P:590-596`, `.64` em `P:653-665` | Texto a 200% sem conteúdo preso em faixa estreita | Rolagem única da página quando a altura não basta |
| AT-14 | Tabela | vocabulario | DS | `DS/cnt_data_grid.dart:478` e `W/assets_bench.dart:918`: maiúsculas forçadas nos grupos | `padroes.md` 4.2: sem maiúsculas forçadas | Texto como escrito, no componente e no popover |
| AT-15 | Tabela | a11y | DS | `DS/cnt_data_grid.dart:433-447`: "Mais N colunas" é GestureDetector, sem foco nem papel de botão | Todo controle com foco, nome e papel | CntPressable ou botão do catálogo |
| AT-16 | Tabela | vocabulario | TELA | `lib/features/assets/domain/services/bench_positions.dart:30`: "Do topo"; CntTerm.distanciaDoPico diz "Do pico" | Um nome por medida, com ajuda | Depende de D6. As medidas são diferentes: uma mensal, outra diária |
| AT-17 | Raio-X | hierarquia | TELA | `W/security_raiox_pane_layout.dart:70-121`: tudo dentro de um card, inclusive o preço | Pranchas RaioPreco e RaioNegocio: cabeçalho sem card | Cabeçalho direto sobre o painel; ganha 32 px no celular e no painel de 480 |
| AT-18 | Raio-X com falha | hierarquia | TELA | `W/security_raiox_pane_layout.dart:105-114`: aviso depois da posição | Aviso antes do conteúdo que ele afeta | Subir para logo abaixo do cabeçalho |
| AT-19 | Minha posição | responsivo | DS | `DS/cnt_stat_strip.dart:29-33`: só n, 2 ou 1 colunas. Com 7 indicadores e mínimo 240 (`W/security_raiox_pane_position.dart:99`) dá 4 linhas até no painel de 960 | Prancha: posição em grade de 3 colunas (`repeat(3, 1fr)`) | O componente passa a aceitar 3 e 4 colunas quando couber |
| AT-20 | Raio-X carregando | estados | TELA | `W/security_raiox_pane_layout.dart:229-237`: `pending` recebido e nunca lido; preço vira travessão e os selos surgem depois | Carregando é diferente de sem dado | Esqueleto no preço, na faixa e nos selos |
| AT-21 | Raio-X com valores ocultos | estados | TELA | `W/security_raiox_pane_layout.dart:28-35` e `_business.dart:21-26`: checklist, nota e análise por IA somem sem aviso. Usam preço público e percentuais | Regra da Categoria A: a máscara cobre só dinheiro e quantidade | Mostrar os blocos. Ver D7 |
| AT-22 | Movimentações e proventos do ativo com valores ocultos | estados | TELA | `W/security_raiox_pane_income.dart:22-31`: tudo vira "Histórico oculto" | `padroes.md` 2: a estrutura fica, com máscara nos valores | Ver D7: os testes de hoje fixam esse comportamento |
| AT-23 | Velas | estados | TELA | `W/position_candles.dart:129-140`: falha e ausência dão o mesmo "Sem velas deste ativo" | Falha com nova tentativa, distinta de vazio | CntLoadFailure na falha; vazio só quando o mercado respondeu sem preços |
| AT-24 | Consulta de mercado, aba Técnica | estados | TELA | `W/position_price_view.dart:184-196`: sem `hasLiveChart` e com `marketOnly`, a coluna fica sem filhos | Nenhuma aba em branco | Estado de indisponível com o motivo |
| AT-25 | Velas | responsivo | TELA | `W/position_candles.dart:122`, `127`: altura fixa `heightWide` (320) | `CntChartTheme.heightFor` por largura e escala do texto | Usar `heightFor`, no gráfico e no esqueleto |
| AT-26 | Raio-X longo | responsivo | TELA | Abas dentro da rolagem (`W/security_raiox_pane_body.dart:149`, `_layout.dart:129`); "Registrar" no fluxo do topo (`_layout.dart:86`, `153-218`) | `padroes.md` 1.3: abas presas; `telas.md` regra 6: ação ao alcance do polegar | Prender as abas no topo; no celular, "Registrar" em barra inferior |
| AT-27 | Troca de visão | movimento | TELA | `W/security_raiox_pane_body.dart:81-101`: AnimatedSwitcher próprio | CntLensFade | Usar o componente |
| AT-28 | Movimentações | componente | TELA | `W/security_raiox_pane_income.dart:43-45`: contagem escrita no título, já presente na aba | `CntSectionCard.count` | Usar `count` ou deixar só na aba |
| AT-29 | Risco do ativo | vocabulario | TELA | `W/position_price_view.dart:167`: "Drawdown máximo"; existe CntTerm.quedaMaxima | Um nome por medida, com ajuda | Depende de D6: a ajuda fala em dias e a conta é mensal |
| AT-30 | Minha posição | vocabulario | TELA | `W/security_raiox_pane_position.dart:157-205`: Resultado, % da carteira e YoC sem CntTerm | Termo com ajuda (`resultadoSobreCusto`, `rendimentoSobreCusto` já existem) | Usar os termos existentes, após conferir se a conta é a mesma |
| AT-31 | Qualidade | vocabulario | DS | `W/cvm_financials_section.dart:196-208`: ROIC, Margem líquida, Dívida líquida/EBITDA e Liquidez corrente não têm entrada em `lib/core/copy/cnt_terms.dart`; ROE tem (`retornoPatrimonio`) e não é usado | Termo com ajuda | Criar os quatro termos; a redação é do responsável |
| AT-32 | Gráficos de cinco anos | vocabulario | DS | `DS/cnt_small_multiples.dart:143`: "N/D" | Travessão (`CntFormat.missing`) | Trocar no componente |
| AT-33 | Preço-teto | vocabulario | TELA | `W/security_raiox_pane_valuation.dart:85-94`: sem a ressalva | Prancha RaioNegocio: diz que é conta de referência, não recomendação | Acrescentar a frase da prancha |
| AT-34 | Registro | componente | TELA | `W/quick_composer_sheet.dart:76-94`: `Dialog` do Material e caixa à mão; altura 780 em `:91`; `_sideWidth` 260 em `_layout.dart:4` | CntDialog. `material_check.cjs` não cobre `Dialog` | Usar a superfície do catálogo e nomear as medidas |
| AT-35 | Registro | componente | TELA | `W/quick_composer_sheet_standard.dart:159-167`: "Usar preço atual" abaixo do campo | `telas.md` 5: ação dentro do campo | Usar `suffix` do CntNumberField, se couber em 320 px |
| AT-36 | Registrando | estados | TELA | `W/quick_composer_sheet_layout.dart:325-330`: só "Registrando…" | `padroes.md` 2: linha de andamento após 4 s | Acrescentar a linha |
| AT-37 | Registro | vocabulario | TELA | `W/quick_composer_sheet_standard.dart:193`: "Total da operação (BRL)" | Moeda pelo símbolo, sem código | "Total da operação", com R$ no campo |
| AT-38 | Previdência e Produtos sem código | componente | TELA | `W/quick_composer_sheet_custom.dart:166-178`; `W/custom_products_overlay.dart:67-70`, `270-283`: taxa em CntTextField com conversão manual | CntNumberField em percentual, já usado no editor de curva | Trocar o campo |
| AT-39 | Produtos sem código | estados | TELA | `W/custom_products_overlay.dart:331-344`: só carregando ou vazio; numa falha de leitura diz "Nenhum produto cadastrado" | Falha nunca se passa por vazio | Estado de falha com nova tentativa |
| AT-40 | Produtos sem código | a11y | TELA | `W/custom_products_overlay.dart:311-314`: Salvar desabilitado sem motivo; `:282`: erro enquanto digita | `padroes.md` 3: validar ao sair do campo, focar o primeiro erro | Botão ativo, validação e foco, como no Registro |
| AT-41 | Todas | estados | DS | Sem história nem imagem de tela em `lib/widgetbook/stories` e `test/golden` | `padroes.md` 7: grupo Telas | História e imagens clara e escura das telas principais e dos seus estados |

Contagem por classe: estados 10, vocabulario 9, componente 6, hierarquia 5, responsivo 5, a11y 4, token 1, movimento 1, largura 1 (AT-42, abaixo). Origem: DS 6, TELA 36. Total 42, com AT-42.

## Largura acima de 1440

| # | Superfície | Classe | Origem (DS/TELA) | Evidência | O que a referência pede | Correção proposta |
| :-- | :-- | :-- | :-- | :-- | :-- | :-- |
| AT-42 | Detalhe da posição | largura | TELA | `W/asset_perspectives.dart:429-440`: duas colunas em qualquer largura; rótulo e valor se afastam | 100% da área útil sem perder a ligação entre rótulo e valor | Mais colunas em tela larga; número e limiar em D8 |

- **Meus ativos.** Já ocupa 100%: não usa `CntPageScaffold`, só `marginFor` (`P:276-284`). Retirar `CntSize.contentMax` não a afeta.
  - Estica bem: apoio do topo, colunas da lista (a sobra é dividida acima de 1530, `W/asset_perspectives.dart:592-600`) e linhas de classe.
  - Precisa refluir: o detalhe da posição (AT-42).
  - Conferir na imagem: a coluna do nome, que cresce, contra a barra de peso (128) e o minigráfico (44), que são fixos. AT-06 fica mais visível em 1920 e 2560.
- **Tabela.** A grade divide a sobra entre as colunas (`_leadingMax` 360). O painel ao lado é fixo em 480: em 2560 a tabela cresce e o Raio-X não. É Categoria A, ver D2.
- **Raio-X em painel.** Metade da janela, com teto de 960. Em 1920 chega ao teto; em 2560 ocupa 37%. O teto protege os gráficos. Ver D3. A prancha mostra página em duas colunas, mas `telas.md` 4 decide pelo painel.
- **Registro.** Diálogo de 580 ou 888. Não deve esticar: é formulário.
- **Produtos sem código e editor de curva.** Painéis `md` e `sm`: seguem a regra de largura dos painéis.

## Arquivos que a onda tocaria

**Fundamentos (onda 1)**
- `lib/core/widgets/cnt_stat_strip.dart` (AT-19), `lib/core/widgets/cnt_data_grid.dart` (AT-14, AT-15), `lib/core/widgets/cnt_small_multiples.dart` (AT-32), `lib/core/copy/cnt_terms.dart` (AT-31).
- `lib/widgetbook/stories/` e `test/golden/` desses componentes e das telas (AT-41).
- `CntStatStrip` e `CntDataGrid` são usados por outras áreas: as imagens delas podem mudar.

**Onda da área**
- `lib/features/assets/presentation/pages/assets_page.dart`
- `lib/features/assets/presentation/widgets/`: `asset_perspectives.dart`, `asset_class_row.dart`, `assets_bench.dart`, `security_raiox_pane_layout.dart`, `_body.dart`, `_position.dart`, `_business.dart`, `_valuation.dart`, `_income.dart`, `position_price_view.dart`, `position_candles.dart`, `cvm_financials_section.dart`, `quick_composer_sheet.dart`, `_layout.dart`, `_standard.dart`, `_custom.dart`, `custom_products_overlay.dart`
- `lib/features/assets/domain/services/bench_positions.dart`: só rótulo, se D6 pedir.

**Testes a conferir**
- `test/features/assets/`: `assets_bench_test`, `assets_pricing_filter_test`, `asset_order_journey_test`, `bench_positions_test`, `security_raiox_lens_test`, `security_raiox_bff_profiles_test`, `cvm_financials_race_test`, `presentation/position_summit_test`, `presentation/purchase_crossings_test`
- `test/features/layout/`: `kpi_list_alignment_test`, `news_selic_raiox_drawer_test`
- `test/features/`: `format/pt_br_portfolio_format_test`, `portfolio/empty_wallet_actions_test`, `portfolio_assets_dividends_depth_test`, `privacy/personal_figures_mask_test`, `review_lists_market_insights_test`, `risk_cerrado/risk_journey_test`, `ux_phase_1_command_transfer_test`, `ux_phase_1_surfaces_test`, `ux_portfolio_wave_test`
- `test/app/`: `journey_links_test`, `journey_next_steps_test`
- `security_raiox_lens_test.dart:300-303` e `security_raiox_bff_profiles_test.dart:354` exigem "Histórico oculto": mudam só se D7 aprovar.

**Como dividir em paralelo.** Três frentes sem arquivo em comum: Meus ativos e Tabela; Raio-X; Registro e Produtos.

**Especificação a corrigir.** `openspec/specs/assets-and-custom-curves/spec.md` ainda descreve drawer de `460px`, percentuais mascarados e abas antigas. O código e a Categoria A valem: a mudança deve trazer esses requisitos como MODIFIED.

## Decisões do responsável

- **D1. Topo sobre a Tabela (Categoria A).** Hoje os três cards ficam acima da Tabela (`P:598-603`); a prancha Bancada vai direto à barra. Opções: manter, reduzir a uma linha, omitir. Recomendação: reduzir a uma linha com o valor.
- **D2. Painel ao lado acima de 1440 (Categoria A).** Hoje 480 fixo. Opções: manter, ou crescer com a janela. Recomendação: crescer; a medida é sua.
- **D3. Teto de 960 do Raio-X em painel.** Opções: manter, subir em telas largas. Recomendação: manter.
- **D4. Papel do valor principal.** `telas.md` 3 diz `kpi`; `padroes.md` diz `hero`, um por tela. Recomendação: `hero`.
- **D5. "Por classe" ao abrir (aba de Categoria A).** Hoje fechadas; a prancha mostra abertas. Opções: fechadas, todas abertas, só a maior aberta. Recomendação: manter fechadas.
- **D6. Nomes da queda.** "Do topo" ou "Do pico"; "Drawdown máximo" ou "Queda máxima". As contas mensais não batem com a ajuda atual, que fala em dias. Recomendação: "Do topo" e "Queda máxima", com ajuda própria para a conta mensal, sem mudar cálculo.
- **D7. Raio-X com valores ocultos (Categoria A).** Opções: manter como está; mostrar checklist e nota; também mostrar a lista de movimentações com máscara. Recomendação: a terceira, que segue a regra já escrita.
- **D8. Detalhe da posição em tela larga.** Quantas colunas e a partir de que largura. Nenhuma referência define. Recomendação: decidir vendo a imagem em 1920 e 2560.

## Não verificado

- O app não foi executado: nada foi visto em 1920 ou 2560. As contas de largura vêm da leitura do código.
- Os prints enviados pelo responsável não chegaram a esta tarefa.
- Aparelho real, leitor de tela, contraste medido e texto a 200%: não testados.
- `lib/shared/portfolio/portfolio_filters.dart` foi lido só em parte.
- Aviso de sem conexão: não foi encontrado nos arquivos desta área; não foi seguido até a moldura do app.
- Se `suffix` do CntNumberField aceita uma ação com alvo de 44 (AT-35).
- Se a conta de YoC e Resultado é a mesma descrita em `cnt_terms.dart` (AT-30).
- `node tool/design/literals_check.cjs` não separa por arquivo: não se sabe quantos dos literais restantes são desta área.
- Taxas fixas em texto (CDI 13,15% e IPCA 4,50%, `W/custom_products_overlay.dart:295`): podem estar vencidas. É conteúdo, fora desta mudança.
- Já descartados por falta de dado no backend (`pendencias.md`), por isso fora das lacunas: variação do dia da carteira, P/L, P/VP e ROE na Tabela, medianas de cinco anos, payout, vencimento e valor na curva, resultado da venda antes de registrar.
