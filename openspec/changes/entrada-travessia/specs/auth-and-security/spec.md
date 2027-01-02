# Spec Delta: auth-and-security

## MODIFIED Requirements

### Requirement: Fintech Showcase Login Gate Experience
The unauthenticated Login Gate SHALL present a scrolling landing page whose scene is the same in both themes. A sign-in action labelled "Entrar", carrying the official Google mark, MUST stay visible at every scroll position of the page and MUST start Google Sign-In directly. The full access card, with the "Entrar com Google" button and the official Google mark, MUST be the last stop of the page. The access card and the feature detail panel follow the active theme. The page MUST state that access is by invitation.

The brand scene MUST NOT show an axis, an axis value, or any number. The gate MAY show live previews of app components, and every preview MUST be fed only by fixed sample data, carry the label "Carteira de exemplo", and use invented asset codes. The gate MUST NOT show a real asset code next to a result, a promised or implied return, or a violet wash outside the identity tokens.

On the installed phone app, and on any device that has completed a sign-in before, the page MUST open at the access card, with an action to see the story from the start.

#### Scenario: Unauthenticated user views Login Gate on mobile or desktop
- **WHEN** no authenticated session exists
- **THEN** the app displays the landing page and triggers no requests to `/api/market/*`, `/api/ai/*`, or Firestore prior to authentication
- **AND** the "Entrar" action is visible in the first viewport on mobile and on desktop

#### Scenario: Sign-in from any stop
- **GIVEN** the landing page scrolled to any stop
- **WHEN** the person activates "Entrar" in the header
- **THEN** Google Sign-In starts without scrolling first

#### Scenario: Sign-in error started from the header
- **GIVEN** a sign-in started from the header
- **WHEN** it fails
- **THEN** the page moves to the access card and shows the error there

#### Scenario: Sample previews stay offline
- **WHEN** any preview is displayed before authentication
- **THEN** it shows the label "Carteira de exemplo"
- **AND** no HTTP client or Firestore instance is used to build it
- **AND** it shows no real asset code

#### Scenario: Installed phone app
- **GIVEN** the Android or iOS app on a window narrower than `768px`
- **WHEN** the Login Gate is displayed
- **THEN** the page opens at the access card
- **AND** the action "Conhecer o app" takes the page to its first stop

#### Scenario: Non-allowlisted user receives HTTP 403
- **WHEN** a user signs in with a Google account not present in the server allowlist
- **THEN** the app renders the Restricted Access screen in the same editorial visual language showing the user email and a tactile sign-out action
