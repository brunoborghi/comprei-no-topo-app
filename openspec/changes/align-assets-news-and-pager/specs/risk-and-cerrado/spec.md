# Spec Delta: risk-and-cerrado

## ADDED Requirements

### Requirement: Selic de referência e aporte mascarado
`Risco e Metas` MUST mostrar a Selic ou o CDI de referência vindo da fonte macro já disponível, nunca uma taxa hardcoded. Com privacidade ativa, o campo de novo aporte MUST mascarar o valor em reais. A tela MUST oferecer volta para Visão Geral, Ativos ou Proventos. Diversificação e saúde MUST usar o mesmo serviço da Visão Geral.

#### Scenario: Taxa de referência visível
- **GIVEN** o snapshot macro com Selic
- **WHEN** `Risco e Metas` renderiza o Sharpe
- **THEN** a taxa exibida é a do snapshot
- **AND** a tela não fixa `11,75%` quando a fonte traz outro valor

#### Scenario: Aporte mascarado
- **GIVEN** privacidade ativa em `Risco e Metas`
- **WHEN** o campo de novo aporte renderiza
- **THEN** o valor em reais não aparece em claro
