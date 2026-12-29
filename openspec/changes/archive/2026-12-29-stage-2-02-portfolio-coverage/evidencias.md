# Aceite técnico local · 23/12/2026

Change stage-2-02-portfolio-coverage. Pré-requisito [01](../2026-12-29-stage-2-01-contracts/evidencias.md) conferido. Bases API 5407c46, app f13e7c0 e Web 99404cd com alterações locais anteriores preservadas. [Comparativo e custos](comparativo-revisoes.md) e [14 massas sintéticas](coverage.json).

## Problema reproduzido

O repositório aplicava Limit(500) em ativos e Limit(5000) no livro e filtrava os retornos nulos do mapeador. O reset apagava em blocos até esvaziar coleções, embora o backup viesse da consulta limitada. A exclusão gravava movimentos e posições sem resumo. Inclusão e importação gravavam o resumo em uma chamada posterior. O teste de sombra demonstra a perda monetária no limite. O teste de documento inválido usa revisão 17, 5.001 documentos, 250 por página e uma data vazia.

## Implementação

- FirestorePortfolioCoverage.cs distingue consulta pontual da revisão e do resumo, página e leitura integral. O par pontual é candidato interno. A API não o apresenta como atual sem conferir o livro. A ordenação por FieldPath.DocumentId também inclui documentos sem data. O cursor StartAfter usa o último documento e só vale dentro da leitura. Não há nova rota nem cursor público. Páginas exatas exigem uma consulta final vazia.
- O estado fica em users/{uid}/consolidated/revision e o resumo em consolidated/summary. O contador é por titular. A revisão zero identifica legado sem contador. A primeira mutação confirmada cria a revisão 1. O GET legado com movimentos reconstrói posições e resumo em memória e não grava a migração. O resumo legado não é tratado como atual.
- ReadCompleteAsync usa transação de leitura, verifica a versão do controle entre páginas e recusa titular divergente e documentos rejeitados por coleção. As cinco coleções são percorridas até o fim. O identificador interno da leitura combina caminhos e versões dos documentos e é excluído do JSON. Antes de publicar, uma nova transação compara titular, revisão e conjunto de versões. Mudanças de perfil também podem exigir nova tentativa. O cálculo com provedores externos fica fora do callback de gravação.
- Inclusão, exclusão, importação, atualização de avaliação e reconcile usam CommitAsync. Movimento, posições, remoção das posições obsoletas, resumo e revisão são confirmados juntos. Se o cálculo falhar antes do commit, a exclusão também não é publicada. Resumo e controle devem ter mesma revisão e horário de gravação. Contagem ou modificação posterior de movimentos e posições por cliente antigo invalida a projeção mesmo se o cliente não gravar o contador.
- O reset valida novamente a leitura do backup, preserva perfil, alertas, contador e documentos desconhecidos de consolidated. Remove apenas os grupos previstos e summary. O teste confirmou o backup antes da carteira vazia. A proteção não equivale a backup durável, restauração homologada ou idempotência após perda de conexão. Esses assuntos continuam nas changes seguintes.
- GET, exportação e reset recusam projeção pendente. HTTP 409 com code portfolio_conflict em conflito de cobertura. Exemplo de cobertura confirmada após a conciliação da massa de 5.001 registros.

```json
{"revision":18,"projectionRevision":18,"transactionCount":5001,"assetCount":1,"rejected":0,"complete":true,"status":"current"}
```

- Flutter aceita respostas anteriores sem coverage para compatibilidade. Quando presente, verifica contagens, completude, rejeições, estado e revisão corrente. O acesso Firestore alternativo aguarda ativos, movimentos e produtos e sinaliza erro se qualquer consulta exceder o teto. Os listeners continuam independentes e não substituem a leitura integral transacional.
- Web detecta excesso em cinco grupos, não converte erro de leitura de ajustes em lista vazia, consulta subcoleções mesmo se o perfil faltar e aplica listas vazias confirmadas na hidratação. A migração excedente falha antes de criar o lote, sem slice silencioso. Não foram alterados os direitos de acesso do Firestore.
- OpenAPI Flutter e contrato Firestore atualizados. Verificador integrado e referência Web regenerados. O inventário público de 41 operações e as 65 rotas .NET permanecem iguais. O documento gerado pela API não descreve integralmente as respostas de Minimal APIs. O YAML Web continua próprio do servidor Node. Sem mudança de aliases, da base de produção ou do Design System.

## Execução e resultados

| Verificação | Resultado |
|---|---|
| dotnet build CompreiNoTopo.sln -c Release --no-restore | Zero erros. Permanecem NU1510 e NU1903 do Microsoft.OpenApi 2.0.0 já registrados na 01 |
| dotnet test CompreiNoTopo.sln -c Release --no-build | 99 aprovados. LocalFirestoreOnly retorna sem acessar serviços quando COVERAGE_REPORT está ausente |
| PortfolioCoverageTests com emulador explicitamente habilitado | 7/7, incluindo o ensaio de integração. Não somar com a suíte anterior |
| flutter test --no-pub --dart-define=PHASE2_LIMITS=true | 1.451 aprovados |
| flutter analyze --no-pub | Sem problemas |
| Web npm run lint e node tools/contract-surface.cjs | Aprovados |
| Web node --experimental-strip-types --test tools/portfolio-coverage.test.mjs | 3/3 |
| App node --test tool/contracts/check.test.cjs | 5/5 e comparação offline e integrada aprovadas com a captura pública da 01 |
| OpenSpec e Git | Validação strict e revisão dos diffs dos arquivos envolvidos. Sem erros de whitespace nos diffs rastreados examinados |

Para repetir a integração, iniciar o emulador Firestore 1.19.8 em terminal separado com Java e usar apenas o endereço de loopback. O teste fixa o projeto demo-cnt-coverage, identificadores aleatórios e EmulatorOnly. Não usa ADC. Exemplo no repositório API.

```powershell
java -jar ../comprei-no-topo-app/build/firestore-emulator-1.19.8.jar --host 127.0.0.1 --port 18581
```

```powershell
$env:FIRESTORE_EMULATOR_HOST = '127.0.0.1:18581'
$env:COVERAGE_REPORT = Join-Path $PWD 'coverage.candidate.json'
try {
  dotnet test CompreiNoTopo.sln -c Release --no-restore --filter FullyQualifiedName~PortfolioCoverageTests
} finally {
  Remove-Item Env:FIRESTORE_EMULATOR_HOST,Env:COVERAGE_REPORT
}
```

O JAR local fica em build, fora do Git. SHA-256 9D43599ED6151199E8D604DC87FAC51218E49E5F3A48519B1AE560BBE5E3382D. O emulador foi encerrado após o ensaio.

## Reversão e restrições de entrega

A sombra compara o prefixo antigo com o livro integral. As 14 leituras legadas exercitam a ausência da projeção versionada. A proteção de completude é anterior ao uso do resumo e os testes recusam página parcial mesmo sem resumo. Em reversão, manter a leitura integral, checagem de versões, bloqueio de gravações incompletas e contador. Desativar o reaproveitamento do resumo e recalcular somente a partir de livro validado. Não reimplantar a versão que apaga além do backup. Não houve rollback ou implantação em produção.

Priorizar avaliação do custo antes de promover. GET continua integral para compatibilidade e a gravação revalida por nova leitura integral. Grandes transações ainda podem exceder limites de tamanho ou tempo do serviço e falhar. O emulador não homologa cotas de produção. Confirmar banco nomeado e permissões por ambiente, tratar operações recuperáveis, lotes e consultas paginadas de tela nas changes próprias. Não houve teste visual autenticado, aparelho, orçamento de produção ou execução da CI remota. Não foi introduzida nova interface ou serviço pago.
