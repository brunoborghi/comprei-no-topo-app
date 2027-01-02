# Desenho: Esteira rápida

## 1. Metas

Medidas pelo `tool/ci/measure.cjs` nas 100 execuções mais recentes de `ci-pr.yml`, três dias depois da onda 2.

| Medida | Hoje (app) | Meta |
|---|---|---|
| Do push ao check final, PR de código, mediana | 533 s (cerca de 9 min) | 7 min ou menos |
| Do push ao check final, PR só de documentação | igual ao de código | 1 min ou menos |
| Espera por máquina, percentil 90 | 21 s | continuar em 60 s ou menos |
| Diferença entre o grupo de teste mais lento e o mais rápido | 85% | 20% ou menos |
| Execuções causadas por atualização de ramo | a maioria | nenhuma exigida |

Para a API: job `Build, Format & Unit Tests` em 4 min ou menos (hoje 290 s na mediana e 404 s no percentil 90) e PR só de documentação em 1 min ou menos.

A fila não é gargalo hoje. Se a espera passar de 60 s no percentil 90 depois da onda 2, o fecho leva a assinatura do GitHub Pro ao titular (D2).

## 2. Merge sem ramo atualizado

Hoje, nos dois repositórios, o ruleset `protect-main` (id `30042381` no app) tem `strict_required_status_checks_policy: true`.

A mudança é só esse campo, para `false`. O resto do ruleset fica igual.

O que segura a `main`:

- `tool/ci/reuse-verification.cjs` (e `tools/ci/reuse-verification.cjs` na API) não muda. Ele já exige que o PR contivesse a `main` anterior (`behind_by === 0`) e que a árvore do merge seja a da ponta do PR. Quando o PR entra atrás da `main`, ele responde "não" e o deploy roda `ci-pr.yml` inteiro antes de publicar.
- Consequência aceita: o deploy de um PR que entrou atrás da `main` passa de 2 a 3 min para o tempo de uma CI completa mais o build.
- Em rajada de merges, o app verifica só a ponta (`cancel-in-progress: true` em `deploy-web-render.yml`). Na API, `cancel-in-progress: false` mantém um em execução e um pendente.

### Aviso de `main` quebrada

Um job novo no fim de cada workflow de deploy, com `if: always()` e `permissions: issues: write`:

- `verify` terminou em `failure`: procura issue aberta com o rótulo `main-quebrada`. Se não houver, cria uma com o link da execução e o SHA. Se houver, comenta.
- `verify` terminou em `success` ou foi dispensada: fecha a issue aberta, se houver.

Usa `gh issue`, que já vem na máquina. Sem action nova.

## 3. CI seletiva por caminho

### Classificador

`tool/ci/changed.cjs` recebe a lista de arquivos alterados (`git diff --name-only <base>...<head>`) e grava duas saídas: `code` e `android`.

- `code=false` só quando **todos** os arquivos alterados casam com a lista de documentação. Qualquer arquivo fora dela, ou erro ao calcular a diferença, dá `code=true`.
- Lista de documentação do app: `docs/**`, `openspec/changes/**`, `openspec/specs/**`, `openspec/antigravity/**`, `openspec/*.md`, `.agents/**`, `*.md` na raiz, `.github/pull_request_template.md`.
- Ficam de fora da lista, de propósito: `openspec/contracts/**` (os testes e os verificadores leem), `tool/**`, `.github/workflows/**`.
- `android=true` quando muda algo em `android/**`, `pubspec.yaml`, `pubspec.lock`, `lib/app/home_widget_sync.dart`, `tool/design/widget_tokens.cjs`, `tool/ci/central-mirror.init.gradle.kts`, `tool/analytics/**` (gera as constantes Kotlin) ou `.github/workflows/**`.
- Em `workflow_call` e `push` (a verificação da `main`), as duas saídas são `true`.

Um classificador próprio, com teste, em vez de uma action de terceiros: o repositório já testa os scripts de CI com `node --test`, e a regra "na dúvida, tudo" fica explícita.

`tool/ci/changed.test.cjs` cobre: só documentação; documentação mais um arquivo de `lib/`; `openspec/contracts/`; workflow alterado; lista vazia; arquivo renomeado de `docs/` para `lib/`.

### Jobs do app depois da mudança

| Job | Roda quando | Observação |
|---|---|---|
| `changes` | sempre | roda o classificador; menos de 15 s |
| `static` | sempre | os verificadores Node rodam sempre; `flutter analyze` só com `code` |
| `unit` (4 grupos) | `code` | balanceados (seção 4) |
| `golden` | `code` | sem mudança |
| `integration` | `code` | recebe o passo `flutter build web --release --no-pub` do job `web`, que deixa de existir |
| `android` | `android` | sem mudança |
| `ci` | sempre | ver abaixo |

O job final `ci` hoje exige `success` de todos. Passa a aceitar `skipped` **só** nos jobs que o classificador dispensou: lê as saídas de `changes` e compara com o resultado de cada job. Um job que deveria ter rodado e foi pulado falha o check. O passo "Require the complete suite" roda só com `code=true`.

`static` em PR de documentação não instala o Flutter: o passo de instalação e os seguintes ganham `if: needs.changes.outputs.code == 'true'`.

### API

A mudança de mesmo nome na API aplica a mesma regra, com o classificador copiado para `tools/ci/changed.cjs` e a lista de documentação da API.

## 4. Grupos de teste balanceados

`tool/ci/test-shards.cjs` hoje: `files.filter((_, i) => i % total === index)`.

Passa a:

1. Ler `tool/ci/test-timings.json`: `{ "test/caminho_test.dart": segundos }`.
2. Arquivo sem tempo recebe a mediana dos tempos conhecidos.
3. Ordenar do mais lento para o mais rápido e pôr cada arquivo no grupo com a menor soma. Desempate pelo nome, para o resultado ser o mesmo em toda máquina.

O modo `check` não muda: todo arquivo de teste precisa constar em algum relatório.

Modo novo `timings <relatórios...>`: lê os relatórios JSON do `flutter test` (eventos `suite`, `testStart` e `testDone`) e grava `test-timings.json` com a soma por arquivo, mais o tempo de carga da suíte. Os relatórios já saem no artefato `flutter-tests-<sha>`.

Atualização (T6): quando `measure.cjs` mostrar mais de 20% entre o grupo mais lento e o mais rápido, baixar o artefato de uma execução recente da `main`, rodar `timings` e abrir um PR só com o JSON.

Soma dos quatro grupos hoje: cerca de 1.570 s. Balanceado, cada um fica perto de 390 s, contra 480 a 630 s do mais lento.

## 5. Imagens de referência

Primeiro o diagnóstico: classificar as 20 falhas mais recentes de `Reference Images` em (a) tela mudou e a imagem não foi atualizada, (b) imagem gerada fora do Linux e (c) instável. O resultado vai para `docs/guias/esteira.md`.

Workflow `update-goldens.yml`, `workflow_dispatch` com a entrada `branch`:

- `permissions: contents: write`.
- Recusa `main` e `deploy/web`.
- Faz checkout do ramo, roda `flutter test --update-goldens --tags golden test/golden`, e grava um commit `test(golden): imagens redesenhadas no CI` só com `test/golden/**`, se houver diferença.
- As imagens aparecem no diff do PR, onde continuam sendo revistas uma a uma.

Revisto na prova (02/01/2027). A versão acima foi implementada e provada: redesenhou a imagem em 159 s, gravou o commit, pediu a CI do ramo e recusou a `main`. Mas o PR ficou bloqueado para merge com o check obrigatório aprovado: o commit feito com o token do workflow criou uma execução de PR à espera de aprovação, e o ruleset pede aprovação extra para mudança sem autoria atribuída.

O desenho adotado não grava no repositório:

- `workflow_dispatch` sem entrada, disparado no próprio ramo (`--ref`). `permissions: contents: read`.
- Redesenha e entrega no artefato `reference-images` só as imagens que mudaram, com o caminho do repositório. Inclui `web/share.png`, que um dos testes grava fora de `test/golden/`.
- Quem está no ramo baixa, confere, faz o commit e o push. A CI do PR roda como em qualquer push.
- `reuse-verification.cjs` voltou ao que era antes da onda 2.

O ganho em relação ao fluxo antigo continua: as imagens do Linux saem em dois a três minutos, sem esperar uma execução inteira da CI falhar para obtê-las no artefato `golden-diff`.

Se o diagnóstico mostrar (c), a causa é corrigida no teste. Nenhuma tolerância é aberta.

## 6. Compilação agrupada (ensaio)

A compilação de cada arquivo de teste domina o tempo do `flutter test` (comentário em `ci-pr.yml`). A prática conhecida é gerar um arquivo de entrada por grupo, que importa os arquivos do grupo e chama o `main()` de cada um dentro de um `group()`. É o que o `very_good test --optimization` faz.

Ensaio num grupo só, num ramo:

- `tool/ci/test-shards.cjs bundle <índice> <total>` gera `test/.bundle_<índice>_test.dart`, fora do controle de versão.
- O relatório passa a nomear o arquivo agrupado. O modo `check` compara com a lista de arquivos que o grupo importou.
- Arquivos que dependem de estado global próprio ficam fora do agrupamento e rodam como hoje. A lista fica em `tool/ci/unbundled.txt`, com o motivo de cada um.

Critério de aceite: o grupo cai 40% ou mais, e cinco execuções seguidas passam sem falha nova. Se não passar, o ensaio é descartado e o resultado fica registrado em `docs/guias/esteira.md`.

Resultado (02/01/2027): 22 execuções sem falha e queda de 31% a 35%. O titular decidiu adotar abaixo do critério. O que mudou em relação ao desenho acima: cada grupo gera quatro arquivos de entrada, não um, porque um só roda os testes em fila; o arquivo gerado limpa o `GetIt` ao fim de cada arquivo de teste; e o relatório identifica o arquivo pelo grupo de primeiro nível, sem lista à parte.

## 7. Medidor

`tool/ci/measure.cjs [--repo dono/nome] [--workflow ci-pr.yml] [--limit 100]`, com `gh api`:

- execuções por conclusão e duração média;
- mediana e percentil 90 do push ao fim;
- espera por máquina (início do job menos criação da execução), mediana, percentil 90 e máximo;
- duração por job, e a diferença entre os grupos de teste;
- jobs que mais falham;
- execuções por PR.

Saída em texto e, com `--json`, em JSON. A linha de base de 01/01/2027 e cada medição nova ficam em `docs/guias/esteira.md`.

## 8. Divisão em repositórios (D3)

Avaliado e recusado, com o motivo:

| Opção | Ganho | Custo | Decisão |
|---|---|---|---|
| Manter dois, CI seletiva | O que a divisão daria: rodar só o que o caminho exige | Um classificador com teste | Adotada |
| Pacotes dentro do app (pub workspaces) | Teste só do pacote afetado | Reescrever imports em 965 arquivos e os verificadores de arquitetura | Recusada |
| Terceiro repositório de docs | PR de plano fora da fila | Spec e código deixam de andar no mesmo PR; a CI seletiva já tira esses PRs da fila | Recusada |
| Um repositório só | Mudança de contrato num PR | Fila única, migração grande | Recusada |

## 9. Paralelo

- Onda 1: sozinha. Toca workflows de deploy e a configuração.
- Onda 2: app e API em paralelo (repositórios diferentes). No app, uma sessão só: tudo passa por `ci-pr.yml`.
- Onda 3: sozinha, depois da 2. Toca `test-shards.cjs` e `ci-pr.yml`.
- Onda 4: sozinha.

Enquanto a onda 2 do app está aberta, nenhuma outra mudança edita `.github/workflows/ci-pr.yml`.
