# Spec Delta: auth-and-security

## MODIFIED Requirements

### Requirement: Fintech Showcase Login Gate Experience
The unauthenticated Login Gate SHALL present one responsive scene, graphite in both themes. From `768px` the headline and the access card sit side by side above the brand illustration, which runs from edge to edge of the window; on mobile the scene sits above an access sheet. The access card and the access sheet follow the active theme. The Google Sign-In button with the official Google mark MUST stay visible in the first viewport, without requiring scroll. The gate MUST NOT show a return figure, ticker, axis value, fake equity performance, or a violet wash outside the identity tokens. The gate MAY show one brand illustration of the "bought at the top" story: a price line with the purchase pinned at its peak, the old top as a dashed level named "TOPO", the valley under it hatched, and the five moments of the story named with what the app offers at each. The illustration carries no number and is announced to assistive technology as an illustration.

#### Scenario: Unauthenticated user views Login Gate on mobile or desktop
- **WHEN** no authenticated session exists
- **THEN** the app displays the Fintech Showcase Login Gate with the official Google Sign-In action and triggers no requests to `/api/market/*`, `/api/ai/*`, or Firestore prior to authentication
- **AND** the Google action is visible in the first viewport on mobile and on desktop
- **AND** the screen does not show a fabricated `12M` return

#### Scenario: Access above the story
- **GIVEN** a window at least `768px` wide
- **WHEN** the Login Gate is displayed
- **THEN** the access card sits at the right margin, above the illustration
- **AND** the illustration spans the full width of the window

#### Scenario: Non-allowlisted user receives HTTP 403
- **WHEN** a user signs in with a Google account not present in the server allowlist
- **THEN** the app renders the Restricted Access screen in the same editorial visual language showing the user email and a tactile sign-out action
