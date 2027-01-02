# 0001. Flutter único para Web, Android e iOS

Para quem pergunta por que há um código só. Ao fim, você sabe o que a escolha exige de cada tela.

- **Estado:** em vigor
- **Data:** 2026-12-18

## Contexto e problema

O produto nasceu como protótipo web em React, com um servidor Node, no Google AI Studio. Faltava o app de celular. O plano de migração pedia Android, iOS e Web responsiva desde a primeira onda, com a mesma infraestrutura.

## Opções

- **Um app Flutter para as três plataformas.** Escolhida.
- Manter o protótipo web e fazer o Flutter só para celular. Foi o arranjo de transição: o protótipo seguia como fonte das telas. Acabou quando ele saiu do escopo.

O motivo da escolha é ter um código só para as três plataformas. Motivo informado pelo titular em 02/01/2027; não havia registro anterior. Não houve comparação escrita com React Native, com apps nativos ou com uma Web em outra tecnologia.

## Decisão

Um código Flutter atende Web, Android e iOS. O que muda entre elas é a largura da tela e uns poucos adaptadores de plataforma. O protótipo não é mais fonte de nada.

## Consequências

- Toda tela é desenhada para três larguras, e não para três sistemas.
- O que é de uma plataforma só fica atrás de uma interface: janela de login e trava entre abas na Web; widget, biometria e Wi-Fi no Android.
- O gráfico do mercado ao vivo precisa de duas pontes, uma para a Web e outra para o celular ([ADR 0009](0009-tradingview-e-fl-chart.md)).
- O iOS compartilha o código, mas nenhum workflow o gera ou publica, e ele não recebe push.

## De onde veio

- [Playbook de migração](../../openspec/MIGRATION_PLAYBOOK.md), introdução.
- [AGENTS.md](../../AGENTS.md), seções 1 e 2, com a retirada do protótipo.

Conferido em 2027-01-02.
