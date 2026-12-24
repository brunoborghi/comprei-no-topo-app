# Spec Delta: list-pagination

## ADDED Requirements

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
