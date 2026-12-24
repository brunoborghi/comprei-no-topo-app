## ADDED Requirements

### Requirement: Completude do livro e consistência das posições
Uma operação integral SHALL recusar insumos truncados ou revisões incompatíveis antes de produzir qualquer efeito definitivo.

#### Scenario: Há 5001 movimentos e o mais antigo determina o custo de uma posição
- **WHEN** há 5001 movimentos e o mais antigo determina o custo de uma posição
- **THEN** o cálculo completo inclui todos uma vez ou é bloqueado com motivo e sem sobrescrever a projeção

#### Scenario: Ocorre venda ou exclusão enquanto uma leitura paginada está em andamento
- **WHEN** ocorre venda ou exclusão enquanto uma leitura paginada está em andamento
- **THEN** a leitura reinicia ou acusa conflito e nenhum resumo de outra revisão é exibido como atual

#### Scenario: Resumo antigo depois de excluir
- **WHEN** um movimento é removido e o recálculo falha após a exclusão
- **THEN** os leitores detectam diferença entre revisão do livro e da projeção e não mostram o saldo antigo como confirmado
