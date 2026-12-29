# market-refresh Specification

## Purpose

Define a atualização automática dos dados de mercado enquanto a tela está visível, isolada por conta e por superfície.

## Requirements

### Requirement: Atualização visível e isolada

O Flutter SHALL limitar a atualização automática à tela visível e à sessão que iniciou a operação, mantendo a precisão do dado e o controle manual.

#### Scenario: Retomada

- **WHEN** a tela ou aba volta após perder vários intervalos de atualização
- **THEN** cada consulta vencida dispara uma única vez e uma consulta em dia aguarda seu prazo

#### Scenario: Pausa

- **WHEN** a tela fica oculta ou o usuário pausa a atualização
- **THEN** o temporizador correspondente deixa de iniciar consultas até a retomada e a pausa explícita é respeitada

#### Scenario: Concorrência e sessão

- **WHEN** dois consumidores pedem a mesma série ou lote durante a requisição de uma sessão
- **THEN** eles compartilham o resultado em curso e uma nova sessão fica isolada dos lotes da anterior

#### Scenario: Atualização manual

- **WHEN** o usuário pede uma atualização após concluir a requisição anterior
- **THEN** o aplicativo consulta a fonte novamente e mantém os preços e horários retornados
