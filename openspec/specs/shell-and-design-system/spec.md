# Capability: Shell, Navegação Responsiva e Design System

## Purpose
Define a estrutura de navegação em 9 seções organizadas em 3 grupos, o comportamento responsivo simultâneo para Android, iOS e Web (incluindo telas >1440px), o sistema de temas (`Obsidian Dark` e `Editorial Light`), privacidade inline e busca global.

## Requirements

### Requirement: Navegação em 9 Seções e 3 Grupos
The system MUST organize all primary destinations into 3 semantic groups totaling 9 sections:
- **Carteira**: `visao-geral` (Visão Geral), `ativos` (Meus Ativos), `proventos` (Proventos e Extrato), `risco` (Risco e Metas).
- **Mercado e Notícias**: `mercado` (Mercado ao Vivo), `noticias` (Notícias e Focus), `explorar` (Explorar Ativos).
- **Planejamento**: `fire` (Simulador FIRE), `ir` (Imposto de Renda).

#### Scenario: Adaptação de navegação por breakpoint
- GIVEN the user opens the app on a viewport width `< 768px` (Android/iOS mobile)
- WHEN the main shell renders
- THEN it MUST display a bottom navigation bar with 4 primary destinations (`Início`, `Ativos`, `Mercado`, `Explorar`) plus a `Mais` bottom sheet listing the remaining 5 sections and quick actions
- AND the bottom navigation bar and the `Mais` bottom sheet MUST respect system navigation bar safe-area insets (including Android 3-button and gesture edge-to-edge bars) so no tab or quick action is obscured behind the OS footer
- AND all interactive targets MUST have a minimum touch area of `44x44dp`.

#### Scenario: Navegação em telas Tablet e Desktop Wide
- GIVEN the viewport width is between `768px` and `1199px`
- WHEN the shell renders
- THEN it MUST render a collapsible `NavigationRail`
- AND WHEN the viewport width is `>= 1200px`
- THEN it MUST render a persistent left sidebar grouped by the 3 semantic categories, expanding content fluidly to full available width on viewports `> 1440px`.

### Requirement: Sistema de Temas e Tipografia Tabular
The system MUST consume colors, typography, radii, and elevation strictly from `openspec/contracts/design-tokens.json`, supporting instant switching between `Obsidian Dark` (default) and `Editorial Light`, with **Contrato 1:1** (identidade visual, paleta, superfícies flat e capacidades) combinado a **UX Adaptativa por Dispositivo** (escala tipográfica e ergonomia otimizadas por breakpoint).

#### Scenario: Alinhamento numérico tabular obrigatório
- GIVEN any monetary balance, share price, percentage delta, yield, or table column is rendered
- WHEN typography styles are applied
- THEN the widget MUST enforce tabular numerals (`FontFeature.tabularFigures()`) to prevent horizontal jitter during live quote updates.

#### Scenario: Escala tipográfica adaptativa no mobile
- GIVEN the app renders on a mobile viewport (`< 768px`)
- WHEN body text, secondary metadata, labels, KPI subtitles, or list subtitles are displayed
- THEN the system MUST apply the mobile typography profile defined in `openspec/contracts/design-tokens.json` ensuring body text `>= 14px`, interactive labels `>= 13px`, and readable secondary metadata `>= 12px` (reserving `11px` exclusively for compact chart axes)
- AND all monetary values, percentages, prices, and numeric columns MUST preserve `FontFeature.tabularFigures()`.

#### Scenario: Contraste de controles interativos no tema escuro
- GIVEN the active theme is `Obsidian Dark`
- WHEN a toggle switch is in the OFF state or a primary action button is disabled
- THEN the inactive track/border MUST remain clearly distinguishable against the card surface
- AND disabled save/submit actions SHOULD indicate why they are disabled (e.g., sum of target allocations != 100%).

#### Scenario: Profundidade de elevação única e zero cápsulas excessivas
- GIVEN a dashboard or detail screen renders data panels
- WHEN composing cards and metadata
- THEN panels MUST use single-elevation separation (no nested cards inside cards), zero Material 3 generic ripples/pills on segmented controls, and semantic status labels without pill-bloat.

### Requirement: Privacidade Inline Seletiva
The system MUST allow toggling monetary privacy (`isMasked`) from the header and persisting `startMasked` in user preferences.

#### Scenario: Mascaramento apenas de valores pessoais
- GIVEN `isMasked` is `true`
- WHEN the user views any screen
- THEN personal balances, quantities, invested totals, received dividends, and DARF amounts MUST be masked (e.g., `R$ •••`)
- AND public market metrics (share price, P/L, P/VP, DY, Ibovespa, Boletim Focus) MUST remain 100% visible.

### Requirement: Higiene de Scroll e Overlays
Modals, drawers, search palettes, and bottom sheets MUST release scroll locks cleanly upon dismissal without freezing vertical page scrolling on mobile or desktop, and MUST respect bottom safe-area insets on Android and iOS.

#### Scenario: Retorno de foco e scroll após fechar overlay
- GIVEN the user opens Quick Search, Quick Composer, or Import/Export modal
- WHEN the user dismisses the overlay via button, backdrop tap, or Escape/back navigation
- THEN the underlying page MUST immediately recover normal vertical scrolling.

#### Scenario: Bottom sheets sem corte pela barra do sistema no mobile
- GIVEN the user opens any bottom sheet (`Mais seções`, `Conta, Nuvem & Preferências`, `Lançamento Rápido`, `Importar/Exportar`, `Previdência / Produtos customizados`) on Android or iOS
- WHEN the sheet is rendered or scrolled to the end
- THEN the sheet MUST cover or sit cleanly above system navigation insets so the last interactive row is 100% visible and tappable
- AND dismissing the sheet MUST immediately restore vertical scrolling on the underlying page.

### Requirement: Cabeçalhos de Seção Responsivos
Section cards containing a title/subtitle and trailing controls (tabs, filters, or action buttons) MUST adapt their header layout by breakpoint without collapsing the title into a narrow vertical column.

#### Scenario: Empilhamento automático de cabeçalho no mobile
- GIVEN a section card renders on a viewport `< 768px` with trailing controls (e.g., segmented tabs, action buttons, or dynamically revealed `Resetar` / `Salvar` buttons)
- WHEN the card lays out its header
- THEN the title and subtitle MUST occupy the full available card width on top, with the trailing controls stacked cleanly below (wrapping or scrolling horizontally as needed)
- AND no section title or subtitle MUST ever wrap into single-character vertical lines.

### Requirement: Formatação pt-BR Unificada
All user-facing numeric values, currencies, percentages, multiples, index points, dates, and pluralized counts MUST follow consistent Brazilian Portuguese (`pt_BR`) formatting rules across every screen.

#### Scenario: Consistência numérica e de datas em toda a interface
- GIVEN any screen displays percentages, multiples, BRL amounts, index points, or dates
- WHEN values are formatted for display
- THEN decimal numbers MUST use comma as decimal separator (e.g., `15,2%`, `-0,02`, `1,03x`), BRL amounts MUST use prefix `R$` (e.g., `R$ 5,70`, never `5.70R$`), dates in lists and forms MUST display `dd/MM/yyyy` (with a native date picker in forms rather than raw `YYYY-MM-DD` text), and counts MUST use grammatically correct singular/plural forms (never `1 alerta(s)` or `1 cotas/ações`).
