# Spec Delta: portfolio-overview

## ADDED Requirements

### Requirement: Rótulo da quantidade ajustada por desdobramento
A memória da rentabilidade e a tabela mensal de `Visão geral` MUST apresentar a estimativa `split_adjusted` como "Quantidade ajustada pelo desdobramento".

#### Scenario: Mês com quantidade ajustada
- **GIVEN** um mês cuja estimativa é `split_adjusted`
- **WHEN** o usuário consulta a memória da rentabilidade do ativo
- **THEN** o mês aparece como estimado, com o texto "Quantidade ajustada pelo desdobramento"
