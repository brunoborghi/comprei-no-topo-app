# Tarefas

Cada item numerado com dois níveis (1.1, 3.4) é uma tarefa. Cada bloco marcado **PR** é um PR. As decisões (D1 a D13) estão em [design.md](design.md), os achados (T, C, G, Q, F, E, M) em [auditoria.md](auditoria.md) e os valores em [tokens.md](tokens.md).

## Como executar

**Papéis.** O Fable planeja e revisa a direção. O Opus executa, um PR por sessão.

**O que cada sessão lê, nesta ordem:** `AGENTS.md`, `docs/arquitetura-e-design.md`, [proposal.md](proposal.md), [design.md](design.md), [viabilidade-flutter.md](viabilidade-flutter.md), a seção do PR neste arquivo e as especificações que ela cita. Não precisa ler o resto.

**Regras do executor**

1. Não altera valor de [tokens.md](tokens.md) nem regra de [assinatura.md](assinatura.md), [lentes.md](lentes.md), [componentes.md](componentes.md), [graficos.md](graficos.md), [telas.md](telas.md) e [padroes.md](padroes.md). Se um valor não passa no verificador, não cabe ou contradiz o código, ele para, registra em "Desvios" no fim deste arquivo e pede revisão.
2. Não muda a ordem de leitura de nenhuma tela, a não ser a reordenação por lente da onda 10. O resto pertence a `ux-experiencia-clara`.
2a. Constrói cada peça com a API indicada em [viabilidade-flutter.md](viabilidade-flutter.md). Os pintores de [prova/](prova/README.md) são a referência de técnica, reescritos sobre os tokens. Não troca de técnica sem registrar em "Desvios".
2b. Não desenha curva de nível, relevo nem montanha. O grafismo da marca é a linha e o alfinete de `cnt_pin_chart.dart`, que não muda de desenho.
3. Não toca contrato de API nem esquema do Firestore. As únicas regras de cálculo novas são as quatro da onda 10 (distância do topo, compra perto da máxima, número mágico e fases do cursor), cada uma em função pura com teste, e só depois do aceite do responsável onde a tarefa pede.
4. Mantém assinaturas públicas até a onda 9, a não ser onde a tarefa diz o contrário.
5. Cada componente novo vem com história no catálogo, imagem de referência e teste de interação e de leitor de tela.
6. Marca a tarefa aqui ao concluir.

**Pronto em cada PR**

- `flutter analyze` sem ocorrências e `flutter test` verde.
- `node tool/architecture/check.cjs` sem violações.
- Verificadores de `tool/design` verdes, a partir da onda em que cada um é criado, com o inventário igual ou menor.
- Catálogo atualizado e imagens de referência aprovadas.
- Conferência manual em 390, 768, 1200 e 1440 px, nos dois temas, em alto contraste, na densidade compacta, a 200% e com valores ocultos. Capturas em `evidencias/`.
- Nenhum quadro perdido a mais nas telas tocadas, medido na Web em modo `--profile`.

**Ordem e paralelismo**

```
0 ─ 1 ─ 2 ─ 3A ─ 3B ─ 3C ─ 3D ─┬─ 4 ───────────────┐
                               ├─ 5A ─ 5B ─ 6A ─ 6B ┼─ 8.1 … 8.9 ─ 10A … 10D ─ 9
                               └─ 7 ────────────────┘
```

As ondas 0 a 7 não tocam `features`, a não ser a ponte do TradingView, e podem andar junto com as ondas 5 e 6 de `ux-experiencia-clara`. A onda 8 só começa depois que aquela mudança for integrada e arquivada. Dentro da onda 8, os PRs são independentes entre si e podem andar em paralelo, um por área.

**Tamanho.** 27 PRs. As ondas 3, 8 e 10 concentram o trabalho. A onda 10 pode ser adiada sem prejudicar as anteriores: sem ela o sistema fica completo, com ela o produto ganha a assinatura.

## 0. Portão de direção

**PR 0.** Nada muda fora do catálogo. A fonte já foi escolhida: Bricolage Grotesque.

- [ ] 0.1 Embarcar a Bricolage Grotesque variável do repositório oficial `google/fonts` (`ofl/bricolagegrotesque`), com o `OFL.txt`. Já provado em Flutter em 27/12/2026 com esse arquivo ([prova/fonte_test.dart](prova/fonte_test.dart)): `tnum`, eixos `wght`, `wdth` e `opsz`, acentos, menos tipográfico (U+2212) e espaço fino (U+2009). Setas não existem na fonte e são desenhadas. Todo estilo de display declara `FontVariation('opsz', …)`: o Flutter não ajusta o eixo sozinho. Conferir em um Android e um iOS reais e registrar em `evidencias/medidas.md`. **Parcial:** fonte e licença embarcadas e conferidas em teste. Falta ver em um Android e um iOS reais.
- [x] 0.2 Só se o arquivo recortado da 0.3 perder `tnum`: registrar em "Desvios". O valor principal passa a IBM Plex Sans em peso 600 e a display fica só nos títulos (D3). *Não se aplica: o arquivo não foi recortado e mantém `tnum`.*
- [x] 0.3 Recortar para latim e latim estendido, manter os três eixos e medir. O arquivo inteiro tem 408 KB. Rodar `fonte_test.dart` no arquivo recortado: ele precisa passar sem mudança. Alvo: 120 KB. Se passar de 180 KB, testar a remoção do eixo `wdth`, fixando a largura em 100, e registrar. **Pendente:** sem ferramenta de recorte na máquina, o arquivo entrou inteiro. Ver "Desvios".
 *Feito em 27/12/2026 com fontTools: 238.928 bytes, ver "Desvios".*
- [x] 0.4 Criar `lib/widgetbook/direcao_cume.dart` com a história "Direção Cume", com tema local, sem tocar `CntTheme`.
- [x] 0.5 Montar nela a primeira dobra da Visão geral de [telas.md](telas.md) 1, com dados de `catalog_fixtures.dart`: valor principal, faixa de indicadores, gráfico com Topo, barra lateral nova.
- [x] 0.6 Controles: chrome do tema claro (claro e grafite) e paleta de classes (atual e nova).
- [x] 0.7 Capturar em 1440 e 390 px, nos dois temas, e anexar em `evidencias/`.
- [x] 0.8 **Decisão do responsável:** chrome do tema claro. Registrar na pergunta 2 de `design.md`. Se o chrome claro for aprovado, acrescentar ao delta de `shell-and-design-system` a alteração do requisito "Chrome grafite no tema claro", com os nomes dos cenários vigentes.

## 1. Fundamentos (BREAKING visual)

Muda valores e preserva nomes. Depois desta onda o app inteiro já tem a cor, a tipografia e os raios novos.

**PR 1A. Cor**

- [x] 1.1 Criar `cnt_palette.dart` com as 13 rampas de [tokens.md](tokens.md) 2, em constantes, com o OKLCH de origem no comentário de cada uma.
- [x] 1.2 Criar `tool/design/palette_check.dart`: conversão para OKLab, contraste da WCAG, simulação de protanopia e deuteranopia (matrizes de Machado, 2009) e as regras de [padroes.md](padroes.md) 9. Teste do próprio verificador com casos conhecidos.
- [x] 1.3 Reescrever `CntColors` com as tabelas 3.1 a 3.4. Atualizar `copyWith`, `lerp` e as quatro variantes (escuro, claro e os dois em alto contraste).
- [x] 1.4 Cores de dados: `assetClass` com ETFs e "Previdência e outros" em cinza, `benchmark` reduzido a cinco cores, as escalas `sequential`, `diverging` e `gainLoss`, e `CntChartTheme.indicators`. Rodar o verificador. Se alguma cor da tabela 4.1 não passar na implementação em Dart, registrar em "Desvios" (M8, M9, C1, C2).
- [x] 1.5 Remover `AppSemanticColors`, `heatLevels` e `tvIndicatorDotColors`. Migrar os leitores (`income_heatmap.dart`, `dividends_ledger_page_heatmap.dart`, `candlestick_chart_widget.dart`, `live_market_page_panels.dart`) (T1).
- [x] 1.6 Remover `_menuGradient`, `chromeButtonBg` e `chromeAccent`. A barra lateral fica com fundo `chrome` liso até a onda 4.

**PR 1B. Tipografia e medidas**

- [x] 1.7 Embarcar a Bricolage em `assets/fonts` com a licença e declarar em `pubspec.yaml`. Conferir se `google_fonts` ainda tem uso e remover a dependência se não tiver.
- [x] 1.8 Reescrever `CntTextStyles` com os 14 papéis de [tokens.md](tokens.md) 5, com `FontVariation` e os apelidos. Teto de 130% na escala de `hero` e `display`. Remover `app_typography.dart` e `CntTheme.monoNum` (T9).
- [x] 1.9 Criar `cnt_tokens.dart`: `CntSpace`, `CntRadius` reescalado, `CntStroke`, `CntSize`, `CntBreakpoint`, `CntLayer`, `CntOpacity`, `CntElevation` e `CntMotion` com `of(context)`.
- [x] 1.10 Reescrever `CntDensity` em tokens ([tokens.md](tokens.md) 6).
- [x] 1.11 Ajustar `_build` em `cnt_theme.dart` e `cnt_interactive_theme.dart`: anel de foco afastado, cores de hover e pressão, temas de menu, diálogo, folha, tooltip, aviso, caixa, opção e interruptor com os níveis de profundidade.
- [x] 1.12 Criar `CntFocusRing` e usá-lo em `CntPressable`. Os demais desenhos de foco migram na onda 3 (E1).

**PR 1C. Publicação e travas**

- [x] 1.13 Criar `tool/design/publish_tokens.dart` e publicar `design-tokens.json` 4.0.0 ([tokens.md](tokens.md) 13). Trocar `design_tokens_identity_test.dart` por `design_tokens_publication_test.dart` (Q3).
- [x] 1.14 Criar `tool/design/literals_check.cjs` com o inventário inicial e ligar ao CI ao lado do verificador de arquitetura.
- [x] 1.15 Atualizar `AGENTS.md` (seções 1, 2 e 4.5), `.agents/rules/03`, `05` e `06`, `openspec/antigravity/VISUAL_BLUEPRINT.md` e `docs/arquitetura-e-design.md`. Retirar `golden_toolkit` e Syncfusion desses textos (Q1, Q2). Absorve a tarefa 0.2 de `ux-experiencia-clara`.
- [x] 1.16 Atualizar `test/core/theme/*` e os testes que comparam cor ou tamanho exato. Trocar os fundos de `web/index.html`, do manifesto e dos recursos nativos de abertura para `#0E0E12` e `#F5F5F8`.
- [x] 1.17 Medir o tamanho do pacote Web antes e depois e registrar em `evidencias/medidas.md`.

## 2. Catálogo e teste de imagem

**PR 2.**

- [x] 2.1 Acrescentar `alchemist` em `dev_dependencies`. Configurar fontes e temas em `test/flutter_test_config.dart`.
- [x] 2.2 Reorganizar o catálogo em Fundamentos, Componentes, Gráficos, Padrões e Telas ([padroes.md](padroes.md) 7). Remover a árvore atrás de `CATALOG_LEGACY`.
- [x] 2.3 Páginas de Fundamentos geradas a partir do tema: cores com contraste, rampas, dados com simulação de daltonismo, tipografia, espaço, raio, profundidade, movimento.
- [x] 2.4 Controles globais: tema, densidade, escala de texto, valores ocultos, movimento reduzido e largura.
- [x] 2.5 Histórias para os 14 componentes que não têm (E11) e imagem de referência de todos os componentes existentes, como linha de base antes da onda 3.
- [x] 2.6 Criar `tool/design/catalog_check.cjs` e ligar ao CI.
- [x] 2.7 Fila própria no CI (`tool/ci/test-shards.cjs`) e instruções em `tool/contracts/README.md`. Remover `test/widgetbook/phase2_capture.dart`.

## 3. Componentes

Especificação em [componentes.md](componentes.md). Cada tarefa cria ou refina o componente, a história, a imagem e os testes. Nenhuma tela é alterada: os componentes ficam prontos para a onda 8.

**PR 3A. Ações e entrada**

- [x] 3.1 `CntButton`, `CntIconButton`, `CntSpinner` e `CntKbd`. `CntActionStyles` passa a ler os mesmos tokens, para os botões do Material ficarem iguais durante a adoção (F1).
- [x] 3.2 `CntActionLink`, `CntActionMenu` (item destrutivo, divisor, grupo, marcado), `CntActionBar` e `CntActionGroup`.
- [x] 3.3 `CntTextField`, `CntNumberField` e `CntSearchField` sobre `CntFieldWell` (F2). Testes: formatação ao sair, vírgula e ponto, setas, colar, 200%.
- [x] 3.4 `CntCombobox` com `OverlayPortal` (F11). Testes de teclado e dos três estados da lista.
- [x] 3.5 `CntSelectField`, `CntDropdown`, `CntDateField`, `CntDateRange` e o calendário.
- [x] 3.6 `CntSlider` e `CntSliderField` (F9). Conferir que o cálculo só roda em `onChangeEnd`.
- [x] 3.7 `CntCheckbox`, `CntRadio`, `CntSwitch` e `CntPreferenceSwitch`.
- [x] 3.8 `CntChoiceChips`, `CntFilterChip`, `CntFilterMenu`, `CntFilterBar` e `CntFileDrop`.
- [x] 3.9 Criar `tool/design/material_check.cjs` com o inventário inicial.

**PR 3B. Dados**

- [x] 3.10 `CntAmount`, `CntDelta` e `CntRollingNumber` em `cnt_numbers.dart`. Testes: máscara, leitor de tela, negativo, zero, ausente, valor muito grande, forma curta automática, 200%, e ausência de animação na primeira exibição.
- [x] 3.11 `CntMetric` (tom `hero`), `CntKpiCard`, `CntStatStrip` (F7) e `CntKeyValue` (F5). `CntMetricChange` delega a `CntDelta`.
- [x] 3.12 Tabela: `CntTableHeader`, `CntSortHeading`, `CntDataRow`, `CntRecord`, `CntPagedList` com `loading` e `error`, `CntPager` com reticências e variante compacta.
- [x] 3.13 `CntAssetLogo` e `CntAssetCell`.
- [x] 3.14 `CntBadge` com o mapa de estados, `CntCount`, e a retirada de `CntStatusText` (C4, F12).
- [x] 3.15 `CntProgress` (F3), `CntSplitBar` e `CntLegend`.
- [x] 3.16 `CntQuoteTile` (F6), `CntFreshness`, `CntMaskedValue` com largura estável, `CntUserAvatar` e `CntTermHelp` com popover.

**PR 3C. Superfície, retorno e marca**

- [x] 3.17 `CntCardSurface` (tons `outline` e `danger`, `onTap`, `selected`), `CntSectionCard` (`collapsible`, rodapé), `CntLinkCard`.
- [x] 3.18 `CntDisclosure` e `CntDisclosureGroup` (F4). `CntDivider` (E7).
- [x] 3.19 `CntPageScaffold` com a grade de [padroes.md](padroes.md) 1 e as regiões de estado.
- [x] 3.20 Extrair `cnt_pin_story.dart` e `cnt_pin_marks.dart` de `cnt_pin_chart.dart`, sem mudar o desenho da ilustração (teste de imagem antes e depois). `CntPin`, `CntEndDot`, `CntPinArt` (quatro variantes, três tamanhos) e `CntIcon` com o vocabulário.
- [x] 3.21 `CntNotice` (faixa lateral, título, fechar, tamanho `sm`), `CntBanner` (F8) e o aviso flutuante novo.
- [x] 3.22 `CntEmptyState` (F10) e a remontagem de `CntEmptyPortfolioState`, `CntClosedPortfolioState` e `CntPagedEmptyState` sobre ele. `CntLoadFailure` em três tamanhos.
- [x] 3.23 Esqueletos: pulso único de 1600 ms, formas por tipo, regra dos 300 ms. `CntTopProgress`.
- [x] 3.24 `CntMoment`, com o registro de "já mostrado" e o teste de execução única.

**PR 3D. Camadas e navegação**

- [x] 3.25 `showCntRightDrawer` com os três tamanhos nomeados, cabeçalho e rodapé presos, foco preso e devolvido, pergunta ao fechar com alteração (E8). Conferir `cnt_panel_interactions_test.dart`.
- [x] 3.26 `showCntDialog` e `CntActionDialog` (F13). `showCntSheet` para a folha inferior.
- [x] 3.27 `CntTooltip` e `CntPopover`.
- [x] 3.28 `CntUnderlineTabs` (indicador que desliza, contagem, desabilitada, rolagem) e `CntSegmentedTabs` (polegar que desliza). Conferir `underline_tabs_test.dart`.
- [x] 3.29 `CntStepHeading` e `CntBreadcrumbs`.
- [x] 3.30 Migrar todos os desenhos de foco restantes para `CntFocusRing` (E1). Corrigir o estado desabilitado de `CntPressable` (E2).

## 4. Moldura

**PR 4.** Especificação em [componentes.md](componentes.md) C e em [telas.md](telas.md) 16.

- [x] 4.1 Barra lateral: chrome, item ativo com barra de 2 px que desliza, rótulos de grupo, estado recolhido, cartão da conta. Lembrar o estado recolhido em `shared_preferences` (C3, E10).
- [x] 4.2 Cabeçalho: título em `pageTitle`, busca com `CntKbd`, ações em `CntIconButton`, Registrar em `CntButton`.
- [x] 4.3 Barra inferior com o traço de 2 px no item ativo. Folha "Mais" com `showCntSheet` e `CntLinkCard`.
- [x] 4.4 Barra de comandos. Remover o segundo caminho "Ir para seção".
- [x] 4.5 Entrada, boas-vindas, acesso restrito e carregador de abertura: tipografia de display e tokens. `CntPinChart` e a animação de abertura não mudam de desenho.
- [x] 4.6 Conferir `shell_chrome_identity_test.dart`, `shell_command_keyboard_test.dart`, `shell_semantics_test.dart`, `navigation_phase4_test.dart` e `mobile_foundation_test.dart`. Atualizar `openspec/specs/app-branding-and-splash`.

## 5. Gráficos: redesenho

Especificação em [graficos.md](graficos.md) 2 e 3.

**PR 5A. Gramática**

- [x] 5.1 `CntChartTheme` e a ligação de `CntChartFrame` e `cnt_chart_plot.dart`: grade, eixo à direita, linha, área, barra, vão de empilhamento (G1, G2).
- [x] 5.2 Linha de leitura acima do desenho, com `CntAmount` e `CntDelta`.
- [x] 5.3 Rótulos no fim das séries, com afastamento e a troca com a legenda (G3).
- [x] 5.4 Cursor, etiqueta de data presa ao eixo, medição de intervalo e tooltip em camada (G4).
- [x] 5.5 Hachura e padrões de área. Traços por série.
- [x] 5.6 Estados: esqueleto por tipo, vazio, um ponto, lacuna, parcial, valores ocultos (G5).
- [x] 5.7 Regras de tamanho por largura e eixo dentro da área abaixo de 420 px.
- [x] 5.8 Entrada única por recorte e `lib/core/utils/cnt_downsample.dart` com teste. Medir quadros na Web com 24, 250 e 1000 pontos.
- [x] 5.9 Resumo em frase para o leitor de tela, gerado dos dados.

**PR 5B. Cada gráfico**

- [x] 5.10 Patrimônio, com Topo, distância do topo e total investido. Testes: série plana, máximo no último ponto, menos de três pontos, lacunas, valores ocultos.
- [x] 5.11 Rentabilidade contra índices.
- [x] 5.12 Rosca, com centro, lista e marca de meta.
- [x] 5.13 Proventos por mês, por ano e comparativo.
- [x] 5.14 Indicadores comparados e a variante de série temporal.
- [x] 5.15 Projeção de independência, com faixa de cenários e ponto de chegada.
- [x] 5.16 Curva de juros, fluxo de investidores e Boletim Focus.
- [x] 5.17 `CntSparkline` e a troca de `CntMicroSparkline` e `PositionSparkline` (G6).
- [x] 5.18 Atualizar `chart_gallery.dart` com os nove conjuntos de dados de teste por gráfico e as imagens. Conferir `cnt_chart_integrity_test.dart`, `cnt_chart_interaction_test.dart` e `cnt_analytical_charts_language_test.dart`.

## 6. Gráficos: novos

Especificação em [graficos.md](graficos.md) 4. Cada um com tabela de dados, teclado, leitor de tela, máscara, esqueleto, história e imagem.

**PR 6A**

- [x] 6.1 `CntAllocationBar`, com a variante `withTarget`.
- [x] 6.2 `CntDriftChart`.
- [x] 6.3 `CntMeter`, com a variante linear.
- [x] 6.4 `CntRangeBar`.
- [x] 6.5 `CntMonthStrip`.

**PR 6B**

- [x] 6.6 `CntCorrelationMatrix`, com a frase de leitura e a variante em lista (G7, M6).
- [x] 6.7 `CntHeatGrid`.
- [x] 6.8 `CntWaterfall`.
- [x] 6.9 `CntTreemap` e `lib/core/utils/cnt_treemap_layout.dart`, com teste de proporção e de estabilidade.

## 7. TradingView no tema

**PR 7.** Especificação em [graficos.md](graficos.md) 6.

- [x] 7.1 Campo `theme` como objeto na mensagem `render`, com os valores atuais como padrão quando ausente (G8, M1).
- [x] 7.2 Ações `applyTheme` e `setIndicators`, sem recriar o gráfico (M4).
- [x] 7.3 Montar o objeto no Flutter a partir de `CntColors` e `CntChartTheme`, incluindo alto contraste, tamanho de fonte e movimento reduzido.
- [x] 7.4 Embutir a IBM Plex Mono na página por `@font-face` (M3).
- [x] 7.5 Tirar o contador da vela e o botão de restaurar escala da página (M5).
- [x] 7.6 Legenda de indicadores com as mesmas cores enviadas (M2). Teste de igualdade.
- [x] 7.7 Conferir `test/tradingview_web_lifecycle_test.dart` e os testes de contrato da ponte. Atualizar `openspec/specs/live-market-and-news-focus`.

## 8. Adoção por tela

Especificação em [telas.md](telas.md). Em cada PR: montar a composição descrita, trocar os padrões feitos à mão pelos componentes, apagar os widgets privados listados em "Sai", zerar o inventário dos três verificadores na área, desenhar os quatro estados e capturar antes e depois.

- [x] 8.1 **PR 8.1** Visão geral, Pendências e Meus ativos.
- [x] 8.3 **PR 8.3** Proventos e Extrato.
- [x] 8.4 **PR 8.4** Risco e metas.

- [x] 8.2 **PR 8.2** Raio-X e Registro.
- [x] 8.5 **PR 8.5** Mercado e Panorama de mercado.
- [x] 8.6 **PR 8.6** Explorar, Independência financeira e Imposto de Renda. Dividir `fire_simulator_page.dart` em arquivos por região.
- [x] 8.8 Decidir com o responsável a pergunta 3 (mapa de posições na Visão geral) e aplicar. Nota do planejador: as listas de altas e baixas seguem como padrão e `CntTreemap` é a segunda visão, a partir de 1040 px, com alternância na própria seção. O responsável revê depois.

- [x] 8.7 **PR 8.7** Conta, Arquivos da carteira e Administração.
- [x] 8.9 Confirmar com o responsável e remover o código sem uso ([telas.md](telas.md), fim).

## 10. Assinatura e lentes

Depois da onda 8. Especificação em [assinatura.md](assinatura.md) e [lentes.md](lentes.md). Técnica em [viabilidade-flutter.md](viabilidade-flutter.md).

**PR 10A. Topo e alfinetes.**

- [x] 10.1 Avaliar `two_dimensional_scrollables`: licença, peso no pacote Web e 250 linhas com coluna presa a 60 quadros. Registrar em `evidencias/medidas.md`. Recusado, a bancada segue sem coluna presa (pergunta 9). Medido e recusado: a rolagem vertical rápida fica entre 17 e 36 quadros.
- [x] 10.2 Escrever em [componentes.md](componentes.md) e [graficos.md](graficos.md) a ficha de cada peça de [lentes.md](lentes.md) 5, na forma das demais, e pedir revisão antes do código. Fichas escritas. A revisão do responsável vem depois.
- [x] 10.4 `lib/core/utils/cnt_high_water.dart` com os cinco testes de [assinatura.md](assinatura.md) 1.2 e o teste das fases.
- [x] 10.5 `CntSummitChart` (variantes padrão e `compact`) sobre `cnt_pin_marks.dart`. Substituir `CntWealthEvolutionChart` na Visão geral. Métrica "Distância do topo" nas três faixas. Imagens de referência: no topo, abaixo, um ponto, lacuna, valores ocultos.
- [x] 10.9 **Decisão do responsável:** regra da compra perto da máxima (pergunta 7). Sem aceite, 10.6 a 10.8 entram sem a cor rosa e sem a contagem. Nota do planejador: aprovada como proposta. A cor rosa e a contagem entram.
- [x] 10.6 Ponte do TradingView: ações `setMarkers` e `setPriceLines`, com teste de contrato. Etiqueta do Flutter sobre o marcador, com o iframe sem eventos de ponteiro enquanto aberta.
- [x] 10.7 `purchase_reading.dart` em `features/assets/domain/services`, com testes: compra no terço de cima, no limite do terço, antes do histórico, sem velas, agrupamento acima de 24.
- [x] 10.8 Alfinetes no `CntSummitChart` da posição e nas velas. Leitura de compras em `CntStatStrip`.

**PR 10B. Numerais, frase e origem.**

- [x] 10.10 As dez regras de [assinatura.md](assinatura.md) 2 em `CntAmount`, `CntDelta` e `cnt_format.dart`. Regra em `literals_check.cjs` contra "▲", "▼" e hífen como sinal de menos em texto de interface.
- [x] 10.11 `lib/core/utils/cnt_readouts.dart`: uma função por gráfico de [lentes.md](lentes.md) 6, com as três formas e teste por frase. Ligar a frase e o resumo de leitor de tela em todos os gráficos.
- [x] 10.12 `CntProvenance` e `CntMetric.withProvenance`, lendo `Indicator.status`, `source`, `period` e `published`. Teste: atual, defasado, estimado, indisponível com motivo.
- [x] 10.13 Matéria: `RoundedSuperellipseBorder` em cartão, camada e controle; realce de topo por pintor nas camadas flutuantes do tema escuro. Imagens de referência refeitas.
- [x] 10.14 Preferência "Tom descontraído" em Conta e os textos de [assinatura.md](assinatura.md) 7.

**PR 10C. Lentes.**

- [x] 10.3 **Decisão do responsável:** lente padrão (pergunta 8). **Negócio.**
- [x] 10.15 `CntLens`, `app_lens_preference.dart` e `LensCubit`, no molde da densidade. Seletor no cabeçalho, em Conta e na barra de comandos.
- [x] 10.16 `CntReturnsTable`, `CntPeriodReturns`, `CntRiskReturnScatter`, `CntContribution` e `CntDistribution`, cada um com história, imagem de referência e os estados de [graficos.md](graficos.md) 2.6.

- [x] 10.17 `CntValuationStrip`, `CntDividendLadder`, `CntPayoutBar`, `CntSmallMultiples` (cursor compartilhado por um só `ValueNotifier`) e `CntMagicNumber` com `magic_number.dart` e teste.
- [x] 10.18 Raio-X nas duas lentes ([lentes.md](lentes.md) 2), incluindo a variação de fundos imobiliários e a ausência de lente em renda fixa, Tesouro e cripto. Antes de cada bloco, conferir no modelo Dart que o campo existe; se não existir, o bloco não entra e vai para "Desvios".

- [x] 10.19 Visão geral nas duas lentes ([lentes.md](lentes.md) 3), com chave estável por bloco.

**PR 10D. Bancada.**

- [x] 10.20 `CntDataGrid` e o terceiro nível de densidade. Colunas por lente, seletor de colunas e gravação por lente.
- [x] 10.21 Teclado ([lentes.md](lentes.md) 4.2) com `Shortcuts` e `Actions`. Teste: nenhuma tecla de uma letra age com campo em foco.
- [x] 10.22 Painel lateral do Raio-X a partir de 1440 px.
- [x] 10.23 Medir quadros com 250 posições na Web e registrar.

## 9. Movimento, acabamento e aceite

**PR 9.**

- [x] 9.1 `CntRollingNumber` no patrimônio, na cotação e nos cartões de índice. Conferir que só o número reconstrói.
- [x] 9.2 Os quatro momentos de destaque, com `CntPinArt` `novoTopo` e a onda do ponto de chegada, cada um com teste de execução única.
- [x] 9.3 Vibração padronizada ([padroes.md](padroes.md) 5.3).
- [x] 9.4 Remover os apelidos de `CntTextStyles`, `CntAssetMonogram`, `CntMetricChange`, `CntMicroSparkline` e `CntCancelButton`. Zerar os inventários dos verificadores.
- [x] 9.5 Roteiro de acessibilidade por tela ([padroes.md](padroes.md) 6), em [acessibilidade.md](acessibilidade.md). A execução com leitor de tela real continua aberta, com a 9.7.
- [ ] 9.6 Medir quadros na Web e em um Android intermediário nas cinco telas principais, e o tamanho do pacote. Registrar antes e depois. **Aberta:** a Web e o pacote estão medidos ([medidas.md](evidencias/medidas.md)); falta o Android, por não haver aparelho.
- [ ] 9.7 Revisar em aparelho Android e iOS: áreas seguras, folhas, teclado aberto e gestos. **Aberta:** nenhum aparelho disponível.
- [x] 9.8 Nota de versão sobre as cores de classe, na primeira abertura.
- [ ] 9.9 Teste de reconhecimento com cinco pessoas ([padroes.md](padroes.md) 11). **Aberta:** precisa de pessoas.
- [ ] 9.10 Mover [tokens.md](tokens.md), [componentes.md](componentes.md), [graficos.md](graficos.md) e [padroes.md](padroes.md) para `docs/design-system/`. Atualizar `openspec/flutter-overrides.md`, `openspec/flutter-baseline.md` e `openspec/antigravity/reference/`. Arquivar a mudança. **Aberta:** os documentos foram copiados e atualizados; o arquivamento vem depois do merge.

## Desvios

### Onda 0 (27/12/2026)

| Tarefa | Desvio | Encaminhamento |
|---|---|---|
| 0.1 | A Bricolage não foi vista em Android e iOS reais: nenhum aparelho conectado | Fica aberta. Conferir no aceite da onda 1B ou, no mais tardar, na 9.7 |
| 0.3 | Recortado em 27/12/2026 para latim e latim estendido (U+0020–007E, U+00A0–017F e pontuação tipográfica, incluindo U+2009 e U+2212), com `tnum`, `pnum`, `case` e `locl`. Eixos reduzidos ao que os tokens usam: `wght` 400 a 800, `wdth` 96 a 100, `opsz` 12 a 96. Tamanho: 238.928 bytes (era 408.496). Sem o eixo `wdth` ficaria em 162.072 bytes, mas o `hero` perderia a largura 96 | Mantido o eixo `wdth`, acima do alvo de 120 KB e do limite de 180 KB: 77 KB a mais para preservar o desenho do valor principal. `bricolage_font_test.dart` passa; o caso do eixo `wdth` passou a medir 96, 98 e 100. Estilos com `wght` abaixo de 400 ou `wdth` abaixo de 96 não existem mais na fonte |
| 0.5 | No computador, a barra de alocação por classe ocupa o lugar do mapa de posições. O mapa usa a escala de ganho e perda, e sem a barra o controle de paleta de classes não teria o que colorir | Só na prova. A Visão geral segue [telas.md](telas.md) 1 |
| 0.5 | O gráfico da prova não tem a aba Rentabilidade nem o tooltip. A leitura acima do desenho acompanha o cursor | Só na prova. Entram na onda 5 |
| 0.5 | `catalog_fixtures.dart` não tinha série com topo no passado nem alocação. Entraram `catalogMonthlyWealth`, `catalogAllocation` e `catalogOverview` | Nenhum |

Contradições entre documentos, encontradas nesta onda e **não** resolvidas:

- **Tamanho mínimo da display.** O delta de `shell-and-design-system` ("Tipografia em duas vozes") proíbe a fonte abaixo de `20px`. [tokens.md](tokens.md) 5 usa display em `sectionTitle` com 17 (16 no celular), e [design.md](design.md) D3 fixa o mínimo em 16. A prova segue tokens. Corrigir o delta antes da 1B.
- **Máscara de valores.** [assinatura.md](assinatura.md) 2 pede um ponto por dígito e o delta pede a largura do valor original. [componentes.md](componentes.md) (`CntAmount`) pede cinco pontos fixos, para não revelar a ordem de grandeza. A prova usa os cinco pontos, a opção que protege mais. Decidir antes da onda 3. **Resolvido pelo planejador em 27/12/2026:** valem os cinco pontos fixos; assinatura.md e o delta foram corrigidos.
- **Barra inferior.** O delta "Item ativo da navegação" ainda fala em "ponto do cume" no texto, mas o cenário e D5 pedem o traço. A prova usa o traço.
- **Outros requisitos que citam o chrome grafite no claro.** "Preferências de acessibilidade no menu do usuário" e "Chrome sem linhas de separação no header", na especificação vigente, e o delta de `ux-experiencia-clara`, que também modifica "Chrome grafite no tema claro". Esta mudança precisa ser arquivada depois daquela. Atualizar os dois primeiros na onda 4.
- **Cenário acrescentado.** "Painel da marca na entrada" é novo em "Chrome grafite no tema claro". O nome do requisito e os dos cenários vigentes foram mantidos, embora agora descrevam o contrário do texto.
- **Arquivamento.** O `openspec validate` aprova a mudança, mas avisa que o arquivamento seria recusado hoje: "Temas grafite sóbrio e claro neutro" só passa a existir na especificação vigente depois que `ux-experiencia-clara` for arquivada, como [proposal.md](proposal.md) já prevê.

- **Display abaixo de 20 px.** O delta proibia a fonte de display abaixo de 20 px e [tokens.md](tokens.md) usa `sectionTitle` em 17 e 16. **Resolvido pelo planejador em 27/12/2026:** vale tokens.md; o delta passou a 16 px e inclui título de seção.
- **Trilho `elevated` sobre `canvas` no tema claro.** `#F0F0F3` sobre `#F5F5F8` quase some. **Resolvido pelo planejador:** controle segmentado e trilhos que ficam direto sobre o `canvas` ganham borda `borderSubtle` de 1 px; os valores de cor não mudam.

### Onda 1, PR 1A (27/12/2026)

**Cores abaixo do contraste, corrigidas em 27/12/2026 por autorização do planejador.** Só a luminosidade mudou, no menor passo que dá folga de 0,05. Matiz e croma foram mantidos; onde a cor sairia do sRGB, o croma caiu até caber (no máximo 0,010). A lista `_known` de `test/tool/palette_check_test.dart` ficou vazia.

| Valor | Antes | Depois | Contraste no pior par |
|---|---|---|---|
| `borderControl` claro | tinta 46% | tinta 48% | 2,87 → 3,06 |
| `dangerButtonHover` escuro (`rose` 8), com branco | `#D9485F` | `#D14059` | 4,16 → 4,58 |
| `chromeFaint` claro, sobre `chrome`. Deixa de ser igual a `textTertiary` | `#6D6E77` | `#666770` | 4,11 → 4,56 |
| `gainLoss` escuro, passo 6, com a tinta escura | `#248860` | `#288B63` | 4,37 → 4,55 |
| `green` escuro, passo 7, com branco | `#048A5E` | `#00865B` | 4,37 → 4,60 |
| `teal` escuro, passo 7, com branco | `#098777` | `#028575` | 4,43 → 4,55 |
| `amber` claro, passo 7, com branco. A tinta escura daria 4,47 | `#9A7403` | `#957000` | 4,31 → 4,57 |
| `yellow` claro, passo 7 | texto branco | texto em tinta `#0E0E12`, cor igual | 3,96 → 4,86 |
| `positive` claro (`green` 9) sobre `positiveSoft` em `chrome` | `#00764F` | `#006D49` | 4,09 → 4,58 |
| `warning` claro (`amber` 9) sobre `warningSoft` em `chrome` | `#856302` | `#795A00` | 3,98 → 4,56 |
| `info` claro (`sky` 9) sobre `infoSoft` em `chrome` | `#006C97` | `#00668E` | 4,20 → 4,56 |
| `negative` e `pin` escuros (`rose` 9) sobre `negativeSoft` em `overlay` | `#FC7182` | `#FF7686` | 4,40 → 4,56 |
| `warning` claro em alto contraste, novo em 3.4 | `#856302` | `#715400` | 3,68 → 4,56 |
| `info` claro em alto contraste, novo em 3.4 | `#006C97` | `#005E85` | 3,80 → 4,57 |

As pontas de `gainLoss` acompanham `negative` (escuro) e `positive` (claro), como antes. O passo 7 claro de `green` e `sky` continua `#00764F` e `#006C97`. O verificador passou a conferir os fundos suaves sobre todas as superfícies e sobre `chrome`, nos quatro temas, e não só sobre `card`.

As cores de classe da tabela 4.1 passam nos dois temas. O mínimo medido em Dart é de 0,098 em OKLab e de 0,064 nas duas simulações.

| Tarefa | Desvio | Encaminhamento |
|---|---|---|
| 1.2 | `palette_check.dart` não roda com `dart run`: o tema usa `Color`, que depende do motor do Flutter. O arquivo tem a conta e as regras em Dart puro, e o teste lê o tema. Comando: `flutter test test/tool/palette_check_test.dart`, que já faz parte do conjunto do CI | Feito na 1.13: `flutter test tool/design/publish_tokens.dart` |
| 1.1, 1.3 | O OKLCH de cada comentário foi calculado a partir do valor em sRGB. `CntColors.dark` e `light` passaram de `const` a `static final`, porque leem as rampas | Nenhum |
| 1.3 | `textOnPrimary` não existia. `primaryButtonFg`, `accent` e `sidebar` continuam como apelidos de leitura | Remover na onda 9 |
| 1.3 | O painel da marca na entrada, as boas-vindas e `CntPinChart` leem `CntColors.graphite`, para continuarem grafite no tema claro. O desenho não mudou, só o violeta e o rosa da paleta nova | Usar o mesmo recurso em `CntPinArt` sobre a moldura |
| 1.4 | Os cinco índices sem cor própria usam `textSecondary` e se distinguem só pelo traço, que já existia. Nos seletores de índice eles aparecem com a mesma cor | O traço na legenda entra na 5.3 |
| 1.4 | `CntChartTheme` só tem indicadores e tinta. O restante da seção 12 de tokens.md fica para a 5.1. O ponto de Volume na legenda usa a cor de alta, sem transparência | Onda 5 |
| 1.5 | A tarefa cita quatro leitores. Foram migrados também os outros seis de `AppSemanticColors` e os sete de `assetClassColors`, que mostravam as cores do tema escuro no tema claro | Nenhum |
| 1.5 | O mapa de proventos passou de cinco níveis com limites próprios para os sete passos de `sequential`, em faixas iguais | Nenhum |
| 1.6 | A contagem de alertas na barra lateral usa `chromeText`, porque o verde não alcança 4,5:1 na moldura clara. O item ativo tem só o fundo suave | A barra de 2 px entra na 4.1 |

`design-tokens.json` publica as cores novas desde a 1.13.

Conferência visual parcial: só a moldura e a entrada, por captura de teste em 390 e 1440 px, nos dois temas. Faltam 768 e 1200 px, alto contraste, densidade compacta, 200%, valores ocultos e a medida de quadros em `--profile`.

### Onda 1, PR 1B (27/12/2026)

| Tarefa | Desvio | Encaminhamento |
|---|---|---|
| 1.7 | `google_fonts` só era usado em testes e em `widgetbook/main.dart`. Saiu do projeto | Nenhum |
| 1.8 | `monoNum` e `AppTypography.mono` tinham 49 usos, e não 2. Foram trocados pelo tamanho: 12 → `caption`, 13 → `labelStrong`, 14 a 16 → `bodyStrong`, 18 e 22 → `kpiSm`. Por isso o PR toca importação, Raio-X, produtos próprios, metas, mercado e IR | Nenhum |
| 1.8 | `caption` passou a `textTertiary`, que tem 4,45:1 sobre `elevated` no claro. Nos textos auxiliares sobre `elevated` do detalhe do ativo, da busca do registro, do comparador e do FIRE, a cor é `textSecondary` | **Resolvido pelo planejador em 27/12/2026:** `textSecondary` em todo `caption` e texto em `textTertiary` sobre `elevated`. Regra em tokens.md 5 e padroes.md 6 |
| 1.8 | A entrada mantém os tamanhos 32, 38 e 54, e as boas-vindas 30 e 42, por `display.atSize` | 4.5 |
| 1.8 | Textos que leem `Theme.of(context).textTheme` (importação, análise por IA, auditoria de retornos, velas) continuam nos tamanhos do Material, em Plex. Já era assim | Migrar com cada tela, ondas 6 a 8 |
| 1.8 | O título do cabeçalho no celular usa altura de linha 1,08: duas linhas de 22 px não cabem em 56 px com a altura do token | 4.2 |
| 1.9 | `CntRadius.compact`, `smallCorners` e `fields` ficaram como apelidos. Os métodos de `CntElevation` recebem `CntColors` | Remover os apelidos na onda 9 |
| 1.9 | `layout.radii` de `design-tokens.json` já foi atualizado, porque `design_tokens_identity_test.dart` compara os raios. O restante continua antigo | Feito na 1.13 |
| 1.10 | `CntMetric` e a altura dos botões ainda não leem a densidade nova. O texto dos botões continua em 14 e a altura em 44 | 3.1 e 3.11 |
| 1.11 | O tooltip usa raio `control`, de componentes.md. A seção 7 de tokens.md diz `panel` | **Resolvido pelo planejador em 27/12/2026:** vale `control`; a seção 7 de tokens.md foi corrigida |
| 1.11 | Não há token de pressão para o botão de perigo. Hover e pressão usam `dangerButtonHover` | **Resolvido pelo planejador em 27/12/2026:** criado `dangerButtonPressed`, 0,05 em luminosidade abaixo do hover. Com branco: 5,66 no escuro e 8,90 no claro. No claro o croma caiu de 0,192 para 0,172, para caber no sRGB |
| 1.11 | Caixa, opção e interruptor mantêm a borda de foco de 2 px no próprio desenho, sem afastamento | 3.7 |
| 1.11 | O brilho no topo das camadas flutuantes no escuro não foi feito. O seletor de data recorta a própria sombra. Diálogos e painéis montados à mão ainda usam `card` | 10.13 e onda 3 |
| 1.12 | O anel fica fora do controle e é cortado por listas e áreas com recorte. `CntPressable` tem `focusInset`, que o desenha por dentro; já vale para cantos retos, abas e linhas de tabela. Botões do Material dentro de áreas recortadas ainda podem perder parte do anel | Onda 3 |
| 1.12 | O anel só aparece com teclado (`FocusHighlightMode.traditional`), e não ao focar por toque | Nenhum |

A prova da onda 0 lê os estilos reais, e as dez capturas de `evidencias/` foram refeitas.

Testes ajustados por mudança intencional: cor do botão de perigo, foco por anel, cor do tooltip, 11 px permitido só na tecla de atalho, altura do título de seção no celular (limite de 80 para 85 px) e altura da janela em `review_lists_market_insights_test.dart` (2400 para 2800 px, porque as 39 linhas ficaram mais altas).

Conferência visual parcial, por captura de teste: a prova e parte do catálogo, em 390 e 1200 ou 1440 px, nos dois temas. Não foram vistos as telas reais, 768 px, alto contraste, densidade compacta, valores ocultos nem aparelhos Android e iOS. A medida de quadros em `--profile` não foi feita.

### Onda 1, PR 1C (27/12/2026)

| Tarefa | Desvio | Encaminhamento |
|---|---|---|
| Decisões | O tooltip passou a `control` só na seção 7 de tokens.md. A seção 12 de tokens.md e graficos.md ainda pedem `panel` no tooltip dos gráficos | **Resolvido pelo planejador em 27/12/2026:** o tooltip de gráfico também usa `control`. Corrigidos tokens.md 12, graficos.md e a tabela de design.md |
| 1.13 | `identity` ganhou o arquivo, o tamanho e os eixos da fonte. `elevation` traz a ordem das camadas e `size`, a fração do painel lateral. Os blocos `accessibility`, `brand` e `layout` da versão 3 saíram, como pede a seção 13 | Nenhum |
| 1.13 | `chart` só tem as duas tintas, porque o restante de `CntChartTheme` ainda não existe. `data.assetClass` e `data.benchmark` não trazem traço nem padrão de área | 5.1: acrescentar em `publish_tokens.dart` e publicar |
| 1.14 | Inventário inicial, em todo o `lib` fora do tema: 99 `fontSize:`, 82 raios, 25 durações, 20 cores, 110 transparências, 162 `EdgeInsets` e 264 `SizedBox` fora da escala, 243 `Icon` com tamanho numérico, nenhuma seta em texto e 10 hifens como sinal de menos. O total inclui `lib/widgetbook`. A contagem difere da de padroes.md 9, que é anterior aos PRs 1A e 1B | Zerar nas ondas 3 a 9 |
| 1.14 | O verificador falha também quando o inventário diminui sem ser regravado, como o de arquitetura. `--update` aceita mover código entre arquivos, mas recusa aumento no total de uma regra | PRs em paralelo que mexam no mesmo arquivo podem ter conflito em `literals-baseline.json`: juntar e rodar `--update` |
| 1.14 | O hífen que `NumberFormat` produz em valores negativos não aparece no código e não é contado | 3.10, em `CntFormat` |
| 1.15 | A regra 06 mandava ler o protótipo React antes de cada tela, contra a seção 1 de `AGENTS.md`. Passou a pedir a página Flutter, a especificação e o catálogo | Nenhum |
| 1.15 | Fora da lista da tarefa e sem mudança: as regras 07 e 08, os roteiros de `.agents/workflows` e as cópias em `openspec/antigravity` ainda citam Syncfusion e `GoogleFonts`. A seção 4.6 de `AGENTS.md` diz que o painel lateral tem 460 px; o código usa metade da janela, de 560 a 960 | **Resolvido pelo planejador em 27/12/2026:** vale o código. `AGENTS.md` 4.6 corrigido. As regras 07 e 08, os roteiros e as cópias em `openspec/antigravity` não citam mais Syncfusion nem o protótipo. `sync-openspec` e `reconcile-flutter-changes` ficaram como aposentados. As cópias voltaram a ser idênticas às originais. `reference/cnt_analytical_charts.dart` continua com o código antigo, marcado como histórico em `AGENTS.md`, e sai na 9.10 |
| 1.15 | telas.md e componentes.md não citam 460 px. Mas componentes.md G define o painel em `narrow` 440, `standard` 560 e `wide` 720, com teto de 50% da janela e piso de 440, e telas.md usa `standard` e `wide`. O código abre com metade da janela, de 560 a 960, e trata a largura pedida como mínimo | **Aberto:** dizer, antes da 3.25, se os três tamanhos ficam como mínimos ou saem |
| 1.16 | A abertura nativa usa `#0E0E12` nos dois modos do Android, como antes, e também no iOS, que era branco: o tema do app não segue o do sistema e o padrão é o escuro. `#F5F5F8` vale na Web, quando o tema claro está salvo | Conferir em aparelhos na 9.7 |
| 1.17 | O pacote Web cresceu 251.974 bytes sem compressão e 142.412 com gzip. O alvo de padroes.md 11 é "até +150 KB" e não diz qual das medidas vale | **Resolvido pelo planejador em 27/12/2026:** a medida é com gzip. Escrito em padroes.md 11. O pacote passa |

Não foi feita conferência visual nesta parte: a única mudança no app é a cor de pressão do botão de perigo e o fundo da abertura.

### Onda 2, PR 2 (28/12/2026)

| Tarefa | Desvio | Encaminhamento |
|---|---|---|
| 2.1 | As fontes do produto são carregadas em todos os testes, e não só nos de imagem. Uma expectativa mudou em `ux_income_risk_wave_test.dart`: com a fonte real, o rótulo do mês cabe no eixo e aparece duas vezes. `alchemist` não compila para o Chrome, então a configuração usa import condicional | Nenhum |
| 2.1 | `tradingview_web_lifecycle_test.dart` compila, mas não carrega no Chrome desta máquina. A falha é a mesma sem o `flutter_test_config.dart` | Conferir na fila de integração do CI |
| 2.2 | A prova "Direção Cume" é a página Padrões, Primeira dobra. As páginas de Ícones e de Marca em Fundamentos, citadas em padroes.md 7, não estão na tarefa 2.3 e dependem de componentes futuros. `CntPinChart` e `CntBrandMark` estão em Componentes, Marca | Acrescentar com a 3.20 e com `CntPinArt` |
| 2.3 | A conta do verificador de paleta e os nomes dos tokens foram para `lib/widgetbook/palette_math.dart` e `token_tables.dart`. Os arquivos de `tool/design` os reexportam | Token novo entra em `token_tables.dart` |
| 2.5 | Uma prancha por componente, em dois temas e na densidade confortável: 77 histórias e 154 imagens, 2,4 MB em disco. padroes.md 8 pede quatro temas e duas densidades. Alto contraste, densidade compacta, valores ocultos e texto a 200% têm teste de renderização, sem imagem | Ampliar só se a revisão sentir falta |
| 2.5 | Hover, pressão e foco não aparecem nas pranchas: dependem de interação | Avaliar com os componentes novos da onda 3 |
| 2.5 | Os gráficos têm os estados normal, um ponto e vazio, e valores ocultos onde se aplica. As composições de Telas estão no catálogo, sem imagem de referência | 5.18 para os nove conjuntos. Telas, com a migração de cada uma |
| 2.5 | Peças que só existem juntas dividem uma prancha, pelo campo `covers`: a moldura (barra lateral, cabeçalho e barra inferior), a ajuda de termos, os esqueletos e a linha de lista | Nenhum |
| 2.5 | O nome da imagem repete o componente (`dados/cnt_metric/cnt_metric_claro.png`), porque as diferenças de um teste que falha vão todas para uma pasta só | Nenhum |
| 2.5 | As referências foram geradas no Windows. viabilidade-flutter.md 7 pede geração só no Linux do CI, que não está disponível aqui | **Aberto:** a primeira execução do CI confirma. Se houver diferença, versionar as imagens do artefato `golden-diff` |
| 2.6 | Nove peças sem desenho próprio estão na lista de exceções do verificador, cada uma com o motivo | Nenhum |

A imagem de base registra defeitos atuais, que não foram corrigidos aqui: o hífen como sinal de menos em `CntInvestorFlowChart` (3.10), a máscara com três pontos nos gráficos em vez de cinco e a ilustração de montanha em `CntSummitPanel`.

Conferência visual: todas as pranchas com texto real em um dos dois temas, as oito páginas de Fundamentos a 1000 px e o catálogo compilado para a Web, no navegador, a 390 px.

### Decisões do planejador após o PR 2 (28/12/2026)

- **Painel lateral (3.25).** Vale o código: metade da janela, de 560 a 960 px, com a largura pedida como mínimo. Os três tamanhos nomeados de [componentes.md](componentes.md) G passam a ser mínimos: `sm` 560, `md` 640, `lg` 720. Corrigir o texto de componentes.md na 3.25.
- **`CntSummitPanel` (3.22).** Desenha montanhas, contra a direção da marca. Sai na 3.22: `CntEmptyPortfolioState` é remontado sobre `CntEmptyState` com `CntPinArt` `inicio`, e o arquivo `cnt_summit_panel.dart`, sua história e suas imagens são removidos.
- **Máscara nos gráficos.** Cinco pontos, como no restante. Corrigir na 3.10 (componente) e na 5.1 (gráficos).
- **Imagens de referência.** Dois temas e densidade confortável bastam como imagem. Alto contraste, compacta, valores ocultos e 200% ficam em teste de renderização, como o PR 2 deixou. [padroes.md](padroes.md) 8 passa a dizer isso.

### Onda 3, PR 3A (28/12/2026)

| Tarefa | Desvio | Encaminhamento |
|---|---|---|
| 3.1 | O alvo de 44 px dos botões do Material usa densidade −1. Uma altura mínima ou margem passada à mão pela tela perde 4 px | Some com a migração de cada tela |
| 3.1 | A largura só é reservada antes da espera quando há `loadingLabel` | Nenhum |
| 3.2, 3.5, 3.8 | Menu, seleção e filtro abrem em `PopupRoute`, e não em `OverlayPortal` (viabilidade-flutter.md 5). Mantém a barreira, o voltar do Android, o foco preso e devolvido e o aviso de camada aberta ao iframe do TradingView | Confirmar |
| 3.2 | `CntActionBar` é lida e percorrida da ação principal para o cancelar, ao contrário da regra anterior do código. `CntActionDialog` ainda recebe botões do Material | 3.26 |
| 3.3 | Com 40 px no computador, o campo fica abaixo do alvo de 44, como a especificação pede. `reserveMessage` é verdadeiro em `CntTextField` e `CntNumberField` e falso no poço e na busca | Nenhum |
| 3.4 | A lista de sugestões usa `OverlayPortal.overlayChildLayoutBuilder`, sem `CompositedTransformTarget` | Nenhum |
| 3.4 | `CntAssetCell` ainda não existe: a linha usa `leading`, `title`, `subtitle` e `trailing` | Trocar na 3.13 |
| 3.5 | `CntDateField` ganhou `onCleared`, para avisar que a data anterior deixou de valer durante a digitação | As telas que gravam precisam tratá-lo na migração |
| 3.6 | A borda do trilho sobre `canvas` é pedida pela tela, com `onCanvas` | Usar na migração |
| 3.7 | O tema do Material para caixa, opção e interruptor continua, porque um teste o confere. Nenhuma tela o usa | Remover na onda 9 |
| 3.7 | `CntTapTarget`, a área de toque de 44 px comum a caixa, opção, interruptor e chip, está nas exceções do catálogo por não ter desenho próprio | Nenhum |
| 3.8 | `CntCount`, `CntDisclosure` e `CntProgress` ainda não existem. A contagem é uma peça local de `cnt_filter_bar.dart`, o painel de filtros abre como antes e `CntFileDrop` usa `CntTopProgress` | Trocar na 3.14, 3.15 e 3.18 |
| 3.8 | O prefixo de `CntFilterMenu` ("Ordenar: Saldo") é opcional, e nenhuma tela o passa ainda. `compact` passou a esconder o prefixo, e não a reduzir a margem | Onda 8 |
| 3.8 | `CntFilterChip` removível sem `onRemove` continua removendo pelo chip inteiro, como as telas usam | Onda 8 |
| 3.8 | Com duas áreas `CntFileDrop` na mesma tela, o cursor segue a última. Cada área só recebe o que cai sobre ela | Usar uma por tela |
| 3.9 | O verificador também entrou em `ci-pr.yml`, ao lado dos outros dois | Nenhum |

As telas não foram alteradas, mas as que já usavam estes componentes mudam de aparência. Não houve conferência das telas reais, em aparelhos nem em `--profile`. O arraste de `CntFileDrop` foi conferido no catálogo compilado para a Web, com eventos simulados.

### Decisões do planejador após o PR 3A (28/12/2026)

- **Menu, seleção e filtro em `PopupRoute`.** Confirmado. O voltar do Android, o foco e o aviso de camada aberta ao iframe do TradingView pesam mais que o `OverlayPortal`. `OverlayPortal` fica só para o que não prende foco (sugestões do `CntCombobox`, tooltip, popover). Corrigir [viabilidade-flutter.md](viabilidade-flutter.md) 5 na 3.27.
- **Campo de 40 px no computador.** Confirmado: com ponteiro, 40 px atende. Em telas de toque (abaixo de 768 px ou densidade confortável no celular) a altura mínima é 48, como em [tokens.md](tokens.md) 6.
- **`CntActionBar`.** Vale a especificação: ação principal primeiro na leitura.

### Onda 3, PR 3B (28/12/2026)

| Tarefa | Desvio | Encaminhamento |
|---|---|---|
| 3.10 | A máscara tem cinco pontos na largura de cinco algarismos, como em assinatura.md 2. componentes.md pede "a largura de um valor típico", que mudaria com o valor | Confirmar |
| 3.10 | O espaço fino entre símbolo e valor só existe em `CntAmount` e `CntDelta`. `CntFormat.brl` mantém o espaço comum sem quebra, porque muitos testes e textos das telas dependem dele. `brlCompact` continua "184,2k" | 5.1 e onda 8 |
| 3.10 | Os gráficos e os textos próprios das telas ainda mostram três pontos | 5.1 e onda 8 |
| 3.10, 3.14 | Texto positivo, negativo e dos outros tons sobre o fundo suave leva 12% da tinta do texto. A cor pura ficava em 4,29:1 sobre uma linha escolhida no escuro | Nenhum |
| 3.11 | O tom `hero` é o construtor `CntMetric.hero`, e não um valor de `CntCardTone`, que também serve às superfícies | Nenhum |
| 3.11 | `valueColor` continua ao lado do novo `valueTone`, porque as telas o usam | Remover na onda 9 |
| 3.11 | O ícone de `CntMetric` só aparece no destaque. Nas telas atuais, os ícones dos outros indicadores somem | Nenhum |
| 3.12 | A primeira coluna presa na rolagem horizontal não foi feita: nenhuma tabela do componente rola na horizontal | 10.1 |
| 3.12 | O detalhe da linha que abre usa `AnimatedSize`, porque `CntDisclosure` ainda não existe | Trocar na 3.18 |
| 3.12 | `header` e `footer` de `CntPagedList` ficam presos só a partir de 768 px e com mais de 12 linhas na página. No celular o cabeçalho não aparece e o total vem depois da última linha | Usar na onda 8 |
| 3.12 | "Itens por página" usa `CntFilterMenu`, e não `CntSelectField`, que não tem o tamanho `sm` | Nenhum |
| 3.12 | A lista vazia continua em `CntPagedEmptyState`, com o texto "Nenhum resultado". `CntEmptyState` compacto ainda não existe | 3.22 |
| 3.12 | O cabeçalho de 36 px fica abaixo do alvo de 44 a partir de 768 px, como a especificação pede. No celular ele tem 44 | Nenhum |
| 3.13 | O fundo fica branco sob a imagem do logotipo, nos dois temas. Com `elevated`, os logotipos escuros e transparentes somem no tema escuro. O monograma usa `elevated` | Confirmar |
| 3.13 | `CntSuggestion` perdeu `leading` e ganhou `brandCode` e `accentColor` | Nenhum |
| 3.14 | `_AlertCount`, da moldura, e a contagem das abas não foram trocados | 4 e 3.28 |
| 3.15 | A barra sem andamento conhecido não tem o papel de barra de progresso, que exige um valor | Nenhum |
| 3.15 | `CntChartReference` continua: é usado pelos gráficos atuais | 5.3 |
| 3.16 | O ponto de `CntFreshness.live` é desenhado em `_LiveDotPainter`, e a onda para em 14 px para não cobrir o texto. A marca vai a 35 px | Trocar pelas funções da marca no PR 3C |
| 3.16 | `CntQuoteTile` recebe o minigráfico pronto em `sparkline`, porque `CntSparkline` ainda não existe | 5.17 |
| 3.16 | O balão de `CntTermHelp` é local de `cnt_term_help.dart`, com `OverlayPortal`. `showCntTermHelp`, chamado por um botão da tela, continua no painel lateral | 3.27 |
| 3.16 | "Como calculamos" não aparece: `CntTerm` não tem esse texto | Precisa de conteúdo |

As telas não foram alteradas, fora o hífen trocado pelo sinal de menos em quatro rótulos, mas as que já usavam estes componentes mudam de aparência. Não houve conferência das telas reais, em aparelhos nem em `--profile`.

### Decisões do planejador após o PR 3B (28/12/2026)

- **Máscara de valores.** Vale [assinatura.md](assinatura.md) 2: cinco pontos na largura de cinco algarismos, sempre. Corrigir o trecho "a largura de um valor típico" de [componentes.md](componentes.md) no PR 3C.
- **Fundo do logotipo.** Confirmado: branco sob a imagem nos dois temas, com borda `borderSubtle`. Os logotipos das empresas são feitos para fundo claro. O monograma segue em `elevated`. Corrigir o texto de componentes.md no PR 3C.
- **"Como calculamos" na ajuda.** `CntTerm` ganha um campo opcional com esse texto e o balão só mostra a seção quando ele existe. O conteúdo entra com a origem dos números, na onda 10 (PR 10B).
- **Commit `8d2b6ae`.** Ficou com um teste falhando, corrigido em `91d66aa`. Os dois entram juntos em qualquer revisão ou reversão.

### Onda 3, PR 3C (28/12/2026)

| Tarefa | Desvio | Encaminhamento |
|---|---|---|
| 3.17 | A seleção tem borda de 2 px e mantém o fundo `primarySoft`. A borda extra fica por fora, para o conteúdo não se mover | Nenhum |
| 3.17 | `CntSectionCard` recebe as ações num só widget. O limite de duas está na documentação, e não no tipo | Onda 8 |
| 3.18 | `gap` de `CntDivider` é o espaço total ocupado, como em `Divider`, e aceita 0. Os `Divider` das telas continuam | Ondas 8 e 9 |
| 3.19 | Nenhuma tela usa `CntPageScaffold` ainda. A coluna lateral tem 29% da largura, entre 320 e 392 px, e a página com ela não é lista preguiçosa | Conferir o desempenho na onda 8 |
| 3.20 | O traço dos ícones é o da fonte Lucide, de 2 em 24. A espessura de `CntStroke` pediria outra fonte de ícones | Confirmar |
| 3.20 | O nível do topo na arte usa 24% de `textPrimary` nos dois temas, como em componentes.md. O token `topLevel` tem 30% no claro | Confirmar |
| 3.21 | Só a Web tem aviso que interrompe a leitura. No Android e no iOS, atenção e erro usam a região viva comum, porque o Flutter não oferece outra | Nenhum |
| 3.21 | O aviso flutuante é `CntToast`, uma subclasse de `SnackBar`. Assim `cntSnackBar` mantém a assinatura e as telas não mudam. A pausa e o "um por vez" são dele | Nenhum |
| 3.21 | Com leitor de tela ligado, o aviso com ação não expira | Nenhum |
| 3.22 | componentes.md pede arte de 160 e de 72, mas `CntPinArt` tem 96, 160 e 240. `page` usa 160 e `section` usa 96 | Confirmar |
| 3.22 | A frase da falha, a hora do último dado e a espera do botão existem em `CntLoadFailure` (`cause`, `staleSince` e `retrying`), mas nenhuma tela as passa | Onda 8 |
| 3.22 | As telas com botão próprio ainda dizem "Tentar novamente". O componente diz "Tentar de novo" | Onda 8 |
| 3.22 | O guia de `CntEmptyPortfolioState` continua em `Dialog`, sem a arte | 3.26 |
| 3.23 | `elevated` sobre `canvas` no claro quase não aparece (`#F0F0F3` sobre `#F5F5F8`), e o pulso o reduz mais. Está como especificado. Acontece nas listas fora de card | Decidir a cor |
| 3.23 | Dentro de card `inset`, que já é `elevated`, o bloco usa `overlay`. Em alto contraste, usa `textSecondary` a 36% | Confirmar |
| 3.23 | Os 400 ms mínimos valem em `CntPending` e no que o usa: indicador, seção, cotação e lista paginada. As telas que trocam `CntAreaSkeleton` pelo conteúdo só têm a espera de 300 ms | Onda 8 |
| 3.23 | Com outro esqueleto à vista, o novo aparece sem esperar 300 ms, para a carga em etapas não piscar | Nenhum |
| 3.23 | tokens.md 11 fala em 4800 ms na barra do topo. O código usa um ciclo de 1500 ms, mantido porque a especificação pede o mesmo comportamento | Corrigir tokens.md |
| 3.23 | As formas de gráfico existem (`CntShapedSkeleton`), mas os gráficos ainda não as usam. Falta a grade do mapa | 5.6 |
| 3.24 | Nenhum dos quatro momentos é disparado. Quem chama `showCntMoment` passa `DevicePreferences` e um nome de evento com o titular e sem valor. Ficam os 200 últimos | Onda 8 |
| 3.16 | `CntTerm.calculation` existe sem texto, com um aviso do analisador silenciado na linha | 10B |

As telas não foram alteradas, mas as que já usavam estes componentes mudam de aparência. Não houve conferência das telas reais, em aparelhos nem em `--profile`.

### Decisões do planejador após o PR 3C (28/12/2026)

- **Cor do esqueleto.** O bloco usa sempre um degrau visível acima do fundo: `overlay` sobre `canvas` e sobre `inset`, `elevated` sobre `surface`. Vale nos dois temas. Aplicar no PR 3D e corrigir o texto de [componentes.md](componentes.md).
- **Arte do vazio.** 160 em `page` e 96 em `section`, os tamanhos que `CntPinArt` tem. Corrigir o texto no PR 3D.
- **Nível do topo na arte.** Usa o token `topLevel` (24% no escuro, 30% no claro), e não um valor fixo. Aplicar no PR 3D.
- **Traço dos ícones.** O traço da Lucide é fixo. `CntStroke` vale só para o que o app desenha (marcas, gráficos, arte).
- **Barra do topo.** Fica o ciclo de 1500 ms do código. Corrigir [tokens.md](tokens.md) 11 no PR 3D.
- **Aviso que interrompe a leitura.** Aceito: só na Web. Android e iOS usam a região viva comum.
- **Mínimo de 400 ms do esqueleto.** As telas passam a `CntPending` na onda 8, junto com "Tentar de novo" nos botões próprios.
- **Momentos.** Nenhuma tela dispara os quatro momentos ainda. Entram na onda 10 (PR 10A).

### Onda 3, PR 3D

| Tarefa | O que ficou diferente | Destino |
|---|---|---|
| 3.25 | Com `scrollBody: false`, a margem do corpo é 12. As telas que o usam trazem a própria margem | Onda 8 |
| 3.25 | `useCardSurface` continua na assinatura e não tem efeito: a camada é sempre `floating` | Onda 9 |
| 3.25 | No escuro, os cards dentro do painel ficam mais escuros que o fundo dele, porque a camada é `overlay`. É o que a rampa pede | Confirmar |
| 3.25 | Nenhuma tela passa `unsaved` nem `size`. A pergunta ao fechar só aparece quando a tela informar a alteração | Onda 8 |
| 3.25 | O realce de 1 px no topo das camadas não foi feito | 10.13 |
| 3.26 | `showCntSheet` existe, mas a folha "Mais" e o "Ir para seção" ainda usam `showModalBottomSheet` e `showDialog` | 4.3 e 4.4 |
| 3.26 | Os diálogos das telas continuam em `showDialog`, e `CntActionDialog` ainda aceita um widget em `primary` | Ondas 8 e 9 |
| 3.27 | O tooltip no foco por teclado vem do tema, com `showOnFocus`, e vale também para os botões com tooltip. Pede `material_ui` 1.14, que já era a versão travada. O primeiro Esc fecha o tooltip, o segundo fecha o painel | Nenhum |
| 3.27 | `Tooltip` do Material continua na moldura e nos gráficos | Ondas 4 e 5 |
| 3.27 | O popover não é uma rota. Sobre o gráfico do TradingView, a tela precisa ligar `onOpenChanged` ao aviso do iframe. Nenhuma tela o usa ali hoje | Onda 7 |
| 3.28 | A troca para `CntFilterMenu` com mais de cinco opções é escolha da tela. O componente quebra em linhas | Onda 8 |
| 3.28 | O trilho segmentado ganha borda `borderSubtle` fora de card, onde o tom não basta | Confirmar |
| 3.28 | As setas movem o foco entre as abas, e o Tab também passa por todas | Nenhum |
| 3.29 | `CntStepHeading` e `CntBreadcrumbs` não são usados em nenhuma tela | Onda 8 |
| 3.30 | Os campos, a caixa, a opção e o interruptor do Material mantêm o foco do tema. A barra de comandos desenha o próprio | Ondas 9 e 4 |
| 3.30 | `CntPressable` esmaece só com `enabled: false`. Com `onTap` nulo é conteúdo, e não muda. O documento da CVM sem link deixou de ser um controle desabilitado | Nenhum |
| 3.23 | `CntSunkenGround` virou `CntGround`, com três fundos. No escuro, o esqueleto sobre painel usa `elevated`, um degrau abaixo do fundo | Confirmar |

As telas não foram conferidas em aparelhos nem em `--profile`.

### Decisões do planejador após o PR 3D (28/12/2026)

- **Cards dentro do painel no escuro.** Aceito por ora: dentro de `overlay` o card lê como poço. Rever na conferência visual da onda 9.
- **Esqueleto sobre painel.** A regra é o degrau ser visível, para cima ou para baixo. `elevated` sobre `overlay` vale.
- **Trilho segmentado fora de card.** Borda `borderSubtle` confirmada, como já decidido para trilho `elevated` sobre `canvas`.
- **Mais de cinco opções no segmentado.** A troca por `CntFilterMenu` é escolha da tela, na onda 8.
- **Ondas 4, 5 a 6 e 7 em paralelo.** Cada uma numa árvore de trabalho e numa branch própria, saindo de `feat/ds-cume`. Cada onda escreve só na própria seção de desvios. Imagens de `test/golden` e inventários de `tool/design` são regravados depois da junção, nunca resolvidos à mão.

### Onda 5, PR 5A

| Tarefa | O que ficou diferente | Destino |
|---|---|---|
| 5.1 | `CntFormat.brl` e `brlCompact` continuam com espaço comum. O espaço fino entra só no número do eixo e no rótulo do fim da linha, montados na moldura. O tooltip, a legenda e a tabela seguem com espaço comum | Decidir com as telas, onda 8 |
| 5.1 | O eixo diz "R$ 60 mil", "mi", "bi" e "tri". Eram "k", "mi", "bi" e "tri" | Nenhum |
| 5.1 | A cor de uma série como texto (`labelInk`) recebe um pouco da tinta do tema quando não alcança 4,5:1. graficos.md pede a cor da série e o contraste | Confirmar |
| 5.1 | graficos.md 4.2 dá três tracejados para os cinco índices de mesma cor. Nikkei e DAX ficam com 2-4 e 8-6, que já usavam, porque o teste exige cinco tracejados distintos | Completar a tabela |
| 5.2 | O valor em destaque usa `CntAmount`, com espaço fino. Um teste de interação mudou a busca do texto, não o que verifica | Nenhum |
| 5.2 | O patrimônio continua com "Escolha um ponto do gráfico" em repouso (`readOnExplore`), porque o saldo já abre a página e os testes exigem | 5.10 |
| 5.2 | A variação desde o começo só aparece onde o gráfico pede (`change`). Hoje, só no patrimônio e sem cor, porque inclui aportes | 5B |
| 5.3 | Abaixo de 420 px não há rótulo no fim das séries. A seção 2.4 fala só do valor nessa largura e a 2.7 manda a legenda para baixo. Valeu a 2.7 | Confirmar |
| 5.3 | Com os nomes no fim das linhas, a legenda some em repouso e volta com o valor do ponto escolhido. O lugar dela fica reservado, para o desenho não se mover | Nenhum |
| 5.3 | O valor sobre a barra em foco, ou sobre até seis barras, não foi feito | 5B |
| 5.3 | `CntChartReference` ganhou `dash` e a marca da legenda: vazia quando desligada. `portfolio_return_comparison.dart` passa o tracejado, uma linha | 5.11 |
| 5.4 | O tooltip aparece só com o ponteiro. No ponto fixado ficam o cursor, a data e a leitura, como o teste de interação exige | Confirmar |
| 5.4 | "Diferença" só entra com duas séries, nenhuma de referência. "Total", só na pilha | 5B |
| 5.4 | `Tooltip` do Material saiu dos gráficos do núcleo e de `position_sparkline.dart`. As telas ainda têm outros | Onda 9 |
| 5.5 | O padrão por classe só aparece em alto contraste, na barra. A linha usa o tracejado sempre. A legenda mostra o tracejado e a hachura do previsto, mas não o padrão da classe | 5.12 |
| 5.6 | A lacuna continua "Indisponível" ou "N/D", e não "Sem dado", porque os testes de integridade exigem | Unificar o texto |
| 5.6 | A moldura não tem estado de falha: a tela mostra `CntLoadFailure` no lugar dela. `loading`, `partialFrom` e `freshness` existem, e nenhuma tela os passa | Onda 8 |
| 5.7 | As telas que passam `height` continuam com a altura delas. A regra por largura vale para quem não passa | Onda 8 |
| 5.7 | Abaixo de 420 px o eixo fica dentro da área, à esquerda. À direita, cobria o valor mais recente. O zero na base não tem número | Confirmar |
| 5.7 | Com texto acima de 125%, a variação perde o "desde" para o valor não encolher | Nenhum |
| 5.8 | A entrada roda uma vez por montagem. A Visão geral troca a chave do gráfico ao mudar o período, então ela roda de novo | Onda 8 |
| 5.8 | Os tokens `minHeight` (190 e 260) foram publicados, mas só a tabela usa o de 260. Nenhum gráfico tem altura mínima imposta | Rever os tokens |
| 5.8 | O primeiro quadro com mil pontos leva até 14 ms só de montagem (ver medição) | 10.14 |
| 5.9 | O resumo fica em `cnt_chart_text.dart`, junto dos nomes do eixo. `cnt_readouts.dart` continua sendo da 10.11 | 10.11 |

**Medição na Web (5.8).** Build `--release` com CanvasKit, Chrome sem janela, 1084 × 705, 60 Hz, NVIDIA RTX 4080 SUPER por ANGLE D3D11. Moldura de três séries com 320 de altura, escuro, duas rodadas depois de uma de aquecimento. Cada célula é mediana / percentil 95 / máximo em ms, da pior rodada.

| Pontos | Entrada, montagem | Entrada, pintura | Cursor, montagem | Cursor, pintura |
|---|---|---|---|---|
| 24 | 1,3 / 1,7 / 10,0 | 1,6 / 1,7 / 1,8 | 0,3 / 2,6 / 3,9 | 0,6 / 0,8 / 1,5 |
| 250 | 2,1 / 3,8 / 9,7 | 2,4 / 2,5 / 2,8 | 2,4 / 2,8 / 5,4 | 0,8 / 0,9 / 2,5 |
| 1000 | 4,5 / 7,9 / 14,2 | 6,5 / 6,7 / 6,8 | 2,4 / 2,8 / 5,5 | 1,3 / 1,4 / 6,5 |

A entrada manteve um quadro a cada 16,7 ms. No cursor, o intervalo médio foi de 16,7 ms em uma das seis passagens e de 22,2 ms nas outras. O trabalho por quadro não explica a diferença, e a causa não foi investigada: pode ser do roteiro de medição, que pede um quadro por vez. É uma máquina rápida. Não houve medição em celular, em `--profile` nem dentro das telas reais.

### Onda 7, PR 7

| Tarefa | O que ficou diferente | Destino |
|---|---|---|
| 7.1 | Sem `theme`, valem as cores antigas, mas não o contador e o botão, que saíram da página para todos (7.5) | Nenhum |
| 7.1 | O contrato ganhou três cores que graficos.md 6.3 pede e 6.2 não lista: `crosshairLabel`, `priceLabel` e `priceLabelText`. `indicators` leva também as chaves de `CntChartTheme` para os tons mais claros: `bollingerSoft`, `rsiUpper`, `rsiLower`, `macdUp` e `macdDown` | Acrescentar em graficos.md 6.2 |
| 7.1 | O fundo desenhado é `theme.background`, igual ao do card, e não transparente. Os separadores dos painéis são translúcidos e mostrariam o que está atrás do iframe. Antes do primeiro desenho a página é transparente | Nenhum |
| 7.1 | O texto da etiqueta do cursor é preto ou branco, escolhido pela biblioteca. Ela não aceita `textPrimary` | Nenhum |
| 7.1 | A área usa 20% no escuro e 14% no claro, como em tokens.md 12. graficos.md 6.3 diz 20% nos dois | Corrigir graficos.md |
| 7.1 | `pin` é enviado e ainda não é usado: o ponto de chegada tem a cor da série, como `CntEndDot` | 10.6 |
| 7.2 | `render` ganhou `seriesKey` (ativo, período e intervalo). Com a mesma chave, a atualização automática e a troca de tipo também mantêm o gráfico e o trecho visível. Antes, cada atualização recriava o gráfico. Sem a chave, recria | Nenhum |
| 7.2 | O período entra na chave porque 3M, 6M e 1A têm o mesmo intervalo | Nenhum |
| 7.3 | A ponte recebe `CntTvChartData`. `isDark`, `intervalSeconds` e `intervalLabel` saíram de `CntTradingViewChart`, porque o tema vem do contexto e o contador saiu da página. É uma exceção à regra 4 | Nenhum |
| 7.3 | Desenho sem cor própria segue o tema. As cores fixas de `CntTvDrawing` saíram | Nenhum |
| 7.4 | O recorte tem 104 sinais, 7 KB em WOFF. Inclui letras, porque o eixo do tempo escreve os meses e as etiquetas têm texto. viabilidade-flutter.md pede só dígitos e pontuação. O comando que o gera está na página | Nenhum |
| 7.5 | Para não perder as duas funções até a onda 8, o PR toca `live_market_page*.dart`: `CntCandleCountdown` na leitura da vela e "Restaurar escala" na faixa de controles, sem redesenhar nenhuma das duas | 8.5 |
| 7.5 | O contador conta a partir da hora UTC, como antes. Na vela semanal e fora do pregão ele não acompanha a sessão | 8.5 |
| 7.6 | O ponto da legenda tem a cor cheia. Bollinger e volume são desenhados com transparência, no mesmo tom | Nenhum |
| 7.7 | `tradingview_web_lifecycle_test.dart` passa nesta máquina por `test/support/run_tradingview_chrome.ps1`. O comando direto do CI continua sem carregar no Windows | Nenhum |
| 7.7 | O comportamento da página é conferido por `tool/charts/tv_chart_check.cjs`, num Chrome sem janela. Não está no CI | Decidir se entra em `ci-pr.yml`, ao lado do teste no Chrome |
| 7.7 | A especificação foi alterada no delta desta mudança, e não em `openspec/specs`, que muda no arquivamento | Nenhum |
| 7.7 | As regras 06, 07 e 08 de `.agents` e suas cópias citavam o contador da página e `renderCntChart`. Foram corrigidas | Nenhum |
| graficos.md 6.3 | O título dos painéis ("RSI 14"), desenhado pelo Flutter por cima, não foi feito. Nenhuma tarefa o pede, e ele precisa que a página informe a altura de cada painel | Decidir. Se ficar, 8.5 |
| 3.27 | Nenhum `CntPopover` fica sobre o gráfico hoje, então não havia `onOpenChanged` a ligar. A documentação de `disablePointerEvents` diz como fazer | 8.5 |

Não houve conferência da tela Mercado real, em aparelhos Android e iOS nem em `--profile`.

### Onda 4, PR 4

| Tarefa | O que ficou diferente | Destino |
|---|---|---|
| 4.1 | O item tem 40 px de desenho e 44 de alvo. As linhas ficam a 4 px uma da outra | Nenhum |
| 4.1 | O alerta é só um ponto, também com a barra aberta, como pede componentes.md. O número fica no rótulo do leitor de tela e na folha "Mais" | Confirmar |
| 4.1 | O apoio do cartão da conta usa `chromeMuted`. Saíram a engrenagem e o ícone de conta | Nenhum |
| 4.1 | Os rótulos de grupo usam `overline`, com 11 px no computador. A especificação vigente de acessibilidade diz que texto de interface não usa 11 px | Decidir: `overline` com 12 ou corrigir a especificação |
| 4.1 | A marca que desliza saiu das abas para `CntSlidingMark`, usado também nas duas barras | Nenhum |
| 4.2 | `CntIconButton` ganhou o tipo `primary`, para o Registrar do celular | Nenhum |
| 4.2 | No foco, os botões da moldura usam `focus`, e não `focusOnChrome`: só o de recolher fica sobre `chrome` | Nenhum |
| 4.2 | `CntButton` com `loadingLabel` mantinha o arco girando fora da vista, o tempo todo. Corrigido no componente | Nenhum |
| 4.3 | Conta e tema, no topo da folha, e as ações rápidas usam `CntButton`: não levam a outro lugar. `CntLinkCard` ganhou `selected` | Nenhum |
| 4.4 | A tecla de abrir aparece como "Enter": a IBM Plex Mono não tem o sinal ↵, e o app não busca fonte | Nenhum |
| 4.4 | A linha não mostra atalho à direita: nenhuma ação tem atalho hoje | Nenhum |
| 4.4 | Em alto contraste, a linha ativa tem o anel de foco comum | Nenhum |
| 4.4 | O texto de 17 px do campo é `CntTextStyles.command`, fora do contrato publicado | Confirmar |
| 4.4 | `showCntDialog` ganhou `safeArea`, para a tela cheia do celular | Nenhum |
| 4.4 | Sem `onOpenCommandSearch`, a busca do cabeçalho fica desabilitada. O app sempre a passa | Nenhum |
| 4.5 | O nome do produto fica em `sectionTitle`, que já é a fonte de display com peso 650. Em `display`, disputaria com o título da entrada | Confirmar |
| 4.5 | O carregador de abertura mantém os corpos 22 e 13, iguais aos da página que antecede o Flutter na Web | Nenhum |
| 4.5 | A entrada e as boas-vindas duram 2600 ms (`story`), antes 2800 e 2700. O desenho não muda | Nenhum |
| 4.5 | O acesso restrito usa `CntStateLayout`, que ganhou `detail`: `CntEmptyState` não mostra o e-mail nem a espera | Nenhum |
| 4.5 | No celular, "Acesse sua carteira" continua numa folha encostada embaixo, agora em `card` | Nenhum |
| 4.6 | Nos testes, os botões de ícone são achados por `findNamed`, porque o nome vem do texto de ajuda. O foco da busca passou a ser conferido pelas cores do tema | Nenhum |

A moldura foi conferida em imagens geradas por teste, e não em aparelhos, no navegador nem em `--profile`.

### Decisões do planejador após a junção das ondas 4, 5A e 7 (28/12/2026)

Junção feita em `feat/ds-cume`, com `flutter analyze` limpo e 2433 testes verdes, imagens incluídas.

**Onda 4**
- **`overline` de 11 px.** Vale a especificação de acessibilidade: nenhum texto de interface abaixo de 12 px. `overline` passa a 12 px em todas as larguras e a isenção do teste sai. Aplicar no PR 5B, com [tokens.md](tokens.md) corrigido.
- **Nome do produto na barra lateral.** `sectionTitle` confirmado.
- **Texto de 17 px da barra de comandos.** `command` entra no contrato publicado. Aplicar no PR 5B.
- **Alerta como ponto.** Aceito, com o número também no texto de ajuda do item.
- **"Enter" por extenso.** Aceito.

**Onda 7**
- **Fundo do gráfico.** Fica a cor do card. **Área no claro:** 14%. Corrigir [graficos.md](graficos.md) 6.2 e 6.3 na onda 9, incluindo as chaves novas do contrato.
- **Título dos painéis de indicador.** Entra na 8.5, com o contador e a restauração de escala na faixa única.
- **`tv_chart_check.cjs` no CI.** Entra na onda 9.

**PR 5A**
- **Tracejados dos índices.** Ficam os cinco do código. Corrigir a tabela 4.2 no PR 5B.
- **Abaixo de 420 px.** Legenda embaixo (2.7) e eixo à esquerda. Corrigir o texto no PR 5B.
- **"N/D", "Indisponível" e "Sem dado".** "N/D" em célula de valor, "Indisponível" em estado de fonte, "Sem dado" só no vazio do gráfico.
- **Tooltip só com ponteiro.** Aceito.
- **Entrada repetida ao trocar o período.** Corrigir na 8.1: a chave do gráfico não muda com o período.
- **Tokens `minHeight`.** O PR 5B aplica como piso em cada gráfico ou retira os que não usar.
- **Intervalo de 22 ms no cursor.** Não explicado. Medir de novo nas telas reais na onda 9.
- **PRs 6A e 6B.** Rodam em paralelo ao 5B, em árvores próprias.

### Onda 5, PR 5B

| Tarefa | O que ficou diferente | Destino |
|---|---|---|
| Tokens | Os dois `minHeight` saíram: 210, 260 e 320 por largura já fazem o papel de piso. Entraram `barMaxWidthPaired`, `comparedFill`, `bandFill` e `zoneFill` | Nenhum |
| 5.10 | O valor aparece em repouso, e `readOnExplore` saiu da moldura. Quatro testes mudaram por isso ou porque a leitura é um `CntAmount` | Nenhum |
| 5.10 | A leitura não diz há quantos dias o topo aconteceu: os pontos têm rótulo, e não data | 10.4 |
| 5.10 | Os aportes na base (`showContributions`) existem, e a tela não os passa | 8.1 |
| 5.11 | A área em degradê continua. A seção 3.2 pede nenhuma, mas a especificação em `specs/` pede o degradê também no modo Retorno % e um teste o confere | **Decidir** |
| 5.11 | O gráfico não limita a três índices nem troca o seletor da tela. A ordem de `activeBenchmarks` define com quem a leitura compara, e hoje a tela passa a ordem do enum | 8.1 |
| 5.12 | Uma só fatia abaixo de 1,5% fica com o próprio nome. "Outros" só soma duas ou mais | Confirmar |
| 5.12 | A lista (`showList`) vem desligada, porque as telas já têm a delas. Abaixo de 480 px a rosca continua: `CntAllocationBar` é do PR 6A | Onda 8 |
| 5.12 | O toque vale também 24 px para dentro do furo, porque o anel de 12 px é estreito para o dedo | Nenhum |
| 5.13 | Anunciado e estimado são uma série só, hachurada. Quando há os dois, ela se chama "Previsto" e o tooltip os separa | Nenhum |
| 5.13 | O empilhamento por classe existe (`receivedByClass`, `expectedByClass`), e a tela não o usa: o domínio não divide o mês por classe | 8.3 |
| 5.13 | A média é `averagePerMonthBrl`, o recebido dividido por doze, também no ano corrente. É o mesmo número do indicador da tela | Confirmar |
| 5.13 | O ano em andamento não mostra crescimento. A tela só conhece o anunciado, e a comparação pareceria uma queda | Confirmar |
| 5.13 | A divisão por classe saiu das barras do ano e foi para a frase da leitura | Nenhum |
| 5.14 | O comparador de Explorar mantém a regra atual: só entram ativos com rendimento e ROE. O gráfico já aceita `s/d` | 8.6 |
| 5.15 | A linha da base é toda tracejada 10-4. A seção 3.8 diz "linha cheia" numa linha e "tracejada longa" em outra | Corrigir o texto |
| 5.15 | A idade na chegada só aparece com `currentAge`, e o simulador não pergunta a idade | 8.6 |
| 5.16 | As curvas de 1 semana e de 1 mês atrás existem no gráfico, e a API não as fornece. Sem elas, continuam prefixado, juro real e inflação implícita | **Decidir** (contrato da API) |
| 5.16 | A faixa da meta de inflação existe (`target`), e a API não informa a meta | **Decidir** (contrato da API) |
| 5.16 | O acumulado do fluxo vem desligado (`showAccumulated`): ele aumenta a escala e achata as barras | Confirmar |
| 5.17 | `PositionSparkline` continua, só para escolher a série da posição. O desenho é todo de `CntSparkline` | Nenhum |
| 5.17 | Nas linhas de ativo e na faixa do mercado a largura é 44, e não 56, porque a coluna não comporta | Onda 8 |
| 5.18 | Alguns conjuntos não se aplicam e ficaram fora, em `ChartSample.of`: barras de mês e de ano não têm lacuna nem 250 pontos, e taxas públicas não se ocultam | Nenhum |
| 2.3 | O padrão entre classes vizinhas de cor parecida não foi feito. O padrão segue só no alto contraste, agora também na legenda e na rosca | Confirmar |
| 2.6 | `freshness` e `partialFrom` continuam só na moldura. Todo gráfico tem `loading`, e as telas ainda usam o esqueleto delas | Onda 8 |

No celular, o rótulo da média fica sobre as barras do fim do ano, com o fundo da superfície.

Os gráficos foram vistos em imagens com a fonte real, nos dois temas, em alto contraste e a 340 px. Não houve conferência das telas reais, no navegador, em aparelhos nem em `--profile`.

### Onda 6, PR 6A

| Tarefa | O que ficou diferente | Destino |
|---|---|---|
| 6.1 a 6.5 | Os arquivos ficam em `lib/core/widgets`, e não em `lib/core/widgets/charts/`, como pede graficos.md 4 | Decidir a pasta para os dez gráficos |
| 6.1 a 6.5 | Teclado, leitura de tela e tabela são comuns, em `cnt_chart_items.dart` (`CntChartItems` e `CntChartData`). `CntChartFrame` não serve: pede eixo de períodos | 6B pode usar |
| 6.1 a 6.5 | A legenda e o nome da faixa fazem o papel do tooltip. Só `CntMonthStrip` dentro de uma linha tem tooltip | Confirmar |
| 6.1 | Não usa `CntSplitBar`, que aceita só de duas a quatro partes, some com valores ocultos e não tem foco. Com valores ocultos, a barra e os percentuais continuam, e só o dinheiro vira cinco pontos, como em graficos.md 2.6 | Nenhum |
| 6.1 | A parte pequena é desenhada com ao menos 2 px, e não com 2%, para a barra da meta continuar comparável. Metas que somam menos de 100% deixam o fim da barra vazio | Nenhum |
| 6.1 | Sem largura para as três colunas (com a meta no celular, ou com texto a 200%), o valor e a meta passam para o lado do nome | Nenhum |
| 6.1 | O padrão por classe aparece na barra em alto contraste, mas não na legenda nem na barra fina da meta | 5.12 |
| 6.2 | A cor usa o segundo passo de cada ponta da escala `diverging`, e o último em alto contraste. O tamanho já diz a intensidade | Confirmar |
| 6.2 | Um cabeçalho diz "Abaixo da meta" e "Acima da meta". graficos.md não o pede | Confirmar |
| 6.2 | A margem compara o desvio já arredondado para uma casa: "2,0 p.p." está na margem de 2. A faixa nunca passa da metade do alcance | Nenhum |
| 6.2 | Abaixo de 480 px a barra desce para uma linha própria. Com texto a 200% no celular, o desvio fica do outro lado do eixo, e não na ponta da barra | Nenhum |
| 6.3 | As faixas são obrigatórias, e não opcionais: sem elas a própria ficha manda usar `CntProgress`. Os nomes ficam numa legenda abaixo do arco | Nenhum |
| 6.3 | Os tons das faixas são mistura de `elevated` com `textTertiary`, de 25% a 80%, sem token próprio. `elevated` puro quase some sobre o card | Criar token ou confirmar |
| 6.3 | Não há arco preenchido até o valor, que a prova tinha e a ficha não pede | Nenhum |
| 6.3 | Nota e percentual continuam com valores ocultos. Para esconder, `private: true` | Conferir por tela, onda 8 |
| 6.4 | O trilho usa `borderStrong`. A ficha não diz a cor, e `elevated` quase some | Confirmar |
| 6.4 | Com valores ocultos, a marca `private` (preço médio) sai do trilho: entre dois preços públicos, o lugar dela diria o valor. A tabela também esconde a diferença | Nenhum |
| 6.4 | O valor ou a marca fora da faixa fica na ponta, e o texto diz "acima do máximo" | Nenhum |
| 6.4, 6.5 | `inline` tira a parada de teclado e o botão da tabela, para uso dentro de uma linha ou de um card que já é um controle | Onda 8 |
| 6.5 | Não mostra valor, então não há o que mascarar. As iniciais usam `axis`, de 11 px, para caber em 128 px. Sem largura, pulam de dois em dois ou mais | Confirmar os 11 px |

Conferência visual: as cinco histórias com texto real, por captura de teste, em 800 px no escuro, 390 px no claro a 100% e a 200%, 390 px no escuro com alto contraste, densidade compacta e valores ocultos, e três delas em 1200 px no claro com os mesmos ajustes. Hover, foco e tabela só foram conferidos em teste. Não houve conferência no navegador, em aparelhos, em 768 e 1440 px nem medida de quadros.

### Onda 6, PR 6B

| Tarefa | O que ficou diferente | Destino |
|---|---|---|
| 6.6 a 6.9 | Os arquivos ficam em `lib/core/widgets`, e não em `lib/core/widgets/charts`, junto dos demais. Leitura, foco, teclado, rolagem e tabela são de `ChartCellBoard`, em `cnt_chart_cells.dart`. As contas estão em `lib/core/utils` | Corrigir graficos.md 4 |
| 6.6 a 6.9 | O tooltip só existe no mapa de posições, como a seção 4 pede. Nos outros, a leitura acima do desenho segue o ponteiro com o mesmo dado | Confirmar |
| 6.6 a 6.9 | Não há entrada animada nem medição de intervalo: a seção 2 as descreve para linha e barra no tempo | Confirmar |
| 6.6 | O coeficiente continua à vista com valores ocultos: não é dinheiro. tokens.md 4.3 diz que toda célula fica em `elevated` | Corrigir tokens.md 4.3 |
| 6.6 | Os nomes das colunas ficam embaixo do triângulo, encostados nas células. Sem o número, a célula negativa tem hachura e a legenda explica | Nenhum |
| 6.6 | A lista é escolha da tela (`layout`), e não troca sozinha pela largura | 8.4 |
| 6.7 | O número do previsto fica sobre a cor lisa, com a hachura em volta: sobre as linhas ele perderia contraste | Nenhum |
| 6.7 | Os totais somam só o realizado, como na tela atual. Mês com recebido e previsto usa a cor do recebido e um asterisco | Nenhum |
| 6.7 | A frequência e a média por mês do mapa atual não têm lugar na grade. A linha tem só uma segunda linha de texto (`detail`) | Decidir na 8.3 |
| 6.7 | O cabeçalho dos meses não fica preso na rolagem vertical | Nenhum |
| 6.8 | A lista vale abaixo de 420 px ou quando cada passo tem menos de 84 px. O total é calculado, e um total no meio é subtotal. O começo usa a cor das parcelas que somam | Nenhum |
| 6.8 | Na lista, a linha de ligação para no texto, para não o cortar | Nenhum |
| 6.9 | A área do grupo, com o nome dentro, é proporcional ao saldo. Dentro do grupo a proporção é exata. Entre grupos, o nome e os vãos tiram alguns pontos | Nenhum |
| 6.9 | Uma posição pequena sozinha não vira "Outros", e "Outros" pode ficar menor que 24 px: somar mais uma esconderia uma posição que cabe. A lista abre pelo teclado e os itens estão na tabela | Confirmar |
| 6.9 | Duas posições de saldo quase igual podem trocar de lugar de um dia para o outro | Nenhum |
| 6.9 | O texto só aparece quando o código e a variação cabem. Sem texto, a queda tem hachura | Nenhum |
| 6.9 | BDRs no tema claro (`#2C8396`) dá 4,38:1 com branco e menos com a tinta escura. No modo classe, a célula recebe de 2% em 2% a tinta do texto até 4,5:1. A legenda mantém a cor do token | Decidir se o token muda |
| 6.9 | A variação de "Outros" não é mostrada. A ponta da escala é 3% por padrão, e a tela passa outra para o mês e para 12 meses (`changeRange`) | 8.1 |
| 6.9 | O nome da classe não vai em maiúsculas: "FIIs" viraria "FIIS" | Nenhum |

Conferência visual em imagens geradas por teste com o texto real: 800 px nos dois temas, 390 px a 200% no escuro e 1200 px em alto contraste no claro, além de foco, tooltip e tabela. A densidade compacta e os valores ocultos só têm teste. Não houve conferência no navegador, em aparelhos nem em `--profile`, e as telas não foram alteradas.

### Decisões do planejador após a junção dos PRs 5B, 6A e 6B (28/12/2026)

Junção feita em `feat/ds-cume`, com `flutter analyze` limpo e 2547 testes verdes, imagens incluídas.

- **BDRs no tema claro.** Aprovado pelo responsável: o token muda. `#2C8396` passa a `#487C8E`, a cor mais próxima que dá 4,6:1 com branco e mantém a distância mínima de FIIs e de ETFs no verificador de paleta. `classFill` do mapa de posições fica como rede de segurança.
- **Pasta dos gráficos novos.** Ficam em `lib/core/widgets/`. Acertar [graficos.md](graficos.md) 4 e a pasta `charts/` na onda 9.
- **Texto de eixo de 11 px.** Vale para eixo e iniciais de mês dentro do desenho. Texto de interface segue no mínimo de 12 px.
- **Correlação com valores ocultos.** O coeficiente fica visível: não é dinheiro. Corrigir [tokens.md](tokens.md) 4.3 na onda 9.
- **"Outros" do mapa de posições e estabilidade.** Aceitos como estão, com acesso por teclado e tabela.
- **Rentabilidade.** Fica o degradê, como a especificação em `specs/` e o teste pedem. **Projeção:** base tracejada. Corrigir os textos na onda 9.
- **Ano em andamento sem crescimento, média mensal por 12, padrão de classe só em alto contraste.** Confirmados.
- **Duas bases de teclado e tabela** (`CntChartItems`, do 6A, e `ChartCellBoard`, do 6B). Unificar na onda 9.
- **8.8, mapa de posições na Visão geral.** Sem o teste de compreensão, entra como alternativa: as listas de altas e baixas seguem como padrão e o mapa é uma segunda visão a partir de 1040 px. O responsável revê depois.
- **8.9, código sem uso.** Nada é removido sem o aceite do responsável. Cada PR da onda 8 só confirma, na sua área, se os itens da lista continuam sem uso.
- **Onda 8 em quatro frentes:** 8.1 e 8.2 na pasta principal; 8.3 e 8.4, 8.5 e 8.6, e 8.7 em árvores próprias.

### Onda 8, PR 8.1

| Tela | O que ficou diferente | Destino |
|---|---|---|
| Visão geral e Meus ativos | O `CntDelta` do dia da carteira não entrou: o domínio só tem a variação do pregão por ativo | Decidir se o domínio passa a entregar |
| Visão geral | A faixa não traz "p.p. acima do CDI": o domínio não entrega a diferença pronta | Decidir se o domínio passa a entregar |
| Visão geral | O mapa mostra só o último pregão. Não há mês nem 12 meses por posição | Decidir se o domínio passa a entregar |
| Visão geral | O cartão segue com o nome "Progresso FIRE", e não "Independência": é nome protegido e coberto por teste | Confirmar |
| Visão geral | A rosca fica com `showList` desligado em Metas por classe: a lista dali é o editor de metas e já mostra peso e meta. O resto do cartão, com campos e botões antigos, fica para a 8.4 | 8.4 |
| Visão geral | O vazio usa as ações de `CntEmptyPortfolioState` (Registrar, Importar, Explorar), e não só "Registrar primeira movimentação" | Confirmar |
| Visão geral | O painel Mercado ainda é o de `market_news` | 8.5 |
| Visão geral | Com valores ocultos, a aba Rentabilidade vira vazio do tipo `masked` e o aviso de pendências some | Confirmar |
| Visão geral | A distância do topo usa o cálculo que já existia. A métrica própria é da onda 10 | 10.5 |
| Pendências | O título de cada passo é curto ("Primeiro", "Depois") e a frase fica no corpo: inteira no título, pesava mais que o nome da pendência | Corrigir telas.md 2 |
| Meus ativos | Sem `CntPageScaffold`: a lista é preguiçosa numa rolagem única, e no computador rola dentro do painel. A margem é a dele (`marginFor`) | Nenhum |
| Meus ativos | `CntAllocationBar` ganhou `compact`: legenda em linha, só com o percentual. A lista completa repetiria a tabela por classe logo abaixo | Confirmar |
| Meus ativos | Com valores ocultos, a legenda `compact` esconde o percentual, porque as linhas da tela também escondem o peso. Nas outras formas ele continua à vista, como em graficos.md. O tamanho das partes continua visível | Decidir uma regra só para peso oculto |
| Meus ativos | Maior alta e Maior queda viraram duas linhas no cartão do pregão, em vez de cartões. No celular, o topo tem só valor e barra | Confirmar |
| Meus ativos | `_PositionLaunchButton` continua, agora com `CntIconButton` e `CntButton`: registrar pela linha e devolver o foco são comportamento protegido | Corrigir telas.md 3 |
| Meus ativos | A linha de posição abre o Raio-X, e o detalhe abre por botão próprio. No celular o detalhe continua: é onde estão custo, proventos e o registro | Corrigir telas.md 3 |
| Meus ativos | No celular o saldo da linha pode sair abreviado. O valor inteiro está no detalhe | Nenhum |

### Onda 8, PR 8.7

| Tela | Desvio | O que falta |
| --- | --- | --- |
| Conta | O tema "Sistema" não entra: a preferência e o contrato só têm escuro e claro | Decidir se o contrato muda |
| Conta | O painel não usa `unsaved`: cada escolha é gravada na hora | Nenhum |
| Conta | "Sair" fica no rodapé e só existe se havia conta ao abrir o painel | Nenhum |
| Arquivos | No computador é um diálogo de até 920 por 740 px, sem fechar ao clicar fora, como antes. No celular é `showCntSheet`, e a folha agora fecha com arraste | Nenhum |
| Arquivos | Ao fechar com alguma ação alterada na revisão, há a pergunta "Descartar a revisão?". Ela é da tela, porque `unsaved` só existe na folha e no painel | Nenhum |
| Arquivos | As quatro etapas só cabem em linha a partir de 560 px, medida que cresce com o texto. Abaixo disso aparece a atual, com "Etapa 1 de 4" | Nenhum |
| Arquivos | A ação da linha é um `CntFilterMenu`, porque `CntSelectField` não tem o tamanho `sm` | Nenhum |
| Arquivos | "Duplicado" e "Conflito" passam a "Repetido" e "Com problema" na tela. As situações do domínio não mudam | Nenhum |
| Arquivos | As falhas de leitura e de gravação usam `CntStateLayout`: `CntLoadFailure` tem título fixo e uma só ação, e aqui há "Importar sem IA" e "Tentar de novo" | Nenhum |
| Arquivos | O link de exemplos só aparece com `UX_TRANSFER_EXAMPLES`, porque são dados sintéticos | Decidir se haverá exemplos para o público |
| Arquivos | `CntMoment` na conclusão não entrou | 10A |
| Arquivos | A zona de risco pede a palavra no próprio card, e não num `CntActionDialog`, para manter a ligação da frase com a prévia do servidor | Nenhum |
| Administração | As três medidas ficam em linha a partir de 840 px. Com menos, "Dados compartilhados" encolhia e desalinhava | Nenhum |
| Cards de IA | `ai_asset_analysis_card`, `ai_market_briefing_card` e `ai_report_loading` não foram tocados: `telas.md` os põe no Raio-X e no Panorama | 8.2 e 8.5 |

**Mudanças fora das pastas do PR.** `CntLinkCard` ganhou `enabled` (padrão verdadeiro). `run_tradingview_chrome.ps1` aceita outro arquivo de teste em `-Test`.

**Arquivo solto.** `transfer_journey_test.dart` entrega um arquivo pelo `onDrop` da área na tela e confere os bytes que chegam à leitura. `test/file_drop_web_test.dart` dispara um `DragEvent` com um `File` no Chrome e confere os bytes que a área entrega. O evento é criado pelo teste: o arraste com a mão, a partir do sistema, não foi conferido. O teste de Chrome não está no `ci-pr.yml`.

**Para a base.** Em `CntStatStrip` com três colunas, as do meio têm menos largura útil que as das pontas. Perto de 215 px, só elas reservam duas linhas para o rótulo e o valor desce. Pela conta das larguras, isso acontece na revisão com a janela entre cerca de 731 e 767 px e entre 801 e 861 px. Em `showCntDialog`, se o botão focado some, o foco vai para fora do diálogo e Esc deixa de fechar. Aqui um `FocusScope` resolve. Os outros diálogos não foram verificados.

Conferência visual em imagens geradas por teste, com as fontes reais, em 390, 800 e 1440 px, nos dois temas. A área de soltar só existe na Web e não aparece nelas. Não houve conferência em aparelhos.

### Onda 8, PR 8.3

| Região | O que ficou diferente | Destino |
|---|---|---|
| Mapa anual | Frequência e média por mês ficam numa seção recolhível, "Frequência e média por mês", abaixo da grade e com os mesmos ativos da página. A linha da grade só tem um segundo texto, que é a classe | Nenhum |
| Mapa anual | A escala e os totais por mês consideram todas as linhas filtradas, e não só a página: trocar de página não muda a cor de um valor | Nenhum |
| Mapa anual | No celular a grade rola na horizontal, em vez de quebrar os meses em linhas. Abre no mês corrente | Nenhum |
| Mapa anual | Ordenação e escala seguem ocultas com valores ocultos. O resumo do ano passou a aparecer, mascarado | Nenhum |
| Proventos por mês | A divisão por classe não entra: o domínio não divide o mês por classe | Depende do domínio |
| Proventos | A cobertura parcial usa `CntNotice`, e não `CntBanner`: o aviso não tem ação, e o `CntBanner` exige uma | Corrigir telas.md 6 |
| Quem mais pagou | A faixa de meses e a contagem somem com valores ocultos, como na tela anterior | Confirmar |
| Extrato | `CntDateRange` não entra: a página filtra por mês pelo endereço e o bloc não tem intervalo. O intervalo de datas continua no painel "Escolher período" | Depende do bloc |
| Extrato | `CntFilterBar` não entra: há um só filtro na página, com efeito imediato. O painel do histórico já a usa | Corrigir telas.md 7 |
| Extrato | O valor não leva sinal de entrada ou saída: o domínio não o define. Só um valor negativo fica em vermelho | Confirmar |
| Extrato | A linha de total só aparece quando os registros são todos do mesmo tipo ou todos proventos. Somar compras com aportes não tem leitura | Confirmar |
| Extrato | O cabeçalho do mês traz a contagem e o subtotal de proventos do mês inteiro. Não fica preso ao rolar, e repete no começo de cada página | Confirmar |
| Histórico | O período mantém `LedgerDateRange`, com `CntTextField`. O `CntDateRange` não avisa a tela quando a data digitada é inválida, e aqui isso bloqueia "Aplicar filtros" | Onda 9 |
| Histórico | A paginação não usa `CntPager`: a consulta é por cursor e não informa o total de páginas | Nenhum |
| Código | `DividendKpiCard` só é usado no catálogo. Ficou, por ser assinatura pública | Onda 9 |

Conferência visual em imagens geradas por teste, com fontes reais, em `evidencias/onda8/8.3/`. Os painéis de detalhe, o histórico, a conferência com o arquivo e os estados de carga e falha só têm teste. Não houve conferência no navegador nem em aparelhos.

### Onda 8, PR 8.4

| Região | O que ficou diferente | Destino |
|---|---|---|
| Metas | O formulário (`allocation_goals_card.dart`) não foi alterado aqui: é da pasta de `portfolio` e está em mudança no PR 8.1. A aba passou para a moldura e o card. Deslizante editável, soma no rodapé e `CntActionBar` dependem daquele PR. Sem ele, o topo ainda é a rosca, e não `CntAllocationBar.withTarget` | 8.1, conferir na junção |
| Metas | `AllocationGaps` saiu da aba Risco, trocado por `CntDriftChart`. A classe continua, porque a Visão geral a usa | 8.1 |
| Onde está o risco? | O medidor mostra o índice de concentração, de 0 a 10.000, nas faixas que a tela já usava (1.500 e 2.500). As duas primeiras ocupam só um quarto do arco | Confirmar |
| Quanto oscila? e Compensa? | As duas perguntas ficam numa superfície só. Em três cards, dois ficariam quase vazios ao lado do medidor | Nenhum |
| Correlação | A matriz fica sempre à vista, sem "Ver matriz". Classes sem nenhum par saem da grade e são citadas abaixo dela | Nenhum |
| Correlação | Vira lista quando a célula teria menos de 44 px | Nenhum |
| Correlação | Continua oculta com valores ocultos, como toda a composição na tela. A decisão após o 6B permite mostrá-la | Confirmar |
| Notas por ativo | A lista passou a ter páginas. As barras de peso são relativas ao maior peso, atual ou ideal | Nenhum |
| Simulações | O cálculo da duração roda ao soltar o deslizante, e não a cada passo | Nenhum |
| Núcleo | `CntTermHelp` e o toque de `CntMetric` recortavam o conteúdo com o raio de card, o que comia a primeira letra da legenda. Passaram a `CntRadius.tags` | Nenhum |

Conferência visual em imagens geradas por teste, com fontes reais, em `evidencias/onda8/8.4/`. A gaveta de amostras, a edição de notas e os estados de carga e falha só têm teste. Não houve conferência no navegador nem em aparelhos.

### Decisão do responsável: percentual com valores ocultos (28/12/2026)

- **Percentual não é dado sensível.** Com valores ocultos, a máscara cobre só dinheiro e quantidade. Peso na carteira, variação em %, desvio da meta, correlação e a faixa de meses de pagamento ficam visíveis.
- **Aplicar no acabamento da onda 8:** Meus ativos mostra o peso na legenda e nas linhas; Risco mostra a correlação; Proventos mostra a faixa de meses. Corrigir a especificação do shell, que mandava mascarar, e [tokens.md](tokens.md) 4.3.
- **Continua oculto:** o preço médio no trilho de `CntRangeBar`, porque a posição entre dois preços públicos revela o valor.

### Onda 8, PR 8.2

| Tela | Desvio | O que falta |
| --- | --- | --- |
| Raio-X | O título do painel é "Raio-X": o código e o nome ficam no cabeçalho, com o `CntAssetCell` | Nenhum |
| Raio-X | A minissérie não diz o período. O perfil entrega 12 fechamentos, e o intervalo depende da consulta | A API informar o período |
| Raio-X | Renda fixa e Tesouro não têm vencimento no domínio. A barra do tempo até o vencimento não entrou | Decidir se o contrato ganha a data |
| Raio-X | O domínio entrega um valor só, na curva ou informado. "Na curva" e "a mercado" não aparecem lado a lado | Idem |
| Raio-X | No Tesouro a ação é "Informar saldo": a curva digitada ali já não era gravada | Nenhum |
| Raio-X | "Configurar curva" ocupa o lugar de "Ver gráfico" quando o ativo não tem gráfico | Nenhum |
| Raio-X | O cartão do valor patrimonial de FII não mostra margem: o domínio só a calcula para Bazin e Graham | Nenhum |
| Raio-X | Sem ROE no perfil, o indicador sai da primeira grade das ações brasileiras. O valor aparece nos demonstrativos, logo abaixo | Nenhum |
| Raio-X | Os demonstrativos da CVM não têm total, e não há linha de total. Eles continuam dentro de "Resultados" | Nenhum |
| Raio-X | O gráfico de cinco anos usa a receita e o lucro da CVM. Ativo sem demonstrativo mostra o aviso | Nenhum |
| Raio-X | `position_reference.dart` não mudou: a lista de Meus ativos também o usa | Nenhum |
| Registro | O diálogo tem 580 px, e o resumo pede a partir de 760 px. O formulário fica em 580 e o resumo soma 260 ao lado. Com a janela abaixo de 936 px, só o total fica preso | Confirmar |
| Registro | `showCntDialog` recomenda o painel lateral para formulário com mais de três campos. Seguiu `telas.md`, que pede diálogo | Acertar o texto |
| Registro | A pergunta "Descartar alterações?" é da tela, porque `unsaved` só existe na folha e no painel | Nenhum |
| Registro | São 11 tipos de movimentação. Compra e Venda ficam à vista, e "Outros" abre um seletor com os nove restantes | Nenhum |
| Registro | A classe continua no formulário: é ela que define a moeda de um código fora da busca | Nenhum |
| Registro | Quantidade, preço, total e taxas usam `CntTextField`. `CntNumberField` corta o preço em duas casas e não aceita controlador, e o registro guarda 12,346 | Decidir na onda 9 |
| Registro | "Usar preço atual" fica abaixo do campo: dentro dele não sobraria lugar para o preço | Nenhum |
| Registro | A revisão da venda não mostra o resultado. O cálculo pelo preço médio não existe no domínio | Decidir se entra uma regra nova |
| Registro | O aviso cita a quantidade só em compra e venda. Com valores ocultos, sai "Compra de PETR4 registrada." | Nenhum |
| Produtos sem código | O painel fecha antes de abrir o registro. Com um cadastro começado, pergunta antes | Nenhum |

**Mudanças fora das pastas do PR.** `CntModalEscape` ganhou um `FocusScope` próprio. `lib/app/app.dart` monta o texto do aviso (`recordedMessage`). A prévia do resumo em `lib/widgetbook` acompanha os novos parâmetros de `ComposerSummary`.

**Esc nas camadas.** O defeito descrito pelo 8.7 se repetiu na revisão da venda: ao soltar o foco na troca de passo, Esc deixava de fechar. A correção vale para diálogo, painel e folha, com teste em `cnt_layers_test.dart`. O contorno do 8.7 pode sair.

**Colunas de `CntStatStrip`.** Com seis colunas, o painel de 960 px abreviava o saldo e cortava o custo. O Raio-X pede no mínimo 240 px por coluna no computador e fica com duas. O caso das três colunas não acontece aqui.

**Percentual com valores ocultos.** O Raio-X ainda oculta o peso, o resultado em % e os proventos em % sobre o custo. A decisão de 28/12/2026 os deixa visíveis e entrou em `feat/ds-cume` depois da base deste PR. Falta aplicar no acabamento da onda 8.

**Código sem uso.** Nenhum item da lista é usado em `lib/features/assets` nem em `lib/features/ai_import_export`.

Conferência visual em imagens geradas por teste, com as fontes reais, em 390, 800 e 1440 px, nos dois temas, e a posição do Raio-X também em 1600 e 1920 px. Não houve conferência no navegador nem em aparelhos.

### Onda 8, PR 8.6, Imposto de Renda

Pronto: cabeçalho com os anos, roteiro em três passos com estado, grade de meses com selo, cálculo do mês com `CntStatStrip`, `CntWaterfall` e sanfonas por modalidade, situação do DARF, conferência com `CntCheckbox`, `CntFilterMenu` e `CntPagedList`, resumo do PDF na página, painéis de ajustes, informes, simulação e textos nos componentes comuns, os quatro estados e as cores do PDF lidas do tema claro. A tarefa 8.6 segue aberta até a junção com Explorar e Independência.

| Região | O que ficou diferente | Destino |
|---|---|---|
| Cálculo do mês | A cascata vai das vendas à base de cálculo e o imposto fica numa frase abaixo. O imposto é a base vezes a alíquota, não uma parcela, e a alíquota não vem na apuração | Corrigir telas.md 13 |
| Cálculo do mês | Uma cascata por modalidade, com seletor. Somar modalidades não fecha: o prejuízo de uma não abate o ganho de outra | Corrigir telas.md 13 |
| Cálculo do mês | Um trecho que não fecha com os valores da API não aparece. Com prejuízo, a cascata para no resultado. Parcelas zeradas ficam de fora | Nenhum |
| Cálculo do mês | A faixa tem um quarto número, Prejuízo a compensar, que a tela já mostrava | Corrigir telas.md 13 |
| Meses | Além de Isento, DARF a pagar e Sem vendas, há DARF pago, Sem DARF, Abaixo do mínimo e A conferir, todos lidos do fechamento da API. Sem pagamento informado, o mês com guia fica como DARF a pagar | Confirmar |
| Período | Os anos além dos cinco últimos ficam num menu, Anos anteriores | Nenhum |
| Roteiro | Meses ficam feitos sem avisos e com todos os fechamentos. Bens, com todos os itens marcados e sem pendências. Resumo, com o PDF salvo. As marcas valem só enquanto a tela está aberta, como antes | Confirmar |
| Roteiro | Só o passo atual tem o botão violeta. O primeiro passo não tem ação principal | Nenhum |
| Bens e rendimentos | A caixa de conferido vale também nos anos sem calendário, onde o progresso aparecia e não podia andar | Nenhum |
| Resumo | O painel "Resumo em PDF" saiu: o conteúdo está no card do passo 3 e "Gerar PDF" age direto | Nenhum |
| Textos | O retorno de "copiado" fica no botão. O aviso flutuante apareceria atrás do painel | Corrigir telas.md 13 |
| Ajustes fiscais | Fechar com alteração pergunta antes de descartar | Nenhum |
| Campos em reais | Usam `CntTextField`, e não `CntNumberField`: o rascunho separa vazio de zero e valida o texto escrito | Onda 9 |
| Valores ocultos | As abas saíram do estado oculto: não levavam a nada | Nenhum |
| PDF | Só as cores mudaram de origem. Os literais de tamanho, raio e margem de `tax_document.dart` ficam, como telas.md 13 manda | Nenhum |

Conferência visual em imagens geradas por teste, com fontes reais e dados fictícios, em `evidencias/onda8/8.6-ir/`. A simulação, a conferência de informes, a conferência já conciliada e as sanfonas abertas só têm teste ou não foram vistas. O PDF é gerado em teste, sem conferência visual. Não houve conferência no navegador nem em aparelhos.

### Onda 8, PR 8.5

| Onde | O que ficou diferente | Destino |
|---|---|---|
| graficos.md 6.3 | A página envia a mensagem `panes` com nome, topo e altura de cada painel de indicador, também ao arrastar o separador. O Flutter escreve "RSI 14" e "MACD 12, 26, 9" por cima. Sem a mensagem nada muda | Registrar em graficos.md 6 |
| graficos.md 6.4 | O tipo do gráfico não tem ícones: `CntSegmentedTabs` só aceita rótulo. O período tem sete opções em segmentado, como a 6.4 pede, embora o componente sugira até cinco | Decidir se o componente ganha ícone |
| graficos.md 6.4 e telas.md 9 | Tela cheia fica só na faixa de controles, e não também junto de Registrar. O celular ganhou as ferramentas de desenho na faixa, e o grupo "Desenhar e ampliar" saiu das "Opções do gráfico" | Confirmar |
| telas.md 9, OHLCV | A faixa tem também "Força relativa" e o tempo restante da vela. Sem largura para tudo, vira duas faixas no tablet e duas colunas no celular. O contador conta a partir da hora UTC, como antes | Confirmar |
| telas.md 9, referências | `CntQuoteTile` não tinha `flash`: o tile passou a piscar sempre que o preço muda. A faixa de referências não tem minigráfico porque a cotação não traz série. O minigráfico está em "Brasil no exterior" | Nenhum |
| telas.md 9, preço ausente | O travessão das referências virou "Indisponível", que é o texto do componente. Um preço vencido diz "Desatualizado desde", e um preço sem hora confirmada continua com o próprio aviso | Nenhum |
| telas.md 9, carteira | `row` pede preço, e a lista lateral passou a mostrar o preço atual do ativo. O sufixo "dia" ou "fech." virou "Fechado" na linha e uma frase acima dos chips | Confirmar |
| telas.md 9, preço | O preço em reais de um ativo segue sem "R$" no cabeçalho, como antes. A regra é de `formatBenchmarkPrice` | Decidir |
| telas.md 9, busca | `CntCombobox` ganhou `onOpenChanged`, para o gráfico soltar o ponteiro na Web, e `onSubmitted`, para Enter abrir o código digitado | Registrar em componentes.md |
| telas.md 9, "Sai" | `CandlestickChartWidget` e `CntTradingViewHeightHelper` ficam, pela decisão da 8.9. Seguem sem uso em telas | 8.9 |
| telas.md 9, `_MacroStripTile` e `_ReferenceTile` | Os nomes continuam, só para ligar o dado ao `CntQuoteTile`. O desenho próprio saiu | Nenhum |
| telas.md 10, curva de juros | Sem as curvas de uma semana e de um mês: a API não entrega. A leitura mantém pré, IPCA+ e implícita | API |
| telas.md 10, Focus | Sem a faixa da meta de inflação: nenhuma fonte traz a meta | API |
| telas.md 10, fluxo | `showAccumulated` desligado, como combinado | Nenhum |
| telas.md 10, indicadores | As quatro taxas perderam a cor do índice. A situação "Referência" ou "Estimado" continua escrita na atualidade | Nenhum |
| telas.md 10, resumo do dia | O arquivo é `ai_market_briefing_card.dart`, em `ai_import_export`. Só ele foi tocado fora da pasta da tarefa. O tom do dia é texto livre da IA e fica em selo neutro | Nenhum |
| telas.md 10, falha de notícias | A falha escondida estava no bloco de mercado da Visão geral (`market_indices_and_news_row.dart`), que passou a mostrar `CntLoadFailure` em notícias e em Focus. O pedido de nova leitura ganhou `retry` no bloc de apresentação | 8.1 |

Conferência visual em imagens geradas por teste, em 390, 800 e 1440 px. Nelas o gráfico do TradingView é só um texto no lugar. O título dos painéis foi conferido pela posição, em teste e no Chrome por `tv_chart_check.cjs`, e não numa captura do app. Leitor de tela, aparelhos e `--profile` não foram conferidos.

### Onda 8, PR 8.6 (só Independência financeira)

A tarefa 8.6 continua aberta. Entrou a Independência financeira. Explorar e Imposto de Renda não foram iniciados.

| Onde | O que ficou diferente | Destino |
|---|---|---|
| telas.md 12, resposta | "Você chega lá em 2041" é a resposta. A frase com aporte e mês vem logo abaixo, porque explica o ano | Nenhum |
| telas.md 12, ajuste | A projeção roda ao soltar o deslizante, e não durante o arraste, como pede `CntSliderField`. O número acompanha o dedo | Confirmar |
| telas.md 12, ajuste | O número digitado no campo do deslizante é limitado à faixa dele. Aporte acima de R$ 30 mil ou renda acima de R$ 40 mil entram por "Editar valores" | Nenhum |
| telas.md 12, ajuste | O interruptor é `CntPreferenceSwitch`, o `CntSwitch` com texto à vista. O painel usa `CntPanelSize.sm`, a menor largura: "narrow" não existe | Corrigir telas.md 12 |
| telas.md 12, projeção | Sem a idade na chegada: o simulador não pergunta a idade | Decidir |
| telas.md 12, progresso | `CntProgress`, e não `CntMeter`: a tela não tem faixas com nome | Nenhum |
| telas.md 12, valores ocultos | O gráfico dá lugar a um aviso, como antes: a curva e o ano da chegada revelam o tamanho da carteira | Nenhum |
| telas.md 12, momento | Só com o saldo real, a carteira lida sem falha e a meta confirmada pelo titular. A simulação e a meta sugerida não contam. Uma vez por revisão da meta, em cada aparelho | Confirmar |
| telas.md 12, momento | `ScreenFactory.devicePreferences()` entrou em `lib/core/di/injection.dart`, para a tela ler o que já foi mostrado | Nenhum |
| telas.md 12, cotas | O percentual passa de 100% quando o titular já tem mais cotas do que precisa. Antes parava em 100% | Nenhum |
| `CntStatStrip` | Com três ou mais colunas, todas têm a mesma área útil. Antes, só as do meio reservavam duas linhas de rótulo e o valor delas descia | Registrar em componentes.md |

Conferência visual em imagens geradas por teste: 390 px nos dois temas, 800 px no claro e 1440 px no escuro. Não vistos: o painel "Editar valores", os valores ocultos, o momento, leitor de tela, aparelhos e `--profile`.

### Onda 8, PR 8.6, Explorar

A tarefa 8.6 continua aberta: o Imposto de Renda é de outro PR. Entrou Explorar inteiro: busca e filtros, fundos imobiliários, bandeja, comparador e alertas.

| Onde | O que ficou diferente | Destino |
|---|---|---|
| telas.md 11, heatmap | A seção não descreve um heatmap e a tela não tinha um. Nada entrou | Decidir |
| telas.md 11, valor ausente | "N/D" nas tabelas, e "s/d" só no gráfico, pela decisão já tomada. A cor é a de `CntMarketValue`, `textSecondary`, e não `textTertiary` | Corrigir telas.md 11 |
| telas.md 11, filtros | A contagem do rascunho vale para os ativos já carregados. Ao trocar a classe ela some, porque só uma nova consulta responde | Nenhum |
| telas.md 11, filtros | No fim da faixa, P/VP e P/L mostram 10 e 40 no campo, com "Sem limite" abaixo do deslizante. No limite, o filtro deixa de valer, como antes | Confirmar |
| `CntFilterBar` | "Aplicar filtros" confirma antes o número que ainda está no campo. Sem isso, o toque aplicava o valor anterior | Registrar em componentes.md |
| telas.md 11, alertas | A barra mostra a faixa de 52 semanas com o preço atual e a marca do alvo. Do preço atual ao alvo não há progresso a medir: o alerta não guarda o preço de quando foi criado. Sem a faixa no catálogo carregado, não há barra | Decidir |
| telas.md 11, alertas | Excluir agora pede confirmação. O botão fica ao lado do `CntLinkCard`, que não tem espaço para uma segunda ação | Confirmar |
| telas.md 11, comparador | No celular continua um indicador por vez, com seletor. Os grupos em `CntDisclosure` são do tablet e do computador | Nenhum |
| telas.md 11, comparador | O campo procura entre os ativos já carregados. Sem resultado, a ação leva a Buscar ativos com o mesmo texto | Nenhum |
| telas.md 11, comparador | O gráfico pede dois ativos e pelo menos um valor. Rendimento ou ROE ausente aparece como "s/d" | Nenhum |
| telas.md 11, listas | Buscar ativos e Fundos imobiliários usam a mesma lista (`explore_asset_list.dart`). Vacância e cap rate só têm coluna quando algum fundo traz o dado | Nenhum |

Conferência visual em imagens geradas por teste, em 390, 800 e 1440 px, com dados fictícios e sem os logotipos reais. Não vistos em imagem: esqueletos, falhas, avisos de lista parcial ou vencida, sugestões abertas, confirmação de exclusão, texto ampliado, leitor de tela, aparelhos e `--profile`.

### Decisões do planejador após a junção da onda 8 (28/12/2026)

Junção feita em `feat/ds-cume`, com `flutter analyze` limpo e 2580 testes verdes, imagens incluídas. A tarefa 8.6 está completa (Independência, Explorar e Imposto de Renda em três partes). A 8.9 segue aberta, à espera do responsável.

- **Acabamento da onda 8 (PR 8.10, antes da onda 10).** Percentuais visíveis com valores ocultos (Meus ativos, Raio-X, Risco, Proventos), conforme a decisão do responsável. `CntNumberField` com casas decimais configuráveis, e o Registro passa a usá-lo. Sanfona com resumo em duas linhas colada na divisória. Legenda dos gráficos de barras cortando o segundo valor em 390 px. `showList` da rosca e `CntSliderField` no formulário de Metas. O `FocusScope` local de Arquivos sai, porque o Esc foi corrigido na origem. Itens restantes dos inventários nas telas.
- **Registro.** Fica em diálogo, como [telas.md](telas.md) pede, com o resumo ao lado a partir de 936 px. O responsável revê.
- **Imposto de Renda.** Cascata até a base de cálculo, uma por modalidade; selos extras dos meses e critérios de "feito" aceitos como estão em Desvios. O responsável revê.
- **Explorar.** Sem mapa de calor: [telas.md](telas.md) 11 não descreve nenhum. Barra do alerta pela faixa de 52 semanas.
- **Fora por falta de dado no contrato:** variação do dia da carteira, "p.p. acima do CDI", mapa por mês e 12 meses, vencimento, "na curva" e "a mercado", resultado da venda, curvas de juros anteriores, meta de inflação no Focus, idade no simulador, tema "Sistema", intervalo de datas no Extrato, sinal de entrada e saída no Extrato.
- **Onda 10.** 10A e 10B em paralelo; depois 10C e 10D. As decisões 10.3 e 10.9 já foram delegadas: lente padrão Negócio; regra da compra perto da máxima aprovada como proposta.

### Decisão do responsável: código sem uso (28/12/2026)

Aprovada a remoção, na onda 9, de nove itens sem uso fora do próprio arquivo, do catálogo ou de testes: `AllocationTargetsDialog`, `ReturnsAudit`, `PortfolioPricingGaps`, `CandlestickChartWidget`, `CntTradingViewHeightHelper`, `CntDensityListRow`, `CntPagedEmptyState`, `DividendKpiCard` e `test/widgetbook/phase2_capture.dart`, com as histórias, imagens e testes que só existem por causa deles. `ManagementReturns` fica: `portfolio_issues_page.dart` ainda o cita. Antes de apagar cada um, conferir de novo que não ganhou uso nas ondas 8 e 10.

### Onda 8, PR 8.10

Acabamento da onda 8, oito itens. Com valores ocultos, só dinheiro e quantidade ficam cobertos. A especificação do shell e [tokens.md](tokens.md) 4.3 já dizem isso.

| Onde | O que ficou diferente | Destino |
|---|---|---|
| componentes.md, barra `weight`, e padroes.md, "Somem barras de peso" | Os dois textos ainda mandam esconder o peso. A decisão do responsável vale, e a barra fica visível | Corrigir os dois |
| Preço médio | Fica coberto no trilho de `CntRangeBar`. Com o resultado % visível e a cotação pública, dá para calculá-lo | Decidir |
| Continuam cobertos | Pendências da carteira, Imposto de Renda, prazos, datas e número mágico da Independência, histórico de movimentações, notas do extrato, ordem e cor do mapa e `StockIncomeCard` | Confirmar |
| Passaram a aparecer | Além dos percentuais: oscilação, reação à bolsa, retorno pelo risco, diversificação, datas e contagem de pagamentos. Nenhum é dinheiro nem quantidade | Confirmar |
| `CntDelta.money` | Com percentual, ainda esconde os dois juntos. Na renda fixa do Raio-X o percentual foi separado do dinheiro | Onda 10 |
| Campos de aporte | Com valores ocultos, "Aporte planejado" e "Aporte simulado" ficam só para leitura | Registrar em telas.md |
| `CntNumberField` | O padrão segue em 2 casas. No campo de 2 casas, o ponto digitado separa milhar; acima disso, o ponto de um valor colado é decimal. O meio centavo arredonda para o par | Registrar em componentes.md |
| Registro | A conferência mostra preço e quantidade com vírgula e separador de milhar. O valor gravado não mudou | Nenhum |
| telas.md 8, topo de Metas | A barra com a meta substitui a rosca em todas as larguras. Com isso, `showList` deixa de ter uso nesta tela | Nenhum |
| graficos.md, legenda | Abaixo de 420 px, a legenda dos gráficos de barras quebra em linhas. A de linhas continua com rolagem | Corrigir graficos.md |
| Esqueletos do Mercado | Duas medidas foram para a escala: 42 para 40 e 56 para 48 | Nenhum |
| Observação do Imposto de Renda | Continua em `TextFormField`: `CntTextField` não tem várias linhas | Onda 9 |

Inventário de literais, antes e depois: tamanho de fonte 12 e 9; duração 6 e 5; alfa 23 e 22; `EdgeInsets` 22 e 20; `SizedBox` 41 e 24. Raio (12), cor (20) e tamanho de ícone (22) não mudaram. Controles do Material: `FilledButton` 2 e 1, `TextButton` 2 e 1, `TextField` 2 e 1, `Tooltip` 1 e 0. `OutlinedButton` (3), `TextFormField` (1) e `Divider` (2) não mudaram. O que resta está em código aprovado para remoção, no PDF do imposto ou tem função própria.

Conferência visual em imagens geradas por teste, com valores ocultos e dados fictícios: Meus ativos, Raio-X, Risco, Metas e Proventos, em 1440 px no escuro e 390 px no claro. As de Metas não foram guardadas. Não vistos em imagem: Visão geral, Independência, Notas e Simulações com valores ocultos, o mapa anual de Proventos, Registro, a legenda de barras com duas séries e a sanfona com resumo em duas linhas no celular, texto ampliado, leitor de tela e aparelhos.

### Decisões do responsável após o PR 8.10 (28/12/2026)

- **Resultado em % por posição fica visível com valores ocultos**, sabendo que, com a cotação pública, ele permite calcular o preço médio. A máscara protege o tamanho da posição (dinheiro e quantidade), não o preço médio. O preço médio segue coberto onde aparece escrito e no trilho de `CntRangeBar`. Corrigir [componentes.md](componentes.md) (barra `weight`) e [padroes.md](padroes.md) ("Somem barras de peso") na onda 9.
- **`ManagementReturns` sai junto com `ReturnsAudit`** na onda 9: `portfolio_issues_page.dart` usa `ManagementReturnsTable`, que é outro widget e fica. `test/widgetbook/phase2_capture.dart` já não existe. A lista de remoção passa a ser: `AllocationTargetsDialog`, `ReturnsAudit`, `ManagementReturns`, `PortfolioPricingGaps`, `CandlestickChartWidget`, `CntTradingViewHeightHelper`, `CntDensityListRow`, `CntPagedEmptyState` e `DividendKpiCard`.
- **10B:** `CntDelta.money` ainda esconde o percentual junto com o dinheiro. Corrigir na junção da onda 10.
- **Legenda dos gráficos de barras:** quebra em linhas abaixo de 420 px, em vez de rolar. Corrigir [graficos.md](graficos.md) na onda 9.

### Onda 10, PR 10B

Tarefas 10.10 a 10.14. Onde os documentos divergem, valeu [assinatura.md](assinatura.md).

| Onde | O que ficou diferente | Destino |
|---|---|---|
| assinatura.md 2, regra 9 | `CntDelta` em zero não tem seta nem traço. componentes.md pedia o traço | Corrigir componentes.md |
| assinatura.md 2, regra 10 | Cada algarismo rola em 220 ms (`CntMotion.base`), com o passo de 20 ms entre eles. O token `deliberate`, de 480 ms, fica com a entrada do gráfico | Corrigir tokens.md |
| assinatura.md 2, regra 2 | O espaço fino e os dois tamanhos valem em `CntAmount` e `CntDelta`. `CntFormat.brl`, usado em texto corrido, exportação e leitor de tela, mantém o espaço sem quebra de largura comum | Nenhum |
| assinatura.md 2, regra 6 | `CntFormat.brlCompact` passou de "R$ 2,4M" e "R$ 8k" a "R$ 2,4 mi" e "R$ 8 mil". Aparece no comparador e na lista de fundos de Explorar | Nenhum |
| assinatura.md 2, regra 4 | A memória de cálculo da rentabilidade (`returns_audit.dart`) escrevia taxa negativa com hífen. `literals_check.cjs` agora pega `toStringAsFixed` seguido de "%" ou "p.p." | Nenhum |
| assinatura.md 4 e lentes.md 6 | Com valores ocultos, só dinheiro e quantidade saem da frase. O percentual fica, pela decisão do responsável: "2,7% abaixo do topo, há 61 dias." | Corrigir assinatura.md 4 |
| lentes.md 6 | Frases além da tabela, para casos que ela não cobre: igualdade com o índice, queda, perda no período, lucro que virou prejuízo, meta já alcançada, meta depois do período, nenhuma cota faltando | Confirmar |
| lentes.md 6, projeção | Com valores ocultos o ano sai da frase, porque revela o tamanho da carteira. A frase fica só no leitor de tela: a tela já abre com ela em destaque | Nenhum |
| 10.11, ligação | Dos dez gráficos da tabela, três existem hoje. Rentabilidade e projeção usam a função nova. A matriz de correlação já mostrava a mesma frase e continua com `correlationSentence`. Os outros sete esperam os componentes: topo (10A) e seis da 10C | 10A e 10C |
| 10.11, demais gráficos | Barras, rosca, cascata, mapa e faixas não têm frase na tabela. Ficam com o resumo de leitor de tela que já tinham | Decidir |
| 10.11, `CntWealthEvolutionChart` | Não foi ligado a `summitReadout`: a 10A o substitui | Junção com 10A |
| assinatura.md 5 | Nenhum modelo Dart lê `Indicator.status`, `source`, `period`, `published`, `collectedAt` ou `formula`, que existem no contrato em `OfficialIndicators`. `CntProvenance` recebe `CntOrigin` pronto, e nenhuma tela o usa ainda | 10C |
| assinatura.md 5 | No contrato, `status` é por indicador, e fonte, período e publicação são do conjunto. O único valor escrito para `status` é "calculated": a tradução para atual, defasado e estimado precisa da lista da API | API, antes da 10C |
| assinatura.md 5 | O balão abre com toque, Enter ou espaço, e não só por receber o foco, como nos outros balões. O ponto do indisponível é vazado, para a situação não depender da cor | Confirmar |
| `CntTerm.calculation` | 14 termos cuja conta está no app. Ficaram sem "Como calculamos" os que chegam prontos: rentabilidade, método mensal, proventos a receber, reação à bolsa, retorno pelo risco, P/L, P/VP, ROE, rendimento em 12 meses, vacância e renda dos imóveis. A retirada por ano também, porque é um valor informado | API |
| `CntTerm.oscilacao` | A conta descrita é a da estimativa do app. Quando o número vem da API, a fórmula dela não foi conferida | API |
| assinatura.md 3 | O realce de topo entrou nas camadas flutuantes, como pede a 10.13. O "cartão principal da tela" ficou sem ele: nenhum tom de card diz qual é | Decidir |
| assinatura.md 3 | Superelipse de raio 10 a 24. Selo, barra (raio 4) e pílula continuam circulares. O recorte de `CntPressable` também, por desempenho: a superelipse fica sempre dentro do canto circular de mesmo raio | Nenhum |
| assinatura.md 3 | Logos de ativo e superfícies montadas à mão nas telas mantêm o canto circular | 9.x |
| assinatura.md 7 | A preferência fica só no aparelho. O perfil da conta não tem o campo no contrato | API |
| assinatura.md 7 | Ligados: carteira vazia e página não encontrada. Novo topo, etiqueta do alfinete, leitura da compra e cursor têm o texto pronto em `cnt_voice.dart` e dependem dos gráficos da 10A | Junção com 10A |

Conferência visual: imagens geradas por teste com as fontes reais (frases, origem, balão, diálogo, gráfico de rentabilidade em 390 px) e o catálogo compilado para Web no Chromium, na página Profundidade, sem erro de console. As imagens de referência foram refeitas. Não vistos: painel Conta com o controle novo, carteira vazia, leitor de tela, aparelhos, `--wasm` e `--profile`.

### Onda 10, PR 10A

Imagens em `evidencias/onda10/10a`.

**Desvios**

- **10.1:** o pacote foi recusado pela medida. O `pubspec.yaml` não mudou. A bancada (10D) rola só na vertical e não prende a coluna.
- **Fases:** a tabela de `assinatura.md` 1.2 deixa um ponto caber em duas fases. A precedência adotada é a ordem dela, com Euforia antes de Topo: novo topo, euforia, topo, arrependimento, paciência. Uma lacuna interrompe a sequência de euforia. As fases são de pontos mensais, que é a série que existe.
- **`CntSummitChart` usa a moldura comum**, e não um `CustomPainter` só dele, para manter tabela, teclado, tooltip e zoom dos outros gráficos. A variante `compact` tem pintor próprio.
- **Topo e período:** a frase e a métrica falam do topo da história inteira. O período só corta o desenho. Com o topo fora dele, não há nível, hachura nem fase.
- **Série plana ou com menos de três pontos** usa a frase "Ainda sem histórico para medir o topo.", porque não há outra na tabela.
- **Visão geral:** a linha de topo que ficava sob o valor principal saiu. A métrica "Distância do topo" diz o mesmo.
- **Meus ativos:** a métrica aparece só sem filtro. É a distância da carteira inteira, e ao lado do saldo filtrado seria outra coisa.
- **`compact` ainda não tem tela:** não existe hoje um card por classe com gráfico.
- **Novo topo:** a onda e o aviso aparecem uma vez por mês de topo, porque a série é mensal.
- **`CntSummitChart` da posição** sobe também com os aportes: a série é o saldo, como pede `lentes.md` 2.1.
- **Alfinetes na série mensal:** ficam no mês da compra, e as compras do mesmo mês dividem um.
- **Compra avaliada:** a faixa vai dos 364 dias anteriores até a véspera. Com menos de um ano de velas, vale o que existe. O preço é ajustado por desdobramento e grupamento, não por bonificação. Compra em outra moeda, ou a mais de 20% da vela do dia, não é avaliada: seria um evento que a carteira não conhece.
- **Grupo:** o preço é a média ponderada, e o alfinete é rosa se uma das compras foi perto da máxima.
- **Faixa de 52 semanas no Raio-X:** a leitura de compras não a repete quando o cabeçalho já a mostra.
- **Ponte:** `assinatura.md` 1.3 diz que o evento de cursor traz as coordenadas. Ele não traz. Entrou a mensagem `marker`, com `id`, `x` e `y`. Venda e provento são de um desenho próprio da página, porque a biblioteca não tem círculo vazado nem ponto na base.
- **Etiqueta nas velas:** o raio `compact` de `assinatura.md` 1.1 não existe em `tokens.md`. Usa `CntRadius.control` e a camada `raised`.
- **Provento nas velas:** a etiqueta diz só a data. Sem quantidade e valor por cota no registro, não há o que calcular.
- **Alfinetes nas velas do Raio-X:** o Raio-X ainda não tem velas. Elas entram com a lente Preço (10C), com `PositionTrades` pronto.

**Para o planejador**

- `summitSentence` e `CntSummitSentence` cobrem a mesma frase de `summitReadout`, do PR 10B. Na junção, fica uma só.
- O parâmetro `playful` de `CntSummitChart`, `CntPurchaseLabel` e `PurchaseReadingStrip` espera a preferência "Tom descontraído" (10.14). Hoje vale verdadeiro.
- `lentes.md` 2.3 põe o número mágico em `features/dividends`. Já existe `magic_number_service.dart` em `explore_fire_tax/domain/services`.

### Junção dos PRs 10A e 10B

| Onde | O que foi decidido |
|---|---|
| `cnt_chart_frame.dart` | Ficam os quatro parâmetros: `readout` e `showReadout` (10B), `moment` e `celebrate` (10A) |
| `cnt_analytical_charts.dart` | Fica o import de `cnt_readouts.dart`. O de `cnt_high_water.dart` sai, porque só `CntWealthEvolutionChart` o usava |
| `security_raiox_pane_position.dart` | A estrutura da 10A (`PositionSummit`, distância do topo) com a regra do PR 8.10: só dinheiro e quantidade ficam cobertos |
| `admin_panel_and_personal_actions_test.dart` | As asserções do PR 8.10, com o percentual visível, sobre `CntSummitChart`. "Rentabilidade oculta", da 10A, contradiz a decisão do responsável |
| `cnt_wealth_evolution_chart` | As duas imagens saíram com o componente |
| Frase do topo | Só `summitReadout`, mostrada por `CntReadoutText` acima da moldura. `highWaterReadout` a liga a `CntHighWater`. `summitSentence` e `CntSummitSentence` saíram. O selo "Novo topo" continua |
| Fases do cursor | `CntSummitMoment` (10B) repetia `CntSummitPhase` (10A). Fica a segunda |
| "Tom descontraído" | `playful` saiu dos componentes, que leem `CntVoice.of(context)`. Vale para o cursor, a etiqueta do alfinete (também nas velas), a leitura das compras e o aviso de novo topo |
| Aviso de novo topo | O texto inteiro vai no título. `message` de `CntMoment` passou a ser opcional |
| Superelipse | Nada a trocar: a etiqueta nas velas usa `CntElevation.raised.decoration`, que já desenha a superelipse |

### Onda 10, PR 10C, parte 1

- **Seletor sem efeito por enquanto:** aparece no cabeçalho do Raio-X e da Visão geral, em Conta e na barra de comandos. O conteúdo só muda com 10.18 e 10.19.
- **Onde não há lente:** o seletor não aparece no Raio-X de renda fixa, Tesouro e cripto.
- **Largura:** ao lado do conteúdo a partir de 480 px no Raio-X e de 600 px na Visão geral, na escala do texto. Abaixo, desce uma linha.
- **`contributionReadout` mudou de base.** Com ganhos e perdas juntos, a parte é sobre a soma dos ganhos, como nas linhas do gráfico: "ITSA4 respondeu por 31% dos ganhos.". Antes a frase usava o saldo, e os dois números não batiam.
- **Frases novas:** `periodReturnsReadout` e `distributionReadout`. `graficos.md` não traz frase para esses dois.
- **`CntReturnsTable` não usa `CntHeatGrid`:** aquele é de dinheiro, com escala de uma cor só. A cor do texto vem de `inkOn`, que garante 4,5:1, e não de um limite fixo.
- **Meses no celular:** sem número e com 44 px de altura. A perda leva hachura, para não depender só da cor. A largura do mês fica abaixo de 44 px: doze não cabem.
- **Ano com buraco no meio** fica sem total. Compor por cima do mês que falta daria outro número.
- **Home e End** vão às pontas da linha na tabela mensal. `ChartCellBoard` ganhou `rowOf`, opcional.
- **`CntPeriodReturns` não tem botão de dados nem parada de teclado:** já é uma tabela e não tem controle. Cada linha é uma frase para o leitor de tela.
- **`CntRiskReturnScatter`:** nome que cobriria outro não é escrito. A 200% no celular, quatro dos sete nomes da história somem, e o ponto se lê por toque, teclado ou tabela.
- **"Outros"** soma as menores em módulo, para uma perda grande não sumir. Abre a tabela, por `CntChartData.table`, opcional.
- **"Ibovespa", não "IBOV":** `graficos.md` usa a sigla, que a verificação dos textos recusa. `benchmarkColor` passou a reconhecer o nome exibido.
- **`CntDistribution`:** o limite entre duas faixas fica com a mais distante do zero.
- **Densidade compacta:** não muda estes gráficos. Só as linhas de `CntPeriodReturns` seguem a tabela.

### Onda 10, PR 10C, parte 2

Tarefa 10.17. As cinco peças estão em `lib/core/widgets`, com história em `lens_b_stories.dart`. Nenhuma tela as usa ainda.

| Onde | O que ficou diferente | Destino |
|---|---|---|
| lentes.md 2.3, número mágico | A conta fica em `lib/core/utils/magic_number.dart`, e não em `features/dividends`: um componente de `core` não pode importar uma feature. `MagicNumberService` passou a chamá-la, com o mesmo resultado. Há uma só regra | Corrigir lentes.md |
| lentes.md 2.3, número mágico | A regra existente é 1.200 ÷ rendimento em 12 meses, em porcento. É igual a preço ÷ provento mensal quando o rendimento é exato. Se a fonte o arredonda ou usa outro preço, o resultado muda: 8,25% dá 146 cotas e 8,3%, 145. Vale a existente | Confirmar |
| lentes.md 2.3, "Faltam N meses" | A regra existente não conta meses. `CntMagicNumber` recebe `monthsMissing` da tela | 10.18 |
| componentes.md, `CntMagicNumber` | Com valores ocultos a ficha pede "Faltam ••••• cotas…". Vale a frase pronta da 10B, sem a quantidade: "Faltam cotas para o rendimento…" | Decidir |
| componentes.md, `CntMagicNumber` | **Privacidade.** A barra e "67% do caminho" ficam com valores ocultos, como a ficha manda. As cotas necessárias são públicas (saem do rendimento), então a proporção permite calcular quantas cotas a pessoa tem | Decidir |
| graficos.md 4.16, margem EBITDA | O crescimento composto de uma margem (de 24,5% para 26,5%, "+1,5% ao ano") pode ser lido como pontos percentuais. Ficou como a ficha pede. A diferença em p.p. seria mais clara | Decidir |
| graficos.md 4.16, cursor | O ano aparece nos seis quadros, e não só no que está sob o ponteiro: com o teclado e o toque não há ponteiro, e o notificador guarda só o ano | Confirmar |
| graficos.md 4.16, cursor | Escutam o notificador os pintores e `CntChartItems`, que precisa do ano para o leitor de tela. Quadros, grade e pai não se reconstroem, com teste | Nenhum |
| lentes.md 5.3 | Os 120 px são do quadro inteiro, com o cabeçalho. Com texto maior, cresce só o cabeçalho. As barras são de um pintor próprio: `CntSparkline` só desenha linha | Nenhum |
| graficos.md 4.16, crescimento | Com menos de cinco anos, vale a história que existe, e o quadro diz "ao ano em 3 anos". A frase some quando a receita não tem duas pontas positivas, para não dizer "indisponíveis" acima de quadros com dado | Confirmar |
| graficos.md 4.15, frase | Cinco barras com o ano corrente dão só três intervalos fechados. A frase usa até seis anos fechados quando a tela os passa, e então o primeiro pode não estar no desenho | Confirmar |
| componentes.md, `CntValuationStrip` | P/VP com uma casa mostra 0,96 como "1,0x" e esconde se está acima ou abaixo do patrimônio. As telas atuais usam duas casas | Decidir |
| componentes.md, `CntValuationStrip` | P/VP e EV/EBITDA negativos também viram "—" com o motivo. Zero conta como sem dado | Confirmar |
| `CntTerm` | Três termos novos: EV/EBITDA, valor de mercado e rendimento do FFO. A ficha pede ajuda em cada rótulo, e eles não existiam | Revisar os textos |
| `cnt_readouts.dart` | `dividendLadderReadout` ganhou `unit` ("cota" nos fundos) e `magicNumberReadout` ganhou `owned` ("São necessárias 112 cotas…", da ficha) | Nenhum |
| `CntPayoutBar` acima de 100% | A barra com a marca é `CntProgress`, porque `CntSplitBar` não tem marca | Nenhum |
| Tabela e teclado | Só nos dois gráficos. A faixa, a barra do lucro e o número mágico já mostram todos os números em texto | Nenhum |

**Dados para as telas (10.18 e 10.19)**

- `CntValuationStrip`: `DynamicAssetProfileEntity.fundamentals` tem `pl`, `pvp`, `valorMercadoBi` (em bilhões; a peça recebe a unidade) e `dividendYieldPct`; `dy12m` fica no perfil. **EV/EBITDA, vacância e rendimento do FFO não estão no perfil.** EV/EBITDA e vacância só existem na lista de referência de Explorar, e o rendimento do FFO não existe em nenhum modelo Dart, embora esteja em `FundamentusRow` no contrato.
- `CntDividendLadder`: `annualDps5y` é uma lista sem os anos. O Raio-X atual supõe que o último é o ano corrente. O contrato não diz, nem separa o previsto. `yieldPct` é `dy12m`, e `costYieldPct` é `PortfolioAssetEntity.yoc12m`.
- `CntPayoutBar`: não há provento por ação em 12 meses pronto. Dá para usar `price × dy12m ÷ 100` contra `fundamentals.lpa`, se os dois forem do mesmo período.
- `CntSmallMultiples`: `CvmFinancialsEntity.incomes`, `balances` e `cashFlows`, unidos por `year` e multiplicados por 1 bilhão. **`CvmFinancialsModel` lê receita, lucro e caixa livre ausentes como zero:** a lacuna viraria uma barra zerada. `incomes` tem `period`: só exercícios fechados devem entrar.
- `CntMagicNumber`: `currentPrice`, `dy12m` e `quantity` de `PortfolioAssetEntity`. Os meses que faltam precisam sair dos eventos do perfil.

Conferência visual em imagens geradas por teste, com fontes reais e dados fictícios: as cinco histórias a 800 px e na largura de celular (cada uma em um dos temas), o cursor pelo teclado, a tabela dos quadros e o número mágico com valores ocultos em 1000 px no claro, e os quadros a 200% em alto contraste. Não vistos: navegador, aparelhos, leitor de tela real, densidade compacta e `--profile`.

### Decisões do planejador após as peças das lentes (28/12/2026)

Junção das duas partes do PR 10C em `feat/ds-cume`, com `flutter analyze` limpo e 2783 testes verdes, imagens incluídas.

- **Número mágico com valores ocultos.** A barra e "67% do caminho" ficam cobertos: o total de cotas necessárias sai de dados públicos, então a proporção revela a quantidade, que é dado sensível. Aplicar na 10.18. A frase omite a quantidade, como a 10B fez.
- **Regra do número mágico.** Vale a regra que o app já tinha (1.200 ÷ rendimento em 12 meses), agora numa só função.
- **P/VP.** Duas casas, como as telas atuais. Corrigir `CntValuationStrip` na 10.18.
- **Lacuna nos demonstrativos.** `CvmFinancialsModel` transforma receita, lucro e caixa livre ausentes em zero. A 10.18 passa a distinguir ausente de zero no modelo, sem mudar o contrato, antes de ligar `CntSmallMultiples`. Sem isso, o bloco não entra.
- **"Ibovespa" por extenso**, como o teste de textos exige. Corrigir [graficos.md](graficos.md) na onda 9.
- **`contributionReadout`.** Fica a base nova (parte sobre a soma dos ganhos), porque frase e linhas precisam dar o mesmo número. O responsável revê o texto.
- **Margem EBITDA.** A variação de uma margem é dita em pontos percentuais. Aplicar na 10.18.
- **Telas nas lentes.** 10.18 (Raio-X) e 10.19 (Visão geral) em paralelo.

### Onda 10, PR 10C, Raio-X

**Blocos por lente e tipo de ativo**

| Ativo | Lente Preço | Lente Negócio |
|---|---|---|
| Ação brasileira | Velas com movimentos e preço médio, suas compras, retorno por período, risco, mês a mês, distribuição, valor da posição | Quanto custa, preço-teto, quanto paga, o negócio em 10 anos (com DRE, Balanço e Caixa), qualidade, checklist, IA, documentos |
| Fundo imobiliário | Igual | Indicadores do fundo, preço-teto, quanto paga, número mágico |
| Ação dos EUA | Igual | Quanto custa, preço-teto, quanto paga, aviso de que não há resultados, checklist, IA |
| ETF | Igual | Quanto paga |
| Renda fixa, Tesouro e cripto | Sem lente: posição, gráfico do saldo e movimentações | Sem lente |

**Não entrou**

| Bloco ou dado | O que falta |
|---|---|
| EV/EBITDA, vacância e rendimento do FFO | `DynamicAssetProfileEntity` não os lê. Saem da faixa por `without`, em vez de ficar sempre em travessão |
| `CntPayoutBar` | O contrato não diz o período de `fundamentals.lpa`: provento de 12 meses contra lucro de outro período daria uma parte errada |
| `CntProvenance` em cada número | Nenhum modelo diz a situação do dado. Fonte e data ficam num `CntFreshness` por bloco, e o exercício no subtítulo de Qualidade |
| Tempo de recuperação da pior queda | `CntHighWater` não o calcula, e seria uma regra nova |
| Gráfico de proventos por ano, sem prova do ano | `annualDps5y` não traz os anos. O gráfico só aparece quando a soma dos `events` do mesmo perfil, por ano da data ex, repete a lista inteira. Se não, ficam os rendimentos e o motivo. Antes a tela supunha o ano |

**Desvios e escolhas**

| Onde | O que foi feito | Pendência |
|---|---|---|
| Dados da CVM | Receita, lucro e os quatro fluxos de caixa são anuláveis na entidade e no DTO. Tabelas mostram "—" no lugar de "0,00". O comparador trata ausente como já tratava zero | A API declara esses campos como `double` e já pode mandar zero no lugar de ausente: o app não tem como saber |
| lentes.md 2.2, bloco 6 | Fica "Checklist fundamentalista", o que a tela já tinha. O Diagrama do Cerrado é outra nota | Confirmar o nome |
| Preço-teto | Aparece com um método só, e o outro diz o que falta. Antes, um fundo da carteira nunca o mostrava, porque a tela exigia também o valor de Graham | Confirmar |
| Pior queda | Sobre o retorno acumulado de meses fechados, e não sobre o saldo: uma venda não é queda | Confirmar |
| Janelas de retorno | Só meses fechados, e "desde a primeira compra" conta o mês da compra inteiro como o servidor o mediu. Janela incompleta fica nula com o motivo | Nenhum |
| Aba ao trocar de lente | Volta à aba da lente escolhida. Cabeçalho, posição e rolagem não mudam | Nenhum |
| Aba Proventos | Repete "Quanto paga" e lista só os proventos recebidos | Nenhum |
| Barras de resultados em 5 anos e telha de crescimento | Saíram: os seis quadros já dizem o mesmo | Nenhum |
| "Ver gráfico" | Virou "Ver no Mercado", de lentes.md 2 | Nenhum |
| Velas | `PositionChartBuilder`, entregue por `AppPortfolioScope`: uma área não importa a tela de outra. Vêm uma vez, em 5 anos diários, e o período só recorta | Nenhum |
| Margem EBITDA | Variação em pontos percentuais, também na fala | Nenhum |
| `CntMagicNumber` com valores ocultos | Sem barra e sem proporção | Nenhum |

**Para o PR 10D:** `_RaioXBody` é a única parte que depende da lente e recebe um `_RaioXData`; `PositionPriceView` é um componente próprio, que pode ir para a bancada. As velas e as compras dependem de um `PurchaseReadingHost` acima. O painel lateral a 1440 px não foi feito.

**Para o planejador:** na seção do PR 10C, as tarefas 10.3, 10.15 e 10.16 aparecem duas vezes, marcadas e desmarcadas, por causa da junção.

Conferência visual em imagens geradas por teste, com fontes reais e dados fictícios, em `evidencias/onda10/10c-raiox/`: 390 px no claro e 1440 px no escuro. As velas aparecem como um texto no lugar do gráfico, porque o teste não tem WebView. Não vistos: as velas reais com os pontos, navegador, aparelhos, leitor de tela real, ação dos EUA, ETF e `--profile`.

### Onda 10, PR 10C, Visão geral

Tarefa 10.19. A lente muda a faixa do topo e a ordem dos blocos. Nenhum bloco sai da tela: depois dos seis da lente vêm os demais. O que deixa a faixa aparece no bloco do assunto. Sem `LensCubit` vale Negócio.

| Onde | O que ficou diferente | Destino |
|---|---|---|
| lentes.md 3, faixa Preço | "Diferença para o CDI" não entrou: o domínio não entrega esse número pronto. A faixa tem rentabilidade, oscilação e distância do topo. A frase do gráfico de rentabilidade diz a diferença no período escolhido | Decidir |
| lentes.md 3, Maiores posições | P/L, P/VP e rendimento por posição não entraram: `/api/v1/portfolio/fundamentals` não tem modelo nem fonte de dados no app. Ficou a lista atual, com o mapa como segunda visão a partir de 1040 px | Tarefa nova |
| lentes.md 3, Risco e retorno | CDI e Ibovespa não entraram: não há oscilação deles no domínio | Decidir |
| graficos.md, Risco e retorno | A oscilação do servidor é anual e usa de 12 a 36 meses, e não 12. `CntRiskReturnScatter` ganhou `volatilityLabel`, e o eixo diz "Oscilação anual". O texto padrão e as imagens não mudaram | Confirmar |
| Variação do dia da carteira e mapa por mês ou em 12 meses | Não entraram: sem dado | Nenhum |
| telas.md e especificação atual, abas do gráfico | Patrimônio e rentabilidade eram abas de um cartão. A lente pede a rentabilidade em outro lugar, então ela virou bloco, com período próprio e o CDI já ligado. O histórico dos índices agora carrega ao abrir a tela, e não ao tocar na aba | Corrigir telas.md |
| Rentabilidade contra índices, lente Negócio | Com o período "Tudo", o acumulado aparece duas vezes: no indicador que saiu da faixa e na leitura do gráfico | Decidir |
| Metas e mercado | As metas saíram da coluna lateral e ficam ao lado da alocação. O mercado foi para a coluna lateral a partir de 1200 px, que termina muito antes do corpo | Confirmar |
| lentes.md 1, troca em 220 ms | Só a opacidade anima. Duas ordens na tela ao mesmo tempo perderiam o estado dos blocos | Nenhum |
| De onde veio o resultado | Por classe: valor atual menos o custo das posições de hoje, sem proventos nem vendas. Um ativo sem preço aparece sem valor. Um sem custo fica fora, e só "Parcial" no indicador avisa. Não há rota por classe: o cartão leva a Meus ativos | 10D |
| Proventos por mês e Renda | Usam a conta da tela Proventos, em `lib/app/overview_income.dart`, porque `portfolio` não pode importar `dividends`. Se a conta depende de eventos que só aquela tela busca, os blocos dizem que não há dado. A média pode diferir da que a API manda | Confirmar |
| `CntPeriodReturns`, `CntDistribution`, `CntDividendLadder` e `CntMagicNumber` | Não usados: lentes.md 3 não os pede para a carteira. `CntDistribution` segue sem tela aqui | Decidir |
| `CntReturnsTable` | O tracejado do mês em andamento quase some sobre o verde mais forte, no tema escuro | Corrigir na peça |

Conferência visual em oito imagens geradas por teste, com fontes reais e dados fictícios, em [evidencias/onda10/10c-visao-geral](evidencias/onda10/10c-visao-geral): as duas lentes em 390, 800 e 1440 px, um tema em cada, e valores ocultos em Preço 1440 px e Negócio 390 px. O painel de mercado está sem dados nas imagens. Não vistos: navegador, aparelhos, leitor de tela real, densidade compacta e `--profile`.

### Decisões do planejador após o PR 10C (28/12/2026)

PR 10C completo em `feat/ds-cume`, com `flutter analyze` limpo e 2824 testes verdes, imagens incluídas. `tasks.md` foi limpo das linhas de tarefa duplicadas pelas junções.

- **Raio-X.** Para o responsável confirmar: preço-teto com um método só; pior queda no retorno acumulado; saída das barras de 5 anos e da telha de crescimento; "Ver no Mercado". O bloco 6 segue "Checklist fundamentalista".
- **Lacuna nos demonstrativos.** O app distingue ausente de zero. A API declara os campos como não anuláveis e pode mandar zero no lugar de ausente: pendência do backend, fora desta mudança.
- **Visão geral.** Patrimônio e rentabilidade em blocos separados, com o histórico dos índices carregado ao abrir. Corrigir [telas.md](telas.md) na onda 9. Na onda 9: acumulado repetido em Negócio com "Tudo"; tracejado do mês em andamento sobre o verde no escuro; lateral curta a partir de 1200 px.
- **Sem dado no app:** fundamentos por posição (P/L, P/VP, rendimento), EV/EBITDA, vacância, rendimento do FFO, período do lucro por ação, situação do indicador, oscilação do CDI e do Ibovespa, tempo de recuperação da queda. `CntProvenance` e `CntPayoutBar` ficam sem uso em tela.
- **Velas do Raio-X com alfinetes.** Não vistas em navegador. Conferir no app compilado para a Web na onda 9.
- **PR 10D.** Bancada sem coluna presa, só rolagem vertical. Colunas de Negócio limitadas ao que o app lê hoje (`dy12m`, `yoc12m`). `overviewLens` sobe para `core` se a bancada precisar.

### Onda 10, PR 10D

Tarefas 10.20 a 10.23. A bancada é um modo de Meus ativos a partir de 1200 px, ligado em Conta, na barra de comandos ou no botão ao lado dos filtros. Desligada, ou em telas menores, a lista é a de antes. O estado e as colunas ficam no aparelho, em `BenchCubit`.

| Onde | O que ficou diferente | Destino |
|---|---|---|
| lentes.md 4, lente Negócio | P/L e P/VP não entraram: `PortfolioAssetEntity` não tem os campos, e `/api/v1/portfolio/fundamentals` não tem modelo no app | Tarefa nova |
| lentes.md 4, minigráfico de 30 dias | A cotação traz até cinco fechamentos (`LiveQuoteEntry.sparkline`). A coluna se chama "Recente" | Decidir |
| lentes.md 4.2 e 5 | Ainda citam `TableView.builder` e a primeira coluna presa, recusados na 10.1. A grade é um `ListView.builder` de altura fixa | Corrigir lentes.md |
| Densidade confortável | lentes.md diz 56, o código usa 52. Não mexi | Corrigir lentes.md |
| Densidade em Conta | "Bancada" é a terceira opção, só a partir de 1200 px. Não vai para o perfil: o contrato só conhece as outras duas, e a escolhida antes fica guardada | Nenhum |
| Um só ponto de tabulação | O corpo é um. Os títulos que ordenam são paradas à parte, para ordenar sem mouse | Confirmar |
| Ordenação anunciada | Pelo valor do título ("Crescente" ou "Decrescente"), que muda com o foco nele. Não há aviso à parte | Conferir com leitor de tela |
| Botão de registrar da linha | Fora da ordem de foco: a tecla é R. Só a linha sob o ponteiro monta o botão com dica. Nas outras fica o ícone, que também responde ao toque | Nenhum |
| Rodapé | Média pelo saldo só em hoje, rendimento e rendimento sobre o custo. "Sobre o custo" é resultado ÷ custo. Rentabilidade, do topo e oscilação ficam sem total: a média não é o número da carteira | Confirmar |
| Do topo | Sobre os fechamentos mensais do relatório, em texto neutro | Nenhum |
| Seletor de colunas | `CntPopover` com caixas, e não `CntFilterMenu`, que é de escolha única | Nenhum |
| Colunas que não cabem | Saem pela direita, mas o saldo fica sempre. O aviso "Mais N colunas" abre o seletor | Nenhum |
| Classes | A bancada é uma lista única, sem "Por classe" | Confirmar |
| Painel lateral | Não segue as setas: Enter troca o ativo. A 1440 px, com a barra lateral aberta, a tabela ao lado dele mostra três colunas | Confirmar |
| Tokens | `CntSize.benchRow` 32, `benchPanel` 480 e `logoXs` 20 | Nenhum |

**Para a onda 9:** a troca de lente e a abertura do painel não têm animação. No painel, a roda do mouse sobre as velas fica com o gráfico e não rola o painel. Uma dica aberta pelo ponteiro fica com o primeiro Esc, comportamento do Flutter. A leitura por leitor de tela real não foi feita.

Conferência visual em sete imagens geradas por teste, com fontes reais e dados fictícios, em [evidencias/onda10/10d](evidencias/onda10/10d). Também no app compilado para a Web (`tool/ux_sim`), num Chrome sem janela, 1440 por 1000 no escuro: Ctrl K, setas, J, L, ?, C, Enter, /, Esc e G, e o começo das velas no painel. Não vistos: ⌘ no macOS, Conta no navegador, posição de outra moeda com valores ocultos, texto a 200% (só sem estouro, em teste) e aparelhos. Medidas em [medidas.md](evidencias/medidas.md).

### Decisões do planejador após o PR 10D (28/12/2026)

- **Bancada.** Aceita como está: a partir de 1200 px, lista única, sem coluna presa, com "Recente" no lugar de "30 dias" (a cotação traz até cinco fechamentos). O responsável revê os itens de "confirmar" da seção do PR 10D.
- **Onda 9 em duas etapas.** 9A, código: 9.1 a 9.4, a remoção aprovada na 8.9 e as pendências de componente anotadas nos blocos anteriores. 9B, medição, documentos e aceite: 9.5, 9.6 na Web, 9.8, 9.10 sem o arquivamento, os textos das especificações e a conferência do app compilado.
- **Ficam abertas, com motivo:** 0.1 e 9.7 (aparelho Android e iOS), a parte de Android da 9.6, 9.9 (teste com cinco pessoas) e o arquivamento da 9.10 (depois do merge).

### Onda 9, etapa 9A

| Tarefa | O que ficou diferente | Destino |
|---|---|---|
| 9.1 | Os números já rolavam nas três áreas. Entrou só o teste. Nos quadros da rolagem nada se reconstrói; no fim, só o próprio número. Patrimônio e cartões de índice são testados no widget da tela; a cotação, com os dois componentes que o Raio-X e o Mercado usam, e não nas telas inteiras | Nenhum |
| 9.2 | Importação concluída aparece dentro da própria tela de conclusão, e não como aviso flutuante: o aviso ficaria atrás do véu da gaveta. A arte passa a ser `novoTopo` e a onda toca uma vez por arquivo enviado | Corrigir [componentes.md](componentes.md) |
| 9.2 | O primeiro registro espera o aviso "Compra de ... registrada" fechar, para não levar o "Desfazer". Não aparece se a pessoa desfizer ou se outro aviso tomar o lugar | Nenhum |
| 9.2 | Correção em `CntToast`: o aviso que estava saindo ouvia o seguinte e o fechava | Nenhum |
| 9.3 | [padroes.md](padroes.md) 5.3 diz "linha" em `light` na tabela e em `selection` no texto. Valeu `selection` | Corrigir o texto |
| 9.3 | O nível vem do componente: aviso de sucesso em `medium`, aviso de erro, campo recusado e botão de perigo em `heavy`. As mensagens de conclusão da carteira, que apareciam como informação, viraram aviso de sucesso | Nenhum |
| 9.4 | `CntChartReference` ficou: `portfolio_return_comparison.dart` o usa | Nenhum |
| Bases dos gráficos | `CntChartItems` e `ChartCellBoard` não foram unificadas. A leitura do código mostra duas navegações (uma lista e uma grade com colunas presas e rolagem) e duas tabelas de desenho diferente. Juntar mudaria imagens | Decidir se vale outra mudança |
| Visão geral | Em Negócio com "Tudo", o indicador do bloco passa a dizer o retorno do mês, com "Em mês/ano" embaixo, e o gráfico diz o acumulado. Nos outros períodos volta o acumulado. O rótulo é "Rentabilidade" nos dois casos | Confirmar |
| `CntReturnsTable` | O tracejado do mês em andamento usa a tinta do número da célula | Nenhum |
| Foco do Material | Saíram o tema de caixa, opção e interruptor e `cntSearchDecoration`, sem uso. `CntFieldWell` mantém a borda `primary` com halo, que é o que [componentes.md](componentes.md) pede para campo. O tema de campo do Material continua para o calendário em modo de digitação | Nenhum |
| Troca de lente | A Visão geral e o Raio-X já esmaeciam. Faltava a bancada. A opacidade única virou `CntLensFade` | Nenhum |
| Painel da bancada | Entra em 320 ms e sai em 220. A largura da tabela muda de uma vez, na abertura e no fim da saída, para as linhas não se refazerem a cada quadro | Nenhum |
| Roda sobre as velas | Limitação do iframe na Web: o evento fica no documento de dentro e não chega ao Flutter. Conclusão pela leitura do código, sem medir no navegador. Não foi contornada | Nenhum |
| CI | O job `integration` passa a rodar `test/file_drop_web_test.dart` e `tv_chart_check.cjs`, com Node 22. Exercitado só no Windows | Conferir no primeiro PR |
| 9.8 | A nota fica na Visão geral, abaixo dos indicadores, até fechar ou até a próxima abertura. Quem abre o app sem carteira não a recebe depois. O título entrou em `CntVoice` e não está na lista de [assinatura.md](assinatura.md) 7 | Acrescentar à lista |

**O que sobra nos inventários.** Material: zero. Literais, com o motivo:

- Prova do portão de direção (`direcao_cume*`), com tema próprio: todas as cores, opacidades e tamanhos de ícone, e parte dos demais.
- PDF (`tax_document`): três tamanhos de fonte, dois raios e oito espaços. [telas.md](telas.md) manda manter.
- Desenho calculado: a fonte de `cnt_pin_chart`, que não muda, o raio por barra de `cnt_chart_plot` e o do logotipo em `cnt_primitives`.
- Durações que não são movimento: espera de rede em `dio_client`, digitação em `market_search_bloc` (350 ms, e não os 300 de [tokens.md](tokens.md)) e o prazo de 1 ms de `quote_freshness`.
- Medidas de um componente: osso de `cnt_area_skeleton`, ficha de `cnt_quote_tile`, campo de `cnt_slider_field` e as larguras de demonstração do catálogo. `cnt_stat_strip` é falso positivo.

**Para a etapa 9B:** vibração e gestos não foram vistos em aparelho, nem as animações no navegador. `openspec/antigravity/reference/cnt_tradingview_chart.dart` ainda cita `CntTradingViewHeightHelper`, que saiu. `openspec validate` avisa que o arquivamento recusaria a mudança: o cabeçalho "Temas grafite sóbrio e claro neutro" não existe na especificação de `shell-and-design-system`.


### Onda 9, etapa 9B

Conferência no app compilado para a Web (`tool/ux_sim`, dados fictícios), Chrome 159 sem janela, por roteiro. Capturas em [evidencias/onda9](evidencias/onda9). Nenhuma página registrou erro no console.

**Visto no navegador**

| Tela | O que foi visto |
|---|---|
| Visão geral | As duas lentes, claro e escuro, com e sem valores ocultos, 1440 e 390 px. A troca de lente muda a faixa. A parte abaixo de 2.700 px só foi vista em parte |
| Meus ativos e bancada | Por classe e lista; bancada nas duas lentes; setas, Enter e Esc |
| Raio-X | WEGE3 nas duas lentes, HGLG11 em Negócio com valores ocultos, VOO em Preço. Velas reais com as compras, a venda, os proventos e a linha do preço médio, e a etiqueta de cada um nos dois temas |
| Painel da bancada a 1440 px | Desliza com o quadro das velas dentro, sem saltos na saída. Na entrada, o gráfico só aparece perto do fim |
| Mercado, Proventos, Imposto de Renda, Conta | Claro e escuro. Valores ocultos em Proventos, Imposto e Conta. As três primeiras também em 390 px |

Com valores ocultos, dinheiro e quantidade ficaram cobertos e os percentuais, à vista. O esmaecer da troca de lente não apareceu nas capturas, por serem espaçadas demais: só tem teste.

**Não aberto:** Extrato, Pendências, Risco e metas, Panorama, Explorar, Independência, Registro, Arquivos, Administração e a entrada; 768 px; alto contraste; texto a 200%; Safari e Firefox; aparelhos; leitor de tela real.

**Corrigido**

| Onde | O que mudou |
|---|---|
| Eixo das velas | RSI e volume saíam com seis casas ("82,780502"). Agora têm duas casas ou nenhuma, e só número pequeno usa mais. Entrou um caso em `tv_chart_check.cjs` |
| Simulação | As velas eram aleatórias, os resultados não existiam e todo ativo era tratado como ação. As velas passam pelas compras fictícias, e o tipo do ativo e os dez anos de resultados existem |

**Encontrado e não corrigido:** a lista está em [pendencias.md](../../../docs/design-system/pendencias.md), "Defeitos e alvos não atingidos". Os dois que pedem decisão são o peso do pacote (+255 KB com gzip, alvo de +150 KB) e as velas sem resposta ao ponteiro quando a árvore de leitura está ligada.

**Desvios**

| Onde | O que ficou diferente | Destino |
|---|---|---|
| Delta de `shell-and-design-system` | O requisito do tema claro passou de `MODIFIED` para `REMOVED` do nome antigo e `ADDED` do novo. `RENAMED` não serve: a ferramenta recusa perder o cenário "Tema claro em papel quente". `ux-experiencia-clara` faz a mesma troca | A segunda a ser arquivada retira essa parte |
| "Privacidade Inline Seletiva" | O texto foi encurtado, e a lista do que é coberto foi para os cenários. O sentido não mudou | Nenhum |
| "Origem do indicador" | Pedia fonte, período e defasagem por indicador, e o app diz fonte e data por bloco. O requisito foi ajustado ao código | Responsável: aceitar ou manter como tarefa |
| "Resposta em frase" e "Regressão visual automatizada" | Diziam "todo gráfico" e quatro temas. Agora dizem o que existe | Responsável |
| [acessibilidade.md](acessibilidade.md) | Também foi copiado para `docs/design-system/`, porque padroes.md aponta para ele | Nenhum |
| Cópias em `docs/design-system/` | Os endereços para a pasta da mudança quebram ao arquivar | Ajustar no arquivamento |
| Barra inferior | `AGENTS.md` e a regra 03 diziam "Explorar" na quarta aba. O app tem "Proventos" | Corrigido |

### Junção com main

PRs #63 a #67: rentabilidade por ativo e por classe do resumo da API, custo estimado pela API, classe sem preço, rótulo do desdobramento e script de comparação. As regras, os campos, os textos e os contratos de `main` entraram inteiros. A apresentação é a desta mudança.

| Conflito | Decisão |
| --- | --- |
| `assets_page.dart` | A classe usa o resumo gerencial e passa `returnNote`. `masked` não volta: `AssetClassRow` já não o recebe, porque percentual não é sensível |
| `asset_class_row.dart` | A nota entra na linha de apoio, em `caption` com `textSecondary` |
| `asset_perspectives.dart` | Os detalhes mostram o motivo da rentabilidade ausente. O saldo inteiro no celular fica |
| `security_raiox_pane.dart` | Importações desta mudança, mais `return_reasons.dart` e `_returnNote` |
| `security_raiox_pane_bonds.dart`, `security_raiox_pane_listed.dart` | Continuam apagados. A nota foi para `_return`, em `security_raiox_pane_position.dart`, que atende renda fixa e ativos listados |
| `management_returns_table.dart` | Os motivos vêm de `returnReasonLabel`, e a tabela interna sai. A quantidade continua na coluna de valor |
| `returns_audit.dart`, `test/returns_audit_test.dart` | Continuam apagados: nenhuma tela de `main` usa `ReturnsAudit`. A alteração descartada escrevia "Quantidade ajustada pelo desdobramento" no mês com `estimate == 'split_adjusted'`. O texto continua em `returnReasonLabel`, com a asserção em `class_returns_test.dart` |

| Teste de `main` | Adaptação |
| --- | --- |
| `security_raiox_bff_profiles_test.dart` | O ativo listado escreve "+12,34% de rentabilidade · Estimada", e não "Rentabilidade +12,34% · Estimada" |
| `ux_honest_states_test.dart` | Sem o argumento `masked` |

| Onde | O que ficou sem os dados novos | Destino |
| --- | --- | --- |
| Bancada, coluna Rentabilidade | Mostra o valor do resumo, sem a marca de estimativa e sem o motivo da ausência. A lista também não os mostra na linha | Decidir se a célula ganha a marca |
| Raio-X, retornos mensais e janelas | Continuam na série mensal estrita. O resumo por ativo só traz o acumulado, e os dois números podem divergir | Nenhum, até a API publicar os meses |
| Visão geral, risco e retorno por classe | Usa 12 meses fechados da série estrita. O resumo por classe só traz o acumulado | Nenhum, até a API publicar os meses |
| Raio-X, aviso de posição sem preço ou custo | Mostra a rentabilidade sem dizer que é estimada, como em `main` | Decidir |
