# Spec Delta: shell-and-design-system

## ADDED Requirements

### Requirement: Flutter lidera a identidade visual
O app Flutter MUST ser a fonte da identidade visual. Cores, tipografia, raios, chrome e estados de acessibilidade MUST ser publicados em `openspec/contracts/design-tokens.json` a partir dessa identidade. O protótipo web MUST NOT ditar mais a paleta nem a escala tipográfica do app.

#### Scenario: Token visual nasce no Flutter
- **WHEN** a identidade visual do produto muda
- **THEN** o app Flutter e o `design-tokens.json` refletem os mesmos valores
- **AND** o splash, o preloader e o chrome usam esses tokens

### Requirement: Temas grafite sóbrio e papel quente
O sistema MUST oferecer tema escuro grafite sóbrio (padrão) e tema claro em papel quente. O roxo MUST permanecer como marca: BrandMark, CTA, seleção, foco e série principal dos gráficos. Superfícies de conteúdo MUST NOT ser lavadas de violeta.

#### Scenario: Tema escuro sóbrio
- **WHEN** o tema escuro está ativo
- **THEN** canvas, surface, card e elevated usam grafite quase neutro
- **AND** o roxo aparece só como acento, CTA, seleção, foco ou série principal

#### Scenario: Tema claro em papel quente
- **WHEN** o tema claro está ativo
- **THEN** o canvas usa papel quente e os cards usam superfície de folha
- **AND** texto principal usa tinta escura e o CTA de conteúdo usa o roxo do tema claro

### Requirement: Chrome grafite no tema claro
No tema claro, sidebar, header e bottom bar MUST usar chrome grafite com texto, muted, acento e borda próprios. Conteúdo, drawers, command bar e sheets MUST permanecer em papel. O CTA `Lançar` no chrome MUST usar o roxo de CTA do tema escuro para separar-se do grafite.

#### Scenario: Desktop claro com lombada e header grafite
- **GIVEN** viewport `>= 768px` e tema claro
- **WHEN** o shell renderiza
- **THEN** sidebar e header usam chrome grafite com texto claro
- **AND** a área de conteúdo permanece em papel quente

#### Scenario: Mobile claro emoldurado
- **GIVEN** viewport `< 768px` e tema claro
- **WHEN** o shell renderiza
- **THEN** header e bottom bar usam chrome grafite
- **AND** o sheet `Mais` e os demais overlays de conteúdo permanecem em papel

### Requirement: Piso de acessibilidade independente do menu
Com todas as preferências de acessibilidade no default, a interface MUST cumprir contraste WCAG AA para texto, alvo mínimo `44x44dp`, foco visível, rótulos semânticos nos controles e respeito à escala de texto, alto contraste e reduzir movimento do sistema. Texto de UI MUST NOT usar `11px`, reservado a eixos compactos de gráfico.

#### Scenario: Layout em 200 por cento de texto
- **GIVEN** a escala efetiva de texto em `200%`
- **WHEN** o usuário navega shell, listas, KPIs e formulários
- **THEN** títulos, valores e ações permanecem visíveis e acionáveis, sem corte que impeça o uso

#### Scenario: Leitor de tela nos controles do shell
- **WHEN** um leitor de tela percorre header, navegação e menu da conta
- **THEN** cada controle expõe nome acessível e estado (selecionado, expandido ou desabilitado)

### Requirement: Preferências de acessibilidade no menu do usuário
O menu `Conta, Nuvem & Preferências` MUST oferecer tamanho de texto (`100`, `115`, `130`, `150`, `200`), alto contraste, reduzir movimento e densidade (`confortavel`, `compacta`), além de tema e privacidade. A escala efetiva de texto MUST ser o máximo entre a escala do sistema e a escolha do menu. Reduzir movimento MUST valer se o menu ou o sistema pedirem. Alto contraste MUST modificar o tema ativo, sem criar um terceiro tema.

#### Scenario: Menu completo no desktop e no mobile
- **WHEN** o usuário abre `Conta, Nuvem & Preferências`
- **THEN** vê tema, privacidade, tamanho de texto, alto contraste, reduzir movimento e densidade
- **AND** no mobile o mesmo conjunto aparece a partir de `Mais` e `Conta e Nuvem`

#### Scenario: Alto contraste reforça o tema ativo
- **GIVEN** tema claro em papel quente
- **WHEN** o usuário liga alto contraste
- **THEN** muted, bordas e foco ficam mais fortes sobre o mesmo papel e o mesmo chrome grafite

#### Scenario: Densidade compacta preserva alvo de toque
- **GIVEN** densidade `compacta`
- **WHEN** listas e cards renderizam
- **THEN** padding e altura de linha diminuem
- **AND** alvos interativos permanecem com pelo menos `44x44dp`

### Requirement: Catálogo isolado do Design System
O produto MUST ter um catálogo isolado da identidade visual, executável sem login, Firebase ou Cloud Run. A primeira leva MUST cobrir foundations, primitivos, patterns, gráficos, shell, overlays, as 9 seções, login e admin, já na identidade nova, nos dois temas e nos viewports de referência.

#### Scenario: Catálogo abre no look novo
- **WHEN** o catálogo é aberto
- **THEN** tokens, chrome, tipografia e componentes aparecem na identidade grafite/papel
- **AND** cada seção principal tem estados vazio, populado e de privacidade com dados fictícios

## MODIFIED Requirements

### Requirement: Sistema de Temas e Tipografia Tabular
The system MUST consume colors, typography, radii, chrome, and elevation strictly from `openspec/contracts/design-tokens.json`, supporting instant switching between the default sober graphite dark theme and the warm paper light theme, with Flutter as the visual source of truth and device-adaptive typography.

#### Scenario: Alinhamento numérico tabular obrigatório
- GIVEN any monetary balance, share price, percentage delta, yield, or table column is rendered
- WHEN typography styles are applied
- THEN the widget MUST enforce tabular numerals (`FontFeature.tabularFigures()`) to prevent horizontal jitter during live quote updates.

#### Scenario: Escala tipográfica adaptativa no mobile
- GIVEN the app renders on a mobile viewport (`< 768px`)
- WHEN body text, secondary metadata, labels, KPI subtitles, list subtitles, header title, or bottom-bar labels are displayed
- THEN the system MUST apply the mobile typography profile defined in `openspec/contracts/design-tokens.json` ensuring body text `>= 16px`, interactive labels `>= 14px`, readable secondary metadata `>= 14px`, header title `>= 20px`, bottom-bar labels `>= 13px`, and KPI values `>= 24px` (reserving `11px` exclusively for compact chart axes)
- AND all monetary values, percentages, prices, and numeric columns MUST preserve `FontFeature.tabularFigures()`.
- AND header, bottom bar, and KPI values MUST use that profile rather than smaller hardcoded sizes.

#### Scenario: Escala tipográfica editorial no desktop
- GIVEN the app renders on a viewport `>= 768px`
- WHEN page title, section title, body, labels, and KPI values are displayed
- THEN page title MUST be `>= 22px`, section title `>= 16px`, body `>= 15px`, labels `>= 13px`, and KPI values `>= 28px`

#### Scenario: Contraste de controles interativos no tema escuro
- GIVEN the active theme is the sober graphite dark theme
- WHEN a toggle switch is in the OFF state or a primary action button is disabled
- THEN the inactive track/border MUST remain clearly distinguishable against the card surface
- AND disabled save/submit actions SHOULD indicate why they are disabled (e.g., sum of target allocations != 100%).

#### Scenario: Profundidade de elevação única e zero cápsulas excessivas
- GIVEN a dashboard or detail screen renders data panels
- WHEN composing cards and metadata
- THEN panels MUST use single-elevation separation (no nested cards inside cards), zero Material 3 generic ripples/pills on segmented controls, and semantic status labels without pill-bloat.

### Requirement: Theme-Calibrated Chart Color Palette
The design system SHALL provide distinct chart color palettes for the sober graphite dark theme and the warm paper light theme, harmonized with the violet brand identity and preserving accessible contrast on both dark and paper surfaces.

#### Scenario: User switches between Dark and Light themes while viewing charts
- **WHEN** the user toggles the application theme between sober graphite dark and warm paper light
- **THEN** asset class charts and benchmark series render using the active theme's calibrated palette with clear contrast against the card background
