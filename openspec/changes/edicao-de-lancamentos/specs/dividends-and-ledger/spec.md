# Spec Delta: dividends-and-ledger

## ADDED Requirements

### Requirement: Ações no detalhe da movimentação
O detalhe de uma movimentação do livro MUST oferecer "Editar" e "Excluir". Um provento calculado, que não está no livro, MUST NOT oferecê-las.

#### Scenario: Antes e depois
- **WHEN** a pessoa revisa uma correção
- **THEN** a confirmação mostra o valor anterior e o novo de cada campo que mudou
- **AND** avisa quando a data passa para outro mês

#### Scenario: Exclusão
- **WHEN** a pessoa toca em "Excluir"
- **THEN** a confirmação mostra o ativo, a data e o valor, e diz que não dá para desfazer

#### Scenario: Movimentação travada
- **GIVEN** uma movimentação importada ou de uma conversão
- **WHEN** o detalhe é aberto
- **THEN** as duas ações aparecem desativadas, com o motivo

#### Scenario: Valores ocultos
- **GIVEN** os valores ocultos
- **WHEN** a pessoa toca em "Editar"
- **THEN** o formulário não mostra os campos e oferece mostrar os valores
