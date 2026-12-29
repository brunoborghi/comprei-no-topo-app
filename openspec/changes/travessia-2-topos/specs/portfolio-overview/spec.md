## ADDED Requirements

### Requirement: Lembrança da Travessia na Visão geral
A Visão geral MAY mostrar uma lembrança da Travessia, no máximo uma por vez, em uma linha dispensável abaixo do cabeçalho. Uma lembrança dispensada MUST NOT voltar. A lembrança MUST NOT disparar requisição, MUST NOT usar modal nem animação, e MUST NOT lembrar uma compra que hoje está abaixo do preço pago.

#### Scenario: Aniversário de uma compra com ganho
- **GIVEN** uma compra feita há um ano cujo ativo hoje vale 31% mais que o preço pago
- **WHEN** a Visão geral é aberta
- **THEN** a linha informa a compra de um ano atrás e a variação de 31%

#### Scenario: Compra com perda
- **GIVEN** uma compra feita há um ano cujo ativo hoje vale menos que o preço pago
- **WHEN** a Visão geral é aberta
- **THEN** essa compra não aparece como lembrança

#### Scenario: Lembrança dispensada
- **GIVEN** uma lembrança que a pessoa fechou
- **WHEN** a Visão geral é aberta de novo no mesmo aparelho
- **THEN** essa lembrança não aparece

#### Scenario: Sem lembrança
- **WHEN** não há lembrança a mostrar
- **THEN** a linha não ocupa espaço na página
