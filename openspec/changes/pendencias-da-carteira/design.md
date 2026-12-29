# Design: Pendências da carteira (app)

As decisões D1.0 a D1.6 e D2.1 a D2.4, o diagnóstico e a tabela de validação estão na mudança de mesmo nome em `comprei-no-topo-api`. A numeração foi mantida.

## Regras gerais

- Teste de aceite antes do código, no molde dos testes vizinhos.
- Nenhum ticker, saldo ou valor do titular em código, teste, log, commit ou PR.
- Diferenciar zero, ausente e estimado.
- O PR do app vem depois do PR da API da Onda 2.

## Onda 2 · Pendências honestas

### D2.1 Atraso normal das fontes

- `quoteDate`, `cdi` e `price` (por `estimatedAfter`) só viram item quando o atraso passa de um dia útil.

### D2.5 App

- `PortfolioIssues` lê `incomeBook.unresolved` quando presente; sem o campo, mantém a leitura de `rights`.
- `missing_payment` com data ex há até 90 dias fica em `incomeDate`, automático, com o texto atual. Com mais de 90 dias vai para `paymentReview`, a conferir: "Confira o pagamento de proventos".
- Os códigos `payment_date_evidence` e `reference_payment_date` ganham texto em `return_reasons.dart`: "Data de pagamento do comunicado da empresa" e "Data de pagamento do seu arquivo importado".
- `evidence` não gera item em Pendências.
- A contagem do atalho da Visão geral segue a mesma lista.
