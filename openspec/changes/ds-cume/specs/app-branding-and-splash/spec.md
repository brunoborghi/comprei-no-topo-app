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
