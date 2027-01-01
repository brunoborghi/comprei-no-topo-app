# auth-and-security Specification

## Purpose

Protect the investor session across Firebase, the API, local storage and asynchronous UI work.

## Requirements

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

### Requirement: Authenticated Google Profile Photo Avatar
When a user signs in with Google, the application SHALL expose the Google account profile photo URL in the active user profile and display it in account identity surfaces with graceful fallback to user initials.

#### Scenario: User has a Google profile photo
- **WHEN** an authenticated user with a valid Google `photoURL` opens the app or account menu
- **THEN** the avatar displays the user's profile photo inside the circular identity frame

#### Scenario: Profile photo is unavailable or fails to load
- **WHEN** `photoURL` is absent or the network image fails to load
- **THEN** the avatar falls back seamlessly to displaying the user's initials without layout errors

### Requirement: Session ownership

The client SHALL verify the Firebase UID against a positive authenticated and authorized response from the API before opening private data. Only one refresh can run for a rejected token generation.

#### Scenario: Sign out during work
- **WHEN** A signs out during a request, alert subscription, file selection or image load and B signs in
- **THEN** no result from A can appear in B's session, even if the old request completes
- **AND** only A can resolve a pending financial receipt from A

#### Scenario: Limited permission
- **WHEN** the API rejects an administrative action with INSUFFICIENT_PERMISSION
- **THEN** the investor remains signed in
- **AND** explicit account revocation invalidates the entire private scope
