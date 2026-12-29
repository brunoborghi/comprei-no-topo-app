# shell-and-design-system Delta Spec

## MODIFIED Requirements

### Requirement: Elementos de assinatura
O sistema MUST usar a gramática de `CntPinChart` como identidade: alfinete para compra, nível do topo tracejado e ponto de chegada, com os usos do contrato visual. O logotipo MUST seguir o mesmo desenho, com as cores do tema, e MUST NOT ter moldura nem gradiente. O sistema MUST NOT usar grafismo de curvas de nível.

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

#### Scenario: Logotipo
- **WHEN** `CntBrandMark` aparece em qualquer tamanho
- **THEN** a linha sobe, o alfinete marca a compra no topo, a linha cai e termina acima do topo antigo
- **AND** a linha usa `primary` e o alfinete usa `pin`, sem moldura e sem gradiente
