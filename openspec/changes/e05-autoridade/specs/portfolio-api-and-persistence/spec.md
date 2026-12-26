## ADDED Requirements

### Requirement: Autoridade única para o livro autenticado
O Flutter SHALL enviar comandos apenas à API para a conta autorizada e publicar a confirmação com a revisão do livro correspondente. A leitura do perfil pelo SDK fica limitada a dados complementares.

#### Scenario: Criar produto e registrar compra
- **GIVEN** uma leitura íntegra na revisão N
- **WHEN** o investidor cria um produto pelo formulário
- **THEN** o app envia `POST /api/v1/portfolio/custom-products` com chave, revisão N e dados do produto, sem titular nem datas de servidor
- **AND** confere o ID e a ação `custom-product` no recibo e relê o livro
- **AND** a compra envia o ID do produto e a revisão confirmada

#### Scenario: Preservar metas e ajustes
- **WHEN** a conta abre sua carteira e edita uma meta
- **THEN** a API recebe `If-Match` com a revisão de metas e a confirmação incrementa apenas `targetRevision`
- **AND** o backup JSON conserva os ajustes lidos pela API

### Requirement: Coordenação por titular
O Flutter SHALL ordenar intenções sobre o mesmo livro, inclusive entre fluxos distintos. Uma resposta tardia de sessão encerrada jamais atualiza a nova.

#### Scenario: Concorrência entre comandos
- **WHEN** uma importação, um ajuste de saldo, uma reconciliação, uma transferência ou um desfazer ocupa a fila
- **THEN** a próxima intenção daquele titular aguarda o término e revalida a sessão e a revisão aplicável
- **AND** outra conta não herda a operação

#### Scenario: Perda da resposta
- **WHEN** um comando fica sem confirmação
- **THEN** a próxima leitura consulta a operação pela chave persistida antes de liberar uma repetição
- **AND** somente o recibo válido e o livro compatível confirmam a alteração
- **AND** importação e transferência consultam os manifestos próprios
