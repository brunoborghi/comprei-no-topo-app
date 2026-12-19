# Proposal

## Why

A validação prática do aplicativo na Web e no emulador Android (`Pixel_9`) revelou pontos de atrito visual e funcional: paleta de gráficos desalinhada com o roxo Obsidian nos temas Dark e Light, bug de tema ao alternar claro/escuro dentro do drawer/bottom sheet, cards 2x2 truncando valores no mobile, sliders grosseiros, jargões técnicos no menu de conta, Boletim Focus centralizado no mobile e a lista da Carteira plana com o filtro redundante `Pagadores` em vez de agrupamento por classe de ativo com resumo consolidado.

## What Changes

- **Paleta harmonizada de gráficos (Dark & Light)**: calibrar `assetClassColors` e cores de benchmarks no `CntColors` com variantes distintas para Obsidian Dark e Editorial Light, ornando com o violeta da marca e preservando contraste WCAG AA.
- **Fix do bug de troca de tema no Drawer / Bottom Sheet**: corrigir `showCntRightDrawer` em `lib/core/widgets/cnt_primitives.dart` para resolver `sheetCtx.cnt` e `sheetCtx.cntText` dentro do `builder`, eliminando a mistura de fundo escuro com cards claros (e vice-versa).
- **Nomenclaturas amigáveis de produto**:
  - Renomear *"Previdência / Produtos Customizados"* para **"Outros Ativos"** em botões, atalhos e cabeçalhos.
  - Renomear *"Infraestrutura & Sincronização"* para **"Conexão & Nuvem"**, com **"Cotações e IA"** (`Online`) e **"Carteira na Nuvem"** (`Sincronizada`).
- **Cards KPI 2x2 responsivos no mobile**: evitar truncamento de valores monetários (`FittedBox(fit: BoxFit.scaleDown)` nos valores principais), usar títulos mais concisos e evitar cortes em subtítulos densos (Visão Geral e Simulador FIRE).
- **Sliders editoriais refinados (`CntSlider`)**: substituir o `Slider` padrão Material 3 (bolão e pontinhos grosseiros) por um componente fino e preciso (`3px` de trilho, thumb compacto com borda sutil e `CntHaptics.selection()`).
- **Boletim Focus BCB full-width (Mobile e Desktop)**: corrigir o `Container` do Focus em `overview_sections.dart` para ocupar 100% da largura alinhado aos cards de índice acima em qualquer viewport.
- **Alinhamento global de altura em linhas de cards (`CntEqualHeightRow`)**: garantir em toda a plataforma que cards exibidos lado a lado na mesma linha (ex.: Visão Geral, Proventos, Risco/Cerrado, FIRE, Notícias e Explorar) sempre estiquem para igualar a altura do card mais alto da linha, eliminando bordas inferiores desalinhadas.
- **Limpeza do filtro `Pagadores` & Carteira agrupada por Classe de Ativo (estilo Status Invest)**:
  - Remover o `CntSegmentedTabs` (`Carteira / Pagadores`) do topo da aba Carteira, movendo o filtro opcional "Somente pagadores de proventos" para dentro do painel `Filtros`.
  - Agrupar os ativos da Carteira por **Classe de Ativo** (100% client-side a partir de `PortfolioSnapshotEntity`, sem novo backend) com cabeçalho resumido expansível por classe: cor da classe, nome, contagem de ativos, total da classe, `% da carteira`, valor investido e rentabilidade (`R$` e `%`), mantendo alternador rápido `Por Classe` / `Lista`.

## Capabilities

### Modified Capabilities
- `shell-and-design-system`: Nova paleta de gráficos calibrada para Dark e Light, correção de reatividade de tema em `showCntRightDrawer`, novo componente `CntSlider`, nomenclaturas amigáveis (*Outros Ativos*, *Conexão & Nuvem*) e cards KPI responsivos no mobile sem truncamento de valores.
- `portfolio-overview`: Boletim Focus BCB em largura total no mobile e cards 2x2 com leitura confortável.
- `assets-and-custom-curves`: Remoção do switcher `Pagadores` do topo da Carteira e introdução da visualização agrupada por Classe de Ativo com resumo consolidado por classe (estilo Status Invest).

## Impact

- **Design System & Core**: `lib/core/theme/cnt_theme.dart`, `lib/core/widgets/cnt_primitives.dart`, `lib/core/widgets/cnt_command_bar.dart`, `lib/core/navigation/app_destination.dart`.
- **Auth Menu**: `lib/features/auth/presentation/widgets/auth_account_button.dart`.
- **Visão Geral & Gráficos**: `lib/features/portfolio/presentation/widgets/overview_sections.dart`, gráficos em `lib/features/portfolio/` e `lib/features/dividends/`.
- **Carteira (Ativos)**: `lib/features/assets/presentation/pages/assets_page.dart`, `lib/features/assets/presentation/widgets/custom_products_overlay.dart`.
- **FIRE & Formulários**: `lib/features/explore_fire_tax/presentation/pages/fire_simulator_page.dart` e telas que usam `Slider`.
- **Testes**: testes unitários de agrupamento por classe + testes de widget para `showCntRightDrawer` (troca de tema), `CntSlider` e cards KPI no mobile.
