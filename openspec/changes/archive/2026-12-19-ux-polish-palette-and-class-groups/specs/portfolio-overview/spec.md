# Spec Delta

## ADDED Requirements

### Requirement: Responsive Mobile KPI Cards Without Truncated Currency Values
KPI cards displayed in 2x2 grids on mobile viewports SHALL scale or adapt primary monetary values and concise titles so financial totals are never truncated with ellipses.

#### Scenario: Viewing 2x2 KPI grids on a narrow mobile screen
- **WHEN** the user opens Overview or FIRE Simulator on a mobile viewport (`< 420px` width)
- **THEN** primary currency and metric values remain completely readable without ellipsis truncation and card headers fit cleanly

### Requirement: Full-Width Focus BCB Banner on Mobile Overview
The Boletim Focus BCB summary banner inside the Market Pulse section SHALL stretch to the full available width on mobile viewports, aligned with the market index grid above it.

#### Scenario: Viewing Market Pulse on mobile Overview
- **WHEN** the user scrolls to "Pulso de Mercado & Focus BCB" on mobile
- **THEN** the Boletim Focus BCB banner spans the full card width rather than shrinking and centering inside the container
