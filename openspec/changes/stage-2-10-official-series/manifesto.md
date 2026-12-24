# Manifesto de ingestão · 10

## Escopo operacional

O único workflow existente chama POST /api/v1/admin/market/sync-official com lista explícita e ano corrente por padrão. A lista do agendador não é a carteira completa. Para descoberta, incluir includePortfolioTickers e configurar Market__OfficialOwners com UIDs autorizados separados por vírgula no ambiente do servidor. Sem escopo explícito a descoberta retorna 503. Não incluir UIDs no pedido, manifesto público ou logs. Renovar o escopo conforme consentimento e remoção de contas.

A descoberta percorre grupos de 20 titulares autorizados e páginas de 250 operações ordenadas por ID. Transação por titular, sem snapshot global. Verifica ownerId, inclui encerradas, exclui classes privadas conhecidas, preserva pontuação e retira apenas sufixo .SA. Sem conjunto válido não há download irrestrito. O histórico anterior continua por ticker. A classificação internacional ainda depende das heurísticas existentes da 09.

| Fonte | Granularidade e corte | Retenção e alternativa | Uso |
|---|---|---|---|
| [B3 COTAHIST](https://www.b3.com.br/pt_br/market-data-e-indices/servicos-de-dados/market-data/historico/mercado-a-vista/cotacoes-historicas/) | ZIP anual, última cotação nominal por mês e ticker, BDI 02/12/14. Sem preenchimento em feriado | ZIP temporário, série e deltas persistentes. Não substituir por série ajustada | Acesso público. Conferir direitos antes de redistribuir |
| [B3 proventos](https://sistemaswebb3-listados.b3.com.br/) | Eventos, data ex e pagamento distintos. Reconsulta por símbolo | Cache existente, referência CVM separada | Endpoint público sem garantia de SLA ou licença de revenda |
| [BCB SGS 1](https://api.bcb.gov.br/dados/serie/bcdata.sgs.1/dados?formato=json&dataInicial=17/04/2025&dataFinal=23/04/2025) | USD/BRL por data publicada, último ponto mensal. Não preencher dias ausentes | Cache de memória de 12 horas, consulta atual desde 2018. Referência de mercado não é PTAX | Preservar crédito BCB |
| [SGS](https://www.bcb.gov.br/estabilidadefinanceira/selicdadosdiarios) | Selic diária e anualizada, CDI diário e IPCA mensal têm bases distintas | Amostra Selic congelada no repositório. Manter leitores de CDI e IPCA existentes | Fonte pública com atribuição. finbr usa a mesma base |
| [Tesouro](https://www.tesourotransparente.gov.br/) | Preço por título, vencimento e dia de negociação | Provedor atual. Não inferir marcação por taxa contratada | Conferir licença por conjunto antes de republicar |
| [CVM FII](https://dados.cvm.gov.br/dataset/fii-doc-inf_mensal) | Informe por competência em arquivo anual. Datas estimadas não substituem data ex comprovada | ZIP temporário e eventos persistentes. Respeitar escolha administrativa e meses não retornados | Dados abertos, preservar fonte e competência |
| Yahoo | Candle mensal internacional. Base de ajuste não certificada | Separar yahoo.monthly de b3.raw. Não copiar como fechamento oficial | Alternativa existente sujeita a termos do provedor |

## Integridade e custo

O [layout B3](https://www.b3.com.br/data/files/C8/F3/08/B4/297BE410F816C9E492D828A8/SeriesHistoricas_Layout.pdf) exige 245 posições e contagem no trailer. O leitor exige cabeçalho, tipo, ano, data, preço numérico e trailer. Exige todos os meses encerrados no arquivo global. Não comprova cada pregão de cada papel. A cobertura por mês não autoriza interpolação, especialmente em IPO ou encerramento.

Reprocessar anos anteriores pelo parâmetro years. O ano corrente é relido, com revisão dos pontos disponíveis. Incrementalidade na publicação, não no download anual. A transação por símbolo confere identidade do documento, concorrência e origem, preserva meses externos e salva revisão com valores anteriores e alterados em seriesRevisions. through indica o último mês existente, não certifica continuidade. Nenhuma atualização para valores idênticos. Não há expurgo automático. O fallback interativo não sobrescreve uma geração versionada.

Cada titular autorizado implica leitura das operações e das páginas finais vazias quando aplicável. A descoberta não exige varrer usuários alheios. Cada tentativa de publicação de fechamento lê um documento. Uma alteração grava dois documentos, uma repetição idêntica grava zero. Considerar leituras adicionais por disputa, armazenamento de revisões e tamanho do documento. Não há job adicional, banco novo ou aprovação para despesa. Manter descoberta desabilitada no cron até dimensionar a abrangência.

## Operação

O acionador verifica synced com jq. Falha parcial mantém HTTP 200 com synced falso e pending, sem fingir êxito do cron. Uma falha de configuração ou pausa retorna 503. Para interromper novas publicações definir Market__PauseOfficialPublication=true. Reativar após revisar o escopo e testar. Não cancela uma execução já iniciada. Em recuperação preservar o histórico, verificar a revisão corrente e reprocessar apenas os anos afetados. Não há restauração automática de revisões.
