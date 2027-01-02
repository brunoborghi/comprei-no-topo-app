# 0005. `flutter_bloc` e Clean Architecture por funcionalidade

Para quem vai criar uma tela ou uma funcionalidade. Ao fim, você sabe por que o código se divide assim. As regras estão em [O app por dentro](../arquitetura/app.md).

- **Estado:** em vigor
- **Data:** 2026-12-18

## Contexto e problema

O app calcula preço médio, imposto, risco e rentabilidade. Essas contas precisam ser testadas sem tela e sem rede. Também era preciso impedir que uma tela lesse o banco direto, o que já acontecia em dois pontos quando a primeira auditoria foi feita.

## Opções

- **Três camadas dentro de cada funcionalidade, com `flutter_bloc`.** Escolhida no primeiro commit.
- Um repositório à parte só para os dados da CVM. Recusada: dividiria dados da mesma origem.

O motivo de usar `flutter_bloc` é ter eventos e estados explícitos, fáceis de testar. Motivo informado pelo titular em 02/01/2027; não havia registro anterior. Não houve comparação escrita com Riverpod, Provider ou outra biblioteca de estado.

## Decisão

Cada funcionalidade tem `domain`, `data` e `presentation`. `Bloc` cuida de evento assíncrono ou complexo; `Cubit`, de estado simples. `get_it` com `injectable` monta as dependências. A fronteira é conferida por máquina, não por revisão.

## Consequências

- A regra de cálculo é Dart puro e roda em teste rápido.
- Uma funcionalidade nova custa mais arquivos.
- A ligação entre funcionalidades fica em `lib/app`. Uma tela não importa a tela da outra.
- A E07 levou a zero as exceções que existiam, e o inventário não aceita novas.

## De onde veio

- [AGENTS.md](../../AGENTS.md), seções 2 e 3.
- Regras [01](../../.agents/rules/01-clean-architecture.md) e [02](../../.agents/rules/02-bloc-state-management.md).
- [Fronteiras e teste de guarda](../../openspec/changes/archive/2026-12-20-flutter-clean-architecture-and-bloc-polish/design.md).
- [E07, controles compartilhados](../../openspec/changes/archive/2026-12-29-e07-core/proposal.md) e as demais mudanças `e07` do arquivo.

Conferido em 2027-01-02.
