# Delta: risk-and-cerrado

## ADDED Requirements

### Requirement: Amostra estimada por ativo
As amostras por classe e ativo MUST dizer quantos meses são estimados quando a API informa `estimatedN`.

#### Scenario: Ativo com meses estimados
- **GIVEN** um ativo com 14 meses de volatilidade, 5 deles estimados
- **WHEN** o usuário abre as amostras em Risco e metas
- **THEN** a linha do ativo mostra "14 meses · 5 estimados"
