# Spec Delta: list-pagination

## Purpose

Define o contrato único de listas paginadas do Flutter: pager numerado no desktop/web e carregamento incremental no mobile, para impedir listas gigantes em qualquer workspace.

## ADDED Requirements

### Requirement: Paginação adaptativa por breakpoint
Toda lista de produto com mais itens do que o lote visível MUST paginar. Em viewports `>= 768px` a UI MUST exibir um pager com página atual, total e ações anterior/próxima. Em viewports `< 768px` a UI MUST carregar o próximo lote ao aproximar o fim da lista. O lote padrão MUST ser 20 itens, salvo contrato de API que imponha outro teto.

#### Scenario: Pager no desktop
- **GIVEN** uma lista com 47 itens em um viewport `>= 768px`
- **WHEN** a tela renderiza a lista
- **THEN** a primeira página mostra 20 itens e o pager indica página 1 de 3
- **AND** avançar para a página 2 mostra os itens 21 a 40

#### Scenario: Lazy load no mobile
- **GIVEN** uma lista com 47 itens em um viewport `< 768px`
- **WHEN** o usuário rola até o fim do lote visível
- **THEN** o próximo lote de até 20 itens é anexado sem substituir os anteriores
- **AND** a rolagem permanece na posição atual

### Requirement: Filtro reinicia a paginação
Quando o usuário altera busca, classe, ano ou qualquer filtro da lista, a paginação MUST voltar à primeira página (desktop) ou ao primeiro lote (mobile) sobre o conjunto já filtrado.

#### Scenario: Troca de filtro volta ao início
- **GIVEN** o usuário está na página 3 de uma lista filtrada
- **WHEN** ele altera o termo de busca ou a classe
- **THEN** a lista mostra o primeiro lote do novo resultado
- **AND** o pager ou o lazy load refletem o novo total

### Requirement: Estado vazio e total explícitos
A lista paginada MUST exibir o total de itens do resultado atual. Se o filtro não retornar itens, a UI MUST mostrar um empty state com ação para limpar filtros, sem pager vazio.

#### Scenario: Filtro sem resultado
- **GIVEN** um filtro que não encontra nenhum item
- **WHEN** a lista paginada renderiza
- **THEN** o empty state aparece com ação para limpar filtros
- **AND** o pager fica oculto
