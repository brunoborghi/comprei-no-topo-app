# Decisões de calendario-proprio

Respostas do responsável em 31/12/2026, por questionário.

| # | Assunto | Decisão |
|---|---|---|
| C-01 | Calendário próprio como mudança separada de `cume-movimento` | Pedido do responsável em 30/12/2026 |
| C-02 | Célula do dia | 44 px no toque e 36 px com ponteiro. A largura sai de sete células mais o respiro de `CntSpace`. Se 36 não for um valor publicado pelo tema, entra nele e o contrato é republicado |
| C-03 | Digitação dentro do calendário | Sai. `CntDateField` já aceita digitação no próprio campo. `initialEntryMode` sai de `showCntCalendar` |
| C-04 | Escolha de ano | Lista de anos, como hoje |
| C-05 | Passagem de mês | A grade desliza de lado, em `base`, e acompanha o dedo no gesto. Troca direta com movimento reduzido |
| C-06 | Primeiro dia da semana | Domingo |
| C-07 | Onde abre a partir de 1200 px | Diálogo no meio, como nas outras larguras |
| C-08 | Dias do mês vizinho | Em branco |
| C-09 | Execução | Proposta mesclada e executada em seguida, num agente Opus; o PR do código é mesclado com o CI verde |

## Perguntas em aberto

Abertas na execução, em 31/12/2026. O código segue pelo caminho indicado.

| # | Pergunta | Caminho seguido | Recomendação |
|---|---|---|---|
| CQ-01 | Em telas de toque com menos de 372 px de largura, sete células de 44 não cabem com a margem de 24 que todo diálogo tem. A célula fica com 42 px de largura em 360 e 37 em 320. A altura continua em 44 | Manter a margem do diálogo e estreitar a célula | Aceitar. A alternativa é uma margem menor só neste diálogo |
| CQ-02 | Textos novos: "Escolher ano" (ajuda do botão do mês) e, só para o leitor de tela, "hoje" e "indisponível" depois da data | Os três estão no código | Confirmar a redação |

CQ-01 e CQ-02 seguem pelo caminho do código por decisão de quem coordena, em 31/12/2026, com a autorização do responsável de 30/12/2026 para seguir até o fim. As duas ficam para ele rever na conferência (tarefa 2.6). Fica para a mesma conferência: o tooltip "Escolher ano" aparece sobre a data por extenso.
