# TWR como método gerencial principal

Atualização de 24/12/2026, posterior ao [primeiro replay de 82 competências](twr-diario-24.md). Estado local. A série hospedada não foi alterada.

## Decisão e contrato

GET /api/v1/portfolio, dentro de consolidatedSummary.returns. A projeção primaryManagement aponta para dailyTwr quando há relatório diário e usa o último mês da revisão. method, scope, series, month, returnPct, linkedPct, quality e provisional permitem exibir o resultado sem interpretar o histórico inteiro. comparisonMethod, comparisonPct e comparisonLinkedPct identificam o Dietz calculado com os mesmos insumos. No histórico usar dietzPct e dietzLinkedPct. Não reiniciar o encadeamento depois de uma base ausente. Uma competência inteira sem exposição tem no_exposure e taxa indisponível. Uma lacuna na série diária não autoriza trocar o método.

Sem série diária, a projeção pode indicar managementScope e portfolio_ex_rdb. Sem nenhuma das séries, aceitar ausência de primaryManagement. A seleção é derivada da revisão já carregada, sem recálculo no GET. O campo returns.method continua identificando a carteira canônica e a série observada usada em risco. Não substituir métricas fiscais, FIRE ou taxas verificadas por estimativas. A implementação de interface cabe apenas ao Flutter em outra frente.

## Proventos e titularidade

O conjunto importado de referência tem 1.682 movimentos. A janela privada de 25/03/2020 a 20/12/2026 contém cinco saldos no corte e 1.259 pagamentos. A fonte privada é exclusiva nessa janela. Fora dela são mantidos os pagamentos oficiais. A troca ocorre apenas no TWR e seu controle. Detalhes individuais permanecem privados.

Conferência por instrumento e data de pagamento, em centavos, preservando parcelas. Os 1.259 registros formam 1.153 chaves e os 1.004 direitos pagos formam 952. Das 950 em comum, 917 coincidem até um centavo e 33 divergem. Há 203 chaves exclusivas da exportação e duas exclusivas do livro. Rever VRTA11 em 14/11/24 e BBAS3 em 21/03/25, inclusive datas de efetivação. Chave exclusiva não prova ausência do evento.

O carregador usa arquivo privado com hash fixado, titular exato e assinatura do histórico econômico até o corte. Rejeita esquema inesperado, duplicidade, alteração de valores e titular divergente. Uma correção ou exclusão anterior ao corte invalida a referência inteira. Movimentos posteriores preservam a referência. A API retorna sinalizadores agregados, sem incluir o conteúdo do arquivo. Os caminhos de reconciliação, inclusão, importação, alteração e exclusão usam o contexto de mercado. Conferir o procedimento em RELEASE-24.md da API.

## Preços e conversões

Arquivo local de 119.711 observações de mercado em BRL com SHA-256 e5d832dbbbdb30cb5050074e037900be47a0944b65e8e60d4c57f7205f4eec0b. Foram adicionados 66 fechamentos mensais de BK, CIO e IRCP da série Real price da Digrin e 103 cotações diárias de IRCP da ChartExchange a partir do desdobramento. Conversão pela última PTAX de venda disponível na data ou antes. Os novos preços são referências secundárias estimadas. Não confundir fechamentos mensais com pregões observados. Evitou-se a série anterior ao evento em base incompatível e o código DOC associado a outro emissor.

Em conversão pareada sem preço do recibo, transferir proporcionalmente a última marcação da posição de origem. O custo fiscal continua separado. Detectada diferença entre simulação direta e consolidação que carregava o custo contábil. Após ajuste, os dois acumulados coincidem. A flag conversion_mark identifica o uso do valor transferido. price_older_than_week marca repetições além de sete dias corridos. Contagem de instrumentos-dia avaliados a custo caiu de 5.586 para 3.444. Permanecem 76 meses com algum custo e 55 com preço repetido além de uma semana. Faltam séries de previdência, BTC, BPYU, DOC, ANT e recibo transitório. Conferir ajustes de BFH e IRS.

## Precisão observada

Erro absoluto médio mensal em pontos percentuais. A linha de 82 meses inclui dezembro parcial com corte local em 20/12 e tela em 24/12.

| Janela | TWR principal | Dietz de controle | TWR sem RDB |
| --- | ---: | ---: | ---: |
| Mar/20 a ago/22 | 0,4352 | 1,5451 | 0,4352 |
| Set/22 a nov/26 | 0,1316 | 0,1287 | 0,2632 |
| 81 meses encerrados | 0,2441 | 0,6533 | 0,3269 |
| 82 competências | 0,2773 | 0,6798 | 0,3666 |

77 competências a até 1 p.p. e 71 a até 0,5 p.p. O desvio acumulado nos meses encerrados cresceu de 2,52 para 2,61 p.p., apesar da redução do erro médio. O cenário principal segue a metodologia escolhida e não o melhor ajuste retrospectivo de cada mês.

| Mês | TWR menos tela em p.p. | Investigação |
| --- | ---: | --- |
| Out/20 | +1,0565 | Dietz com os mesmos insumos fica a +0,2710. O mês de entrada em USD é sensível à ordem dos fluxos. Trocar a marcação cambial pelo câmbio do mês anterior altera o TWR em −0,192 p.p. apenas em simulação. |
| Nov/21 | +0,8483 | Estava em +1,5299. As novas séries reduzem o resíduo e o mês sai do grupo acima de 1 p.p. |
| Dez/21 | +1,9673 | Antecipar o corte de preços para 29/12 em ensaio altera o mês em −0,506 p.p. |
| Jan/22 | −2,0199 | O mesmo ensaio muda janeiro em +0,501 p.p. O bimestre diverge só −0,0333 p.p. Testar deslocamento da bonificação altera cerca de 0,25 p.p. em cada mês. Causa não isolada. |
| Dez/25 | +1,4211 | Trocar o livro inteiro pelos direitos pagos reduz a taxa em 1,093 p.p. Retirar isoladamente os pagamentos de IRDM11, UNIP6 e IRS muda a taxa em −0,520, −0,361 e −0,139 p.p. Não excluir para ajustar à tela. |
| Dez/26 | −2,9664 | Datas distintas. A sensibilidade sem RECR11 e TRXF11 é de −1,299 p.p. para a carteira completa contra o recorte. Repetir com mesma data antes de atribuir causa. |

Os ensaios de sensibilidade não alteram lançamentos, datas, pagamentos ou posições na série entregue.

## Evidências e pendências

Replay privado em principal/Replay.csproj. Carregamento dos dois arquivos locais, comparação de contexto direto e carregador, verificação de invalidação após retirada de movimento, consolidação de posições, serialização e conferência dos dois encadeamentos em 82 meses. Build Release sem avisos, 310 testes .NET aprovados. O arquivo privado usa titular de ensaio. Antes da publicação gerar manifesto com os dados normalizados persistidos do titular real. Não reutilizar o manifesto local em produção.

Ficam pendentes a conferência Nubank, dados primários para lacunas, validação de cota na virada 2021/22, mesmo corte de dezembro, aprovação e publicação da nova versão e reconciliação hospedada. Preservar escala a zero e as evidências anteriores de recuperação.
