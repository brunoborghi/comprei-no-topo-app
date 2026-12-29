# Roteiro da Travessia

Índice das cinco mudanças. A decisão de produto e as três regras estão em `proposal.md` desta pasta.

| Ordem | Mudança | Entrega | Depende de | Rede e gravação |
|---|---|---|---|---|
| 1 | `travessia-1-motor-e-retrospectiva` | motor de marcos, página Travessia, retrospectiva do ano | | nenhuma |
| 2 | `travessia-2-topos` | museu dos topos, linha com alfinetes, Raio-X, lembrança na Visão geral | 1 | velas, uma vez por sessão; uma chave no aparelho |
| 3 | `travessia-3-trilha-da-renda` | degraus da renda, bola de neve, cartão em Proventos | 1 | campo `journey` no Firestore (regras na API) |
| 4 | `travessia-4-habitos` | constância, fechamento mensal, sequências | 1 e 3 | `journey.closings`; uma leitura fiscal por fechamento |
| 5 | `travessia-5-narracao` | próximos passos, nota da IA | 1 | contrato do boletim (API) |

Cada mudança é um PR próprio, aplicado com `/apply-openspec-change` e arquivado ao fim. As mudanças 2 e 3 são independentes entre si e podem ser feitas em qualquer ordem depois da 1.

## Trabalho fora deste repositório

- Mudança 3 (e 4): regras do Firestore para o campo `journey`, no repositório da API.
- Mudança 5: contrato e prompt de `POST /api/ai/market-briefing`, no repositório da API.

## Decisões que valem para todas

- Sem pontos, níveis, medalhas, ranking, confete, notificação do sistema ou "anti-selo".
- Marco é comportamento e tempo. Nada nasce de rentabilidade ou de número de operações.
- Texto seco por padrão; a versão descontraída só com a preferência "Tom descontraído".
- Dinheiro e quantidade mascaráveis; percentual, data, contagem e ticker visíveis.
- O que não tem histórico não é estimado: equilíbrio, imposto em dia e Magic Number atingido contam a partir do primeiro fechamento.
- `journey` nunca é importada por outra funcionalidade; a ligação é feita em `lib/app`.

## Direção visual

`direcao-visual.md`, nesta pasta, vale para as cinco mudanças: princípios, componentes novos, composição de cada tela e movimento. O código do protótipo aprovado está em `prototipo/`. Cada mudança começa por uma etapa 0 de aprovação visual, em que o executor monta as telas com dados fictícios, entrega as capturas e para até o responsável aprovar.
