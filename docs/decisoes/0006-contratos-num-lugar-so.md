# 0006. Contratos num lugar só, conferidos contra a captura da API

Para quem muda uma rota, um campo ou o cliente dela. Ao fim, você sabe onde o contrato mora e o que falha quando os lados divergem. A API tem um ADR com o mesmo número, do ponto de vista dela.

- **Estado:** em vigor
- **Data:** 2026-12-26

## Contexto e problema

Os dois lados mudavam em ritmos diferentes. Três operações publicadas pela API não constavam no contrato do app, e o contrato descrevia caminhos de banco que o código não usava.

## Opções

- **Um contrato escrito no app, comparado por máquina com a captura da API e com os clientes.** Escolhida.
- Confiar só no OpenAPI gerado pela API. Não basta hoje: ele omite respostas e políticas de acesso.
- Uma cópia do contrato em cada repositório. Descartada pela regra de um lugar só.

## Decisão

`openapi.yaml` e `firestore-contract.json` ficam em `openspec/contracts/`, neste repositório. A API gera uma captura do que publica. `tool/contracts/check.cjs` compara contrato, captura e clientes do app em todo PR.

## Consequências

- Mudança de rota na API inclui atualizar o contrato aqui.
- A captura é versionada, com soma de verificação. Trocar uma sem a outra falha.
- Diferença tolerada tem dono, prazo e saída ([Riscos](../arquitetura/riscos.md)). Exceção vencida falha na CI.
- Uma entrega nos dois repositórios precisa de dois PRs, e a ordem importa.

## De onde veio

- [Contratos e mapa das leituras](../../openspec/changes/archive/2026-12-29-stage-2-01-contracts/proposal.md).
- [project.md](../../openspec/project.md), seção 2, "Um OpenSpec por repositório".
- [Contrato da API](../../tool/contracts/README.md).

Conferido em 2027-01-02.
