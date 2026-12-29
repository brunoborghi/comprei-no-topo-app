# Delta: dividends-and-ledger

## ADDED Requirements

### Requirement: Crédito em dólar comprovado por partes
A API SHALL informar em separado o bruto, o imposto, as tarifas, o câmbio e o líquido de um crédito em dólar, com a situação da comprovação, e MUST NOT preencher parte desconhecida com zero, alíquota presumida ou PTAX.

#### Scenario: Crédito completo
- **GIVEN** 10 unidades a US$ 1, US$ 2 de imposto, US$ 0,50 de tarifa e câmbio comprovado de 5
- **WHEN** o crédito de R$ 37,50 é conferido
- **THEN** a situação é `consistent`, com líquido de US$ 7,50

#### Scenario: Câmbio sem comprovante
- **GIVEN** o mesmo crédito sem o câmbio da operação
- **WHEN** ele é conferido
- **THEN** a situação é `missing_fx` e o valor em reais fica nulo

#### Scenario: Conferência não altera o livro
- **GIVEN** qualquer situação de comprovação
- **WHEN** a conferência termina
- **THEN** nenhum lançamento, retenção ou custo fiscal muda
