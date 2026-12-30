# Proposal: Edição de lançamentos (app)

## Why

Uma movimentação registrada com erro só se corrige apagando tudo o que veio depois ou mexendo direto nos dados. O app só desfaz o último registro, e só enquanto o aviso está na tela.

A API passou a corrigir uma movimentação em uma única revisão e a explicar por que recusa uma mudança. O desenho completo está na mudança de mesmo nome em `comprei-no-topo-api`.

## What Changes

- O detalhe de uma movimentação ganha "Editar" e "Excluir", no Extrato, em Proventos e no Raio-X.
- As movimentações do Raio-X passam a abrir o detalhe.
- A correção mostra o antes e o depois, e a exclusão mostra o que sai. Nada é gravado sem essa confirmação.
- Uma movimentação importada ou de uma conversão mostra as duas ações desativadas, com o motivo.
- Cada recusa da API tem um texto próprio.

## Impact

- **App:** `features/portfolio` (comando, envio e recuperação), `features/assets` (`transaction_actions.dart`, `transaction_edit_form.dart`, Raio-X), detalhe do Extrato, `cnt_failures.dart` e a porta `AssetDestinations`.
- **Contrato:** `PUT /api/v1/portfolio/transactions/{id}`, os códigos 422 do `DELETE` e a ação `edit` no recibo.
- **Dados:** nenhum formato novo. Uma correção gravada só se desfaz com outra correção.
