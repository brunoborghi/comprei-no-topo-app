# Design: Identidade visual Flutter, catálogo Widgetbook e acessibilidade

## Context

See `proposal.md` for motivation. Today `CntColors` still maps the violet Obsidian canvas (`#120E20`). The light sidebar token exists but `CntDesktopSidebar`, `CntTopHeader` and `CntMobileBottomBar` paint with `c.surface`. Mobile type is only slightly larger than desktop, while header (`15`), bottom bar (`11`) and many lists hardcode smaller sizes. `density` is stored on the profile and never applied. The account sheet only toggles theme and privacy. There is no Widgetbook. `design-tokens.json` is still v2.3.0 and AGENTS still treats the web prototype as visual source.

## Goals / Non-Goals

**Goals:**
- One token set consumed by app, splash and catalog.
- Chrome tokens separate from content tokens so light theme can keep paper pages and graphite chrome.
- Accessibility preferences as a modifier layer on top of the two themes.
- Widgetbook 3 as the isolated catalog, already on the new identity.

**Non-Goals:**
- Publishing a separate DS package or Widgetbook Cloud.
- Pixel-matching the React prototype after this change.
- Recalculating layout IA of the 9 sections.

## Decisions

### 1. Flutter publishes tokens; web follows later
- **Decision:** Implement identity in `CntTheme` / `design-tokens.json`. Do not wait for the web prototype. Governance text that still says 1:1 with web visual parity is updated in the same change.
- **Rationale:** The user chose Flutter as visual lead.
- **Alternative considered:** Refresh the prototype first. Rejected because the product surface is Flutter.

### 2. Two themes plus modifiers, not four themes
- **Decision:** `dark` graphite and `light` warm paper. High contrast is a modifier that swaps muted, border, and focus tokens. Reduce motion and text scale are runtime modifiers. Density changes spacing, not color.
- **Rationale:** Avoid combinatorial theme explosion while still covering the a11y menu.
- **Alternative considered:** Dedicated high-contrast themes. Rejected because chrome and paper already encode identity.

### 3. Chrome token group
- **Decision:** Add `chrome`, `chromeText`, `chromeMuted`, `chromeAccent`, `chromeElevated`, `chromeBorder`. In dark theme, chrome can sit one step below canvas. In light theme, chrome is `#16141A`. Sidebar/header/bottom bar read chrome tokens; content keeps `textPrimary`.
- **Rationale:** Light `textPrimary` (`#1C1915`) on graphite is ~1:1. Light CTA `#5B2BB8` on graphite is ~2.16:1; chrome CTA uses `#7C3AED`.
- **Alternative considered:** Keep light header on paper. Rejected by the user.

### 4. Typography profiles, including hardcoded shell sizes
- **Decision:** Desktop editorial scale and a larger mobile floor. Header, bottom bar and KPI cards must read `CntTextStyles`. KPI values must not rely on `FittedBox(scaleDown)` as the default overflow strategy.
- **Rationale:** The last mobile build still felt small because tokens were bypassed.
- **Alternative considered:** Only bump tokens. Rejected because hardcoded `11–15px` would remain.

### 5. Text scale policy
- **Decision:** Effective scale = `max(systemTextScale, userTextScale/100)`, layout validated at `200%`. Steps: 100/115/130/150/200.
- **Rationale:** Respect OS users without shrinking an explicit in-app choice.
- **Alternative considered:** Multiply OS × in-app. Rejected because 200% × 200% would explode layouts in the first wave.

### 6. Persistence mirrors theme
- **Decision:** New optional profile fields with defaults. Local `SharedPreferences` first; authenticated write to named Firestore. Density UI finally reads the existing field.
- **Rationale:** Theme already syncs this way; old documents keep opening.
- **Alternative considered:** Local-only a11y prefs. Rejected because theme already follows the user across devices.

### 7. Widgetbook 3 in-repo, fixtures only
- **Decision:** Add Widgetbook 3.x (stable), not v4 beta and not `storybook_flutter`. Stories wrap theme/privacy fakes and mock blocs. Logos fall back to monogram. Catalog covers the merged UX surfaces: pager, macro strip, portfolio chips, calendar, paged lists.
- **Rationale:** First wave must be complete and runnable offline.
- **Alternative considered:** Catalog only primitives. Rejected by the user.

### 8. Restyle the preferences sheet with DS controls
- **Decision:** Replace `SwitchListTile` in the account sheet with DS segmented/toggle rows. Keep `Recalcular carteira` if that admin change has landed.
- **Rationale:** The sheet is part of the identity, not a Material leftover.

## Token sketch

Dark: canvas `#101114`, surface `#16171C`, card `#1C1D24`, elevated `#262830`, text `#F4F4F5`, muted `#B4B4BE`, primary `#A78BFA`, CTA `#7C3AED`.

Light content: canvas `#F4F1EA`, surface `#FBF8F2`, card `#FFFCF7`, elevated `#EBE6DC`, text `#1C1915`, muted `#5C564E`, CTA `#5B2BB8`.

Light chrome: `#16141A`, text `#F4F4F5`, muted `#B4B4BE`, accent `#C4B5FD`.

Exact high-contrast deltas are tuned in the catalog against AA, then frozen into `design-tokens.json`.

## Risks / Trade-offs

- **[200% text overflow]** → Validate shell, KPI, pager and forms in Widgetbook at 390px / 200% before painting every page.
- **[Hardcoded sizes remain]** → Tasks include a sweep of header, bottom bar, KPI labels and `micro` outside chart axes.
- **[Chrome/content token mixups]** → Catalog stories for sidebar, header and bottom bar in light theme.
- **[Old profile documents]** → Optional fields with defaults; no backfill job.
- **[Admin menu collision]** → Account sheet tasks treat `Recalcular carteira` as an existing or incoming row, not a replacement.
- **[Unarchived pagination specs]** → Catalog still documents `CntPager` even if `list-pagination` is not yet in main specs.

## Migration Plan

1. Land tokens, type profiles, chrome and a11y modifiers in theme.
2. Point shell, splash and account sheet at the new tokens.
3. Stand up Widgetbook with the complete first-wave catalog on the new identity.
4. Sweep hardcoded sizes and `FittedBox` KPI shrink.
5. Publish `design-tokens.json` and optional Firestore fields.
6. Rollback is the previous Flutter revision; old profile fields remain readable.

## Open Questions

None that block capture. High-contrast hex deltas are tuned in the catalog during implementation, then written back to tokens.
