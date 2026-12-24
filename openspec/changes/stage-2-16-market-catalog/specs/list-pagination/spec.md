## ADDED Requirements

### Requirement: Catálogo de FIIs, busca e paginação estável
A listagem SHALL usar o universo elegível da revisão consultada e distinguir continuação, fim, erro e total desconhecido.

#### Scenario: Uma página intermediária só contém ETFs e existe um FII elegível na página seguinte
- **WHEN** uma página intermediária só contém ETFs e existe um FII elegível na página seguinte
- **THEN** a continuação é explícita e o FII aparece uma vez no total elegível

#### Scenario: A origem repete a página ou deixa de responder
- **WHEN** a origem repete a página ou deixa de responder
- **THEN** a consulta informa interrupção sem declarar fim ou executar laço infinito

#### Scenario: Corte por limite local
- **WHEN** o último FII elegível está na página 26 da origem
- **THEN** o consumidor consegue continuar ou recebe recorte explícito, sem informar total completo indevido
