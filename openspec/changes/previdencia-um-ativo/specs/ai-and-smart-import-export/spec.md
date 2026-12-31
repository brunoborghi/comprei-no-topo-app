# Spec Delta: ai-and-smart-import-export

## ADDED Requirements

### Requirement: Aviso de plano gravado em outro formato
A prévia do extrato da previdência MUST explicar o aviso `stale_rows` com texto próprio e dizer o que fazer.

#### Scenario: Plano dividido por perfil
- **GIVEN** uma carteira com o plano gravado em um ativo por perfil
- **WHEN** a prévia devolve `stale_rows`
- **THEN** o aviso diz que o plano está gravado em outro formato
- **AND** orienta a desfazer a migração e migrar de novo com o mesmo extrato
