# Spec Delta: list-pagination

## MODIFIED Requirements

### Requirement: Paginação adaptativa por breakpoint
Toda lista de produto com mais itens do que o lote visível MUST paginar, salvo as listas isentas desta capability. Em viewports `>= 768px` a UI MUST exibir um pager com página atual, total, páginas numeradas e ações anterior/próxima. Em viewports `< 768px` a UI MUST carregar o próximo lote ao aproximar o fim da lista. O lote padrão MUST ser 10 itens, salvo contrato de API que imponha outro teto. O usuário MUST poder escolher a quantidade por página entre 10, 20 e 50.

#### Scenario: Pager no desktop
- **GIVEN** uma lista com 47 itens em um viewport `>= 768px`
- **WHEN** a tela renderiza a lista
- **THEN** a primeira página mostra 10 itens e o pager indica página 1 de 5
- **AND** avançar para a página 2 mostra os itens 11 a 20
- **AND** o pager mostra botões numerados além de anterior e próxima

#### Scenario: Lazy load no mobile
- **GIVEN** uma lista com 47 itens em um viewport `< 768px`
- **WHEN** o usuário rola até o fim do lote visível
- **THEN** o próximo lote de até 10 itens é anexado sem substituir os anteriores
- **AND** a rolagem permanece na posição atual

#### Scenario: Troca da quantidade por página
- **GIVEN** uma lista paginada com lote padrão 10
- **WHEN** o usuário escolhe 20 itens por página
- **THEN** a lista volta à primeira página e mostra até 20 itens
- **AND** o total de páginas acompanha o novo lote

## ADDED Requirements

### Requirement: Listas isentas de paginação
A lista de posições em `Meus Ativos` e o filtro de ativos da carteira em `Mercado ao Vivo` MUST mostrar o conjunto filtrado inteiro, sem pager e sem lazy load por lote.

#### Scenario: Carteira com mais de um lote em Meus Ativos
- **GIVEN** a carteira filtrada tem 39 posições
- **WHEN** o usuário abre `Meus Ativos` no desktop
- **THEN** as 39 posições aparecem na lista
- **AND** o pager não é exibido
