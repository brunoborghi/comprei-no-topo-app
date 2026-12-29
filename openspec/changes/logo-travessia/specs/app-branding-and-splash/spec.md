## MODIFIED Requirements

### Requirement: Android Adaptive Launcher Icon
The Android application SHALL provide an adaptive launcher icon with the Travessia brand mark: a flat `#0E0E12` background, the symbol in the foreground inside the adaptive safe zone, a monochrome layer for Android 13+ themed icons, and legacy mipmap PNG fallbacks. The icon MUST NOT use a gradient.

#### Scenario: Launcher displays brand icon on Android 8+ and Android 13+
- **WHEN** the application is installed on an Android device with circular, squircle, or themed Material You launcher icons
- **THEN** the launcher renders the Travessia mark cleanly, without clipping the line or the pin and without default Flutter placeholder icons

#### Scenario: Ícone temático
- **WHEN** o lançador usa ícones temáticos do Android 13 em diante
- **THEN** o ícone mostra a linha e o alfinete numa só cor, sem o topo antigo

### Requirement: Entrada com a linguagem Cume
A tela de entrada e o painel de primeiro acesso MUST usar a fonte de display nos títulos. A ilustração do alfinete MUST NOT mudar de desenho. O logotipo e a animação de abertura MUST ser os do símbolo Travessia.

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
- **THEN** a marca do painel usa as cores do tema escuro

## ADDED Requirements

### Requirement: Logotipo Travessia
O logotipo MUST ser o símbolo Travessia: uma linha que sobe, um alfinete no ponto da compra, a queda até um vale e o fim acima do topo antigo, tracejado. Dentro do app ele MUST ficar direto sobre a superfície, sem quadrado de fundo e sem gradiente, com a linha na cor `primary` e o alfinete na cor do alfinete dos gráficos. O peso do traço MUST acompanhar o tamanho: abaixo de 30 px o topo antigo não é desenhado, e a hachura do vale só existe a partir de 120 px.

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
O ícone do aplicativo no iOS, os ícones do manifesto da Web e o favicon MUST usar o símbolo Travessia. Nenhum deles MUST mostrar o logotipo padrão do Flutter. O favicon em SVG MUST trocar de cor com o esquema claro ou escuro do navegador.

#### Scenario: Ícone no iOS
- **WHEN** o app é instalado num iPhone
- **THEN** a tela inicial, a busca, os ajustes e as notificações mostram o símbolo sobre `#0E0E12`

#### Scenario: Aba do navegador
- **WHEN** o app é aberto numa aba de navegador com esquema claro
- **THEN** o favicon mostra a linha em violeta escuro e o alfinete em rosa, sem fundo

#### Scenario: App instalado pela Web
- **WHEN** a pessoa instala o app pelo navegador
- **THEN** o ícone é o símbolo sobre `#0E0E12`, inteiro dentro de uma máscara circular
