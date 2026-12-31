# Prova em aparelho (Onda 0)

Feita em 31/12/2026 no aparelho do responsável, um Galaxy S24 Ultra com Android 17, com o APK `02b3372` do branch `claude/fervent-edison-kp7pwh`. Os números do widget eram de exemplo. A chamada a `GET /api/auth/me` era real.

| Pergunta | Resultado |
|---|---|
| A sessão renova com o app fechado? | **Sim** |
| Volta depois de reiniciar o aparelho? | **Sim** |
| O desenho em `Canvas` sai nítido, com as fontes do Cume? | **Sim** |
| De quanto em quanto tempo atualiza? | 15 minutos na mediana, 31 no maior intervalo, em 2 horas de uso. Falta medir a noite |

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

## O que muda na construção

- A tarefa periódica exige rede (`NetworkType.CONNECTED`). A falha das 07:37 aconteceu porque a da prova não exigia.
- O número ficou pequeno para a altura real do 4 × 2 na One UI, maior que a do estudo. Ele cresce com a altura.
- A grade do aparelho tem cinco colunas. O widget continua 4 × 2 e aceita ser esticado.
- "App em memória" no diário não quer dizer app aberto: o próprio widget inicia o processo.
