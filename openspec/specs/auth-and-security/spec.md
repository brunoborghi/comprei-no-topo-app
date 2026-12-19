# auth-and-security Specification

## Purpose

TBD - created by archiving change branding-splash-and-fintech-login. Update Purpose after archive.

## Requirements

### Requirement: Fintech Showcase Login Gate Experience
The unauthenticated Login Gate SHALL present a responsive Fintech Showcase layout (split two-column layout on desktop/web and stacked layout on mobile) supporting both Obsidian Dark and Editorial Light themes, featuring an illustrative equity-curve visual, clear product value highlights, and a dedicated Google Sign-In button with the official Google mark.

#### Scenario: Unauthenticated user views Login Gate on mobile or desktop
- **WHEN** no authenticated session exists
- **THEN** the app displays the Fintech Showcase Login Gate with the official Google Sign-In action and triggers no requests to `/api/market/*`, `/api/ai/*`, or Firestore prior to authentication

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
