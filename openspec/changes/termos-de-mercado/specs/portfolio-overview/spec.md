## MODIFIED Requirements

### Requirement: Distância do topo
O gráfico de evolução do patrimônio MUST mostrar o nível do maior valor da série e a distância entre esse nível e o valor atual, e MUST ter uma frase que descreve essa distância no rótulo de acessibilidade. A frase MUST aparecer na tela só com a preferência "Mostrar leitura dos gráficos". O cálculo MUST usar a mesma série do gráfico, sem rota nova.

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

### Requirement: Visão geral ordenada pela lente
A Visão geral MUST ordenar seus blocos pela visão escolhida, Técnica ou Fundamentalista, sem remover nenhum bloco. Evolução do patrimônio e rentabilidade MUST ser blocos separados, cada um com o próprio período.

#### Scenario: Troca de lente
- **GIVEN** a Visão geral com a visão Fundamentalista
- **WHEN** a pessoa escolhe a visão Técnica
- **THEN** rentabilidade, rentabilidade mensal e risco passam a vir antes de proventos e alocação
- **AND** todos os blocos da visão anterior continuam na página
