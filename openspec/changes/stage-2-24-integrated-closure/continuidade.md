# Continuidade de transferências · rodada API de 24/12/2026

## Ambiente e autorização

Windows, .NET 10 Release, Firestore Emulator 1.19.8 em loopback, banco acceptance-p0 e projetos demo isolados. Massa TEST3 sintética a R$ 10, sem reset de conta real. Retenção de sete dias somente no ensaio. O código exige Portfolio__ResetEnabled=true e Portfolio__ApprovedRetentionDays de 1 a 365 para novas admissões. Nenhum prazo de produção foi presumido. Sem implantação ou nova infraestrutura. Os hosts HTTP podem iniciar consultas públicas de mercado.

O limite do ensaio físico é de 45 s por filho após iniciar os serviços e quatro minutos no supervisor. A retomada direta permite até 12 chamadas do executor e o descarte até 20 no teste. O orçamento por ciclo está abaixo. São limites de laboratório. O executor anterior dependia da próxima chamada do cliente. Os testes interrompem a operação, comprovam que a leitura permanece fechada e que o modo de diagnóstico deixa o cursor parado. A versão anterior também media validade desde a preparação. No ensaio com relógio deslocado em oito dias, esse prazo já tinha terminado quando a limpeza foi retomada.

## Operação e limites

Portfolio__Maintenance ausente ou desconhecido mantém a manutenção desligada. Usar diagnose para observar, recover para concluir fases admitidas e purge para incluir descarte. Habilitar escrita apenas em ambiente isolado nesta rodada. A execução inicia com o host, sem HTTP, e repete 60 segundos após cada rodada. Pausar novas admissões é independente. Mudar o modo por configuração recarregável ou reinício. O modo desligado não cancela uma transação em andamento.

O serviço lê até quatro manifestos por página por ordem de caminho, até 27 lotes por manifesto ativo, até 400 documentos por lote, até oito partes por descarte e 16 referências de partes para procurar órfãos por ciclo. O limite de verificação é de 128 partes mais uma sentinela. O custo inclui a releitura completa da cópia na retomada e antes de descartar uma cópia completa, a comparação final do livro, documentos de controle, novas tentativas e até 16 leituras dos pais na auditoria. Não inferir custo mensal da contagem de lotes. Consultas de grupo portfolioBackups e parts por __name__, sem ordenação composta. Conferir permissões e índices no banco nomeado remoto. A página de descoberta é volátil e volta ao início em reinício. O cursor de cada titular é durável. Reinícios frequentes podem atrasar as páginas finais.

ReadBookAsync e OfficialSeries.Discover conferem a trava. As regras Web exigem available() para movimentações, posições, produtos e overrides. A checagem estática não certifica permissões implantadas, caches, versões antigas ou leitores com credenciais administrativas. Não foi encontrado agendador autônomo de transferências no serviço anterior. Com zero instâncias ou CPU suspensa não há garantia de execução. Para prazo sem tráfego, avaliar instância com CPU disponível ou acionamento periódico autenticado, dimensionar e aprovar custo antes da promoção. Nenhum serviço contratado.

## Posse e retenção

Cada transação relê revisão, titular, operação, fase, selo e cursor. Não há posse duradoura a renovar. Um executor antigo deve trabalhar sobre o cursor corrente ou parar. A preparação nunca se converte em autorização pelo executor. A parte é verificada antes do uso e o conteúdo do livro é conferido antes da publicação. A revisão final, projeções e liberação da trava são atômicas.

O selo original permanece vinculado a expiresAt. retentionSeal vincula caminho, checksum e dias aprovados. O prazo público usa o maior entre a data original e clearedAt do servidor mais os dias congelados na admissão. A validade é exclusiva no limite. Desabilitar reset depois da admissão preserva o prazo e a continuação. Manifestos v1 já concluídos sem campos novos continuam com a data original. Uma limpeza legada sem política gravada precisa de prazo aprovado para publicar a conclusão. Manter isolada se não houver autorização.

A decisão de descarte e a restauração leem e alteram o mesmo manifesto na transação. Uma fase ativa impede exclusão. Se ambas as transações abortarem por contenção, o próximo ciclo reavalia o manifesto ainda íntegro. A primeira remoção grava purging. Os documentos restantes são a fila persistida. Somente uma consulta vazia autoriza remover o manifesto e eventual restoreId correspondente. Órfãos são sinalizados sem exclusão automática. Os eventos contêm fase, duração, idade desde a atualização do manifesto, número de partes ou classe de erro, sem dados financeiros ou identificadores. A retenção do log depende do ambiente.

## Evidências reproduzíveis

Na API usar emulador limpo por rodada, FIRESTORE_EMULATOR_HOST em 127.0.0.1:18585, TEST_BACKUP=1 e RECOVERY_24=1. Executar dotnet test -c Release -m:1 --filter "BackupAndRecovery|PortfolioMaintenanceTests|ResetHttpRecovery" --logger "console;verbosity=detailed". Para o ensaio físico, definir também PHYSICAL_24=1 e selecionar apenas BackupAndRecovery. O teste pai exige a saída anormal do filho e valida o cursor persistido. Cada filho usa WebApplicationFactory, inicia o serviço via Services sem criar cliente, encerra o próprio processo no callback após commit e deixa o emulador vivo. O pai conclui a publicação pelo mesmo método de manutenção. As fronteiras anteriores aos lotes são o commit precedente, não uma falha de rede dentro do commit. A rodada de medição isolada de BackupAndRecovery usa a porta 18586 sem PHYSICAL_24.

| Compras | Partes | Bytes canônicos | Cursores físicos por fase | Revisão final | Total verificado |
|---:|---:|---:|---|---:|---:|
| 401 | 2 | 159.968 | 2 | 3 | R$ 4.010 |
| 850 | 3 | 334.217 | 2 e 3 | 3 | R$ 8.500 |
| 5.001 | 13 | 1.944.927 | 12 e 13 | 3 | R$ 50.010 |
| 20.000 | 51 | 7.764.990 | 24, 25, 50 e 51 | 3 | R$ 200.000 |

A primeira interrupção física é precedida por exceção no lote 1. Nos quatro tamanhos há comparação integral das movimentações por ID, posição, resumo, histórico, época, perfil, produtos, alertas, outra conta, replay e trava. ResetHttpRecovery verifica autorização, recibo anterior, histórico HTTP e revisão 4 para duas compras. RecoveryContentionAndExpiry cobre preparação, duas instâncias e cliente, troca de titular, revisão, chave, parte ausente, selo de transferência e de prazo, pausa, vencimento na limpeza, prazo exato e restauração já admitida, reinício do descarte e órfão. RestoreAndPurgeShareAdmission verifica legado e corrida no limite. A retirada das 51 partes exigiu seis lotes de oito, um de três e a confirmação vazia.

| Rodada de 20 mil com interrupção no lote 25 | Limpeza com preparação | Recuperação completa | Alocações limpeza | Alocações recuperação |
|---|---:|---:|---:|---:|
| Referência 23 | 23,435 s | 12,35 s | 1.639.684.496 | 1.126.654.056 |
| Primeira 24 | 26,688 s | 15,383 s | 1.995.384.080 | 1.482.303.360 |
| 24 com reuso do selo já verificado | 28,037 s | 16,135 s | 1.386.485.376 | 874.102.072 |

Última rodada, detecção observada desde a alteração do manifesto em 732 e 680 ms, conclusão pelo executor em 1.114 e 14.936 ms. Os testes chamam o ciclo imediatamente. Não representam a cadência de produção. A retomada física com quatro encerramentos por fase levou 45,018 e 26,958 s incluindo criação dos processos. Alocação cumulativa do processo pai exclui filhos e não mede pico. Com execuções concorrentes e uma amostra por configuração, o aumento de tempo requer repetição isolada no ambiente alvo. Faltam pico, indisponibilidade externa, percentis, contadores faturados e orçamento aprovado.

## Contenção e retorno

Em divergência, pausar admissões e descarte, preservar a trava e a cópia, restringir acesso e abrir incidente com fase, versão e horário. Em ambiente isolado conferir caminho do titular, revisão, checksum, partes, cursor e último recibo. Restaurar integridade apenas a partir de origem verificada com autorização registrada. Reativar recover, conciliar resultado e conferir publicação única antes de liberar acesso. Nunca apagar a trava para contornar a verificação. Manter leitor compatível com prazo efetivo durante reversão e impedir TTL no manifesto. A reversão remota e o fechamento físico do app nativo permanecem pendentes.
