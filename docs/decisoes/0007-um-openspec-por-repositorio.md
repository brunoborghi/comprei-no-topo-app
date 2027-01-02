# 0007. Um OpenSpec por repositório

Para quem vai abrir uma mudança. Ao fim, você sabe em qual repositório ela nasce.

- **Estado:** em vigor
- **Data:** 2026-12-29

## Contexto e problema

Todas as especificações ficavam no app, inclusive as que só a API cumpre. O requisito morava longe do código e do PR que o atendiam.

## Opções

- **Cada repositório com as suas especificações e mudanças.** Escolhida.
- Um OpenSpec só, no app. Era o arranjo anterior.

## Decisão

O requisito mora em quem o cumpre: cálculo, persistência, rota e coleta são da API; tela, texto, estado local e tratamento da resposta são do app. O outro lado cita, não copia. Os contratos são a exceção: têm um lugar só, aqui ([ADR 0006](0006-contratos-num-lugar-so.md)).

## Consequências

- Entrega nos dois repositórios vira duas mudanças com o mesmo nome. Cada `tasks.md` diz de que tarefa do outro depende.
- Cada uma é arquivada quando a sua parte termina.
- O arquivo anterior a 29/12/2026 ficou inteiro no app, inclusive o das entregas da API.

## De onde veio

- [project.md](../../openspec/project.md), seção 2.
- [Arquivamento de 29/12/2026](../historico/arquivamento-openspec-2026-12-29.md), "Separação por repositório".

Conferido em 2027-01-02.
