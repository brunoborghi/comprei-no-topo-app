# Desempenho da API · 3.1 e 4.1 · 24/12/2026

## O que foi medido

Base 26e5b0b mais candidata local da 24, .NET 10 Release e Firestore Emulator 1.19.8 com heap máximo de 2 GiB, banco acceptance-p0 em loopback. Cada medição A/B usou processo de teste e emulador recém-iniciados. A massa tem 20.000 compras TEST3 de R$ 10, uma posição, um produto, um override e 51 partes de backup. Os testes injetam falha após o commit 25 nas duas fases. A chamada ao executor é imediata, sem espera pelo agendamento de produção. Não houve alteração de carteira real.

O teste BackupAndRecovery registra o tempo até o último lote, a leitura transacional de conferência, a comparação canônica, o total desde a primeira tentativa de restauração, o intervalo de retomada e a leitura normal posterior. Os relógios se sobrepõem. PeakWorkingSet64 é o máximo acumulado do testhost até a leitura, inclui preparação e não inclui a JVM. Não representa o pico exclusivo de uma única fase. Medições locais sujeitas a concorrência entre processos de desenvolvimento.

| Indicador | A · paginação original | B · consulta limitada pelo manifesto |
|---|---:|---:|
| Preparação retomada e limpeza, ms | 28.910 | 23.301 |
| Retomada até o último lote, ms | 993 | 878 |
| Releitura do livro para publicação, ms | 15.043,1 | 473,8 |
| Comparação do conteúdo, ms | 360,5 | 288,3 |
| Retomada completa, ms | 16.406,49 | 1.649,75 |
| Restauração desde a primeira tentativa, ms | 17.633 | 2.633 |
| Alocações cumulativas da restauração, bytes | 876.260.520 | 873.245.976 |
| Leitura normal posterior, ms | 16.588 | 10.186 |
| Pico do processo, bytes | 547.049.472 | 567.021.568 |

A releitura final consumiu 85,3% do tempo de A. As duas primeiras observações históricas foram 12,35 s na 23 e 16,135 s na 24. Elas não separavam a etapa de conferência. A mesma paginação existia em ambas, por isso não se pode atribuir retrospectivamente a variação inteira ao executor. A diferença entre leituras normais sem alteração de código também demonstra a variabilidade do emulador. O ensaio local identifica uma operação dominante e mostra redução de 85,1% no tempo total de restauração na dupla A/B. O pico do processo foi 3,7% maior. Não há estimativa de p95 de recuperação nem garantia de ganho em produção.

## Mudança e índices

A finalização lia transactions com 80 páginas de 250 e uma vazia, cada uma ordenada por __name__ e iniciada após a anterior. A nova conferência lê na mesma transação até N+1 registros por ordem de ID, com N vindo exclusivamente da cópia íntegra e conferida. N vale zero na limpeza e no máximo 128 × 400 na restauração. Na massa de 20 mil, a verificação passa de 81 consultas lógicas para uma. Continua lendo 20 mil documentos. Não há redução proporcional de leituras faturadas. As escritas continuam segmentadas em lotes de até 400. A leitura pública permanece paginada em 250. Um documento extra, um ausente ou uma quantidade alterada devem manter o bloqueio e impedir a publicação.

| Caminho lógico no banco nomeado | Acesso necessário | Evidência |
|---|---|---|
| users/{uid}/transactions e demais grupos do livro | Ordem ascendente de __name__, limite e cursor | Emulador, inclusive ausência e excedente |
| users/{uid}/consolidated/revision, summary e returns | ID exato | Mesma transação, revisão publicada uma vez |
| users/{uid}/portfolioBackups/{id}/parts | Ordem de __name__, limite conforme verificação ou descarte | 51 partes na massa integral |
| Grupos portfolioBackups e parts | Ordem de caminho, cursor e projeção de ID para órfãos | Descoberta e auditoria locais |

Não foi acrescentada consulta composta. O quadro especifica os acessos do código, sem atestar a configuração remota ou custos. Não promover antes de verificar índices, prazo, memória e cobrança do banco alvo. Para reverter somente a otimização, usar ReadPagesAsync também na conferência final, preservando revisão, cursor e validação canônica.

## Reprodução

Na API, iniciar uma instância local limpa na porta 18586. O modo BENCH_24 omite somente as quatro prévias adicionais de 20 mil. Para A usar a implementação anterior da consulta final com a mesma instrumentação. Para B usar a candidata atual. CROSS_24 acrescenta extrato e CSV após a medição.

~~~powershell
$env:FIRESTORE_EMULATOR_HOST='127.0.0.1:18586'
$env:TEST_BACKUP='1'
$env:RECOVERY_24='1'
$env:BENCH_24='1'
$env:CROSS_24='1'
dotnet test tests/CompreiNoTopo.Tests -c Release -m:1 --filter BackupAndRecovery --logger 'console;verbosity=detailed'
~~~

## Segunda execução e cruzamento com o extrato

Repetição B em emulador limpo 18585. A conferência levou 521,0 ms na leitura e 292,2 ms na comparação. O processo atingiu 563.523.584 bytes. O tempo de restauração abaixo inclui a primeira tentativa, a falha, as verificações intermediárias e a retomada. A consulta normal e a exportação vieram depois. Em todos os casos a revisão foi 3 e o extrato confirmou o total e a competência de janeiro de 2025. O CSV de ExportPortfolioUseCase foi conferido em memória por linha, data, ticker, número de colunas, valor e soma. A identidade das transações foi confrontada com o livro original, pois o CSV não inclui o ID.

| Compras | Restauração em ms | Leitura posterior em ms | Linhas CSV com cabeçalho | Total em reais |
|---:|---:|---:|---:|---:|
| 401 | 63 | 11 | 402 | 4.010 |
| 850 | 134 | 32 | 851 | 8.500 |
| 5.001 | 689 | 677 | 5.002 | 50.010 |
| 20.000 | 2.856 | 10.917 | 20.001 | 200.000 |

Essa prova é específica da carteira TEST3 da recuperação. O teste de extrato com 60/61 ativos a R$ 1,23 por linha tem outra massa. O ensaio não exercita a abertura em aparelho, a geração de arquivo pelo cliente ou o transporte HTTP das 20 mil compras.

## Contratos

A ferramenta do app verificou 75 rotas .NET, 41 operações públicas e 24 rotas Node. Os cinco testes do verificador passaram. A revisão de tool/contracts/reference.json atualiza somente as assinaturas de ResetStatus, PortfolioSnapshot, portfolioBackups e o digest do contrato de armazenamento. Sem modificação nos clientes. O leitor atual precisa aceitar o campo opcional managementComparison e interpretar expiresAt conforme o prazo efetivo.

## Leitura sem resumo e serialização

[Dados da 24](benchmark-24.json) e [referência da 23](../2026-12-29-stage-2-23-acceptance/23-benchmark.json). PortfolioBaselineTests.MeasureSyntheticSnapshot usa repositório simulado, três aquecimentos e 30 medições por cenário. Para reproduzir, definir PORTFOLIO_BASELINE com um caminho absoluto novo e executar dotnet test -c Release --filter MeasureSyntheticSnapshot na API. A instrumentação agora separa execução do caso de uso e serialização. Os percentis são calculados de forma independente e não devem ser somados.

| 20 mil linhas integrais | p95 total 23 em ms | p95 total 24 em ms | p95 caso de uso em ms | p95 JSON em ms | p95 alocado no processo em bytes |
|---|---:|---:|---:|---:|---:|
| Sem resumo | 67,5453 | 52,1001 | 36,2325 | 15,9157 | 14.148.872 |
| Com resumo | 19,7995 | 16,3592 | 0,3064 | 15,9803 | 7.751.072 |

Uma chamada por leitura e 7.575.035 bytes por resposta nos dois ramos, sem mudança de tamanho em relação à 23. Sem resumo, predomina a reconstrução. Com resumo, predomina a serialização. O controle truncado em 5.000 não conta como prova integral. O comparativo usa caminhos forçados antes dos enriquecimentos HTTP. Não inferir acertos de cache, redução de custo, efeito causal da consulta de transferência ou latência para o usuário.

## Regressão física após otimização

Em processo novo com TEST_BACKUP=1, RECOVERY_24=1 e PHYSICAL_24=1, porta 18585, filtro FullyQualifiedName~BackupAndRecovery&DisplayName~20000. As duas fases pararam após o primeiro lote por exceção e sofreram encerramento físico dos hosts filhos após os lotes 24, 25, 50 e 51. O teste confirmou o cursor após cada término anormal. A limpeza levou 36,472 s e a restauração 15,072 s incluindo abertura e término dos quatro processos de cada fase. A releitura final levou 473,7 ms e a comparação 295,1 ms. A consulta normal posterior levou 10,281 s. Revisão 3, R$ 200.000, igualdade integral das compras, projeções e histórico, replay, trava liberada e 51 partes descartadas. Antes da otimização o mesmo protocolo físico havia registrado 26,958 s de restauração. Não comparar a rodada física com a falha única injetada de 2,633 s.
