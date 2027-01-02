# Verificadores

Para quem viu um verificador falhar ou quer saber o que a CI garante. Ao fim, você sabe o que cada um cobre e como atualizar o inventário dele.

Rode da raiz do repositório, com Node 22 e Flutter 3.50.3. Os marcados com **¹** precisam do `js-yaml` no `NODE_PATH`: ver [Primeiro dia](../comecar/primeiro-dia.md#4-rode-os-verificadores). O que roda em cada PR está em [esteira](../guias/esteira.md#o-que-a-ci-roda-em-cada-pr).

**Inventário** é a lista do que já existia quando a regra entrou. Ele só diminui: ao tirar um item, atualize o arquivo; ao acrescentar, o verificador falha e a correção é no código.

## Em todo PR

Job `Contracts & Analyze`. Rodam também em PR só de documentação.

| O que roda | O que garante | Como atualizar |
|---|---|---|
| `node tool/architecture/check.cjs` **¹** | As fronteiras entre `app`, `core` e funcionalidades, sem ciclo; SDK só nos adaptadores; banco nomeado; livro financeiro só pela API; repositório de domínio devolve `Result`; captura da API com o hash revisto | `tool/architecture/baseline.json`, hoje vazio. `--candidate` só mostra a lista atual. O hash é `runtime.sha256` |
| `node tool/contracts/check.cjs` **¹** | `openapi.yaml` e `firestore-contract.json` de acordo com a captura da API e com os clientes do app; o que foi publicado não muda sem aprovação | `tool/contracts/exceptions.json`, com dono, prazo e saída. Ver [o roteiro](../../tool/contracts/README.md#revisão-conjunta) |
| `node tool/design/literals_check.cjs` | Nenhuma cor, letra, canto, espaço, opacidade ou duração escrita à mão fora do tema | `literals-baseline.json`, com `--update` |
| `node tool/design/material_check.cjs` | Controle do Material com equivalente `Cnt*` não ganha uso novo | `material-baseline.json`, com `--update` |
| `node tool/design/catalog_check.cjs` | Todo componente `Cnt*` público tem história e imagem nos dois temas, e toda imagem tem história | Sem inventário. Exceção entra no próprio arquivo, com o motivo |
| `node tool/design/widget_tokens.cjs` | Cores e medidas do widget Android iguais às do contrato visual | `--update` regrava os arquivos do Android |
| `node tool/analytics/generate.cjs` | O código da medição igual ao que o catálogo de eventos gera | `--update` regrava |
| `node tool/analytics/check.cjs` | As regras V1 a V12: limites e nomes do GA4, nenhum parâmetro proibido, telas e Blocs com decisão, seção "Medição" em toda proposta, coleta só nos builds de produção | `tool/analytics/coverage.json` e `baseline.json`. `--console` lista o que falta registrar no GA4 |
| `node tool/docs/links_check.cjs` | Link relativo e âncora existem em `docs/`, `README.md`, `AGENTS.md` e `.agents/`; `produto/` e `ajuda/` não citam código | Sem inventário |

Os próprios verificadores têm teste, no mesmo job:

| Teste | O que prova |
|---|---|
| `node --test tool/analytics/check.test.cjs` | As regras da medição |
| `node --test tool/contracts/check.test.cjs` | A comparação de contratos |
| `node --test tool/docs/links_check.test.cjs tool/docs/site_stage.test.cjs` | Os links e a montagem do site |
| `node --test tool/ci/changed.test.cjs tool/ci/test-shards.test.cjs tool/ci/measure.test.cjs tool/ci/main-alert.test.cjs tool/ci/reuse-verification.test.cjs` | As decisões da esteira |

## Em PR com código

| O que roda | Job | O que garante | Como atualizar |
|---|---|---|---|
| `flutter analyze` | `Contracts & Analyze` | Análise estática sem aviso | Corrija o código. As regras estão em `analysis_options.yaml` |
| `flutter test`, em quatro grupos | `Unit & Widget Tests` | A suíte de unidade e de widget | Ver [Testar](../guias/testar.md) |
| `flutter test --tags golden` | `Reference Images` | O desenho dos componentes, sem tolerância | [Atualizar as imagens](../guias/imagens-de-referencia.md) |
| `flutter test --tags integration` | `Typed Responses, Chrome & Web Bundle` | Os modelos do app leem as respostas sintéticas da API | Fixtures em `test/fixtures` |
| `flutter test --platform chrome` | o mesmo | Gráfico, soltar arquivo, resposta lenta e chave de acesso num navegador | O teste |
| `node tool/charts/tv_chart_check.cjs` | o mesmo | O gráfico de velas num Chrome de verdade. `--shots <pasta>` grava imagens | O próprio arquivo |
| `flutter build web --release` | o mesmo | O pacote Web compila | |
| `./gradlew :app:testDebugUnitTest` | `Android Widget Tests` | O widget da tela inicial. Só roda se o módulo Android muda | Imagens em `android/app/src/test/golden` |

Dois testes da suíte guardam o contrato visual:

| Teste | O que garante | Como atualizar |
|---|---|---|
| `test/core/theme/design_tokens_publication_test.dart` | `design-tokens.json` igual ao tema | `flutter test tool/design/publish_tokens.dart` |
| `test/tool/palette_check_test.dart` | Contraste e distância entre as cores de dados. As regras estão em `lib/widgetbook/palette_math.dart`; `tool/design/palette_check.dart` é o acesso por `tool/` | Ajuste a paleta |

## O check obrigatório

O job `CI (Flutter Analyze & Test)` junta os outros:

| O que roda | O que garante |
|---|---|
| `node tool/ci/changed.cjs` | No job `Changed Paths`, no começo, decide o que o PR precisa rodar |
| `node tool/ci/changed.cjs gate` | Cada job rodou com sucesso ou foi dispensado de propósito |
| `node tool/contracts/check-reports.cjs` | Nenhum teste falhou, foi pulado ou faltou nos relatórios |
| `node tool/ci/test-shards.cjs check` | Todo arquivo de teste consta num relatório. `tool/ci/unbundled.txt` lista os que rodam sozinhos |

## No deploy e no site

| O que roda | Onde | O que faz |
|---|---|---|
| `node tool/ci/reuse-verification.cjs` | Deploy da Web e APK | Dispensa a repetição da CI quando o PR aprovou exatamente este código |
| `node tool/ci/main-alert.cjs` | Deploy da Web | Abre, comenta e fecha a issue `main-quebrada` |
| `node tool/docs/site_stage.cjs` | `docs-site.yml` | Monta as páginas do site. A geração em modo estrito falha com link quebrado |
| OpenSSF Scorecard | `scorecard.yml`, toda segunda e à mão | Práticas de segurança do repositório. O resultado vai só para a aba Security |

O Dependabot, em `.github/dependabot.yml`, abre os PRs de atualização toda segunda.

## À mão

Nada aqui bloqueia um PR.

| O que roda | Para quê |
|---|---|
| `node tool/ci/measure.cjs` | Medir a CI. Ver [esteira](../guias/esteira.md#medir) |
| `node tool/ci/test-shards.cjs` com `list`, `bundle`, `balance` ou `timings` | Ver e reproduzir os grupos de teste |
| `node tool/review/metrics.cjs` | Tamanho do código de `lib/`. Só mede |
| `tool/review/strict_analysis_options.yaml` | Análise mais estrita, para a revisão geral |
| `node tool/parity/compare.cjs <nossa> <referência>` | Comparar a rentabilidade com outra fonte. As entradas são locais e ignoradas pelo Git. O teste, `compare.test.cjs`, não está na CI |
| `flutter test tool/e06/tab_a_test.dart tool/e06/tab_b_test.dart` | Ensaio de duas abas atualizando ao mesmo tempo. Ver [leituras da carteira](../arquitetura/leituras-da-carteira.md) |
| `tool/carbon_review.dart` | Prancha de revisão do catálogo, depois de `carbon_matrix_test` com `CAPTURE_CATALOG=true` |
| `tool/ux_sim/` | [Simulação](../guias/rodar.md#simulação) do app com dados fictícios |
| `tool/market14/*.py` | Coleta e conferência de dados oficiais de mercado, de uma etapa encerrada. Os testes são os `test_*.py` da pasta |

`tool/ci/central-mirror.init.gradle.kts` não verifica nada: faz o teste do Android baixar as bibliotecas de um espelho.

Conferido em 2027-01-02.
