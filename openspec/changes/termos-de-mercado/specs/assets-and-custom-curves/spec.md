## MODIFIED Requirements

### Requirement: Raio-X em duas lentes
O Raio-X de ações, fundos imobiliários, BDRs, ETFs e ações do exterior MUST oferecer as visões Técnica e Fundamentalista. A visão MUST mudar a ordem dos blocos e a aba inicial, e MUST NOT ocultar dados.

#### Scenario: Lente Negócio em ação
- **WHEN** o Raio-X de uma ação abre com a visão Fundamentalista
- **THEN** a ordem é: Valuation, preço-teto, Dividendos, Resultados em dez anos, qualidade
- **AND** o gráfico de preço continua disponível em outra aba

#### Scenario: Ativo sem lente
- **WHEN** o Raio-X é de renda fixa, Tesouro ou cripto
- **THEN** o seletor de visão não aparece
