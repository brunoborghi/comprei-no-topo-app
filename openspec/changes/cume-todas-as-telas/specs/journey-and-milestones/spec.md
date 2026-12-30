## ADDED Requirements

### Requirement: Travessia na largura toda
A Travessia MUST ocupar a largura inteira da área útil. O número de colunas da aba Topos MUST vir da grade do sistema, com a largura mínima de item que a aba já usa. Redimensionar a janela MUST NOT repetir a entrada dos grafismos. Cada aba MUST ter esqueleto com a forma do seu conteúdo.

#### Scenario: Topos em 2560
- **WHEN** a aba Topos é exibida numa janela de 2560 px
- **THEN** as peças ocupam a largura toda, em mais colunas que em 1440 px

#### Scenario: Redimensionar não repete a entrada
- **WHEN** a pessoa alarga a janela de 1440 para 2560 px com a aba Linha aberta
- **THEN** o gráfico não repete a animação de entrada

#### Scenario: Aba carregando
- **WHEN** uma aba é aberta antes de o dado chegar
- **THEN** ela mostra o esqueleto com a forma do seu conteúdo
