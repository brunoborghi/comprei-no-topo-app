# 0012. Dois repositórios com CI seletiva e merge sem ramo atualizado

Para quem acha a esteira estranha ou quer dividir o código. Ao fim, você sabe o que já foi avaliado e recusado.

- **Estado:** em vigor
- **Data:** 2027-01-01

## Contexto e problema

A API saiu do repositório do protótipo em 20/12/2026, para separar o protótipo do servidor de produção. Com o ritmo de entrega, a CI virou fila: 195 PRs do app em 14 dias, de 8 a 12 minutos cada. A regra de ramo atualizado fazia cada merge obrigar os outros PRs a rodar tudo de novo. Um PR só de texto rodava os testes inteiros.

## Opções

Para os repositórios:

- **Manter dois, com CI que roda só o que o caminho exige.** Escolhida.
- Pacotes dentro do app. Recusada: reescreveria os imports de 965 arquivos e os verificadores.
- Um terceiro repositório, de documentação. Recusada: especificação e código deixariam de andar no mesmo PR.
- Um repositório só. Recusada: fila única e migração grande.

Para o merge:

- **Tirar a exigência de ramo atualizado.** Escolhida.
- Fila de merge numa organização, ou manter a regra. Recusadas.

## Decisão

App e API ficam em repositórios separados. Cada CI classifica os arquivos do PR e, na dúvida, roda tudo. O PR entra com a CI verde mesmo atrás da `main`, e a `main` é verificada antes de publicar.

## Consequências

- Dois PRs podem passar separados e quebrar juntos. A verificação da `main` pega o caso: nada é publicado, e uma issue `main-quebrada` é aberta.
- O classificador é código com teste. Arquivo lido por teste ou build não pode entrar na lista de documentação.
- Mudança de contrato pede dois PRs ([ADR 0006](0006-contratos-num-lugar-so.md)).
- O deploy reaproveita a verificação do PR quando o código é exatamente o mesmo.

## De onde veio

- [Esteira rápida, proposta](../../openspec/changes/esteira-rapida/proposal.md), D1 e D3, e [design, seção 8](../../openspec/changes/esteira-rapida/design.md).
- [Separação dos repositórios](../../openspec/changes/archive/2026-12-20-global-repo-separation-and-cicd/design.md).
- Operação: [Esteira](../guias/esteira.md) e [Proteger a main](../guias/proteger-a-main.md).

Conferido em 2027-01-02.
