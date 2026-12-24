## ADDED Requirements

### Requirement: Recuperação da carteira por contexto
O painel SHALL diferenciar indisponibilidade, vazio confirmado e histórico sem posições.

#### Scenario: Falha inicial ou de atualização
- **WHEN** a consulta falha
- **THEN** há nova tentativa e dados anteriores sinalizados apenas para a mesma conta. Só o vazio confirmado sugere primeiro registro
