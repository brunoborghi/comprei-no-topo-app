# Etapa 2 · contratos, dados e regras de negócio

**Planejamento consolidado.** [Ordem das 23 changes](../2026-12-29-stage-2-01-contracts/plano.md) · [Estrutura de dados e finbr](../2026-12-29-stage-2-01-contracts/dados.md) · [Mapa de arquivos e testes](../2026-12-29-stage-2-01-contracts/execucao.md). Os itens abaixo são as evidências originais. Criar as changes não comprova sua resolução.

Executar depois das cinco fases de UX. Nenhum item abaixo autoriza escrita na carteira real. Os links apontam para os casos de reprodução, limitações e critérios específicos. As prioridades refletem impacto na integridade, não um diagnóstico definitivo do servidor.

| Prioridade | Frente e evidência | Critério de saída |
| --- | --- | --- |
| Alta | [Imposto de Renda](imposto-de-renda.md) · validar a aplicação indevida de DARF à renda fixa e a apresentação de quantidade de CDB em Bens e Direitos | Montar casos por produto e exercício com informes sintéticos, resgate parcial, retenção, saldos, emissor e instituição. Confrontar resumo, detalhe e CSV com regra homologada. Separar produto sem regra de valor efetivamente zero. |
| Alta | [Administração](conta-administracao.md) · diagnóstico expirou para PETR4 e VALE3 | Instrumentar latência e falhas por fonte, cancelamento e retorno parcial. Conferir diagnóstico e prévia reais após correção. Vincular confirmação à versão da prévia. Simular mudança entre leituras e rejeitar confirmação obsoleta em ambiente isolado. |
| Alta | [Conta e backup](conta-administracao.md) · dependência do retorno da operação de reset | Testar interrupção após confirmação, recuperação integral por versão e isolamento por conta. Distinguir saúde da API, sincronização e recálculo. |
| Alta | [Proventos e Extrato](etapa-2-api-proventos.md) · divergências entre eventos e lançamentos | Conciliar por ativo e evento com bruto, retenção, líquido, quantidade de direito, câmbio e competência. Distinguir lacuna de mês sem pagamentos e testar limites de paginação. |
| Alta | [Importação](lancamentos-arquivos.md) · perda de resposta após lote parcial | Consultar estado por lote e repetir com chave idempotente sem duplicação. Homologar resolução de conflitos e restauração de metas e preferências. |
| Alta | [Risco e Metas](risco-metas.md) · validação de soma, notas por conta, séries não sincronizadas | Paridade cliente e servidor para arredondamento e limite. Verificar isolamento e sincronização das notas. Devolver calendário comum, benchmark, Selic, cobertura e origem das correlações. |
| Alta | [Visão Geral](visao-geral.md) · histórico estimado | Identificar por ponto a origem, competência e método de retorno da carteira e CDI. Validar lacunas e período comum. |
| Alta | [Notícias e Calendário](noticias-calendario.md) · dados de referência misturados com observações | Identificar fonte, hora, período e natureza por série. Cobrir janela incompleta, ausência de URL e histórico Focus, Tesouro e Fluxo com frequências distintas. |
| Alta | [Explorar e Comparador](etapa-2-api-mercado.md) · contagem bruta de fundos e fundamentos parciais | Paginação estável, total elegível, continuidade após página vazia, erros de origem e métricas por classe com unidade e data. Não converter ausência em zero. |
| Média | Mercado · preço de série, índice sem variação e horário de consulta | Fornecer instante da negociação e fuso da bolsa além de fetchedAt. Preservar nulo no transporte e testar pregão com variação efetivamente zero. |
| Média | [FIRE](simulador-fire.md) e Outros Ativos · hipóteses locais | Distinguir renda histórica de estimativa com quantidade atual. Especificar câmbio, DY, taxas, duração e datas. Decidir persistência dos cenários por carteira e simulação pós-aposentadoria. |

Para cada alteração, anexar contrato, exemplo sintético, regressão da API e do cliente e evidência de reconciliação. Repetir a matriz responsiva em ambos os temas após integração. Não usar dados da sessão como massa permanente.
