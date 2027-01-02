# Esteira de CI e deploy

Para quem entrega código neste repositório ou em `comprei-no-topo-api`. Diz como a CI decide o que roda, como redesenhar as imagens de referência, como medir a esteira, o que fazer quando a `main` quebra e quais são os números de partida da mudança `esteira-rapida`.

## O que a CI roda em cada PR

O job `Changed Paths` lê os arquivos do PR e decide (`tool/ci/changed.cjs`):

| O PR altera | Roda |
|---|---|
| Só documentação | Verificadores Node. Termina em cerca de um minuto |
| Código, sem o módulo Android | Mais `flutter analyze`, os quatro grupos de teste, as imagens de referência, os contratos no Chrome e o build Web |
| O módulo Android ou o que ele consome | Tudo, com os testes Kotlin |

- **Documentação** é: `docs/`, `openspec/changes/`, `openspec/specs/`, `openspec/antigravity/`, `openspec/*.md`, `.agents/`, Markdown da raiz e o modelo de PR. `openspec/contracts/`, `tool/` e os workflows contam como código.
- **Android** é: `android/`, `pubspec.yaml`, `pubspec.lock`, `lib/app/home_widget_sync.dart`, `tool/design/widget_tokens.cjs`, `tool/analytics/`, o espelho do Maven e os workflows.
- A lista de arquivos vem da diferença entre o merge de teste do PR e a `main`, sem consulta à API. Na dúvida, roda tudo: fora de um PR, lista vazia ou erro ao ler a diferença. Na `main`, o deploy sempre roda tudo quando precisa verificar.
- O check obrigatório continua sendo `CI (Flutter Analyze & Test)`. Ele só aceita um job pulado quando o classificador o dispensou.

Para mudar as listas, edite `changed.cjs` e acrescente o caso em `changed.test.cjs`. Um arquivo que algum teste ou build lê nunca entra na lista de documentação.

## Grupos de teste

Os testes de unidade e de widget rodam em quatro grupos. `tool/ci/test-shards.cjs` divide os arquivos pela duração registrada em `tool/ci/test-timings.json`: do mais lento para o mais rápido, cada um vai para o grupo com a menor soma. Arquivo novo, sem tempo, recebe a mediana.

Dentro do grupo, os arquivos rodam agrupados: o modo `bundle` gera quatro arquivos de entrada (`test/.bundle_<grupo>_<parte>_test.dart`, fora do controle de versão), e cada um importa uma parte dos arquivos e chama o `main()` de cada arquivo num grupo com o caminho dele. O grupo compila quatro vezes, em vez de uma por arquivo.

O que muda para quem escreve teste:

- Os arquivos de uma parte rodam no mesmo processo, em fila. Estado global que um arquivo deixa para trás chega ao seguinte. O `GetIt` é limpo ao fim de cada arquivo pelo arquivo gerado; qualquer outro estado global é do teste limpar, com `tearDown` ou `addTearDown`.
- Arquivo que precisa de um processo só dele entra em `tool/ci/unbundled.txt`, com o motivo. Hoje são quatro: os dois que só têm testes de integração e os dois que só registram testes com dados privados no ambiente.
- O job final continua exigindo que todo arquivo de teste conste no relatório. Agrupado, o arquivo consta pelo grupo que leva o caminho dele.
- Para reproduzir localmente o que a CI roda: `node tool/ci/test-shards.cjs bundle 0 4 4` e passe ao `flutter test` os arquivos que ele listar.

```bash
node tool/ci/test-shards.cjs balance 4
```

mostra a soma prevista de cada grupo. Quando `measure.cjs` mostrar mais de 20% entre o grupo mais lento e o mais rápido, atualize os tempos com os relatórios de uma execução recente e abra um PR só com o JSON:

```bash
gh run download <execução> -p 'flutter-tests-*' -D build/tempos
node tool/ci/test-shards.cjs timings build/tempos/*/unit-*.json
```

O modo `timings` lê os dois formatos de relatório. No agrupado, o tempo de cada arquivo é a soma dos testes dele, sem a compilação.

## Imagens de referência

As imagens versionadas são as do Linux da CI. No Windows e no macOS a suavização de borda difere, e a comparação falha.

Quando uma tela muda de propósito, faça o push do código e peça o redesenho no ramo:

```bash
gh workflow run update-goldens.yml --ref <ramo do PR>
gh run watch <execução>
gh run download <execução> -n reference-images -D build/imagens
cp -r build/imagens/. .
git add test/golden web/share.png
```

O workflow `Update Reference Images` redesenha as imagens no Linux, em dois a três minutos, e entrega só as que mudaram, com o caminho que têm no repositório. Ele não grava nada: quem está no ramo confere cada imagem, faz o commit e o push. Sem artefato, nenhuma imagem mudou.

O workflow só tem permissão de leitura. A primeira versão gravava o commit com o token do workflow; na prova de 02/01/2027 esse commit deixou o PR bloqueado, com uma execução à espera de aprovação, e foi abandonada.

### Diagnóstico de 02/01/2027

As 20 falhas mais recentes de `Reference Images`, de 31/12/2026 a 02/01/2027:

| Causa | Falhas | Como apareceu |
|---|---|---|
| Imagem desenhada fora do Linux | 10 | A imagem entrou no ramo minutos antes e foi trocada pela da CI no push seguinte |
| Tela mudou e a imagem ficou para trás | 7 | A imagem era de dias antes ou de outro ramo; o texto ou o arranjo mudou, em cinco casos depois de juntar a `main` |
| Instável | 3 | `cnt_arranging_raio_x` falhou por 0,01% a 0,02% em três ramos que não tocavam nela: a história dependia do dia. Corrigida com data fixa |

As duas primeiras causas custavam uma execução inteira da CI para descobrir e outra para confirmar. O workflow acima troca a primeira por um redesenho de poucos minutos. Nenhuma tolerância foi aberta.

## Ensaio de compilação agrupada (onda 3)

Feito em 02/01/2027. `node tool/ci/test-shards.cjs bundle <grupo> 4 4` gera quatro arquivos de entrada por grupo, fora do controle de versão. Cada um importa uma parte dos arquivos de teste e chama o `main()` de cada arquivo dentro de um grupo com o caminho dele. Assim o grupo compila quatro vezes, em vez de uma por arquivo.

Dois ajustes saíram do ensaio na máquina de desenvolvimento:

- Um arquivo de entrada só não serve: os 127 arquivos compilaram em 31 s, mas rodaram em fila num processo e o grupo levou 388 s. Por isso as quatro partes.
- Um arquivo falhou por herdar o que outro registrou no `GetIt`, que é global. O arquivo gerado limpa o `GetIt` ao fim de cada arquivo de teste. Depois disso, nenhuma falha.

O teste de respiro (`test/widgetbook/respiro_cases.dart`, 671 casos) levava 200 s num arquivo só e segurava o grupo em que caía. Passou a rodar em quatro arquivos, com os mesmos casos, conferidos pelo nome: 85 s na máquina de desenvolvimento.

Resultado na CI, passo de teste, com o respiro já dividido:

| Medida | Um arquivo por vez | Agrupado |
|---|---|---|
| Falhas | 0 em 8 execuções | 0 em 22 execuções |
| Grupo 0 | 315 e 332 s | mediana de 244 s em 13 execuções, de 188 a 284 s |
| Quatro grupos na mesma execução, do mais rápido ao mais lento | 332 a 436 s | 181 a 301 s, três vezes cada |
| Quatro grupos na mesma execução, mediana | 385 s | 250 s |

- A compilação deixou de pesar: 20 a 27 s por grupo, contra cerca de 300 s.
- O que limita agora é o processador da máquina da CI: ela roda duas partes por vez, e pedir quatro processos não mudou o tempo do grupo 0 (mediana de 230 s com quatro, 236 s sem).
- A queda é de 31% no grupo mais lento e de 35% na mediana. O critério de aceite era 40%.

O titular decidiu adotar assim mesmo, em 02/01/2027: um terço a menos no caminho mais longo do PR, sem falha em 22 execuções. Os quatro grupos continuam: nenhum caiu abaixo de três minutos, que era a condição para reduzir o número.

## Medir

```bash
node tool/ci/measure.cjs
node tool/ci/measure.cjs --repo brunoborghi/comprei-no-topo-api
```

Precisa do `gh` autenticado. Opções: `--workflow` (padrão `ci-pr.yml`), `--limit` (execuções lidas, padrão 100), `--jobs` (quantas delas têm os jobs lidos, padrão 30) e `--json`.

O que sai:

- execuções por conclusão, com a duração média;
- duração da execução aprovada: mediana, percentil 90 e máximo;
- execuções por ramo, que mostra quantas vezes um PR rodou a CI;
- espera por máquina: início do job menos criação do job;
- duração por job, e a diferença entre o grupo mais lento e o mais rápido da mesma execução;
- jobs com falha.

A espera é contada a partir da criação do job, não da execução. O job final só é criado quando os outros terminam; contar a partir da execução daria a ele a duração da CI inteira como espera.

## Quando a `main` quebra

Depois de cada merge, o deploy confere se o código é idêntico ao que a CI do PR aprovou. Se não for, roda a CI inteira antes de publicar.

- Se essa verificação falha, nada é publicado e o job `alert` abre uma issue com o rótulo `main-quebrada`, o commit e o link da execução. Se já houver uma aberta, ele comenta nela.
- Quando a verificação de um merge posterior passa, o mesmo job fecha a issue.
- Execução cancelada não muda nada.

Com a issue aberta: abrir a execução, achar o job que falhou e corrigir num PR. Enquanto ela estiver aberta, a produção continua na última versão verificada.

O aviso só age na `main`. A lógica está em `tool/ci/main-alert.cjs`, com teste. Foi provada em 02/01/2027 num ramo descartável, nos dois sentidos.

## Linha de base de 02/01/2027

Antes de qualquer mudança da `esteira-rapida`. 200 execuções de `ci-pr.yml` por repositório, jobs lidos de 120.

### App

| Medida | Valor |
|---|---|
| Aprovadas, com falha, canceladas | 135, 23, 41 |
| Execução aprovada | mediana 533 s, percentil 90 682 s, máximo 806 s |
| Execuções por ramo | mediana 2, percentil 90 5, máximo 6 |
| Espera por máquina | mediana 3 s, percentil 90 21 s, máximo 321 s |
| Diferença entre os grupos de teste | 85% |

| Job | Mediana | Percentil 90 | Máximo |
|---|---|---|---|
| Unit & Widget Tests (cada grupo) | 357 s | 547 s | 731 s |
| Android Widget Tests | 274 s | 341 s | 427 s |
| Typed Responses & Chrome (depois da onda 2, com o build Web) | 112 s | 128 s | 169 s |
| Production Web Bundle (juntado ao job acima na onda 2) | 109 s | 122 s | 130 s |
| Reference Images | 97 s | 139 s | 214 s |
| Contracts & Analyze | 63 s | 72 s | 85 s |

Jobs com falha, fora o job final: Reference Images 17, Contracts & Analyze 3, Unit & Widget Tests 3, Android Widget Tests 1.

### API

| Medida | Valor |
|---|---|
| Aprovadas, com falha, canceladas | 167, 6, 27 |
| Execução aprovada | mediana 322 s, percentil 90 428 s, máximo 734 s |
| Execuções por ramo | mediana 2, percentil 90 4, máximo 5 |
| Espera por máquina | mediana 6 s, percentil 90 19 s, máximo 272 s |

| Job | Mediana | Percentil 90 | Máximo |
|---|---|---|---|
| Build, Format & Unit Tests | 290 s | 404 s | 700 s |
| Integrations (cada grupo) | 220 s | 285 s | 428 s |

### Leitura

- A fila de máquinas não é gargalo: a espera é de segundos. A assinatura de um plano com mais jobs simultâneos não encurtaria o PR hoje.
- No app, o tempo do PR é o do grupo de teste mais lento.
- As imagens de referência respondem pela maior parte das falhas do app.

Conferido em 2027-01-02.

## Prova da onda 2

Feita em 02/01/2027, depois do merge do PR 229. "Trabalho" é a soma dos jobs; "execução" é o tempo de relógio, com a espera por máquina.

### CI seletiva

| PR | Altera | O que rodou | Trabalho | Execução |
|---|---|---|---|---|
| 230 | só `docs/` | classificador 10 s, verificadores Node 16 s, job final 17 s. Análise, testes, imagens, builds e Android dispensados | 43 s | 89 s |
| 231 (descartado) | `docs/` e um arquivo de `lib/` | tudo, menos o job Android | 1.895 s | 612 s |
| 232 (descartado) | um arquivo de `android/` | tudo, com os testes Kotlin | 2.341 s | 758 s |

Antes da onda 2, o PR só de documentação rodava a suíte inteira: mediana de 533 s.

### Grupos de teste

| Execução | Grupos, do mais rápido ao mais lento | Diferença |
|---|---|---|
| Linha de base (120 execuções) | | 85% |
| PR 229, primeira | 357, 367, 453 e 476 s | 33% |
| PR 229, depois de juntar a `main` | 399, 404, 444 e 452 s | 13% |
| PR 231 | 371, 386, 392 e 405 s | 9% |
| PR 232 | 403, 431, 459 e 471 s | 17% |

### Imagens de referência

A primeira versão do workflow, que gravava o commit no ramo, redesenhou a imagem trocada em 159 s e recusou a `main`, mas deixou o PR 233 bloqueado para merge. A versão adotada, que entrega um artefato, foi provada num ramo descartável: 145 s, artefato com a única imagem que mudou, idêntica à da `main`.

### Merge atrás da `main`

Os PRs 220, 223 e 229 do app e o 172 da API foram integrados sem estar atualizados com a `main`. Em todos, o deploy registrou "o código do merge difere do PR", rodou a verificação inteira e só então publicou. No 220 e no 229 a verificação já usou o workflow novo, chamado pelo deploy, e rodou todos os jobs.

### Fila de máquinas

Com quatro PRs de prova abertos ao mesmo tempo e outras entregas em curso, a espera por máquina apareceu pela primeira vez: de 32 a 278 s por job nos PRs 231 e 232, e 118 s no job final de um PR da API. No PR 232 a execução levou 758 s para 471 s do job mais longo. A linha de base, medida com menos PRs simultâneos, tinha mediana de 3 s.

É o dado que faltava para a decisão sobre o plano pago (D2): a fila não pesa num PR sozinho, mas pesa quando várias sessões entregam ao mesmo tempo, que é como este projeto trabalha. O critério da proposta (espera acima de 60 s no percentil 90 depois da onda 2) deve ser medido com `measure.cjs` nos próximos dias de uso normal.

## Medição preliminar depois das ondas 2 e 3

De 02/01/2027, no mesmo dia das mudanças. São poucas execuções: serve de primeiro sinal, não de fecho. A medição que fecha a mudança (tarefas 4.1 e 4.2) é a de `measure.cjs` com as ondas na `main` há três dias.

| Medida | Linha de base | Meta | Primeiras execuções |
|---|---|---|---|
| App, PR de código, do push ao check final | mediana 533 s | 420 s ou menos | 368 s na única execução com a compilação agrupada; 483 a 757 s nas cinco anteriores, só com a onda 2 |
| App, PR só de documentação | igual ao de código | 60 s ou menos | 37, 53 e 89 s |
| App, diferença entre os grupos de teste | 85% | 20% ou menos | 9% a 17% com a onda 2; 40% na única execução agrupada (244 a 342 s) |
| API, PR só de documentação | igual ao de código | 60 s ou menos | 41 e 43 s |
| API, job de build e testes de unidade | mediana 290 s | 240 s ou menos | 251 e 349 s |
| Espera por máquina | percentil 90 de 21 s | 60 s ou menos | até 278 s com quatro PRs de prova abertos ao mesmo tempo; 2 a 59 s nas demais |

O que ainda não se sabe:

- se a diferença entre os grupos volta a 20% ou menos com os tempos refeitos pelos relatórios agrupados, que só entraram na última execução;
- se o job de unidade da API fica abaixo de 240 s sem a cobertura: as duas medidas divergem;
- quanto a fila pesa num dia normal, sem as provas desta mudança.

## GitHub Pro: o que muda para esta esteira

Lido em 02/01/2027 na página de planos da conta, que está no plano Free. O Pro custa 4 dólares por mês.

| Item da página | Free | Pro | Pesa aqui? |
|---|---|---|---|
| Minutos de Actions | 2.000 por mês | 3.000 por mês | Não, enquanto os repositórios forem públicos: neles os minutos são gratuitos nos dois planos |
| Regras de repositório, donos de código, Pages, revisores e lembretes | só em repositório público | também em privado | Só se os repositórios virarem privados |
| Packages | 500 MB | 2 GB | Não usamos |
| Codespaces | sem cota | 180 horas de núcleo e 20 GB | Não usamos |

A página não cita o limite de jobs simultâneos, que é o que pesa na fila. Pela documentação do Actions conferida no mesmo dia, são 20 no Free e 40 no Pro.

- Um PR de código do app usa até nove jobs. Dois PRs ao mesmo tempo cabem em 20; do terceiro em diante, há fila.
- Na prova da onda 2, com quatro PRs abertos ao mesmo tempo e outras entregas em curso, a espera chegou a 278 s por job, e uma execução levou 758 s para 471 s do job mais longo.
- O ganho do Pro é esse: com 40 jobs, quatro PRs de código simultâneos cabem sem fila. Num PR sozinho, não muda nada.

Se os repositórios virarem privados (decisão em aberto na `revisao-geral`), a conta muda: o `protect-main` e o site da documentação passam a exigir o Pro, e os minutos deixam de ser gratuitos. Uma execução de código do app soma de 32 a 39 minutos de jobs; 3.000 minutos dariam para menos de cem execuções por mês, e a linha de base mostra duzentas em poucos dias.

Conferido em 2027-01-02.
