## ADDED Requirements

### Requirement: Reconciliação de tentativas de lançamento
O fluxo SHALL distinguir reenvio acidental de uma segunda operação intencional.

#### Scenario: Dois toques durante a gravação
- **WHEN** ocorrem dois toques, atualização de preços e resposta tardia
- **THEN** há um envio, uma confirmação após sucesso e um único Desfazer vinculado à operação. Uma nova tentativa intencional idêntica pode gerar outra movimentação

#### Scenario: Resultado parcial ou incerto
- **WHEN** a resposta falha ou chega após uma troca de contexto
- **THEN** o rascunho permanece recuperável na conta de origem, sem sucesso antecipado ou repetição automática. A contagem do extrato é reconciliada antes de reenviar
