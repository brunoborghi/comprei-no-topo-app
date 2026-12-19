# Spec Delta

## ADDED Requirements

### Requirement: Theme-Calibrated Chart Color Palette
The design system SHALL provide distinct chart color palettes for Obsidian Dark and Editorial Light themes harmonized with the violet brand identity and preserving accessible contrast on both dark and light surfaces.

#### Scenario: User switches between Dark and Light themes while viewing charts
- **WHEN** the user toggles the application theme between Obsidian Dark and Editorial Light
- **THEN** asset class charts and benchmark series render using the active theme's calibrated palette with clear contrast against the card background

### Requirement: Reactive Theme Inside Right Drawer and Bottom Sheet
Drawers and mobile bottom sheets opened via the shared right-drawer helper SHALL resolve theme tokens inside their inner builder context so live theme changes immediately repaint both the sheet container and its children.

#### Scenario: Toggling theme inside the Account and Preferences sheet
- **WHEN** the user toggles between Dark and Light theme while the Account and Preferences bottom sheet or drawer is open
- **THEN** the sheet background, header text, borders, and inner cards all switch themes together without mixed dark/light artifacts

### Requirement: Editorial Slider Control
Numeric range inputs in forms and simulators SHALL use a refined slim slider control with a 3px track, compact thumb, subtle visual feedback without cluttered division dots, and haptic selection feedback on mobile.

#### Scenario: Adjusting simulation parameters in the FIRE simulator
- **WHEN** the user drags a parameter slider in the FIRE simulator
- **THEN** the control renders with the slim editorial track and thumb, updates the displayed formatted value smoothly, and triggers subtle selection haptics on mobile

### Requirement: User-Friendly Product Copy in Navigation and Cloud Status
User-facing labels SHALL replace internal infrastructure jargon and overly long labels with concise product terminology: "Outros Ativos" instead of "Previdência / Produtos Customizados", and "Conexão & Nuvem" ("Cotações e IA" / "Carteira na Nuvem") instead of "Infraestrutura & Sincronização" ("Backend Cloud Run API" / "Banco Firestore Nomeado").

#### Scenario: Opening the Account and Preferences menu or quick actions
- **WHEN** the user opens the Account and Preferences sheet or the portfolio quick actions
- **THEN** the UI displays "Outros Ativos" and "Conexão & Nuvem" with "Cotações e IA" and "Carteira na Nuvem" status rows

### Requirement: Equal-Height Side-by-Side Card Rows Across Platform
Whenever two or more cards are arranged side by side in the same horizontal row on any screen (tablet, desktop, web, or mobile 2-column grids), all sibling cards in that row SHALL stretch to match the height of the tallest card in the row.

#### Scenario: Viewing multi-card rows on Desktop or Web Overview
- **WHEN** the user views side-by-side card rows such as Portfolio Evolution + Risk Health, Top Gainers/Losers + Top 5 Positions, Market Pulse + Latest News, or the 3-card FIRE/Dividends/Alerts strip
- **THEN** every card in the same horizontal row shares the exact same top and bottom edges matching the tallest sibling without uneven gaps

#### Scenario: Viewing multi-card rows across secondary screens
- **WHEN** the user navigates to Dividends, Risk & Cerrado, FIRE Simulator, News & Focus, or Explore on wide viewports
- **THEN** all side-by-side section and KPI cards align evenly in height per row without layout exceptions
