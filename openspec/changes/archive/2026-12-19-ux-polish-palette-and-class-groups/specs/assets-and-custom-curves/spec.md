# Spec Delta

## ADDED Requirements

### Requirement: Portfolio Assets Grouped by Asset Class with Class Summaries
The Portfolio (Carteira) screen SHALL group assets by asset class by default, presenting an expandable summary header per class with class color indicator, asset count, total class value, portfolio weight percentage, and class return (`R$` and `%`), while offering a quick toggle to switch between grouped and flat list views.

#### Scenario: Viewing the Portfolio grouped by asset class
- **WHEN** the user opens the Portfolio (Carteira) screen with assets across multiple classes
- **THEN** assets are organized under expandable class headers showing each class's total value, percentage of portfolio, and consolidated return, computed directly from the active portfolio snapshot

#### Scenario: Collapsing or expanding an asset class group
- **WHEN** the user taps an asset class header
- **THEN** the group toggles its expanded asset list while keeping the class summary metrics visible

### Requirement: Clean Portfolio Top Bar Without Redundant Payers Tab
The Portfolio top bar SHALL NOT display the standalone `Carteira / Pagadores` segmented tab; filtering by dividend-paying assets SHALL instead be available as an optional filter inside the Filters panel.

#### Scenario: Viewing the Portfolio header controls
- **WHEN** the user opens the Portfolio screen
- **THEN** the `Pagadores` segmented tab is absent from the top bar and dividend-payer filtering remains accessible inside the `Filtros` panel
