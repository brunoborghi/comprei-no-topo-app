# app-branding-and-splash Specification

## Purpose

Defines the native launcher branding, splash screen continuity, and web preloader experience for Comprei no Topo across Android, Web, and Flutter boot phases.

## Requirements

### Requirement: Android Adaptive Launcher Icon
The Android application SHALL provide an adaptive launcher icon with the Travessia brand mark: a flat `#0E0E12` background, the symbol in the foreground inside the adaptive safe zone, a monochrome layer for Android 13+ themed icons, and legacy mipmap PNG fallbacks. The icon MUST NOT use a gradient.

#### Scenario: Launcher displays brand icon on Android 8+ and Android 13+
- **WHEN** the application is installed on an Android device with circular, squircle, or themed Material You launcher icons
- **THEN** the launcher renders the Travessia mark cleanly, without clipping the line or the pin and without default Flutter placeholder icons

#### Scenario: Ícone temático
- **WHEN** o lançador usa ícones temáticos do Android 13 em diante
- **THEN** o ícone mostra a linha e o alfinete numa só cor, sem o topo antigo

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
A tela de entrada e o painel de primeiro acesso MUST usar a fonte de display nos títulos, e o título da entrada MUST usar um papel de cartaz. A ilustração do alfinete MUST usar as marcas dos gráficos do app e do logotipo: a linha, o alfinete na compra, o topo antigo tracejado com o rótulo "TOPO" e o vale hachurado até a linha voltar a passar pelo topo. A ilustração MUST NOT ter eixo, código de ativo nem número. O logotipo e a animação de abertura MUST ser os do símbolo Travessia.

A entrada MUST nomear os cinco momentos da história (Euforia, Topo, Arrependimento, Paciência e Novo topo) e dizer, em cada um, o que o app oferece naquela hora. A partir de `768px` os momentos MUST ficar sob a ilustração, cada um na largura que ocupa nela.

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

#### Scenario: Marca sobre o painel grafite
- **GIVEN** o tema claro
- **WHEN** a tela de entrada é exibida
- **THEN** a cena é grafite e a marca usa as cores do tema escuro
- **AND** o cartão de acesso usa as cores do tema claro

#### Scenario: A história contada uma vez
- **WHEN** a tela de entrada é exibida com movimento
- **THEN** a linha sobe, o alfinete cai no topo, o vale é hachurado enquanto a linha cai e volta, e a linha termina acima do topo antigo
- **AND** cada momento aparece quando a linha chega a ele
- **AND** nenhuma animação continua depois da revelação

#### Scenario: Cursor compartilhado
- **GIVEN** a entrada em `1440px` com a revelação terminada
- **WHEN** o ponteiro passa por um momento, na ilustração ou sob ela
- **THEN** o cursor da ilustração fica naquele momento
- **AND** os outros momentos perdem destaque

#### Scenario: Movimento reduzido
- **GIVEN** a preferência de movimento reduzido
- **WHEN** a tela de entrada é exibida
- **THEN** a ilustração, o título e os momentos estão prontos no primeiro quadro

### Requirement: Logotipo Travessia
O logotipo MUST ser o símbolo Travessia: uma linha que sobe, um alfinete no ponto da compra, a queda até um vale e o fim acima do topo antigo, tracejado. Dentro do app ele MUST ficar direto sobre a superfície, sem quadrado de fundo e sem gradiente, com a linha na cor `primary` e o alfinete na cor do alfinete dos gráficos. O peso do traço MUST acompanhar o tamanho: abaixo de 28 px o topo antigo não é desenhado, e a hachura do vale só existe a partir de 96 px.

#### Scenario: Marca na barra lateral
- **WHEN** a barra lateral é exibida no tema escuro ou no claro
- **THEN** a marca aparece sem quadrado de fundo
- **AND** a linha usa a cor `primary` do tema

#### Scenario: Abertura em repetição
- **GIVEN** a conferência da sessão em andamento
- **WHEN** a abertura é exibida
- **THEN** a linha sobe até a compra antes de o alfinete aparecer
- **AND** o desenho recomeça a cada 1,2 s até a sessão ser resolvida

#### Scenario: Abertura da Web e do Flutter iguais
- **WHEN** a abertura da Web dá lugar à do Flutter
- **THEN** as duas mostram o mesmo símbolo, com a mesma linha do tempo de 36 quadros

#### Scenario: Movimento reduzido
- **GIVEN** reduzir movimento ativo no sistema ou nas preferências
- **WHEN** a marca é exibida
- **THEN** o símbolo aparece completo e parado

### Requirement: Ícones da marca no iOS e na Web
O ícone do aplicativo no iOS, os ícones do manifesto da Web e o favicon MUST usar o símbolo Travessia sobre `#0E0E12`. Nenhum deles MUST mostrar o logotipo padrão do Flutter.

#### Scenario: Ícone no iOS
- **WHEN** o app é instalado num iPhone
- **THEN** a tela inicial, a busca, os ajustes e as notificações mostram o símbolo sobre `#0E0E12`

#### Scenario: Aba do navegador
- **WHEN** o app é aberto numa aba de navegador
- **THEN** o favicon mostra a linha e o alfinete sobre `#0E0E12`

#### Scenario: App instalado pela Web
- **WHEN** a pessoa instala o app pelo navegador
- **THEN** o ícone é o símbolo sobre `#0E0E12`, inteiro dentro de uma máscara circular

### Requirement: Boas-vindas com o movimento do sistema
As boas-vindas MUST usar as durações e as curvas de `CntMotion`. A pessoa MUST poder pular as boas-vindas pelo teclado. Com movimento reduzido, as boas-vindas MUST NOT aparecer: quem entra vai direto à tela.

#### Scenario: Pular pelo teclado
- **WHEN** as boas-vindas estão na tela e a pessoa pressiona Esc, Enter ou Espaço
- **THEN** as boas-vindas fecham e o foco vai para a primeira ação da tela

#### Scenario: Movimento reduzido
- **WHEN** a pessoa entra na conta com movimento reduzido ligado
- **THEN** a tela do app aparece direto, sem as boas-vindas
