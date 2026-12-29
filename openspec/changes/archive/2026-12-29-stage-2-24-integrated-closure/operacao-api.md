# Operação da API · seção 3 · 24/12/2026

**Executado localmente.** A rodada final passou em 53 de 53 testes, sem falhas ou ignorados, duração reportada de 30 s. Windows, .NET 10 Release, Firestore Emulator 1.19.8 em loopback, contas e dados sintéticos. Sem publicação. Os hosts de integração também iniciaram consultas públicas de mercado. Não usar esses logs como prova de cobertura ou custo de provedores.

| Tarefa e origem | Evidência e critério | Limite de aceite |
|---|---|---|
| 3.1 · 01–02 | A API referencia Microsoft.OpenApi 2.7.5 para substituir a dependência transitiva 2.0.0 afetada por [GHSA-v5pm-xwqc-g5wc](https://github.com/advisories/GHSA-v5pm-xwqc-g5wc). Removida a referência redundante Microsoft.Extensions.Configuration dos testes. Restore sem NU1903 e NU1510. RuntimeRoutesPoliciesAndPublishedShapesMatchReviewedContract passou. | Conferir também clientes, índices e orçamento de memória em ambiente alvo. |
| 3.2 · 03–05 | TransferIsolationAcrossHttpSessions interrompeu clearing e restoring após o primeiro lote no emulador. A segunda sessão do titular recebeu 409 e private, no-store em carteira, extrato, informe e CSV. A outra conta permaneceu vazia e o titular acompanhou a fase. O executor concluiu ambas sem cliente e o CSV voltou com 200. Corrigido o cabeçalho de cache ausente na exportação. Testes HTTP com JWT sintético verificaram 401 para anônimo, ausência do manifesto de importação para outro titular e 403 para usuário sem privilégio administrativo. | Impedido o aceite entre plataformas. Restam sessões reais, regras, inspeção de caches, máscara, logs e cotas durante recuperação. |
| 3.3 · 04–06 | ImportRecoveryHttp usou banco acceptance-p0. Em 800/850, outro host recuperou dois recibos e 50 linhas restantes. Reenvio do segundo lote preservou o recibo integral. Alterar o primeiro lote retornou 409. Pausa retornou 503. Três hashes distintos, revisão 3, posição 850 e R$ 8.500. CSV com 851 linhas incluindo cabeçalho e soma JSON igual. Nova compra na sessão anterior e replay do último lote na outra mantiveram recibo, revisão 4, 851 compras e R$ 8.510. ImportDecisionsAndInvalidLines cobriu decisões e entradas inválidas separadamente. | Kestrel em loopback abortou a conexão ao iniciar a resposta 200 do segundo lote. O cliente recebeu HttpRequestException e o host foi descartado antes da retomada. LocalEmulatorConcurrentCommitAndRestart validou duplicidade simultânea, reinício de host, venda concorrente, cancelamento e expiração. Falta fechamento nativo no fluxo de importação. |
| 3.4 · 07 | LocalDividendWindow confirmou uma única vencedora entre duas prévias, repetição, preservação fora da janela e restauração única. CancelledPreviewCannotStageLateProviderReply cancelou a prévia em andamento antes da resposta do provedor e verificou zero prévias persistidas e zero trocas de cache. Cobertos atraso, expiração, mudança de ator, 249/250/251 e permissão HTTP. OfficialSeriesTests incluiu falha do segundo download e revisão no emulador. | Repetir com fontes autorizadas e cancelamento real da interface. |
| 3.5 · 08 | TaxReportTests e TaxReconciliationTests passaram, incluindo contratos separados, FX ausente, saída CSV e dados ambíguos. | Revisão fiscal independente e paridade com tela, cópia e informe seguem pendentes. |

## Reprodução a partir da raiz da API

Com o emulador isolado ativo na porta 18587 e as demais flags de integração desligadas, executar em PowerShell descartável.

```powershell
dotnet restore -m:1 --disable-parallel
$env:FIRESTORE_EMULATOR_HOST='127.0.0.1:18587'
$env:TEST_ISOLATION_24='1'
$env:TEST_OPERATIONS='1'
$env:TEST_IMPORT='1'
$env:TEST_DIVIDENDS='1'
dotnet test tests/CompreiNoTopo.Tests -c Release --no-restore -m:1 --filter 'TransferIsolationAcrossHttpSessions|TaxReportTests|TaxReconciliationTests|ImportDecisionsAndInvalidLines|ImportRecoveryHttp|AdminDividendHttpTests|AdminDividendReconciliationTests|LocalEmulatorConcurrentCommitAndRestart|ReplayConflictCancellationAndOwnerIsolation|OfficialSeriesTests|RuntimeRoutesPoliciesAndPublishedShapesMatchReviewedContract'
```
