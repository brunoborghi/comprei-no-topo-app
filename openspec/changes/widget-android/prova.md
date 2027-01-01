# Prova em aparelho (Onda 0)

Feita em 31/12/2026 no aparelho do responsável, um Galaxy S24 Ultra com Android 17, com o APK `02b3372` do branch `claude/fervent-edison-kp7pwh`. Os números do widget eram de exemplo. A chamada a `GET /api/auth/me` era real.

| Pergunta | Resultado |
|---|---|
| A sessão renova com o app fechado? | **Sim** |
| Volta depois de reiniciar o aparelho? | **Sim** |
| O desenho em `Canvas` sai nítido, com as fontes do Cume? | **Sim** |
| De quanto em quanto tempo atualiza? | 18 minutos na mediana, 37 no maior intervalo, em 23 horas |

## Linha do tempo

Horários de Brasília. O fechamento do app e o reinício foram informados pelo responsável; o resto é do diário do aparelho.

| Hora | O que houve |
|---|---|
| 06:42 | Token novo. O app tinha sido aberto, então não prova nada |
| 07:00 | App fechado |
| 07:10 | Aparelho reiniciado |
| 07:21 | Atualização automática, `200` |
| 07:37 | Falha: `UnknownHostException`, sem resolver o endereço da API |
| 07:52 | Token emitido no máximo 2 minutos antes, `200`. O anterior tinha vencido por volta de 07:42 |

A conclusão supõe que o app não foi reaberto entre 07:10 e 07:52.

## Um dia inteiro

De 05:40 de 31/12/2026 a 04:41 de 01/01/2027: 70 atualizações automáticas, 68 com `200`. As duas falhas, às 07:37 e às 18:57, foram `UnknownHostException`, e a leitura seguinte deu certo nas duas.

| Período | Atualizações | Mediana | Maior intervalo |
|---|---|---|---|
| Dia inteiro | 70 | 18 min | 37 min |
| 10:00 às 18:00 | 23 | 19,5 min | 37 min |
| 22:00 às 04:41 | 21 | 15,5 min | 36 min |

- O sistema não segurou a tarefa de madrugada, e a sessão continuou renovando cerca de uma vez por hora.
- O intervalo é o da tarefa no aparelho. A idade do número na tela soma a da cotação.
- O contador "Token renovado com o app fechado" marcou 0 porque só conta quando o processo não existia. Ele não serve de prova; a linha do tempo acima serve.

## O que muda na construção

- A tarefa periódica exige rede (`NetworkType.CONNECTED`). A falha das 07:37 aconteceu porque a da prova não exigia.
- O número ficou pequeno para a altura real do 4 × 2 na One UI, maior que a do estudo. Ele cresce com a altura.
- A grade do aparelho tem cinco colunas. O widget continua 4 × 2 e aceita ser esticado.
- "App em memória" no diário não quer dizer app aberto: o próprio widget inicia o processo.
