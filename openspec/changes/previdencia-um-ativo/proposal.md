# Proposal: Previdência em um ativo (app)

## Why

A API passou a gravar o plano de previdência em um só ativo. A troca de perfil virou um ajuste de cotas, gravado como grupamento ou desdobramento, e um plano gravado no formato anterior, com um ativo por perfil, recebe o aviso `stale_rows` na prévia. O desenho completo está na mudança de mesmo nome em `comprei-no-topo-api`.

O app mostrava esse ajuste como "Grupamento", nome de um evento de bolsa, e não tinha texto para o aviso novo.

## What Changes

- O aviso `stale_rows` ganha título e orientação: desfazer a migração e migrar de novo.
- O ajuste de cotas de uma troca de perfil aparece como "Troca de perfil" no Extrato, no detalhe, na confirmação de exclusão e no Raio-X.

## Impact

- **App:** `plan_statement_copy.dart`, `portfolio_transaction_entity.dart` e as telas que mostram o nome do tipo.
- **Contrato:** `stale_rows` entra na lista de códigos conhecidos de `StatementIssue`. Nenhum campo muda. O tipo gravado continua "Grupamento" ou "Desdobramento", também na exportação.
- **Dados:** nenhum.
