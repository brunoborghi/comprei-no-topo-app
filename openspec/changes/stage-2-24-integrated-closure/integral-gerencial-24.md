# Rentabilidade integral gerencial sem RDB · validação local

## Decisão e alcance

O cenário novo representa todas as séries do escopo sem RDB. A cobertura de instrumentos não certifica preço de mercado, completude dos proventos ou valor fiscal. O [resultado em produção anterior](producao-api-24.md) de 79 meses parciais continua como linha de base antes da reconciliação na [nova publicação](producao-api-24.md). Nenhuma alteração de interface.

GET /api/v1/portfolio expõe consolidatedSummary.returns.managementScope nas novas revisões. Usar scope igual a portfolio_ex_rdb e managementOnly verdadeiro. Selecionar pela revisão do próprio relatório, inclusive returnsRevision. Ausência em histórico antigo é válida. A taxa observada e totalProfitabilityPct conservam o significado anterior. managementComparison na raiz permanece um subconjunto variável sem encadeamento.

| Frente | O que entrou | Limite |
|---|---|---|
| A · Cobertura | Separação por mês e instrumento, estimativas e impedimentos identificados | Uma posição órfã elegível impede a série integral. Um mês bloqueado interrompe o acumulado desde a origem. |
| B · Eventos | Quantidades das movimentações, pares de conversão com mesmo titular, data e valor compatível, referência documental quando disponível | Não aplicar fator duas vezes nem multiplicar uma cotação de base desconhecida. Sem base de preço confiável, usar custo remanescente identificado. |
| C · Renda | Livro completo antes do truncamento da resposta, pagos datados, revisão por competência e PTAX quando aplicável | known_payments_only considera somente pagamentos registrados. Soma vazia nesse cenário é hipótese de nenhum recebimento adicional, sem prova oficial de ausência. income_review sinaliza pendências. |
| D · Saldos | Saldo observado, referência documental, fechamento observado imediatamente anterior sob condições restritas ou custo contábil em BRL | Não encadear preços carregados. Custo pode ocultar valorização e concentrar movimentos no retorno à cotação. Não houve aquisição de uma nova série histórica de mercado. |
| E · Encadeamento | Somar saldos, pagamentos e fluxos ponderados dos instrumentos no mês antes do Modified Dietz. Excluir RDB e prefixo RDB- de todas as parcelas. | Sem base positiva ou fluxo necessário, não calcular. A série acumulada considera as estimativas anteriores mesmo quando a competência atual é verificada. |
| F · Aceite | Repetição em dois emuladores novos, leitura por HTTP e Firestore, revisão determinística e comparação decimal com a linha de base | Não substitui a comparação independente com custodiante ou a validação da carteira real após publicação. |

A venda fracionária importada em USD que bloqueava outubro a dezembro de 2026 foi tratada como encerramento gerencial. Exigir apenas compras anteriores, operação final sem posição remanescente, classe homogênea, identificadores de importação, diferença dentro de meia unidade da precisão da venda e valor confirmado pelo estoque comprado vezes preço unitário a um centavo. Para venda inteira, exigir saldo fracionário e diferença máxima de 0,1% do estoque. Este limite é uma hipótese de produto para a estimativa. A quantidade original continua intacta. Não generalizar para vendas descobertas.

## Campos mensais e critérios de leitura

- month identifica a competência. instruments conta séries no escopo, deferredRdb conta séries adiadas. Não são percentuais patrimoniais.
- returnPct e linkedPct já são percentuais. quality e linkedQuality distinguem estimated, verified e unavailable. provisional sinaliza o mês em curso até through.
- estimates e blockers contabilizam motivos que podem coexistir. ledger_cost e split_cost representam custo remanescente. estimated_opening indica dependência da estimativa anterior. rounded_exit e paired_conversion indicam encerramento e conversão tratados. Não somar os motivos para obter número de instrumentos.
- commonPortfolioPct e commonCdiPct usam apenas a janela contígua compartilhada. Não comparar o acumulado desde a origem com CDI que começa em outro mês.

## Evidência reproduzível

API Release, testes ManagementScopeTests, ManagementIncomeTests, ManagementBalancesTests e InvestorHistoryReplay.LocalOnly. Conforme o [roteiro da referência K](referencia-k-24.md), usar pinos 24 com etiquetas novas e definir INV24_REQUIRE_FULL_SCOPE=1 para exigir taxa e acumulado em todas as competências. Execuções integral5 e integral6, segunda com exigência explícita. Verificar 24-management-summary.json no diretório reservado. Não versionar arquivos de investidores.

| Controle | Resultado |
|---|---|
| Março de 2020 a dezembro de 2026, corte local 20/12 | 82 de 82 meses estimados e encadeados, um provisório, nenhum bloqueio |
| Universo | 2.590 pares instrumento e competência incluídos, 170 pares RDB adiados |
| Saldo estimado por custo | 249 ledger_cost e 59 split_cost, ao menos um em 79 meses |
| Renda | 1.500 ocorrências known_payments_only, 39 income_review. Não interpretar como número de pagamentos ausentes |
| CDI comum | 81 meses, março de 2020 sem comparação |
| Integridade | Relatórios idênticos entre repetições, inclusive revisão. Carteira, classes, instrumentos e 1.063 direitos com multiplicidade preservados contra posdeploy23. Histórico de 1.682 movimentos |
| Produção 00032-led, consulta somente leitura | 2.594 pares fora de RDB, sem fluxo ausente. Três pontos unsupported_book. Universo diferente do replay, sem confirmação remota da nova série |

Pendências após publicação incluem avaliar a sensibilidade ao custo e à renda incompleta e comparar os percentuais com a referência independente. Preservar o histórico anterior e monitorar o tamanho comprimido. A frente de interface deverá explicitar o escopo sem RDB, as hipóteses e a janela do CDI.

## Regressão de recuperação segmentada

Quatro cenários BackupAndRecovery aprovados em Release no emulador 127.0.0.1:18586 com TEST_BACKUP, RECOVERY_24 e BENCH_24 ativos. Foram 401, 850, 5.001 e 20.000 movimentos. No maior, 51 partes e interrupção simulada no lote 25 da limpeza e restauração. Retomada sem cliente, restauração medida em 1.845 ms e FULL23 de 2.805 ms. Revisão 3 verificada. Exercitados expiração e descarte apenas no emulador. Uma amostra local, sem nova simulação de encerramento físico do processo.

A leitura completa READ24 registrou 11.190 ms e pico do processo de teste de 694.308.864 bytes. O processo de testes difere do contêiner da API. Medir novamente sob o limite de 512 MiB do serviço antes de aprovar a capacidade remota de 20 mil.

[Validação de produção antes da limpeza](producao-api-24.md). Confirmadas 82 taxas e 82 acumulados estimados sem RDB, com 80 meses de CDI comum. A [validação após as quatro exclusões](producao-api-24.md) confirmou novamente 82 taxas e acumulados, 2.590 pares incluídos e 170 pares RDB adiados, sem divergências no histórico restante.
