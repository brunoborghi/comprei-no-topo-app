# Spec Delta: portfolio-client

## ADDED Requirements

### Requirement: Correção e exclusão de uma movimentação
O app SHALL enviar cada correção em uma única gravação, com os sete campos, a revisão conferida e uma chave de idempotência, e SHALL explicar cada recusa sem mostrar o texto do servidor.

#### Scenario: Correção confirmada
- **WHEN** a pessoa confirma uma correção
- **THEN** há um envio com a revisão que estava na tela da confirmação
- **AND** a carteira relida substitui a anterior, sem oferecer Desfazer

#### Scenario: Carteira alterada em outro lugar
- **WHEN** a API responde 409, 404 ou 428
- **THEN** o app relê a carteira e mantém o que foi digitado
- **AND** só grava depois de uma nova confirmação

#### Scenario: Recusa do livro
- **WHEN** a API responde 422 com um código conhecido
- **THEN** a tela explica o motivo com texto próprio e permite tentar de novo

#### Scenario: Resposta perdida
- **WHEN** a gravação fica sem resposta
- **THEN** o app não reenvia e bloqueia outra gravação
- **AND** a próxima leitura consulta o recibo e confirma ou libera a tentativa
