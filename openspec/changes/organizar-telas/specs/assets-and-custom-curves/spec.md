# Spec Delta: assets-and-custom-curves

## MODIFIED Requirements

### Requirement: Raio-X em duas lentes
O Raio-X de ações, fundos imobiliários, BDRs, ETFs e ações do exterior MUST oferecer as visões Técnica e Fundamentos. A visão MUST definir a ordem padrão dos blocos e a aba inicial, e MUST NOT ocultar dados. A pessoa MAY mudar a ordem das abas e mover, ocultar e mudar a largura dos blocos de cada aba, como definido em `shell-and-design-system`. O arranjo MUST valer para todos os ativos que têm aquela aba, não para um ativo só.

#### Scenario: Lente Negócio em ação
- **GIVEN** nenhum arranjo próprio no Raio-X
- **WHEN** o Raio-X de uma ação abre com a visão Fundamentos
- **THEN** a ordem é: Valuation, preço-teto, Dividendos, Resultados em dez anos, qualidade
- **AND** o gráfico de preço continua disponível em outra aba

#### Scenario: Ativo sem lente
- **WHEN** o Raio-X é de renda fixa, Tesouro ou cripto
- **THEN** o seletor de visão não aparece

#### Scenario: Arranjo vale para outros ativos
- **GIVEN** a pessoa moveu Dividendos para o início no Raio-X de uma ação
- **WHEN** abre o Raio-X de outra ação, na mesma visão
- **THEN** Dividendos vem primeiro

#### Scenario: Bloco que o ativo não tem
- **GIVEN** um arranjo com preço-teto em primeiro lugar
- **WHEN** o Raio-X é de um ativo sem preço-teto
- **THEN** os demais blocos aparecem na ordem do arranjo
- **AND** preço-teto não aparece nem na lista "Ocultos"
