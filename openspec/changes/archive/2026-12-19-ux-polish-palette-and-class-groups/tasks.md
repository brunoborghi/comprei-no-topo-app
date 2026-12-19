# Tasks

## 1. Paleta Harmonizada de Gráficos (Dark & Light) & Fix de Tema no Drawer

- [x] 1.1 Calibrar paletas distintas de gráficos (`assetClassColors` e benchmarks) para Obsidian Dark e Editorial Light em `lib/core/theme/cnt_theme.dart`, atualizar os gráficos analíticos para consumir a paleta do tema ativo (`context.cnt`) e validar `flutter analyze` + `flutter test`.
- [x] 1.2 Corrigir `showCntRightDrawer` em `lib/core/widgets/cnt_primitives.dart` para resolver `sheetCtx.cnt` e `sheetCtx.cntText` dentro de `buildContent(sheetCtx)` e adicionar teste de widget alternando o tema com o drawer aberto para garantir atualização completa de fundo, bordas e cabeçalho.

## 2. Sliders Editoriais & Nomenclaturas Amigáveis

- [x] 2.1 Criar `CntSlider` (trilho `3px`, thumb compacto sem pontinhos grosseiros, `CntHaptics.selection()`) em `lib/core/widgets/cnt_primitives.dart`, substituir os `Slider` padrão em `fire_simulator_page.dart` (e demais telas) e adicionar teste de widget verificando interação e atualização de valor.
- [x] 2.2 Atualizar nomenclaturas para **"Outros Ativos"** (em vez de *Previdência / Produtos Customizados*) e **"Conexão & Nuvem"** (*Cotações e IA* / *Carteira na Nuvem* em vez de *Infraestrutura & Sincronização* / *Backend Cloud Run API* / *Banco Firestore Nomeado*) em `auth_account_button.dart`, `assets_page.dart`, `custom_products_overlay.dart`, `cnt_command_bar.dart` e `app_destination.dart`, verificando com busca no repo e `flutter test`.

## 3. Responsividade & Alinhamento Global de Cards (`CntEqualHeightRow`)

- [x] 3.1 Ajustar cards KPI 2x2 no mobile (Visão Geral e Simulador FIRE) com `FittedBox(fit: BoxFit.scaleDown)` nos valores monetários principais e títulos/subtítulos concisos para eliminar truncamentos com `...`, verificando via teste de widget em viewport mobile (`390x844`).
- [x] 3.2 Ajustar o banner `Boletim Focus BCB` em `lib/features/portfolio/presentation/widgets/overview_sections.dart` para `width: double.infinity` alinhado à grade de índices acima (Mobile e Desktop) e validar em ambos os viewports.
- [x] 3.3 Criar helper reutilizável `CntEqualHeightRow` (`IntrinsicHeight` + `CrossAxisAlignment.stretch`, sem `LayoutBuilder` interno) em `lib/core/widgets/cnt_primitives.dart`, auditar e aplicar em todas as linhas de cards lado a lado da plataforma (Visão Geral, Proventos, Risco/Cerrado, FIRE, Notícias e Explorar), e adicionar testes de widget em viewport Desktop (`1440x900`) confirmando alturas idênticas entre cards irmãos e zero erros de layout.

## 4. Carteira Agrupada por Classe de Ativo (Estilo Status Invest) & Limpeza de `Pagadores`

- [x] 4.1 Implementar serviço puro de agregação por classe (`AssetClassSummaryService`) calculando total, `% da carteira`, custo investido, lucro/prejuízo (`R$` e `%`), DY ponderado e contagem de ativos a partir de `PortfolioSnapshotEntity`, com testes unitários cobrindo múltiplas classes e carteira vazia.
- [x] 4.2 Remover `CntSegmentedTabs` (`Carteira / Pagadores`) do topo de `lib/features/assets/presentation/pages/assets_page.dart` (movendo o filtro "Somente pagadores de proventos" para dentro do painel `Filtros`) e renderizar a carteira agrupada por Classe de Ativo com cabeçalhos expansíveis resumidos + alternador rápido `Por Classe` / `Lista`, validando com teste de widget, `flutter analyze` e `flutter test`.
