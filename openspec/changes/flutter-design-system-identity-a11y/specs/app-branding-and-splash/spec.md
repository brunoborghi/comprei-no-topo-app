# Spec Delta: app-branding-and-splash

## MODIFIED Requirements

### Requirement: Seamless Obsidian Splash and Web Preloader
The application SHALL display a branded launch screen with the centered Comprei no Topo brand mark on Android (Android 12+ SplashScreen API and pre-12 fallback) and Web (`web/index.html` preloader) before the first Flutter frame renders. The launch background MUST use the canvas of the identity visual vigente: grafite sóbrio no tema escuro padrão e papel quente quando o tema claro já estiver persistido. The previous `#120E20` canvas MUST NOT remain as the launch color.

#### Scenario: Opening the app on Android or Web
- **WHEN** the user launches the app on Android or opens the Web URL
- **THEN** the system displays the branded splash/preloader with the brand mark on the identity canvas and transitions smoothly to the Flutter boot screen on first frame without a blank white flash
- **AND** `theme-color` and the web preloader background match that same canvas

### Requirement: Branded Flutter Boot Screen
While authentication state is `initial` or `loading`, the application SHALL render a branded loading screen with the enlarged brand mark, subtle motion (respecting reduced-motion preferences from the system or the in-app setting), and user-friendly copy without internal technical jargon. The boot canvas MUST follow the same identity tokens as the splash.

#### Scenario: Session check in progress
- **WHEN** the app starts and verifies the current session
- **THEN** the screen shows the branded loading view on the identity canvas and crossfades smoothly into either the Login Gate, Restricted Access screen, or main workspace once resolved

#### Scenario: Reduced motion on boot
- **GIVEN** reduzir movimento is active in the system or in the user preferences
- **WHEN** the boot screen is shown
- **THEN** the brand mark appears without looping motion
