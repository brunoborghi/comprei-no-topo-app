# 0004. Login obrigatório com lista de acesso, sem modo visitante

Para quem encontra a tela de entrada e pergunta por que não há demonstração. Ao fim, você sabe o que é exigido antes de qualquer dado. A API tem um ADR com o mesmo número, do ponto de vista dela.

- **Estado:** em vigor
- **Data:** 2026-12-19

## Contexto e problema

O app começou com um modo visitante, com uma carteira de exemplo guardada no aparelho. Era preciso definir o que uma pessoa pode ver e chamar antes de se identificar, já que a carteira e as rotas da API ficam atrás do login.

## Opções

- **Login com Google e conferência numa lista mantida pelo servidor.** Escolhida.
- Modo visitante. Existiu no início e foi retirado.
- Login com e-mail e senha. Ficou fora do escopo na proposta da tela de entrada.

O visitante saiu e o acesso é por lista, e não aberto a qualquer conta Google, porque o uso é privado e o custo e a cota de mercado e de IA ficam sob controle. Motivo informado pelo titular em 02/01/2027; não havia registro anterior. Um plano posterior fala em até dez pessoas na lista.

## Decisão

Toda sessão entra com Google e passa por `GET /api/auth/me` antes de qualquer outra chamada. Conta fora da lista fica na tela de acesso restrito. Não há modo visitante.

## Consequências

- Quem decide é o servidor. A tela só mostra a resposta.
- A entrada pública explica o produto com dados de exemplo, sem chamar a API.
- Revogar alguém encerra a sessão dele no próximo pedido.
- Sobrou código do modo visitante: o evento de entrada, o caso de uso e a carteira de exemplo. Nenhuma tela o aciona, e a entrada trata "visitante" como quem ainda não entrou.

## De onde veio

- [AGENTS.md](../../AGENTS.md), seção 4, invariante 3.
- [Tela de entrada](../../openspec/changes/archive/2026-12-19-branding-splash-and-fintech-login/design.md), objetivos e o que ficou fora.
- [auth-and-sync](../../openspec/specs/auth-and-sync/spec.md).
- [Jornada de IA, decisões](../../openspec/changes/jornada-de-ia/decisoes.md), T7.

Conferido em 2027-01-02.
