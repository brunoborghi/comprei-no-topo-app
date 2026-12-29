# Manual de reversão · RC23.1

**Atualização posterior da 05** · [Recuperação segmentada](segmentos.md) substitui o bloqueio anterior de 20 mil e atualiza as instruções de reversão. Preservar transferências ativas até a conclusão.

**Atualização de 24/12/2026** · [Rodada P0](rodada-p0.md) · Fluxo da mesma carteira validado localmente nos cinco estágios. O histórico abaixo registra a execução anterior.

Usar a coluna Contenção da [matriz](matriz.md) para selecionar o domínio. As instruções são procedimentos de operação. A disponibilidade de uma versão anterior compatível e de comandos de controle precisa ser confirmada no ambiente antes da promoção.

## Ordem de execução

1. Operação registra incidente, escopo, versão de servidor e clientes, geração ativa e anterior, horário UTC, contagens, revisão, época de importação e identificadores pseudonimizados dos recibos. Preservar auditoria e cópia consistente sob acesso restrito. Nunca anexar token, informe ou carteira.
2. Suspender escritor, agendador ou saída afetada. Se houver exposição entre contas, interromper inclusive leituras afetadas, isolar cache e acionar resposta a incidentes. Suspender produtos dependentes pelo grafo da matriz.
3. Confirmar que a geração anterior lê a revisão atual e respeita a política vigente. Sem essa prova manter modo seguro. Não restaurar dados antigos por cima de lançamentos posteriores nem reexecutar uma confirmação com outro identificador.
4. Executar em ambiente isolado com duas sessões, conferir os controles abaixo e medir do início da contenção à primeira leitura consistente. Se falhar, manter o domínio suspenso. Somente reabrir após registrar aprovador e provas por plataforma. Distinguir duração de RestoreAsync do tempo de recuperação do serviço.

| Escopo | Procedimento e prova para reabrir |
|---|---|
| 01–03 | Fixar contrato compatível e impedir resposta parcial como completa. Invalidar resultados privados por titular e revisão. Conferir snapshot, última página, isolamento A/B e ausência de envio privado. |
| 04 | Ativar Portfolio:PauseTransactions. Conferir 503 em nova escrita e GET de recibo anterior. Reconciliar projeção até a revisão confirmada. Retomar com a mesma chave e comparar recibo, revisão e quantidade. |
| 05 | Pausar reset, preservar manifesto e partes. Conferir titular, janela, quantidades por coleção, progresso, integridade e ausência de gravações posteriores. Retomar pela mesma operação somente com cópia verificada. Conferir perfil, posições, recibos e repetição sem efeito. |
| 06–07 | Congelar lote e promoção compartilhada. Conservar checkpoint, prévia, revisão e trilha administrativa. Revalidar proprietário, permissão e conflitos antes de retomar, sem reenviar itens concluídos. |
| 08 e 15 | Suspender saída fiscal afetada. Manter originais e retificações separados. Exigir revisão independente por exercício e confronto com informes antes de reemitir. |
| 09–13 | Fixar identidade temporal e geração de origem. Reprocessar apenas competências afetadas em cópia. Preservar fatos manuais, invalidar cursores antigos e comparar eventos, preços, totais e CSV na mesma revisão. |
| 14 e 14a–e | Congelar publicação financeira. Manter fontes brutas, versões e divergências. Recalcular com cobertura certificada por instrumento e competência. Ausência de evidência não equivale a zero. Não levar estimativa cambial à saída fiscal. |
| 16–19 | Reverter publicação para geração consistente e datada. Conferir paginação, proveniência, validade, duplicidade e expiração. Ocultar dado sem suporte. |
| 20 | Pausar alteração concorrente e reler versão vigente por conta. Validar perfil e metas em duas sessões antes de permitir nova gravação. |
| 21–22 | Usar controles da matriz. Manter concentração observada e premissas locais. Conferir janela, lacunas e versão dos cenários antes de reativar cálculos. |

## Alcance do ensaio

04 e 12 tiveram falha de projeção simulada com pausa e replay em host de teste. 05 teve restauração efetiva em emulador. 06 teve recuperação HTTP em emulador. Os demais procedimentos, o retorno a um binário anterior de produção e o tempo integral de recuperação permanecem sem homologação. Não apagar manifestos para corrigir uma colisão.
