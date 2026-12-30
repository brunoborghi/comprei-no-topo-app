# Spec Delta: risk-and-cerrado

## ADDED Requirements

### Requirement: Exposição real da carteira
O Risco SHALL mostrar o peso da carteira por empresa, setor e país, somando posições diretas e a composição de ETFs e fundos, com a parte da carteira coberta e a data de referência de cada composição. O bloco SHALL mostrar só percentuais.

#### Scenario: Empresa direta e por fundo
- **WHEN** a API devolve uma empresa com 10% diretos e 1% por fundos
- **THEN** a empresa aparece com 11%, e a barra distingue as duas partes

#### Scenario: Fundo sem composição
- **WHEN** a API marca um fundo como não coberto
- **THEN** o rodapé lista o fundo
- **AND** o subtítulo mostra a cobertura descontada

#### Scenario: Valores ocultos
- **WHEN** os valores estão ocultos
- **THEN** os percentuais da exposição continuam visíveis

#### Scenario: Carteira sem fundos
- **WHEN** a carteira não tem ETF nem fundo
- **THEN** o bloco mostra as posições diretas e não menciona cobertura
