# Homologação integrada · RC23.1 · 24/12/2026

**Atualização posterior da 05** · [Recuperação segmentada](segmentos.md) substitui o bloqueio anterior de 20 mil e atualiza as instruções de reversão. Preservar transferências ativas até a conclusão.

**Atualização de 24/12/2026** · [Rodada P0](rodada-p0.md) · Fluxo da mesma carteira validado localmente nos cinco estágios. O histórico abaixo registra a execução anterior.

**Decisão de liberação retida.** [Matriz única](matriz.md) · [108 escopos iniciais](aceite-inicial.csv) · [72 ambientes](plataformas.csv) · [Custos](custos.md) · [Reversão](reversao.md)

Versão local com alterações de trabalho sobre API 5407c46, Flutter f13e7c0 e Web 99404cd. Os hashes identificam as bases, não um artefato publicado. Sem deploy, intervenção em carteira real, fonte paga ou mudança de esquema. Nenhuma change arquivada.

## Ordem e decisão

1. P0, 01–08. Medir custo e isolamento, conferir leitura integral, recibos sob falha, recuperação de backup e lote, permissões e contenção fiscal antes de promover qualquer dependente.
2. P1, 09–20 incluindo 14a–e. Conferir identidade, fontes, direitos, extrato e precificação antes de rentabilidade, informes e consumidores. Validar conteúdo, atualidade e conta conforme dependências da matriz.
3. P2, 21–22. Reconciliar séries, cenários e premissas. Repetir as verificações transversais da 23 na versão congelada. Reabrir consumidores de qualquer origem retificada.

A matriz reproduz os itens desmarcados das 27 origens e os das cinco fases de UX, incluindo subtarefas. Os critérios por produto cobrem também ressalvas de entregas com checklist fechado. 108 é o cruzamento inicial de 27 produtos com quatro superfícies. As 72 variantes visuais detalham três clientes, três perfis, quatro larguras e dois temas. Validar aplicabilidade antes da execução. Nenhuma variante autenticada ou física foi atestada nesta rodada. Não somar as tabelas como incidentes.

## Evidência local e limites

| Ambiente e escopo | Resultado observado | Pendência para liberação |
|---|---|---|
| API .NET 10 Release | Build e 245/245 após correção. Testes condicionais retornam sem executar com flags desligadas. | Alertas NU1510 e NU1903 em Microsoft.OpenApi 2.0.0 merecem triagem antes da promoção. |
| Firestore local, 02 e 04 | 2/2 na seleção de cobertura e concorrência. 14 massas de 0 a 20 mil, nenhuma rejeição. Maior com 81 páginas, 80 verificações de revisão, R$ 200.990, 7.712.366 bytes, 9.707,16 ms. | Medir índices, latência e cobrança reais. O recorte legado em R$ 50 mil não representa o saldo. |
| Firestore local, 05 | 4/4 incluindo recuperação HTTP. RestoreAsync em 25,98 ms para 401, 100,76 ms para 850 e 321,56 ms para 5.001. | Uma observação por massa. Retenção e recuperação remota pendentes. |
| Importação e fontes | 1/1 ImportRecoveryHttp e 18/18 na seleção administrativa e séries oficiais com emulador habilitado. | Seleções incluem testes unitários. Não somar as 25 reexecuções aos 245 nem inferir disponibilidade externa. |
| API → Flutter → CSV, 02/04/12 | Duas compras SYN3, uma em 01/01 e outra em 03/02/2025. R$ 10 cada, quantidade final 2, investido R$ 20, revisão 19. LedgerQuery e CSV concordam. | HTTP em host de teste com repositório simulado. Flutter consome a captura via Dio. Backup usa outra massa. Ainda falta o mesmo livro nos cinco estágios. |
| Flutter | 1.518 testes passaram com captura habilitada. Análise com dois avisos informativos anteriores em portfolio_api_datasource.dart linha 114 e investor_history_replay_test.dart linha 147. | Não certifica Flutter Web autenticado ou dispositivo nativo. |
| Web React | TypeScript, build e 18/18 testes. Vite alertou sobre configuração e tamanho do bundle. | Navegação autenticada e comportamento em falha pendentes. |
| Contratos | 75 rotas .NET, 41 operações públicas e 24 rotas Node. 5/5 testes do verificador. Captura runtime sem diferença salvo normalização de fim de linha. | OpenAPI público da 01 congelado. Repetir contra a publicação candidata. |
| Controles da 23 | 10/10 em Node, incluindo captura, isolamento de escopo, divergência, custo e validação independente ausente. OpenSpec estrito em 28/28. | Decisão local por evidência declarada, sem conexão automática ao deploy. |

## Falha reproduzida e correção

O teste de 5.001 encerrava após rejeitar uma contagem de 5.000. Ao prosseguir, o manifesto corrigido indicava 400 itens, porém a parte 000001 já existia. A transação de retomada falhou com AlreadyExists. FirestorePortfolioBackup agora confronta todas as contagens com a leitura de origem antes de gravar outra parte. O teste verifica que resta uma única parte após a rejeição, prossegue até restaurar, repete a operação e confere revisão dos retornos, época, quantidade, total, perfil e isolamento. A proteção é preventiva. Uma cópia previamente inconsistente exige diagnóstico isolado, sem exclusão automática.

Em ConfirmedOperationSurvivesProjectionFailure a operação avançou de 17 para 18. Com projeção em 17 a consulta recusou o livro. A pausa retornou 503 para nova tentativa e manteve o recibo disponível. Após normalização o replay devolveu o mesmo recibo e manteve uma transação. O contrato anterior foi simulado pela superfície de leitura preservada. Não houve troca de binário.

A única alteração funcional foi interna à persistência. DTOs, rotas, aliases, leitores, exemplos, código gerado e telas permanecem iguais. A validação antecipou uma rejeição já prevista no contrato.

## Oráculo e impedimentos

[Oráculo sintético](oraculo.json) independente do cálculo. O informe mensal contém quantidade acumulada, compras em centavos e proventos em centavos. Zero conhecido em janeiro e ausência em fevereiro são distintos. Tolerância zero em centavos finais, quantidade, datas, revisão, titular e contagens. Não certificar índices sem janela, unidade, metodologia e margem definidas previamente. O replay interrompido em memória e a retificação de 50 para 55 centavos exercitam a regra de aceite. Não substituem migração remota ou informe fiscal real.

Na massa integral simulada de 20 mil, o payload cresceu 120.428 bytes. O p95 sem resumo piorou 32,7% e com resumo caiu 45,0%. Repetir em processo isolado com instrumentação de serialização e reconstrução. Coletar leituras cobradas, chamadas, bytes HTTP, acertos sobre consultas elegíveis e custo mensal por domínio. Custo desconhecido impede aceite. Nenhuma despesa nova autorizada pela execução.

A [14e](../2026-12-29-stage-2-14-portfolio-returns/publicacao.md) permanece suspensa. Referência anterior de 1.682 movimentos, 980 de 1.259 pagamentos compatíveis e 279 pendentes. Os 321 casos de revisão são outro recorte. Permanecem 81 lacunas iniciais de proventos e uma de fechamento, quatro baixas em três RDBs, fração de IRDM11 e conversões. Sem nova conciliação ou ajuste do motor. Em 08/15 exigir informes e revisão independente por exercício, incluindo os casos de DARF de renda fixa e quantidade de CDB. Estimativas gerenciais ficam fora da apuração.

## Reprodução

No PowerShell a partir da API, com dependências disponíveis e pasta build do app criada, usar apenas massa sintética.

~~~powershell
$app = (Resolve-Path ../comprei-no-topo-app).Path
$env:ACCEPTANCE_23 = "$app/build/23-http.json"
$env:CONTRACT_CAPTURE = "$app/build/23-runtime.json"
$env:PORTFOLIO_BASELINE = "$app/build/23-benchmark.json"
dotnet build CompreiNoTopo.sln -c Release --no-restore
dotnet test CompreiNoTopo.sln -c Release --no-build
Set-Location $app
$d = 'openspec/changes/archive/2026-12-29-stage-2-23-acceptance'
flutter analyze --no-pub
flutter test --no-pub --dart-define=ACCEPTANCE_23=true --dart-define=PHASE2_LIMITS=true
node tool/contracts/check.cjs --check build/stage01-public.json
node --test tool/contracts/check.test.cjs
node --test "$d/aceite.test.cjs"
node "$d/gerar.cjs" --check
openspec validate stage-2-23-acceptance --strict
~~~

Para Firestore, executar um emulador limpo 1.19.8 por seleção, somente em loopback. Definir FIRESTORE_EMULATOR_HOST com 127.0.0.1 e porta, uma flag por processo em 1 e demais desligadas. Rodar dotnet test em Release com --no-build --filter e saída detalhada. Usar TEST_OPERATIONS com LocalFirestoreOnly ou LocalEmulatorConcurrentCommitAndRestart e COVERAGE_REPORT em build/23-coverage.json, TEST_BACKUP com BackupAndRecovery ou ResetHttpRecovery, TEST_IMPORT com ImportRecoveryHttp e TEST_DIVIDENDS com AdminDividendReconciliationTests ou OfficialSeriesTests. Na Web executar npm run lint, npm run build e node --test tools/*.test.*. Manter captura HTTP e logs fora do controle de versão.

## Atualização da matriz

Editar dominios.txt para critérios e contenção. Atualizar tarefas na origem somente com evidência específica. Rodar gerar.cjs sem --check para regenerar os arquivos iniciais. Guardar resultados em arquivo separado por versão. A opção --check compara os artefatos com as fontes e valida os totais da massa.

Executar node aceite.cjs arquivo.json com lista de objetos contendo escopo e prova conforme [testes](aceite.test.cjs). Repetir produto, versao, plataforma e variante em ambos. Identificar perfil, tema, dimensão e dispositivo na variante. Impedido indica evidência ou dependência ausente. Bloqueado indica violação ou reprovação. Executado aguarda decisão. Aprovado exige controles completos e responsável. O comando retorna código 1 para qualquer linha sem aprovação. Avalia apenas linhas fornecidas. Conferir também cobertura da matriz, autenticidade dos anexos, dependências e justificativas de inaplicabilidade antes de qualquer promoção.
