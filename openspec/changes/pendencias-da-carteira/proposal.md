# Proposal: Pendências da carteira (app)

## Why

A tela Pendências mostrava um item a conferir e seis grupos automáticos que somavam mais de duzentas linhas. Quase todas eram rótulo ou excesso de auditoria. Dois problemas são do app:

- "Proventos sem data de pagamento" lista eventos de dois anos atrás com o texto "a fonte ainda não confirmou". A fonte nunca vai confirmar: ela não publica essa data.
- "CDI não publicado", "cotações em atualização" e "último preço disponível" aparecem todo dia, porque a regra não dá prazo de publicação.

Os erros de cálculo, a origem de cada um e o diagnóstico estão na mudança de mesmo nome em `comprei-no-topo-api`.

## What Changes

- O atraso de até um dia útil das fontes deixa de virar item.
- O app separa "aguardando a fonte", até 90 dias, de "confira o pagamento".
- A lista lê os direitos não resolvidos do histórico inteiro, quando a API os envia.
- Os códigos novos ganham texto.

## Impact

- **App:** `portfolio_issues.dart`, `portfolio_issue_details.dart`, `portfolio_reports*.dart`, `lib/core/copy/return_reasons.dart`.
- **Contrato:** `incomeBook.unresolved`, `incomeBook.rightsTotal`, `evidence` e os códigos `payment_date_evidence` e `reference_payment_date`, publicados pela API. O app tolera a ausência de todos.
