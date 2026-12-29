## Rodada autenticada da fase 2

[Resultados das 20 combinações e inspeção a 200%](homologacao.md). Os registros subsequentes preservam as rodadas anteriores.

# Evidências — ux-phase-2-design-system

Data: 2026-12-23 (America/Sao_Paulo). Base: `feat/align-assets-news-and-pager`, HEAD `f13e7c0`, com alterações locais preexistentes (incluindo artefatos não rastreados do OpenSpec). Flutter 3.50.3 / Dart 3.14.3 e Widgetbook 3.25.0. Execução em cópia isolada do working tree: o repositório original estava fora da raiz gravável. Nenhuma mudança de persistência, rota, autenticação, fórmula financeira ou dependência. Não houve commit, merge, deploy nem escrita de dados reais.

## Inventário e decisões

- **DS04:** `CntPressable` apresenta contorno de foco do token `focus`; segmentos, abas e chips anunciam a seleção. Segmentos ativos têm contorno, rótulos completos e adaptação de largura/escala; não usar Material SegmentButton/FilterChip. Alvos de seleção e botões temáticos são de 44 dp ou mais, inclusive em densidade compacta. O campo de busca mantém o mínimo contratual de 48 dp. O campo editorial usa foco contrastante, ajuda flexível e anúncio de erro.
- **DS01:** `CntMaskedValue` conserva tipografia tabular, neutraliza cor direcional quando mascarado e anuncia “Valor protegido”; `CntMarketValue` mantém os estados públicos zero, negativo e indisponível. Sem alterar o cálculo ou o significado dos dados.
- **DS02/03:** barra de consulta, ordenação, paginação e recuperação existentes foram preservadas. `CntListSkeleton` anuncia a carga uma vez via região ativa. O catálogo de skeletons usa geometria do texto também em escala ampliada e pausa/redução de movimento. Não promover variantes à produção sem aceite explícito e comparação com dados reais; decisões por superfície em [pilot.md](../2026-12-29-improve-portfolio-ux/pilot.md).
- **DS05/06:** casos de formulário, feedback, painel e controles ativos/desabilitados no Widgetbook; ver [inventário por grupo](../2026-12-29-improve-portfolio-ux/design-system.md#consolidação-da-fase-2-2026-12-23). Não assumir que fixtures substituem os fluxos de escrita tratados na fase 1. Não foi necessária nova biblioteca; Carbon permanece referência de interação, identidade e tokens Cnt preservados.

## Gates técnicos (reprodutíveis)

| Comando na raiz do app | Resultado observado |
| --- | --- |
| `flutter test --no-pub --reporter expanded` | **385 passaram, zero falhas**, incluindo `test/widgetbook`, `test/core/widgets` e `test/features/portfolio_assets_dividends_depth_test.dart`. |
| `flutter analyze --no-pub` | **No issues found**. |
| `openspec validate ux-phase-2-design-system --strict` | **Change is valid**. |
| `flutter build web --no-pub --release --target lib/widgetbook/main.dart` | Compilação release do Widgetbook concluída; dry-run Wasm bem-sucedido. |

Para executar neste ambiente, o SDK foi copiado para a raiz gravável, com package_config existente e dependências em cache; não houve atualização de dependências. `flutter pub get` não conseguiu resolver pela rede. Os comandos acima foram executados via snapshot do flutter_tools e configuração local `--no-pub`. Não confundir o build release do catálogo com o build do app autenticado.

Durante desenvolvimento, a primeira rodada revelou uma regressão no alinhamento de segmentos expandidos em mobile (teste preexistente `mobile_foundation_test.dart`); corrigidos o fallback de largura e a preservação de segmentos lado a lado. A suíte completa voltou a passar. As primeiras falhas da nova suíte (setup Material/semântica) foram corrigidas no harness; nenhuma falha restante no reteste final.

### Matriz Widgetbook automatizada

`test/widgetbook/design_system_preview_test.dart`: 53 testes (44 combinações de seleção compacta: 11 larguras × 4 paletas; 8 combinações de formulário/valores: 390/1200 × 4 paletas; 1 teclado/foco em desktop grafite). Escala 100% em 390/1200 e 200% nas demais larguras; medidas reais do alvo, toque fora do texto, estado selecionado na árvore semântica, Tab/seta/Enter, erro de formulário, máscara e indicador público. Quatro paletas: Papel quente, Grafite sóbrio e variantes alto contraste. Todos passaram.

`test/widgetbook/skeleton_preview_test.dart`: 30 combinações (5 superfícies × 320/390/1200 × 2 temas). Com texto a 200% em 320 dp: igualdade de altura da proposta/conteúdo com quebra de texto, anúncio de carga, pausa, variante atual e redução de movimento. Todos passaram. A comparação usa conteúdo fictício, não dados da carteira.

`test/widgetbook/explore_pilot_test.dart`, `test/widgetbook/portfolio_filters_test.dart` e `test/features/portfolio_assets_dividends_depth_test.dart`: preservam resultados, filtro, ordenação/paginação, clique aos 80 ms e 315 ms e deslocamento do alvo de limpeza abaixo de 1 dp. O extrato também tem teste de página com cubit controlado. A tabela abaixo registra **somente fixtures locais** (P = passou); não representa sessão autenticada.

| Superfície | 390 Papel | 390 Grafite | 1200 Papel | 1200 Grafite | Fonte |
| --- | --- | --- | --- | --- | --- |
| Explorar Ativos | P | P | P | P | explore_pilot_test |
| Meus Ativos | P | P | P | P | portfolio_filters_test |
| Proventos e Extrato | P | P | P | P | portfolio_filters_test + portfolio_assets_dividends_depth_test |
| Notícias | P | P | P | P | portfolio_filters_test |
| Calendário | P | P | P | P | portfolio_filters_test |

## Evidências visuais do catálogo e homologação pendente

O build do Widgetbook foi servido localmente em endereço loopback; a abertura no navegador integrado e no Chrome local retornou `ERR_CONNECTION_TIMED_OUT`. Como alternativa, a história real de seleção/foco foi renderizada fora do navegador com as fontes oficiais IBM Plex carregadas offline. As quatro capturas foram inspecionadas, com rótulos completos e sem cortes ou sobreposições observados:

| Viewport | Papel quente | Grafite sóbrio |
| --- | --- | --- |
| 390 × 844 | [Captura](evidence/widgetbook-controls-390-papel.png) | [Captura](evidence/widgetbook-controls-390-grafite.png) |
| 1200 × 844 | [Captura](evidence/widgetbook-controls-1200-papel.png) | [Captura](evidence/widgetbook-controls-1200-grafite.png) |

Reproduzir: `flutter test --no-pub --update-goldens test/widgetbook/phase2_capture.dart` (4 capturas, teste manual separado da suíte de regressão). As imagens e a matriz automatizada são de histórias com fixtures locais, não de uma sessão autenticada. Não foi executado ensaio em Android/iOS físicos nem navegação interativa no navegador com o build atualizado.

O catálogo já desabilitava o download de fontes em runtime, mas não empacotava IBM Plex. Incluídos os arquivos TTF estáticos oficiais de Sans (Light, Regular, Medium, SemiBold, Bold) e Mono (Regular), sem modificações, de [IBM/plex](https://github.com/IBM/plex), com `assets/fonts/LICENSE.txt` (SIL OFL 1.1). As famílias e pesos são registrados estaticamente em `pubspec.yaml` e usados por `CntTheme`, mantendo a identidade tipográfica e eliminando downloads e carregamento assíncrono em runtime. O `FontManifest.json` do build release confirma as duas famílias, cinco pesos de Sans e Mono Regular; todos os seis TTFs e a licença estão no bundle. A primeira tentativa com GoogleFonts e assets revelou callbacks de alteração de fontes no encerramento dos testes; a declaração estática foi adotada para removê-los.

Para completar 7.2/7.3: iniciar o app atualizado em ambiente isolado e autenticado, abrir cada uma das cinco superfícies em 390/1200 e Papel/Grafite. Com lista rolada, aplicar filtro, buscar termo inexistente, limpar nos dois tempos, conferir teclado/retorno e contagem, posição, foco, seta e comandos/pager. Registrar os 20 resultados e exceções, sem dados pessoais. Para 7.5: comparar as cinco amostras no Widgetbook com conteúdo real e escala 200%, aprovar ou rejeitar por superfície; integrar Explorar primeiro somente após aceite. Não arquivar o delta enquanto esses itens estiverem pendentes.

## Reprodução manual do catálogo

`flutter run -d chrome -t lib/widgetbook/main.dart`: abrir **Design System financeiro** e **Skeletons**, alternar os addons de viewport, tema, escala e semântica. Usar mouse, toque emulado, Tab, setas e Enter. A referência é [IBM Carbon – busca](https://carbondesignsystem.com/components/search/usage/) e [filtros](https://carbondesignsystem.com/patterns/filtering/), sem copiar CSS nem substituir o Design System Cnt.

## Consolidação visual

[Relatório e reprodução](carbon.md). A matriz atual cobre 39 exemplos em oito grupos, incluindo cinco skeletons oficiais em Feedback, e mais cinco casos de busca. O inventário abaixo registra a rodada anterior.

## Biblioteca do roadmap 2.2

O item de testes anterior não cobria a construção da biblioteca. A árvore padrão de lib/widgetbook/main.dart registra 29 componentes de catálogo e 33 casos de uso. A contagem inclui demonstrações, componentes existentes e propostas. O menu separa oito grupos, cinco buscas e cinco propostas. Para consultar as telas históricas, executar `flutter run -d chrome -t lib/widgetbook/main.dart --dart-define=CATALOG_LEGACY=true`. O build padrão usa `flutter build web --no-pub --target lib/widgetbook/main.dart --output build/widgetbook-pilot --no-web-resources-cdn --no-wasm-dry-run`.

| Grupo | Inspeção | Implementação |
| --- | --- | --- |
| 01 Fundamentos | Cores e camadas, tipografia, borda e densidades | CntColors, CntTextStyles e CntDensity |
| 02 Ações | Hierarquia, ícone, desabilitado, menu, abas e foco | Botões do tema e CntActionMenu |
| 03 Formulários | Preço obrigatório, classe, data, seleção múltipla, exclusiva e preferência | CntFieldWell, CntSelectField, CntDateField e controles do tema |
| 04 Dados financeiros | KPI, moeda, taxa, múltiplo, ausência e privacidade | CntMaskedValue e CntMarketValue |
| 05 Visualização | Ordenação, cartões, página, lista e gráficos | ExplorePilot, CntPager e gráficos Cnt |
| 06 Navegação | Retorno por nível, abas desktop e barra mobile | CntBreadcrumbs e destinos locais |
| 07 Feedback | Alertas, carga, falha, nova tentativa e vazio | CntNotice e estados do piloto |
| 08 Sobreposições | Cancelar diálogo, abrir painel e folha | showCntRightDrawer e CntBottomSheetContainer |
| 09 Busca e filtros | Explorar, Meus Ativos, Proventos e Extrato, Notícias e Calendário | Controles do produto em exemplos locais |
| 10 Propostas | Atual, Proposta e Conteúdo | Comparativos sem promoção automática |

Na árvore de trabalho atual, 232 testes aprovados com `flutter test --no-pub test/widgetbook test/core/widgets test/features/portfolio_assets_dividends_depth_test.dart`. A suíte component_library_test.dart cobre estrutura e dez exemplos novos nos dois temas, interações a 390 e 1200 dp e renderização a 320 dp com texto a 200%. Análise estática de lib/widgetbook, test/widgetbook, cnt_controls.dart e cnt_primitives.dart limpa. Os cinco controles novos em cnt_controls.dart estão disponíveis para adoção. A demonstração local não comprova adoção ou homologação autenticada.
