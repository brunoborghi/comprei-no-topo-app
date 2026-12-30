# Previdência por cotas, renda fixa por contrato e sinais do TWR

Revisão do OpenSpec do app contra a API em `origin/main` (`f4007ee`, 29/12/2026). A primeira versão parou em `8913b93`; esta inclui os PRs 82, 84 e 85 da API. A captura `tool/contracts/contracts.runtime.json` é idêntica à da API. O que falta é o `openapi.yaml`, o `firestore-contract.json`, o domínio e as telas.

## Por quê

A API passou a ler o extrato do plano de previdência, a avaliar renda fixa pelo contrato e a declarar novas marcas no retorno diário. O app não descreve nem usa nada disso, e um dos valores novos era lido errado: `Amortização`, a devolução de parte do principal, virava `Compra`.

## O que falta no contrato do app

| Item | Estado no app | Onde está o delta |
|---|---|---|
| `POST /api/v1/portfolio/statements/preview` | Entregue: contrato, dados e tela | `api.md` 1 e 2 |
| `POST /api/v1/portfolio/statements/import` | Idem | `api.md` 1 e 2 |
| `POST /api/v1/portfolio/statements/migrations/{id}/revert` | Idem | `api.md` 1 e 2 |
| `iof`, `maturity`, `liquidity`, `payments` em `CreateCustomProduct` e na leitura | Só na captura; o app ignora na leitura e não envia | `api.md` 3 |
| `409` do cadastro também para contrato inválido | `openapi.yaml` diz `400` para "produto inválido" | `api.md` 3 |
| Tipo `Amortização` em `POST /transactions` | Ausente no `openapi.yaml` e no `firestore-contract.json` | `api.md` 4 |
| Tipos `Desdobramento`, `Grupamento`, `Bonificação` e grupos `Conversão`, `Evento corporativo` | Lacuna anterior do `firestore-contract.json` | `api.md` 4 |
| `pricing.method` `plan_quote` e `bank_statement`; `pricing.reason` `missing_quote` | Lidos e com texto próprio na tela; falta descrever no `openapi.yaml` | `api.md` 5 |
| `planQuotes` e `planMigrations` em `deletedCounts`, `counts` e `progress` | Mapa livre; `deletedCounts` nem aparece no `openapi.yaml` | `api.md` 6 |
| Ações `plan_statement` e `plan_revert` no recibo | Entregue | `api.md` 2 |
| `409` da importação por linha de `Amortização` indevida | O app deixava toda amortização fora do arquivo | `api.md` 4 |
| `fixedIncome.payments` e `payment` no relatório fiscal: IR e IOF estimados do que o contrato paga | Ignorados na leitura | `api.md` 5 |
| `liquidityNotices` em `GET /portfolio` | Ignorado na leitura | `api.md` 5 |
| `neutralScope`, `fixedIncomeSource`, `deferredFixedIncome`, `neutralEstimate`, `neutralSignals` | O app lê e exige os nomes com `rdb`, que continuam publicados | `api.md` 7 |
| `403 ACCESS_REVOKED` e `503 IDENTITY_UNAVAILABLE` na gravação e na reversão do extrato | Tratados e no `openapi.yaml` nessas duas rotas; faltam nas demais | `api.md` 8 |
| `503` no lugar de `500` em transação disputada | Já tratado; falta no `openapi.yaml` | `api.md` 8 |
| Sinais `contract_curve`, `curve_conflict`, `curve_excess_redemption`, `estimated_ipca`, `bank_statement`, `monthly_quote` | Mapa livre; só `bank_statement` tem texto | `api.md` 7 |

## O que muda

1. **Já nesta mudança (Onda 0):** `Amortização` é lida como tipo próprio. Na importação por arquivo, a de renda fixa espera a decisão da pessoa; antes era sempre descartada, e um backup restaurado ficava com principal a mais. Testes fixam que os sinais, as contagens, os avisos, os nomes neutros e os campos desconhecidos não quebram a leitura, e que os `503` novos não encerram a sessão nem repetem a gravação.
2. **Onda 1:** contrato publicado no app.
3. **Onda 2:** domínio e dados, com textos dos sinais, aviso de liquidez, pagamentos e nomes neutros, sem tela nova.
4. **Onda 3:** contrato de renda fixa no cadastro, lançamento de amortização, imposto estimado dos pagamentos e aviso de liquidez.
5. **Onda 4 (entregue antes das ondas 2 e 3):** extrato do plano: prévia, gravação, migração e reversão, com a parte de contrato e de dados de que ela depende. A entrega não toca em produto, sinais do retorno nem renda fixa.

## O que não muda

Na Onda 0, nenhuma tela. O contrato muda na onda que o implementa: com o extrato, mudaram o `openapi.yaml` e o inventário; o `firestore-contract.json` ainda não. O app não calcula cota, curva, IOF nem IR; mostra o que a API declara.

Ficam fora de escopo campos que só existem no desenho da API (`contributionOrigin`, `planId` na posição, `pending_quote`, `statement_stale`).

## Riscos

- **Lote recusado por uma linha.** O app não lê `payments`, então não sabe se o contrato amortiza. Se a pessoa importar uma amortização indevida, a API recusa o lote inteiro e nada é gravado. A tarefa 2.7 passa a conferir o contrato antes do envio.
- **Backup em carteira vazia.** A importação não recria os produtos, e o cadastro ainda não envia `payments`. Até a Onda 3, a amortização desse backup é recusada, e a pessoa precisa ignorá-la.
- **Nomes com `rdb` saem um dia.** O app exige `scope` igual a `portfolio_including_rdb` ou `portfolio_ex_rdb`. Se a API os retirar antes da tarefa 2.8, a rentabilidade some da tela.
- **Tipo desconhecido vira `Compra`.** `TransactionType.fromContract` mantém essa regra para qualquer outro valor. Se a API criar mais um tipo, o erro volta. A tarefa 2.6 propõe um tipo `desconhecido`.
- **Backup do app perde o contrato.** O JSON exportado pelo app não leva `iof`, `maturity`, `liquidity` e `payments` até a tarefa 2.1. O livro na API não é afetado: o app só cria produto, nunca regrava um existente.
- **Regime de IR padrão.** O cadastro envia `Regressivo` se a pessoa não escolher, e a API agora lê esse campo. Um título isento cadastrado com o padrão pode ganhar IR estimado. Ver a dúvida 7 de `design.md`.
- **Reversão depende do identificador.** Não há rota que liste migrações. Quem limpar os dados do app ou trocar de aparelho não consegue desfazer por ele. Ver D4 em `design.md`.
