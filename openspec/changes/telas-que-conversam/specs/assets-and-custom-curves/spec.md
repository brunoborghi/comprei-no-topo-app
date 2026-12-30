## ADDED Requirements

### Requirement: Frase de abertura de Meus ativos
Meus ativos MUST abrir com uma frase que nomeia a maior classe e o peso dela na carteira, acima do saldo.

#### Scenario: Várias classes
- **GIVEN** Ações BR com 43,5% da carteira, a maior classe
- **WHEN** Meus ativos é exibida
- **THEN** a frase informa Ações BR e 43,5%
- **AND** o saldo continua em destaque abaixo dela

#### Scenario: Uma classe só
- **WHEN** a carteira tem uma classe só
- **THEN** a frase informa que toda a carteira está nessa classe

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** Meus ativos é exibida
- **THEN** a frase é a mesma

### Requirement: Frase de abertura do Raio-X
O Raio-X de um ativo da carteira MUST abrir com a distância entre o saldo da posição e o topo dela, e MUST acrescentar a compra em travessia mais antiga, quando houver. O Raio-X de um ativo fora da carteira MUST NOT mostrar frase de abertura.

#### Scenario: Posição abaixo do topo com compra em travessia
- **GIVEN** uma posição 7,9% abaixo do topo e uma compra em travessia há 3 meses
- **WHEN** o Raio-X é aberto
- **THEN** a frase informa a distância do topo e a travessia de 3 meses

#### Scenario: Ativo fora da carteira
- **WHEN** o Raio-X de um ativo sem posição é aberto
- **THEN** não há frase de abertura

### Requirement: Compra em travessia leva aos Topos
Na lista de compras do Raio-X, a linha de uma compra em travessia MUST levar à aba Topos da Travessia. A linha de uma compra superada MUST continuar como texto.

#### Scenario: Toque na compra em travessia
- **GIVEN** uma compra em travessia há 3 meses
- **WHEN** a pessoa toca a linha no Raio-X
- **THEN** a aba Topos da Travessia é aberta
- **AND** o formulário de compra não é aberto

### Requirement: Caminhos de Meus ativos
Meus ativos MUST oferecer como caminhos, quando houver dado, o número de compras em travessia, com destino na aba Topos, e a maior posição quando ela passa de 25% da carteira, com destino no Raio-X dela.

#### Scenario: Maior posição acima do limite
- **GIVEN** uma posição com 34% da carteira
- **WHEN** Meus ativos é exibida
- **THEN** há um caminho com o código e 34%, que abre o Raio-X

#### Scenario: Contagem de travessia indisponível
- **WHEN** a contagem de compras em travessia ainda não foi calculada
- **THEN** esse caminho não aparece nem reserva espaço
