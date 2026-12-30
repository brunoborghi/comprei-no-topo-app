# Tasks: Edição de lançamentos (app)

As tarefas da API estão na mudança de mesmo nome em `comprei-no-topo-api`. Nenhum dado do titular entra em arquivo versionado.

## 1. Envio e estado

- [x] 1.1 Testes de aceitação do envio, das recusas por código, do 428 que libera e da resposta perdida.
- [x] 1.2 `updateTransaction`, `amendTransaction`, comando do BLoC e porta `PortfolioEntries.amend`.
- [x] 1.3 Recuperação da ação `edit` e textos por `code` e `reason`.

## 2. Tela

- [x] 2.1 Testes de aceitação: provento calculado sem ações, bloqueio com motivo, antes e depois, 409 com o digitado preservado, exclusão confirmada e valores ocultos.
- [x] 2.2 `TransactionActions` e formulário, no Extrato e no Raio-X.

## 3. Contrato e aceite

- [x] 3.1 Captura, SHA-256, `openapi.yaml` e inventário iguais à API `4bae18c`.
- [x] 3.2 `flutter analyze`, `flutter test` e verificadores de arquitetura, design e contrato.
- [ ] 3.3 Depois de publicado e com o pedido do titular: corrigir e excluir uma movimentação de teste em produção.
