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
The application SHALL display a branded launch screen with the centered Comprei no Topo brand mark on Android (Android 12+ SplashScreen API and pre-12 fallback) and Web (`web/index.html` preloader) before the first Flutter frame renders. The launch background MUST use the canvas of the identity visual vigente: `#0E0E12` no tema escuro padrão e `#F5F5F8`, claro neutro, quando o tema claro já estiver persistido. The previous `#120E20` canvas MUST NOT remain as the launch color.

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

### Requirement: Viewport web ativo no primeiro acesso
O documento web de produção MUST declarar o viewport do dispositivo. O login e o shell MUST usar a largura real da tela, sem depender de um viewport comentado.

#### Scenario: Abrir o app web no telefone
- **GIVEN** o app web aberto num telefone
- **WHEN** o login ou o shell renderiza
- **THEN** o layout usa a largura do dispositivo
- **AND** o CTA de Google e a barra inferior permanecem alcançáveis

### Requirement: Entrada com a linguagem Cume
A tela de entrada e o painel de primeiro acesso MUST usar a fonte de display nos títulos. A ilustração do alfinete, a animação de abertura e o logotipo MUST NOT mudar de desenho.

#### Scenario: Primeira pintura na Web
- **WHEN** a página carrega antes do Flutter
- **THEN** a cor de fundo inicial é a do canvas do tema ativo
- **AND** não há troca perceptível de cor quando o Flutter assume

#### Scenario: Entrada sem rede para fontes
- **WHEN** a tela de entrada é exibida
- **THEN** o título usa a fonte de display embarcada

#### Scenario: Conta fora da lista de acesso
- **WHEN** a pessoa entra com uma conta sem acesso
- **THEN** a tela mostra a ilustração, o motivo, o e-mail usado e a ação "Entrar com outra conta"
