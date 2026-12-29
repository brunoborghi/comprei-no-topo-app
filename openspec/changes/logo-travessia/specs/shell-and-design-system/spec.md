## MODIFIED Requirements

### Requirement: Elementos de assinatura
O sistema MUST usar a gramática de `CntPinChart` como identidade: alfinete para compra, nível do topo tracejado e ponto de chegada, com os usos do contrato visual. O logotipo MUST usar essa mesma gramática, sem gradiente: o produto MUST NOT ter gradiente de marca. O sistema MUST NOT usar grafismo de curvas de nível.

#### Scenario: Fim da série principal
- **WHEN** um gráfico de linha mostra a série principal
- **THEN** o último ponto usa o ponto de chegada
- **AND** nenhuma outra série usa esse marcador

#### Scenario: Maior valor do patrimônio
- **GIVEN** o gráfico de evolução do patrimônio com mais de um ponto
- **WHEN** o gráfico é exibido
- **THEN** o maior valor da série recebe o nível do topo tracejado e o rótulo "Topo", com valor e mês
- **AND** com valores ocultos a marca permanece e o valor some

#### Scenario: Tela sem dados
- **WHEN** uma superfície mostra vazio ou falha
- **THEN** um recorte da ilustração do alfinete acompanha o texto
- **AND** a arte não fica atrás de número nem de tabela

#### Scenario: Logotipo sem gradiente
- **WHEN** o logotipo é exibido em qualquer tela ou ícone
- **THEN** a linha e o alfinete têm cor lisa
- **AND** não há quadrado com gradiente atrás do símbolo
