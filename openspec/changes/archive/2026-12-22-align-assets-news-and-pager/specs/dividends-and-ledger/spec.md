# Spec Delta: dividends-and-ledger

## ADDED Requirements

### Requirement: Heatmap e cobertura FIRE sob privacidade
Com privacidade ativa, cada célula com valor do heatmap de Proventos MUST mascarar o montante recebido. O percentual de cobertura FIRE em Proventos MUST ser o mesmo percentual e o mesmo nome usados na Visão Geral e no Simulador FIRE.

#### Scenario: Heatmap mascarado
- **GIVEN** privacidade ativa e um heatmap com células pagas
- **WHEN** o mapa anual renderiza
- **THEN** o valor da célula não aparece em claro
- **AND** a célula vazia continua neutra

#### Scenario: Mesmo FIRE da home
- **GIVEN** a mesma carteira e a mesma meta
- **WHEN** o usuário compara Proventos com a Visão Geral
- **THEN** o percentual de cobertura FIRE é idêntico
- **AND** as duas telas não usam o mesmo rótulo para coberturas diferentes
