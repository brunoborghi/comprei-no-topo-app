# list-pagination Specification

## Purpose

Define o contrato único de listas paginadas do Flutter: pager numerado no desktop/web e carregamento incremental no mobile, para impedir listas gigantes em qualquer workspace.

## Requirements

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

### Requirement: Listas isentas de paginação
A lista de posições em `Meus Ativos` e o filtro de ativos da carteira em `Mercado ao Vivo` MUST mostrar o conjunto filtrado inteiro, sem pager e sem lazy load por lote.

#### Scenario: Carteira com mais de um lote em Meus Ativos
- **GIVEN** a carteira filtrada tem 39 posições
- **WHEN** o usuário abre `Meus Ativos` no desktop
- **THEN** as 39 posições aparecem na lista
- **AND** o pager não é exibido

### Requirement: Item paginado na largura da lista
Cada item de uma lista paginada MUST ocupar a largura útil do conteúdo e MUST alinhar o texto à esquerda. Um item cujo conteúdo é mais estreito que a lista MUST NOT ser centralizado no meio da faixa.

#### Scenario: Item estreito permanece à esquerda
- **GIVEN** uma lista paginada em viewport `>= 768px` cujo item tem título mais curto que a largura do card
- **WHEN** a lista renderiza
- **THEN** o item ocupa a largura útil
- **AND** o título começa na borda esquerda do conteúdo

### Requirement: Pager compacto sob a lista
Em viewport `>= 768px`, o pager MUST manter total, página atual, setas e páginas numeradas numa faixa compacta abaixo da lista. Cada página numerada MUST permanecer um botão do tamanho do próprio controle. Os números MUST NOT virar barras da largura inteira empilhadas uma por linha.

#### Scenario: Onze páginas no desktop
- **GIVEN** uma lista com mais de 10 páginas em um viewport `>= 768px`
- **WHEN** o pager da primeira página renderiza
- **THEN** os botões numerados visíveis cabem na mesma faixa do total e da página atual, ou quebram só quando a faixa não comporta a janela
- **AND** nenhum botão numerado ocupa a largura inteira da lista
- **AND** o dígito fica centralizado dentro do próprio botão

### Requirement: Catálogo de FIIs, busca e paginação estável
A listagem SHALL usar o universo elegível da revisão consultada e distinguir continuação, fim, erro e total desconhecido.

#### Scenario: Uma página intermediária só contém ETFs e existe um FII elegível na página seguinte
- **WHEN** uma página intermediária só contém ETFs e existe um FII elegível na página seguinte
- **THEN** a continuação é explícita e o FII aparece uma vez no total elegível

#### Scenario: A origem repete a página ou deixa de responder
- **WHEN** a origem repete a página ou deixa de responder
- **THEN** a consulta informa interrupção sem declarar fim ou executar laço infinito

#### Scenario: Corte por limite local
- **WHEN** o último FII elegível está na página 26 da origem
- **THEN** o consumidor consegue continuar ou recebe recorte explícito, sem informar total completo indevido
