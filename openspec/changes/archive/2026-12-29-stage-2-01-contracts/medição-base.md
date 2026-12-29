# Linha de base de leitura da carteira · 23/12/2026

**Interpretação.** Em 20 mil movimentos, o limite de 5 mil elimina 75% das linhas da resposta de teste. Com resumo disponível, o p95 local foi 9,3938 ms para o recorte e 36,016 ms para o controle integral. São cargas diferentes. O resumo evita recalcular o histórico, mas ainda transfere movimentos. O resultado de 250 mostra que o p95 pode piorar com resumo nessa amostra. Não adotar uma meta de latência a partir desta rodada.

## Resultados por execução

| Massa | Movimentos entregues | Modelo | Resumo | Chamadas ao repositório | Registros simulados¹ | Bytes UTF-8 | p50 ms | p95 ms |
|---:|---:|---|---|---:|---:|---:|---:|---:|
| 0 | 0 | limite API | frio | 1 | 0 | 216 | 0.0017 | 0.0043 |
| 0 | 0 | limite API | quente | 1 | 0 | 216 | 0.0016 | 0.0089 |
| 250 | 250 | limite API | frio | 1 | 260 | 107409 | 0.6557 | 0.7575 |
| 250 | 250 | limite API | quente | 1 | 261 | 107409 | 0.5211 | 1.3885 |
| 500 | 500 | limite API | frio | 1 | 510 | 200413 | 1.2321 | 1.803 |
| 500 | 500 | limite API | quente | 1 | 511 | 200413 | 0.9617 | 2.5461 |
| 501 | 501 | limite API | frio | 1 | 511 | 200785 | 1.2414 | 3.6997 |
| 501 | 501 | limite API | quente | 1 | 512 | 200785 | 0.9448 | 2.6188 |
| 2000 | 2000 | limite API | frio | 1 | 2010 | 758507 | 4.7122 | 5.2914 |
| 2000 | 2000 | limite API | quente | 1 | 2011 | 758507 | 3.6581 | 3.8538 |
| 5000 | 5000 | limite API | frio | 1 | 5010 | 1874513 | 11.8231 | 12.3575 |
| 5000 | 5000 | limite API | quente | 1 | 5011 | 1874513 | 8.9174 | 9.2806 |
| 5001 | 5000 | limite API | frio | 1 | 5010 | 1874577 | 11.9397 | 12.4521 |
| 5001 | 5000 | limite API | quente | 1 | 5011 | 1874513 | 9.1294 | 9.3574 |
| 5001 | 5001 | controle | frio | 1 | 5011 | 1874885 | 11.9247 | 12.6954 |
| 5001 | 5001 | controle | quente | 1 | 5012 | 1874885 | 9.0151 | 9.2598 |
| 20000 | 5000 | limite API | frio | 1 | 5010 | 1874609 | 11.6764 | 12.0966 |
| 20000 | 5000 | limite API | quente | 1 | 5011 | 1874607 | 8.9396 | 9.3938 |
| 20000 | 20000 | controle | frio | 1 | 20010 | 7454607 | 48.8819 | 50.8956 |
| 20000 | 20000 | controle | quente | 1 | 20011 | 7454607 | 34.6261 | 36.016 |

¹ Movimentos + ativos + documento de resumo quando presente, sem perfil ou outros documentos na massa. Contador verificado por execução para chamadas, contagem de registros derivada da massa. **Zero requisições ao Firestore no ensaio**. Os controles acima de 5 mil desativam o corte apenas no repositório simulado.

## Método

- Windows, SDK .NET 10.0.405, Release, DOTNET_TieredCompilation=0. Teste PortfolioBaselineTests.MeasureSyntheticSnapshot isolado. [Amostras em milissegundos](benchmark.json) em ordem crescente, 3 aquecimentos descartados e 30 observações por linha, 600 observações úteis. Posições 15 e 29 após ordenação, arredondadas a quatro casas. Bytes da última serialização com JsonSerializerDefaults.Web, sem compressão, cabeçalhos ou TLS.
- Uma carteira sintética, de zero a dez tickers SYN00–09, compras de uma unidade a R$ 10, datas distribuídas em 365 dias de 2025. Posições consolidadas com o livro integral antes do cronômetro. Para o recorte, Take(5000) por índice da massa. O banco real não promete os 5 mil mais recentes. 500/501 testa movimentos, não o limite de 500 ativos.
- Cronômetro de alta resolução em GetPortfolioUseCase.ExecuteAsync até o fim da serialização. Frio significa documento ausente e recálculo com o subconjunto entregue. Quente significa resumo do livro completo já carregado. Com zero movimentos ambos não têm resumo. Não é partida a frio de contêiner. Não se mediram autenticação, rede, renderização, armazenamento local, carga concorrente nem latência de produção.
- A diferença de dois bytes no recorte de 20 mil ilustra que o resumo recalculado e o pré-computado podem divergir. Para comparar versões, conservar massa, recorte e modo, conferir cobertura e conteúdo antes de comparar p95 e bytes. Não inferir exatidão contábil pelo tamanho da resposta.

## Consumo por origem

| Origem | Operações esperadas | Limites e implicação |
|---|---|---|
| Flutter autenticado com API | Um GET por fetchPortfolio e uma chamada ao repositório no caso de uso | Não somar ao caminho direto. Não inclui revalidações, tentativas ou autenticação |
| FirestorePortfolioRepository.GetSnapshotAsync | Dois documentos pontuais e cinco consultas iniciadas em paralelo, inclusive com resumo quente | Perfil, resumo, 500 posições, 5.000 movimentos, 100 produtos, 100 alertas e 200 ajustes. Até 5.902 documentos retornados se todos presentes, antes de filtros do mapeador |
| Flutter direto | Escutas do perfil e subcoleções em portfolio_remote_datasource.dart | 150 posições, 250 movimentos e 100 produtos nos leitores limitados. Eventos posteriores dependem de alterações |
| Web direto | portfolioSync.ts lê perfil e consultas por ownerId | 150/250/100/100/200 na mesma ordem da API. Snapshots privados em consulta separada de até 8, abaixo do teto contratual de 20 |
| Convidado | Armazenamento local da carteira | Sem leitura remota de carteira nesse caminho |

Esses limites são de retorno. Consultas vazias, índices, tentativas, listeners e autorização impedem transformar essa tabela em fatura. Nenhuma medição de leituras faturadas ou gasto mensal foi realizada. Para obter esses valores será necessário isolar uma massa autorizada e observar métricas do banco efetivo. Não se contratou infraestrutura.

## Reprodução no repositório da API, em PowerShell

```powershell
dotnet build CompreiNoTopo.sln -c Release --no-restore
$env:DOTNET_TieredCompilation = '0'
$env:PORTFOLIO_BASELINE = Join-Path $PWD 'baseline.candidate.json'
try {
  dotnet test CompreiNoTopo.sln -c Release --no-build --filter FullyQualifiedName~PortfolioBaselineTests
} finally {
  Remove-Item Env:PORTFOLIO_BASELINE,Env:DOTNET_TieredCompilation
}
```

Sem variável de saída a suíte executa uma observação de correção por cenário. Não substitua a linha de base por uma nova coleta sem registrar ambiente, diferenças de cobertura e justificativa.
