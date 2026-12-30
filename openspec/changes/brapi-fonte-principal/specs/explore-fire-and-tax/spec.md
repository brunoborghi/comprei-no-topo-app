# Spec Delta: explore-fire-and-tax

## ADDED Requirements

### Requirement: Classe do ativo vinda do catálogo
Em Explorar, a classe de cada ativo SHALL ser a que a API informa no catálogo. O app SHALL NOT deduzir a classe pela moeda quando a API a informar.

#### Scenario: ETF e BDR
- **WHEN** o catálogo devolve um ETF e um BDR negociados em reais
- **THEN** o primeiro aparece como ETF e o segundo como BDR
- **AND** nenhum dos dois aparece como Ações BR

#### Scenario: Cripto
- **WHEN** o catálogo devolve um criptoativo
- **THEN** ele aparece como Cripto
