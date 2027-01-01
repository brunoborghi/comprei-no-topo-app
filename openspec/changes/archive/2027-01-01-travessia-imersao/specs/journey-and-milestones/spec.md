# Delta: journey-and-milestones

## ADDED Requirements

### Requirement: Travessia em cores próprias
A página Travessia e o cabeçalho do app sobre ela MUST usar as cores próprias da Travessia: violeta no tema escuro e lilás no claro. A barra lateral e a barra inferior MUST continuar com as cores do tema. Cada aba MUST ter no máximo um palco em gradiente, no bloco principal dela. Listas e blocos de apoio MUST usar cards comuns. Em alto contraste, a página MUST usar as cores do tema, e o palco MUST ser um card.

#### Scenario: Entrar na Travessia
- **WHEN** a pessoa abre a Travessia
- **THEN** a página e o cabeçalho ficam em violeta, sem emenda entre os dois
- **AND** a barra lateral não muda

#### Scenario: Sair da Travessia
- **WHEN** a pessoa vai da Travessia para a Visão geral
- **THEN** o cabeçalho volta às cores do tema

#### Scenario: Alto contraste
- **GIVEN** o alto contraste ligado
- **WHEN** a Travessia é exibida
- **THEN** não há violeta de fundo nem gradiente

## MODIFIED Requirements

### Requirement: Marcos identificados por forma e cor
Cada marco MUST mostrar o grupo dele (topos, marcos ou hábitos) por um glifo próprio além da cor. A cor MUST NOT ser o único sinal do grupo. O grupo topos MUST usar o dourado, para se separar do fundo violeta da Travessia.

#### Scenario: Marco de topo
- **WHEN** um marco do grupo topos é exibido
- **THEN** ele traz o glifo de triângulo, em dourado
