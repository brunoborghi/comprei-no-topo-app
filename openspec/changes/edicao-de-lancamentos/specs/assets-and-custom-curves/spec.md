# Spec Delta: assets-and-custom-curves

## ADDED Requirements

### Requirement: Detalhe da movimentação no Raio-X
Cada movimentação listada no Raio-X MUST abrir o detalhe com as mesmas ações e regras do Extrato.

#### Scenario: Correção a partir do Raio-X
- **WHEN** a pessoa abre uma movimentação no Raio-X e confirma uma correção
- **THEN** o detalhe se fecha e a lista mostra os dados corrigidos
