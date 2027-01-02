# 0010. O cálculo acha e a IA narra

Para quem quer usar IA numa tela. Ao fim, você sabe o que ela pode receber, o que pode dizer e quem produz o número.

- **Estado:** em vigor
- **Data:** 2027-01-01

## Contexto e problema

A IA do app eram três chamadas soltas, sem memória. O app já tinha os dados para dizer o que mudou na carteira, mas espalhados, como número. Faltava decidir quem encontra o que merece atenção, quem produz o número e o que da carteira pode ser enviado ao modelo.

## Opções

- **O app calcula os achados; a IA escolhe e escreve.** Escolhida pelo titular.
- A IA procurar padrões e produzir números. Recusada na mesma decisão.
- Conversa livre. Recusada: gasta cota sem limite e abre espaço para texto fora dos dados. No lugar, seis perguntas prontas.

## Decisão

- Todo número vem de cálculo do app ou da API. Os detectores rodam no app, em Dart puro e sem pedido novo.
- A IA recebe códigos de mercado, percentuais, datas e contagens. Nunca reais nem quantidade. A exceção é a tese, que a pessoa escreve sabendo que será enviada.
- Nenhum texto aparece sem conferência, e nenhum recomenda compra ou venda.

## Consequências

- Os achados funcionam com a IA fora do ar.
- Texto reprovado é descartado, sem nova tentativa automática. A pessoa pode pedir outra vez.
- O texto fica no banco da API, por titular. O app não grava o que a IA produziu.
- Há teto diário por titular e no total, para ficar no plano gratuito do modelo.
- Todo texto traz "Gerado por IA".

## De onde veio

- [Jornada de IA, proposta](../../openspec/changes/jornada-de-ia/proposal.md).
- [Decisões](../../openspec/changes/jornada-de-ia/decisoes.md): T1, T3, T4, P1, P2, P5, P9 e P14.
- [AGENTS.md](../../AGENTS.md), seção 4, item "Bússola".

Conferido em 2027-01-02.
