# app-branding-and-splash Specification

## Purpose

Defines the native launcher branding, splash screen continuity, and web preloader experience for Comprei no Topo across Android, Web, and Flutter boot phases.

## Requirements

### Requirement: Android Adaptive Launcher Icon
The Android application SHALL provide an adaptive launcher icon matching the Comprei no Topo brand mark, including a violet gradient background, a safe-zone foreground peak mark, a monochrome layer for Android 13+ themed icons, and legacy mipmap PNG fallbacks.

#### Scenario: Launcher displays brand icon on Android 8+ and Android 13+
- **WHEN** the application is installed on an Android device with circular, squircle, or themed Material You launcher icons
- **THEN** the launcher renders the Comprei no Topo brand mark cleanly without clipping the peak geometry or showing default Flutter placeholder icons

### Requirement: Seamless Obsidian Splash and Web Preloader
The application SHALL display an Obsidian Dark (`#120E20`) launch screen with the centered Comprei no Topo brand mark on Android (Android 12+ SplashScreen API and pre-12 fallback) and Web (`web/index.html` preloader) before the first Flutter frame renders.

#### Scenario: Opening the app on Android or Web
- **WHEN** the user launches the app on Android or opens the Web URL
- **THEN** the system displays the `#120E20` branded splash/preloader with the brand mark and transitions smoothly to the Flutter boot screen on first frame without a blank white flash

### Requirement: Branded Flutter Boot Screen
While authentication state is `initial` or `loading`, the application SHALL render a branded loading screen with the enlarged brand mark, subtle motion (respecting reduced-motion preferences), and user-friendly copy without internal technical jargon.

#### Scenario: Session check in progress
- **WHEN** the app starts and verifies the current session
- **THEN** the screen shows the branded loading view and crossfades smoothly into either the Login Gate, Restricted Access screen, or main workspace once resolved
