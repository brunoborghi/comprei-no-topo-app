# Fechamentos diários e pendências da carteira

## Investigação sobre a revisão 9

O ensaio de 24/12/2026 preservou as 1.682 movimentações, quatro conversões projetadas, os pagamentos, cinco saldos e a metodologia da revisão 9. A reprodução sem os preços complementares coincide com os 82 retornos mensais de produção em até 0,000000001 p.p. Comparação controlada de quatro conjuntos de preços e três datas de corte do CDI. Taxas pessoais e dados da carteira permanecem fora do repositório.

| Preços adicionais | Efeito no TWR acumulado em p.p. |
|---|---:|
| Nenhum | 0 |
| 46 preços brasileiros de 23/12 | +2,022748 |
| 30 preços americanos de 21 a 23/12 | +0,307098 |
| Ambos | +2,329845 |

Somente dezembro de 2026 mudou. No mês, a diferença do TWR foi +1,006995 p.p. O número de ocorrências de preço repetido caiu de 276 para 226. Antecipar ou estender o corte do CDI entre 20, 22 e 23/12 com a taxa testada não mudou os resultados nesses cenários. Isto explica o desvio entre a simulação e a revisão 9. A paridade com a plataforma externa continua sendo uma conferência independente.

O corte global de 22/12 ignorava 20 preços americanos anteriores ou iguais a essa data, apesar de a série desses ativos terminar em 18/12. Das 76 observações, 56 são de 23/12. A consulta pública de controle para PETR4.SA retornou esse pregão. Os registros da execução não isolam o motivo de cada ausência no dia 23. Há respostas HTTP 404 e 200 e um orçamento limitado por requisição. Não foi comprovada indisponibilidade geral da fonte.

No teste privado de TwrMarketRefresh com os dados de mercado fornecidos em moeda nativa, entraram 45 preços brasileiros e 30 dos EUA com a PTAX aplicável. ALOS3 não foi associado automaticamente ao código ALSO3 do histórico. Retirar somente ALOS3 produziu relatórios diários idênticos. Os acumulados de TWR e Dietz dos 82 meses coincidiram com o cenário completo dentro de 0,000001 p.p. O ensaio valida o caminho de cálculo com preços disponíveis. Não garante que o provedor entregue todas as séries em quatro segundos.

## Persistência e atualização

- A API calcula o corte por símbolo na base privada, preserva os preços existentes e considera dias encerrados até ontem em Brasília. Para símbolos ausentes da base, usa o corte da versão privada. O complemento requer a base diária instalada.
- A coleção compartilhada /market/shared/dailyCloses/{symbol} armazena símbolo de mercado, moeda, origem, preços por data e horário da gravação. Nenhum titular, saldo ou operação. O mapa em moeda nativa recebe apenas dias ausentes por transação do Firestore. A conversão de USD para BRL requer PTAX aplicável. Se a taxa estiver ausente o preço em USD continua disponível para o próximo cálculo.
- A leitura em lotes de 100 antecede as consultas de mercado. A lista externa gira por dia e admite 128 símbolos defasados, seis consultas simultâneas e quatro segundos. Janelas de um, três, seis ou doze meses. Falhas de leitura e gravação têm aviso sem identificação da carteira. A memória é temporária quando o Firestore falha. Atualização sob demanda, mantendo a escala a zero.
- Na primeira leitura autenticada com operações, o Flutter apresenta a resposta disponível. Se falta TWR, o último mês está indisponível, o corte está atrasado ou há preço repetido anterior ao último dia de semana, solicita reconciliação silenciosa. Uma tentativa por conta e dia de Brasília por instalação. O calendário de dias de semana pode motivar uma tentativa em feriados. As preferências guardam a data com chave derivada da conta. Troca de sessão, conflito local, resposta antiga ou perda de meses válidos preservam a leitura. GET permanece sem efeitos de escrita.

## Flutter

A Visão Geral traz rentabilidade acumulada e mensal automaticamente, patrimônio, resultado sobre custo, proventos, evolução patrimonial e principais posições. O TWR diário é a seleção da API para a carteira com RDB. Revisões antigas mantêm indicação de origem. O filtro de período é comum aos dois gráficos. O seletor de método e a auditoria ficam fora dessa tela. Abaixo dos gráficos ficam saúde e risco, altas e baixas, principais posições, índices, notícias, FIRE, proventos, alertas, metas e rebalanceamento.

Na seção Carteira, ou em Mais no celular, Pendências agrupa os casos identificáveis na resposta atual. Para você conferir explica como revisar contratos, resgates, conversões, movimentações, pagamentos e a referência de RDB. Aguardando atualização reúne preços, câmbio, dias de CDI, proventos sem data, diferenças entre fontes e períodos com cobertura incompleta. Cada grupo explica consequência e próximo passo. A lista expansível direciona à posição, ao extrato ou aos proventos quando aplicável. O histórico mensal e anual fica recolhido e oferece a comparação no mesmo escopo. Privacidade oculta toda a área. Não se somam grupos sobrepostos para indicar quantidade de erros.

## Evidências e limites

- API Release com 325 testes aprovados, compilação sem avisos e sem erros. Validação estrita do OpenSpec e 18 testes de contratos e aceite aprovados. Ensaio de persistência habilitado separadamente nas duas fases abaixo.

- Flutter analyze sem apontamentos. Suíte padrão com 1.145 aprovados e dois testes condicionais. Os dois foram executados à parte com as capturas sintéticas da etapa 23. Nova execução com 16 aprovações incluindo atualização diária, recuperação e a resposta privada da revisão 9. Os testes de Pendências cobrem 320 px com texto ampliado a 200%, 1.200 px e privacidade. O ensaio com a resposta real capturada verificou as 1.682 operações, os 82 meses e os dois métodos em 390 e 1.200 px. O CDI faltante de cinco produtos apareceu em uma única data.
- PersistentDailyClosesTests executado em dois processos .NET com o mesmo emulador local do Firestore em 127.0.0.1:18628. Usar FIRESTORE_EMULATOR_HOST nessa porta, TEST_DAILY_PROJECT único com prefixo demo-daily- e TEST_DAILY_PHASE igual a seed e depois read. A segunda execução leu os preços sem provedor disponível, manteve o primeiro valor gravado e converteu o fechamento em USD com a PTAX do ensaio.
- Pendente publicar as mudanças, medir a cobertura real do provedor, conferir o armazenamento após troca da instância e validar a nova revisão no dispositivo autenticado. A revisão 9 permanece a última referência de produção verificada. Sem alteração do histórico ou do manifesto nesta rodada.

## Correção da prévia da Visão Geral

A captura privada da revisão 9 contém 82 competências com capital aplicado e apenas uma com saldo consolidado. A linha tracejada representa o capital. O gráfico só marca patrimônio nos meses com saldo, sem interpolar lacunas ou aplicar TWR ao custo. A curva de rentabilidade usa o acumulado do período selecionado. A privacidade oculta os valores e cards sensíveis.

Passaram 43 testes focados, incluindo a reprodução local da captura de produção com 1.682 movimentações, TWR e Dietz em 82 meses e gráfico patrimonial em 390 e 1.200 px. A análise dos sete arquivos Dart alterados passou. A análise global da cópia de trabalho encontrou uma dependência ausente em position_insights.dart, arquivo externo ao PR.

Suíte atual com 1.146 aprovações e dois testes condicionais ignorados. Prévia isolada em localhost:7358, JavaScript servido idêntico ao compilado e preflight da API regional com HTTP 204.

## Curva gerencial na prévia local de 24/12/2026

Esta verificação substitui o resultado de cobertura parcial da prévia anterior. A API preservou maio de 2020 e completou os outros 81 saldos com o valor das posições no fim do dia usado no TWR. Os 82 meses de março de 2020 a dezembro de 2026 têm capital e patrimônio. A série é gerencial estimada com RDB. O mês em andamento é provisório. Não houve interpolação, reinvestimento artificial de proventos ou alteração de lançamentos.

A reprodução privada da revisão 9 usou 1.682 movimentações, conversões, pagamentos e preços da mesma base. Os retornos mensais TWR e Dietz coincidiram com a captura em 82 meses dentro de 0,000001 p.p. Uma execução com preços adicionais mudou dezembro e foi mantida separada. A projeção local foi entregue ao Flutter Web somente para a conta e revisão correspondentes. O complemento local rejeitou a conta de controle com 403 e não integra o produto. O servidor de produção continua na revisão anterior.

No navegador autenticado em localhost:7358, conferidos 82 meses, card em largura integral, alternância e controles internos. A comparação de CDI e IPCA (BCB SGS 433) usa os 80 meses completos de abril de 2020 a novembro de 2026, com nova base comum. Sem índices, a carteira conserva o período inteiro. Os testes Flutter confrontaram os valores de cada ponto em reais e renderizaram a série em 390 e 1.200 px.

O KPI atual é parcial e difere do último ponto gerencial. Verificar composição e datas antes de declarar equivalência entre os dois. Não houve publicação nem nova reconciliação em produção.
