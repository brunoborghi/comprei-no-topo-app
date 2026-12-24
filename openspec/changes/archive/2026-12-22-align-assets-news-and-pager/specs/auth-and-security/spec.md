# Spec Delta: auth-and-security

## MODIFIED Requirements

### Requirement: Fintech Showcase Login Gate Experience
The unauthenticated Login Gate SHALL present a responsive layout, split in two columns from `768px` and stacked on mobile, in the sober graphite dark theme or the warm paper light theme. The Google Sign-In button with the official Google mark MUST stay visible in the first viewport, without requiring scroll. The gate MUST NOT show illustrative return, fake equity performance, or a violet wash outside the identity tokens.

#### Scenario: Unauthenticated user views Login Gate on mobile or desktop
- **WHEN** no authenticated session exists
- **THEN** the app displays the Fintech Showcase Login Gate with the official Google Sign-In action and triggers no requests to `/api/market/*`, `/api/ai/*`, or Firestore prior to authentication
- **AND** the Google action is visible in the first viewport on mobile and on desktop
- **AND** the screen does not show a fabricated `12M` return

#### Scenario: Non-allowlisted user receives HTTP 403
- **WHEN** a user signs in with a Google account not present in the server allowlist
- **THEN** the app renders the Restricted Access screen in the same editorial visual language showing the user email and a tactile sign-out action
