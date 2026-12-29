## ADDED Requirements

### Requirement: Sinais do retorno diário por contrato e por cota
O app MUST ler `estimates` e `blockers` do retorno diário como mapas abertos e MUST explicar em português `contract_curve`, `curve_conflict`, `curve_excess_redemption`, `estimated_ipca`, `bank_statement` e `monthly_quote`. Um código desconhecido MUST NOT quebrar a leitura nem aparecer cru na tela.

#### Scenario: Mês estimado pela curva do contrato
- **GIVEN** um mês com `estimates` igual a `{contract_curve: 30}` e `returnPct` preenchido
- **WHEN** o retorno é exibido
- **THEN** o mês aparece como estimado, com o texto da curva do contrato

#### Scenario: Contratos divergentes
- **GIVEN** um mês com `curve_conflict` em `blockers` e `returnPct` nulo
- **WHEN** o retorno é exibido
- **THEN** o mês aparece sem retorno, com o motivo, e não como 0%

#### Scenario: Cota mensal não é contagem
- **GIVEN** um mês com `estimates` igual a `{monthly_quote: 1}`
- **WHEN** o detalhe é exibido
- **THEN** o texto da cota mensal aparece sem número

#### Scenario: Código novo da API
- **GIVEN** um mês com um código que o app não conhece
- **WHEN** o detalhe é exibido
- **THEN** aparece "Outros dados do cálculo"
