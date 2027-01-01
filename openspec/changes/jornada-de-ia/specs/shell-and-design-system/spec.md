# Delta: shell-and-design-system

## ADDED Requirements

### Requirement: Bússola na navegação
A navegação MUST trazer o destino Bússola no grupo Carteira, logo depois de Visão geral, na barra lateral e no trilho, e como primeiro item da folha "Mais" no celular. A barra inferior do celular MUST continuar com as mesmas quatro abas e "Mais". A busca MUST encontrar a Bússola pelos termos "achados", "carta" e "ia".

#### Scenario: Barra lateral
- **WHEN** a barra lateral é exibida em 1440 px
- **THEN** Bússola é o segundo item do grupo Carteira

#### Scenario: Celular
- **WHEN** a folha "Mais" é aberta em 390 px
- **THEN** Bússola é o primeiro item
- **AND** a barra inferior mostra Início, Ativos, Proventos, Mercado e Mais

#### Scenario: Busca
- **WHEN** a pessoa digita "achados" na barra de comandos
- **THEN** a Bússola aparece entre os destinos

### Requirement: Ponto de novidade na navegação
O item Bússola MUST mostrar um ponto quando há achado que a conta ainda não viu, na barra lateral, no trilho recolhido e na folha "Mais". No celular, a aba "Mais" MUST mostrar o ponto quando a Bússola o tem. O ponto MUST ter nome acessível e MUST NOT usar contagem nem cor de erro.

#### Scenario: Trilho recolhido
- **GIVEN** um achado novo e a barra lateral recolhida
- **WHEN** a navegação é exibida
- **THEN** o ícone da Bússola traz o ponto

#### Scenario: Leitor de tela
- **WHEN** o leitor de tela alcança o item Bússola com o ponto
- **THEN** ele anuncia "Bússola, há achados novos"
