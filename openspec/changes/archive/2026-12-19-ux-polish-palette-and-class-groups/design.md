# Design

## Context

Veja `proposal.md` para o levantamento completo originado da validação na Web e no emulador Android (`Pixel_9`). Todos os ajustes são aditivos ou correções pontuais no cliente Flutter (Repo B), sem necessidade de novos endpoints backend.

## Goals / Non-Goals

**Goals:**
- Harmonizar a paleta de gráficos com o Obsidian Violet tanto no Dark quanto no Light, com contraste WCAG AA.
- Corrigir o bug de tema reativo em `showCntRightDrawer` e o alinhamento do Boletim Focus na Visão Geral mobile.
- Eliminar truncamento de números financeiros nos cards 2x2 mobile e substituir sliders grosseiros por `CntSlider`.
- Reorganizar a Carteira em seções agrupadas por Classe de Ativo com resumo consolidado estilo Status Invest (100% client-side a partir de `PortfolioSnapshotEntity`).

**Non-Goals:**
- Não alterar contratos HTTP ou Firestore para o agrupamento por classe (todos os dados já existem em `PortfolioSnapshotEntity`).
- Não redesenhar o layout desktop das abas não afetadas.

## Decisions

1. **Paleta de gráficos separada por tema em `CntColors`**
   - *Escolha*: adicionar `chartAssetClassColors` e `chartBenchmarkColors` (ou getters temáticos em `CntColors` para Dark e Light) mantendo retrocompatibilidade dos nomes estáticos quando necessário.
   - *Paleta harmonizada com Obsidian Violet*:
     - **Obsidian Dark**: Ações BR `#A78BFA` (Violeta luminoso), FIIs `#38BDF8` -> substituído por `#2DD4BF` (Teal esmeralda suave), Stocks EUA `#60A5FA` (Azul safira suave), Tesouro `#FBBF24` -> `#F59E0B` (Âmbar dourado), Renda Fixa `#818CF8` (Índigo suave), Previdência / Outros `#F472B6` -> `#FB7185` (Coral editorial).
     - **Editorial Light**: tons mais profundos e sóbrios para alto contraste em fundo branco (`#6D28D9`, `#0D9488`, `#2563EB`, `#D97706`, `#4F46E5`, `#E11D48`).

2. **Reatividade de tema em `showCntRightDrawer`**
   - *Escolha*: mover `final c = sheetCtx.cnt;` e `final t = sheetCtx.cntText;` para dentro de `buildContent(BuildContext sheetCtx)` em `lib/core/widgets/cnt_primitives.dart`, garantindo que `AnimatedTheme` / `ThemeCubit` atualize simultaneamente o container externo, cabeçalho, bordas e conteúdo ao alternar Dark/Light dentro do sheet.

3. **Carteira agrupada por Classe de Ativo (estilo Status Invest)**
   - *Escolha*: criar um serviço puro `AssetClassSummaryService` (ou método em `domain/services/`) que agrupa a lista filtrada de `AssetEntity` por `AssetClass` (ordenado por valor total decrescente) e calcula: `totalValue`, `investedCost`, `profitLoss`, `profitLossPct`, `portfolioWeightPct`, `weightedDividendYield` e `assetCount`.
   - *UI*: remover o `CntSegmentedTabs` (`Carteira / Pagadores`) do topo de `assets_page.dart` (movendo "Somente pagadores de proventos" para um toggle opcional no painel `Filtros`) e renderizar cabeçalhos de classe expansíveis (expandidos por padrão) com resumo financeiro + barra de participação sutil, além de um alternador discreto `Por Classe` / `Lista`.

4. **Componente `CntSlider` editorial**
   - *Escolha*: criar `CntSlider` em `lib/core/widgets/cnt_primitives.dart` usando `SliderTheme` customizado (`trackHeight: 3`, sem tick marks grosseiros, `RoundSliderThumbShape(enabledThumbRadius: 7.5)` com halo sutil e `CntHaptics.selection()` ao mudar valor discreto) aplicado na `fire_simulator_page.dart` e demais formulários.

5. **Cards 2x2 mobile sem truncamento & Focus full-width**
   - *Escolha*: envolver valores monetários principais nos KPIs em `FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft)` para que nenhum valor `R$` seja cortado com `...`, encurtar labels longos e dar `width: double.infinity` ao card do Boletim Focus BCB em `overview_sections.dart`.

6. **Nomenclaturas amigáveis**
   - *"Previdência / Produtos Customizados"* → **"Outros Ativos"**
   - *"Infraestrutura & Sincronização"* → **"Conexão & Nuvem"** (`Cotações e IA: Online`, `Carteira na Nuvem: Sincronizada`).

7. **Alinhamento global de altura em linhas de cards (`CntEqualHeightRow`)**
   - *Escolha*: criar um helper reutilizável `CntEqualHeightRow` em `lib/core/widgets/cnt_primitives.dart` baseado em `IntrinsicHeight` + `Row(crossAxisAlignment: CrossAxisAlignment.stretch)` com espaçamento padronizado (`gap`), e aplicá-lo em todas as linhas de cards lado a lado da plataforma (Visão Geral: Evolução + Saúde/Risco, Altas/Baixas + Top 5, Pulso/Focus + Notícias, linha de 3 cards FIRE/Proventos/Alertas; além de Proventos, Risco/Cerrado, FIRE, Notícias e Explorar).
   - *Cuidado técnico Flutter*: `IntrinsicHeight` lança exceção se houver um `LayoutBuilder` direto na subárvore do filho. Portanto, qualquer card com gráfico ou conteúdo adaptativo dentro de `CntEqualHeightRow` deve usar alturas explícitas ou ler o breakpoint/largura acima da linha (`MediaQuery.sizeOf(context)` / `LayoutBuilder` pai), nunca dentro do filho de `IntrinsicHeight`.

## Risks / Trade-offs

- [Uso de `IntrinsicHeight` sobre subárvore com `LayoutBuilder` gerar erro de layout] → Auditar cada linha migrada para `CntEqualHeightRow` com testes de widget em viewports Desktop (`1440x900`) e Tablet (`900x800`) para garantir zero exceções de `RenderBox`.

- [Grupos de classe com muitos ativos aumentarem a altura da lista no mobile] → Cada seção de classe é colapsável com um toque no cabeçalho (mantendo resumo visível mesmo colapsada) e há alternador rápido para `Lista`.
- [Paleta alterada impactar testes golden ou assertions de cor] → Atualizar qualquer teste unitário/widget que referencie cores antigas de classe e validar com `flutter test`.
