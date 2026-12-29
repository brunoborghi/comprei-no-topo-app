# Travessia 5: próximos passos e narração pela IA

Depende de `travessia-1-motor-e-retrospectiva`. Usa o que existir de `travessia-2` a `travessia-4`: cada dado é opcional.

## Por quê

Com topos, trilha e hábitos, a Travessia tem o que contar. Falta quem conte: uma frase por dia que ligue os marcos da pessoa ao momento, e a indicação do que vem a seguir. A IA entra só como narradora. O que é marco, o que falta e o que vem a seguir continuam sendo cálculo determinístico do app.

## O que muda

1. **Próximos passos**: até dois, calculados no app, no topo da página Travessia (fechamento disponível, próximo degrau da renda, mês ainda sem aporte, topo perto de ser superado).
2. **Narração**: o boletim diário de mercado passa a receber um resumo da Travessia e devolve uma nota curta, `journeyNote`.
3. **Onde aparece**: no cartão do boletim, como "Sua travessia", e no topo da página Travessia, marcada como gerada por IA.
4. **Contrato**: campo opcional `journey` na requisição e `journeyNote` na resposta de `POST /api/ai/market-briefing`.

## O que não muda

A IA não cria marcos, não decide próximos passos e não recomenda compra ou venda. O resumo enviado não leva valores em reais nem quantidades. Sem a nota, tudo funciona: a página mostra os próximos passos calculados pelo app.

## Pré-requisito fora deste repositório

A mudança de contrato e do prompt é feita na API .NET antes do app. Tarefa 1.

## Impacto

`openspec/contracts/openapi.yaml`, captura de contrato em `tool/contracts`, funcionalidades `journey` e `ai_import_export`, composição em `lib/app`, especificações `journey-and-milestones` e `ai-and-smart-import-export`.
