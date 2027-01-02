# 0008. Contrato visual gerado do tema

Para quem muda cor, fonte ou medida. Ao fim, você sabe que o valor se muda no tema, e nunca no JSON.

- **Estado:** em vigor
- **Data:** 2026-12-27

## Contexto e problema

Os tokens cobriam só as cores. O código tinha 13 durações, 23 valores de espaço e 139 tamanhos de fonte escritos à mão. Um contrato editado em separado podia discordar do que a tela desenha.

## Opções

- **Gerar `design-tokens.json` do tema Flutter, com um teste que compara os dois.** Escolhida.
- Manter o JSON editado à mão, com um teste de identidade das cores. Era o arranjo anterior; o teste foi trocado.

## Decisão

O tema em `lib/core/theme` é a origem. `flutter test tool/design/publish_tokens.dart` gera o contrato, e um teste falha se ele estiver desatualizado. Fora do tema, nenhum valor visual é escrito à mão.

## Consequências

- O contrato serve a quem não lê Dart: o widget Android tira dele as cores e medidas.
- O gerador roda com `flutter test`, porque as cores dependem do motor do Flutter.
- Os verificadores de literais, de Material e de catálogo sustentam a regra ([Qualidade](../arquitetura/qualidade.md)).
- Mudança visual proposital pede imagens de referência novas, geradas no Linux.

## De onde veio

- [Design system Cume](../../openspec/changes/archive/2026-12-28-ds-cume/proposal.md) e, no mesmo plano, [tokens, seção 13](../../openspec/changes/archive/2026-12-28-ds-cume/tokens.md) e [tarefa 1.13](../../openspec/changes/archive/2026-12-28-ds-cume/tasks.md).
- [AGENTS.md](../../AGENTS.md), seção 4, invariante 5.

Conferido em 2027-01-02.
