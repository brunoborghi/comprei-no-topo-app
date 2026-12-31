# Spec Delta: dividends-and-ledger

## ADDED Requirements

### Requirement: Nome da troca de perfil
O ajuste de cotas que um plano grava ao trocar de perfil MUST aparecer como "Troca de perfil". É o evento de quantidade cujo identificador de origem termina em `:troca`. A exportação e o envio à API MUST manter o tipo do contrato.

#### Scenario: Extrato e detalhe
- **GIVEN** um grupamento ou desdobramento de um plano com identificador terminado em `:troca`
- **WHEN** a movimentação aparece no Extrato, no detalhe, na confirmação de exclusão ou no Raio-X
- **THEN** o nome mostrado é "Troca de perfil"

#### Scenario: Evento de bolsa
- **GIVEN** um grupamento sem esse identificador
- **WHEN** a movimentação aparece
- **THEN** o nome mostrado é "Grupamento"
