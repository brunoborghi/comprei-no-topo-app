## MODIFIED Requirements

### Requirement: Distância do topo
O gráfico de evolução do patrimônio MUST mostrar o nível do maior valor da série e a distância entre esse nível e o valor atual, e MUST ter uma frase que descreve essa distância no rótulo de acessibilidade. Junto do gráfico, a frase MUST aparecer na tela só com a preferência "Mostrar leitura dos gráficos". A mesma frase MUST abrir a Visão geral, como frase de abertura da página, seja qual for a preferência. O cálculo MUST usar a mesma série do gráfico, sem rota nova.

#### Scenario: Carteira abaixo do topo
- **GIVEN** uma série em que o último valor é menor que o maior valor
- **WHEN** o gráfico é exibido
- **THEN** o nível do topo aparece tracejado do maior valor até a borda direita
- **AND** o vão entre o nível e a série aparece hachurado
- **AND** a frase informa a distância em percentual, o valor do topo e há quantos dias

#### Scenario: Carteira no topo
- **GIVEN** uma série em que o último valor é o maior
- **WHEN** o gráfico é exibido
- **THEN** não há hachura
- **AND** a frase informa desde quando a carteira está no topo

#### Scenario: Valores ocultos
- **WHEN** o modo de privacidade está ativo
- **THEN** o nível e a hachura permanecem
- **AND** a frase não mostra valores em reais

#### Scenario: Frase na abertura com a leitura desligada
- **GIVEN** a preferência "Mostrar leitura dos gráficos" desligada
- **WHEN** a Visão geral é exibida com uma série abaixo do topo
- **THEN** a frase da distância aparece acima do patrimônio
- **AND** não aparece de novo junto do gráfico

#### Scenario: Série sem topo a medir
- **WHEN** a série tem menos de três valores ou é plana
- **THEN** a Visão geral não mostra frase de abertura

## ADDED Requirements

### Requirement: Distância do topo dita uma vez
Quando a frase de abertura da Visão geral informa a distância do topo, a nota do último ponto do gráfico MUST NOT repetir o percentual. A nota dos demais pontos continua com ele.

#### Scenario: Último ponto do gráfico
- **GIVEN** a frase de abertura com a distância do topo
- **WHEN** a pessoa vê a nota do último ponto
- **THEN** ela diz só quanto o patrimônio está acima ou abaixo do investido

### Requirement: Frase de abertura de Pendências
Pendências MUST abrir com uma frase que conta os itens a conferir e os que se atualizam sozinhos.

#### Scenario: Itens a conferir
- **GIVEN** 2 itens a conferir e 1 em atualização automática
- **WHEN** Pendências é exibida
- **THEN** a frase informa os dois números

#### Scenario: Nada a conferir
- **WHEN** não há item a conferir
- **THEN** a frase informa que não há nada a conferir
