## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Seamless Obsidian Splash and Web Preloader
The application SHALL display a branded launch screen with the centered Comprei no Topo brand mark on Android (Android 12+ SplashScreen API and pre-12 fallback) and Web (`web/index.html` preloader) before the first Flutter frame renders. The launch background MUST use the canvas of the identity visual vigente: `#0E0E12` no tema escuro padrão e `#F5F5F8`, claro neutro, quando o tema claro já estiver persistido. The previous `#120E20` canvas MUST NOT remain as the launch color.

#### Scenario: Opening the app on Android or Web
- **WHEN** the user launches the app on Android or opens the Web URL
- **THEN** the system displays the branded splash/preloader with the brand mark on the identity canvas and transitions smoothly to the Flutter boot screen on first frame without a blank white flash
- **AND** `theme-color` and the web preloader background match that same canvas
