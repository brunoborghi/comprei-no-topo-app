## ADDED Requirements

### Requirement: Histórico vinculado à consulta e à sessão
O histórico SHALL preservar filtros, ordem, totais e cobertura de cada consulta de movimentos, renda ou direitos. A paginação SHALL aceitar apenas respostas da mesma revisão e do mesmo identificador.

#### Scenario: Respostas fora de ordem
- **WHEN** o investidor troca o filtro com uma consulta em andamento
- **THEN** somente a resposta correspondente ao filtro atual pode aparecer
- **AND** repetir uma intenção de paginação em curso não cria nova leitura

#### Scenario: Consulta desatualizada
- **WHEN** a página tem outra revisão ou outro identificador, ou a API responde 409
- **THEN** o painel descarta a consulta e oferece reinício

### Requirement: Exportação privada e integral
A gravação SHALL ocorrer uma única vez para uma exportação completa, autorizada e da consulta exibida.

#### Scenario: Saída ou privacidade durante exportação
- **WHEN** o usuário fecha o painel, troca de sessão ou ativa a máscara enquanto aguarda o arquivo
- **THEN** nenhuma resposta atrasada pode ser salva

#### Scenario: Cobertura e quantidade
- **WHEN** a resposta tem cobertura parcial ou quantidade diferente da consulta exibida
- **THEN** o arquivo não é gravado e os valores desconhecidos não viram zeros
