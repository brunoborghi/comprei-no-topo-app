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

### Requirement: Data do marco perto do título
Na lista de marcos da Travessia e da retrospectiva, a linha de um marco MUST parar na largura de leitura (680 px), com a data no fim dela. Em área mais estreita, a linha MUST ocupar a área toda.

#### Scenario: Marcos em 2560
- **WHEN** a lista de marcos é exibida numa janela de 2560 px
- **THEN** a linha de cada marco mede 680 px, e a data fica no fim dessa linha

#### Scenario: Marcos em 390
- **WHEN** a lista de marcos é exibida numa janela de 390 px
- **THEN** a linha vai de margem a margem
