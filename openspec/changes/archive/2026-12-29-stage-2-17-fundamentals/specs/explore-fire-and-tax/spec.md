## ADDED Requirements

### Requirement: Fundamentos, Comparador e indicadores por classe
O comparador SHALL expor valores comparáveis por período, classe e unidade, impedindo que referências e substitutos recebam pontuação de dados observados.

#### Scenario: Há cinco exercícios ou um ano intermediário ausente
- **WHEN** há cinco exercícios ou um ano intermediário ausente
- **THEN** CAGR de cinco anos permanece indisponível e a justificativa acompanha o campo

#### Scenario: ROIC não foi apurado mas existe ROE ou um múltiplo está ausente
- **WHEN** ROIC não foi apurado mas existe ROE ou um múltiplo está ausente
- **THEN** o indicador não é fabricado, não recebe pontos e a interface mantém zero observado distinto de ausência

#### Scenario: Unidade e classe
- **WHEN** o contrato fornece volume em unidades e não fornece liquidez financeira média
- **THEN** a interface não rotula o volume como média em reais nem utiliza esse campo para pontuação incompatível
