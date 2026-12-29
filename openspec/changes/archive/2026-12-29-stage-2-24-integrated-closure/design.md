# Desenho da execução

## Context

A [matriz de aceite](../2026-12-29-stage-2-23-acceptance/matriz.md) continua sendo a visão operacional. O [inventário](pendencias.md) congela a origem das pendências para que alterações posteriores não eliminem o histórico. Conferir as diferenças antes de executar. Os [resultados da segmentação](../2026-12-29-stage-2-23-acceptance/segmentos.md) substituem o antigo bloqueio de seis milhões de bytes.

| Linha de base local | Resultado e limite da evidência |
|---|---|
| Banco nomeado no emulador | 20.000 compras TEST3 a R$ 10, R$ 200.000, 51 partes, 7.764.990 bytes canônicos. Falha injetada após lote 25 nas duas fases. Encerramento físico ainda pendente. |
| Tempos | Restauração contínua 11,95 s e interrompida 12,35 s. Prévia média de 10.146,75 para 10.599,75 ms, quatro observações por modo. Sem p95 conclusivo. |
| Memória | Alocações cumulativas do processo de teste de 1.639.684.496 e 1.126.654.056 bytes na limpeza e recuperação. Medir o pico separadamente. |
| Outras massas | A leitura legada de 20 mil soma R$ 200.990. O fluxo HTTP → Flutter → CSV usou duas compras SYN3 e R$ 20. Não misturar os três oráculos. |
| Aceite | 108 escopos iniciais e 72 variantes de ambiente. [Custos](../2026-12-29-stage-2-23-acceptance/custos.md), [reversão](../2026-12-29-stage-2-23-acceptance/reversao.md) e [protocolo da 01](../2026-12-29-stage-2-01-contracts/plano.md#protocolo). |

## Goals / Non-Goals

Resolver a recuperação abandonada e concluir o aceite por evidência independente. Não projetar uma nova plataforma, reescrever o motor para reproduzir o Investidor 10, promover estimativas para o IRPF ou alterar a carteira real para simular falhas. Cada rodada pode encerrar com impedimentos externos documentados e sem liberar o domínio.

## Decisions

1. **Ponto de partida.** No repositório da API revisar FirestorePortfolioBackup.cs, FirestorePortfolioTransfer.cs, FirestorePortfolioCoverage.cs, PortfolioEndpoints.cs, OfficialSeries.cs e PortfolioBackupTests.cs. No Flutter revisar portfolio_api_datasource.dart, portfolio_bloc.dart, stage23_acceptance_test.dart e os contratos OpenAPI e Firestore. Na Web revisar firestore.rules, portfolioSync.ts e consumidores diretos.
2. **Retomada.** A API já usa preparing → clearing → cleared → restoring → restored. Em consolidated/revision existem transfer, phase, cursor e transferSeal. Preservar compatibilidade de manifestos e recibos. Preferir mecanismo recorrente já disponível na infraestrutura. Registrar a escolha, latência de descoberta, orçamento por ciclo e comportamento sem tráfego. Um mecanismo dependente de abrir o app não resolve abandono. Proteger contra dois executores por controle transacional de posse, validação de versão e idempotência. A expiração da posse não autoriza ignorar a integridade.
3. **Admissão e retenção.** Distinguir preparação sem decisão destrutiva de uma transferência já admitida. Recomenda-se contar a janela útil a partir de cleared, preservando os prazos anteriores quando mais favoráveis. Verificar a política autorizada antes de ativar. O selo atual depende da expiração. Versionar metadados ou separar validade de admissão e descarte sem invalidar cópias antigas. Não iniciar limpeza se a janela não puder ser garantida. Exercitar com relógio controlado.
4. **Descarte.** Serializar decisão de descarte e admissão de restauração no mesmo limite transacional. Eliminar partes por lotes retomáveis antes de concluir o manifesto. Preservar trilha mínima autorizada. Conferir dados órfãos e isolamentos. Um TTL que apague o manifesto sozinho não resolve a remoção de subcoleções.
5. **Eficiência.** Instrumentar antes de otimizar. Explorar leitura incremental, reutilização de hashes e redução de listas e serializações repetidas. Manter conferência de titular, revisão, selo, contagens e conteúdo. A API atual processa até 400 documentos por lote, 600.000 bytes canônicos dos itens por parte e 128 partes. Não inferir capacidade real apenas pelo número máximo de linhas.
6. **Amostragem.** Congelar versão, configuração e massa. Comparar fases separadamente, execuções frias/quentes e concorrência de uma e duas carteiras. Registrar quantidade de amostras, aquecimento, mediana, p95 quando suportado, CPU, heap, RSS, GC, bytes HTTP e canônicos, leituras, escritas, exclusões, tentativas, duração total e indisponibilidade. Fixar orçamentos antes da comparação. Distinguir estimativa, emulador e cobrança observada. Incluir o caminho sem resumo da 01, cuja regressão local anterior foi de 32,7% na massa integral.

## Risks / Trade-offs

- A aplicação modifica o livro no lugar. Leitores antigos e privilegiados podem ignorar a trava. Verificar todas as superfícies antes de habilitar. Em inconsistência interromper o domínio, preservar a cópia e indicar recuperação manual auditada.
- Sem processo recorrente confiável na infraestrutura existente, registrar o impedimento e o custo das alternativas antes da contratação. Não prometer prazo de recuperação baseado em um serviço que possa ficar sem instâncias.
- A reversão de versão não pode reabrir o acesso a uma carteira parcial. Desligar novas admissões, concluir ou isolar transferências em curso com executor compatível e só então reverter leitores.
- Incidentes de isolamento, dados divergentes, cobrança nova sem aprovação e ausência de recuperação bloqueiam a promoção. Falta de ambiente ou parecer independente mantém o escopo impedido.

## Migration Plan

Inventariar operações antigas e preparar testes com manifestos anteriores. Publicar primeiro leitores e regras compatíveis, depois retomada e retenção em modo de diagnóstico. Habilitar escrita apenas em ambiente isolado de teste. Ensaiar interrupção, reversão e reativação. Documentar o plano de promoção remota separadamente. Não remover leitores antigos até comprovar equivalência e ausência de transferências incompatíveis.

## Decisões implementadas em 24/12

- [Retomada e descarte](continuidade.md) usam o processo da API com modo explícito e o cursor transacional já publicado. O selo v1 mantém a data de admissão e o prazo efetivo usa a hora do commit.
- [Comparação gerencial](guardrails-api.md) aplica Modified Dietz por competência apenas às bases observáveis. A composição pode variar. Não encadear o recorte.
- A [matriz da rodada](matriz.md) complementa a da 23 e mantém os impedimentos por ambiente.

## Seções 3 e 4 · segunda rodada da API

A [medição por fase](desempenho-api.md) identificou custo na paginação da conferência final de uma transferência. Apenas essa consulta pode usar o tamanho já verificado mais um registro de controle na mesma transação. A regra de página pública e os lotes de escrita continuam inalterados.

A [função de menor guardrail](guardrails-api.md) depende da revisão autorizada. A insuficiência de cobertura de mercado permite um cálculo mensal parcial com exclusões. Divergência de titular, integridade ou posse da transferência continua impedindo a leitura. [Catálogo e FIRE](dominios-api.md) aplicam a regra de preservar dados válidos sem imputação. [Ensaios operacionais](operacao-api.md) cobrem corte de conexão e bloqueio de resposta privada.

## Referência K e fontes

A [política de evidência](fonte-oficial.md) aceita um documento oficial adequado por fato. A geração alternativa é separada da 14, com [manifesto](manifesto-oficial.json) e retorno aos pinos anteriores. Os controles de [reprodutibilidade](referencia-k-24.md) usam a chave externa no desempate de fluxos importados, mantendo ordem temporal e fórmula. A [conferência fiscal](fiscal-24.md) permanece independente. A [grade de aceite](fechamento-24.md) não herda aprovação da cobertura documental.

## Cotização diária com RDB

A [decisão de método principal](twr-principal-24.md) seleciona o TWR na visão gerencial e mantém Dietz como controle com os mesmos insumos. A referência de pagamentos substitui exclusivamente a janela do titular no cálculo gerencial.

O [cenário paralelo](twr-diario-24.md) adiciona uma projeção gerencial opcional. A origem dos fluxos e as marcações de cada titular permanecem separadas do arquivo de mercado compartilhado. O controle Dietz utiliza exatamente os insumos da cotização. A integração de interface fica limitada ao Flutter em outra frente.

## Cenário integral gerencial sem RDB

O [contrato da série integral](integral-gerencial-24.md) amplia a decisão gerencial anterior. Calcular durante a consolidação, antes de truncar o livro de rendimentos para a resposta. Incluir o cenário na revisão do relatório e manter os mesmos limites do documento comprimido. A leitura não produz recálculo. Os consumidores devem distinguir esta série do recorte parcial da raiz. A exposição em tela fica para a frente de interface.
