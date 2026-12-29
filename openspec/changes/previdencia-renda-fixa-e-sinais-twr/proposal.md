# Previdência por cotas, renda fixa por contrato e sinais do TWR

Revisão do OpenSpec do app contra a API em `origin/main` (`8913b93`, 29/12/2026). A captura `tool/contracts/contracts.runtime.json` já é idêntica à da API. O que falta é o `openapi.yaml`, o `firestore-contract.json`, o domínio e as telas.

## Por quê

A API passou a ler o extrato do plano de previdência, a avaliar renda fixa pelo contrato e a declarar novas marcas no retorno diário. O app não descreve nem usa nada disso, e um dos valores novos era lido errado: `Amortização`, a devolução de parte do principal, virava `Compra`.

## O que falta no contrato do app

| Item | Estado no app | Onde está o delta |
|---|---|---|
| `POST /api/v1/portfolio/statements/preview` | Só na captura; lacuna no `openapi.yaml` | `api.md` 1 e 2 |
| `POST /api/v1/portfolio/statements/import` | Idem | `api.md` 1 e 2 |
| `POST /api/v1/portfolio/statements/migrations/{id}/revert` | Idem | `api.md` 1 e 2 |
| `iof`, `maturity`, `liquidity`, `payments` em `CreateCustomProduct` e na leitura | Só na captura; o app ignora na leitura e não envia | `api.md` 3 |
| `409` do cadastro também para contrato inválido | `openapi.yaml` diz `400` para "produto inválido" | `api.md` 3 |
| Tipo `Amortização` em `POST /transactions` | Ausente no `openapi.yaml` e no `firestore-contract.json` | `api.md` 4 |
| Tipos `Desdobramento`, `Grupamento`, `Bonificação` e grupos `Conversão`, `Evento corporativo` | Lacuna anterior do `firestore-contract.json` | `api.md` 4 |
| `pricing.method` `plan_quote` e `bank_statement`; `pricing.reason` `missing_quote` | Texto livre, sem significado descrito | `api.md` 5 |
| `planQuotes` e `planMigrations` em `deletedCounts`, `counts` e `progress` | Mapa livre; `deletedCounts` nem aparece no `openapi.yaml` | `api.md` 6 |
| Ações `plan_statement` e `plan_revert` no recibo | Fora do enum de `OperationReceipt.action` | `api.md` 2 |
| Sinais `contract_curve`, `curve_conflict`, `curve_excess_redemption`, `estimated_ipca`, `bank_statement`, `monthly_quote` | Mapa livre; só `bank_statement` tem texto | `api.md` 7 |

## O que muda

1. **Já nesta mudança (Onda 0):** `Amortização` é lida como tipo próprio, com teste. Fica fora da importação por arquivo, porque a API recusa o lote inteiro quando ele a contém. Testes fixam que os sinais, as contagens e os campos de produto desconhecidos não quebram a leitura.
2. **Onda 1:** contrato publicado no app.
3. **Onda 2:** domínio e dados, com textos dos sinais, sem tela nova.
4. **Onda 3:** contrato de renda fixa no cadastro e lançamento de amortização.
5. **Onda 4:** extrato do plano: prévia, gravação, migração e reversão.

## O que não muda

Nenhuma tela nesta entrega. `openapi.yaml`, `firestore-contract.json` e o inventário não mudam agora: como nas propostas anteriores, o contrato muda na onda que o implementa. O app não calcula cota, curva, IOF nem IR; mostra o que a API declara.

Fora de escopo, por ainda não estarem na `main` da API: nomes neutros ao lado de `rdb`, aviso de liquidez, nova resposta para transação disputada e política de revogação das rotas de extrato. Também ficam fora campos que só existem no desenho da API (`contributionOrigin`, `planId` na posição, `pending_quote`, `statement_stale`).

## Riscos

- **Tipo desconhecido vira `Compra`.** `TransactionType.fromContract` mantém essa regra para qualquer outro valor. Se a API criar mais um tipo, o erro volta. A tarefa 2.6 propõe um tipo `desconhecido`.
- **Backup do app perde o contrato.** O JSON exportado pelo app não leva `iof`, `maturity`, `liquidity` e `payments` até a tarefa 2.1. O livro na API não é afetado: o app só cria produto, nunca regrava um existente.
- **Regime de IR padrão.** O cadastro envia `Regressivo` se a pessoa não escolher, e a API agora lê esse campo. Um título isento cadastrado com o padrão pode ganhar IR estimado. Ver a dúvida 7 de `design.md`.
- **Reversão depende do identificador.** Não há rota que liste migrações. Ver D4 em `design.md`.
