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

#### Scenario: Fundo listado que não é imobiliário
- **WHEN** o catálogo devolve um FI-Infra, um Fiagro, um FIP ou um FIDC com a classe `Fundos Listados`
- **THEN** ele aparece como Fundos Listados, com preço de bolsa
- **AND** não aparece como FIIs nem como Previdência / Outros

### Requirement: Classe Fundos Listados na carteira
O app SHALL aceitar `Fundos Listados` como classe de ativo no registro, na carteira e nos gráficos por classe. Um ativo dessa classe SHALL ser precificado pela cotação de bolsa, como um FII, e SHALL NOT ser tratado como produto de curva própria. Posições já gravadas com outra classe SHALL NOT mudar de classe sozinhas.

#### Scenario: Registro de um fundo listado
- **WHEN** o titular registra uma compra e escolhe a classe Fundos Listados
- **THEN** a posição é gravada com `assetClass` igual a `Fundos Listados`
- **AND** o saldo acompanha a cotação de bolsa

#### Scenario: Posição antiga
- **WHEN** a carteira tem um FI-Infra gravado como `FIIs` antes desta mudança
- **THEN** ele continua como FIIs até o titular editar a classe

#### Scenario: Imposto apurado pela API
- **WHEN** a API devolve a apuração de uma venda de ativo da classe Fundos Listados, com ganho isento ou a conferir
- **THEN** o app exibe o que a API apurou
- **AND** não calcula imposto por conta própria
