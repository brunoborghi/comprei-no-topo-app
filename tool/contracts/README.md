# Contrato do Flutter · E06

Na [leitura conjunta da carteira](../../docs/arquitetura/leituras-da-carteira.md) a API pode entregar a evidência gerencial na própria resposta. A captura da E06 classifica 86 rotas e inclui as consultas de resumo e posições com o mesmo escopo de investidor da carteira. A abertura aceita os parâmetros opcionais `includeIncomeEvidence`, `returnsRevision` e `useProjection`. As duas respostas adicionais possíveis são `incomeEvidence` e `incomeEvidenceUnavailable`, mutuamente exclusivas.

O [extrato da E06](../../docs/arquitetura/leituras-da-carteira.md#extrato-paginado) preserva o contrato HTTP. O índice diário `ledgerDaysV1` e a [conversão reversível](../../docs/arquitetura/leituras-da-carteira.md#adoção-e-reversão-por-titular) são internos à API. A coleção `transactions` mantém os mesmos campos lógicos para o aplicativo. Para conferir respostas novas, copiar o `ledger-pages.json` sintético da suíte Operations para `build/` e acrescentar `--dart-define=ACCEPTANCE_LEDGER=true` ao comando de integração. O CI do app usa a amostra revisada em `test/fixtures/e06`.

A captura atual classifica 126 rotas e é a da API `4799ca2`, com SHA-256 `6e2b3e4f3eb693799a190a6f00ac64a8dab2cfd5b613d9b21b1ed14f47800abc`.

O contrato Firestore está na versão 1.13.0. A 1.10.0 trouxe `layout` em `/users/{uid}` (mudança `organizar-telas`). A 1.11.0 trouxe `safety/street` e `trustedNetworks` (mudança `modo-rua`), com as regras da API publicadas pelo titular em 02/01/2027 (tarefa A.1.3 dela). A 1.12.0 trouxe `analyticsEnabled` e `analyticsNoticeSeen` em `/users/{uid}` (mudança `medicao-de-produto`): as regras deles estão na API desde o PR 168 e foram publicadas pelo titular em 02/01/2027, do commit `9dd12fde` (tarefa 0.1 dela). A 1.13.0 traz `pointLabels` em `trustedNetworks`, o nome opcional de cada ponto de acesso (mudança `modo-rua`, V-04), com a regra da tarefa A.3.1 da API. Nenhuma das quatro altera rota nem captura.

Onze rotas são da mudança `jornada-de-ia`, todas em `/api/v1/ai`: teto do dia, achados vistos (ler e marcar), cartas (ler e pedir), explicação, teses (ler, gravar, apagar e conferir) e balanço. O cliente delas é `insights_api.dart`. Os motivos de `404`, `409`, `422`, `429` e `502`, os valores de `kind`, `question` e `verdict`, as medidas de `metrics`, os fatos de `facts` e os limites de tamanho vêm do código da API e estão só no `openapi.yaml`. Nenhum corpo enviado tem campo para valor em reais nem quantidade, e um teste do verificador cobra isso.

A mesma captura traz `gaps` (`IncomeGap`) no livro de proventos, ainda sem cliente no app.

A captura também tem três campos opcionais: `dividendYieldOrigin.stale`, que o app lê, e `considered` e `reason` em `POST /api/v1/admin/alerts/evaluate`, sem cliente no app. Os valores de `reason`, a lista de `disabled` e a ordem das fontes de `/api/market/events` vêm do código da API e estão só no `openapi.yaml`.

A mesma captura traz `financialVacancy` e `dividendYieldOrigin` nos indicadores de um ativo. O mesmo `dividendYieldOrigin` no perfil, os valores de `source` e os de `unavailable` vêm do código da API e estão só no `openapi.yaml`.

Da mudança `meses-estimados-do-ativo`, ela traz `estimatedMonths` no resumo de cada ativo, `estimatedN` nas medidas de risco e `disabled` em `sync-fundamentals`, que não tem cliente no app. Os valores de `estimate` e `neutralEstimate`, de `quality` e de `disabled` vêm do código da API e estão só no `openapi.yaml`.

`GET /api/v1/admin/market/closes/compare` é da mudança `brapi-fonte-principal` e não tem cliente no app. A mesma captura traz `sourceNotices` na carteira, `identity` na comparação de fundamentos e `checks` nos indicadores. O corpo de `/api/market/treasury` (com `reason` e os valores de `source`), `divergences` no diagnóstico de proventos, os valores de `reason` em `sourceNotices` e `divergences`, os dez índices de `/benchmarks` e os valores novos de `issues` e `source` dos indicadores vêm do código da API e estão só no `openapi.yaml`, porque a captura não os mostra.

Oito rotas são da mudança `recargas-e-configuracao`: a configuração do cliente (`GET /api/v1/config`, em `settings_api.dart`) e as sete da administração (`/api/v1/admin/config`, `/config/history`, `/usage/brapi`, `/usage/ai` e `/access`, em `admin_api.dart`). As da administração alimentam as abas de `/admin`. `If-None-Match`, a `ETag`, o `304` e os códigos aceitos em `409` e `422` vêm do código da API e estão só no `openapi.yaml`.

`GET /api/v1/portfolio/widget` é da mudança `widget-android`. O cliente dela é Kotlin (`WidgetRefresh.kt`), porque o widget lê a API com o app fechado; o inventário de clientes cobre as duas linguagens. `If-None-Match`, a `ETag`, os `401` e `403` e os valores aceitos em `state`, `kind` e `id` vêm do código da API e estão só no `openapi.yaml`. Da mudança `modo-rua`, a captura traz `locked` no retrato. Com o modo rua ligado, o `200` devolve `PortfolioWidgetLock`, só com `locked` e a hora: esse corpo está só no `openapi.yaml`, porque a captura registra um corpo por status. Se a API não consegue ler o modo, responde `503`, e o widget mantém o retrato anterior.

Sete rotas são da mudança `brapi-acompanhamento`: administradores e acionistas (`/api/v1/market/ownership/{ticker}`), opções (`/api/v1/market/options/{ticker}` e `/chain`), os três apelidos em `/api/market` e a avaliação de alertas (`POST /api/v1/admin/alerts/evaluate`), que é da rotina agendada e não tem cliente no app. O app já tem os clientes das leituras em `market_remote_datasource.dart`, mas nenhuma tela os chama antes das ondas 1 a 4 da mudança. O feed de notícias ganhou `minImportance` e `eventTypes`. Os campos dos itens da versão 3, os do calendário (`status`, `fiscalPeriod`, `callDate`, `tradingStart`, `tradingEnd`, `priceUnit`), o `400` dos filtros, os valores aceitos por eles, a obrigatoriedade de `expiration` e os nulos da curva de juros vêm do código da API e estão só no `openapi.yaml`, porque a captura não os mostra. O mapa `evidence` dos retornos, `verified` no retorno diário e a leitura nova de `lastPtaxDate` entraram aqui pela tarefa 2.5 de `pendencias-da-carteira`: o verificador aceita `evidence` como o único acréscimo aos quatro esquemas publicados.

As leituras da mudança `brapi-fundamentos` (demonstrações, FII, buscador, exposição e comparação) têm clientes em `market_remote_datasource.dart` e `portfolio_exposure_repository_impl.dart` e respondem `404` com `reason` igual a `not_available` quando não há dado. No buscador, a obrigatoriedade de `market`, os valores dele (`acoes`, `fiis` e `fundos-listados`) e os limites `{chave}Min` e `{chave}Max` vêm do código da API e estão só no `openapi.yaml`. `GET /api/v1/admin/system/status` tem esquema, com o consumo da BRAPI e as trocas de código.

A 91ª rota é a correção de uma movimentação (`PUT /api/v1/portfolio/transactions/{id}`), da mudança `edicao-de-lancamentos`. Os campos de renda fixa, os avisos de liquidez e os nomes neutros dela estão na mudança `previdencia-renda-fixa-e-sinais-twr`. As três de extrato de previdência (`/api/v1/portfolio/statements/*`) estão no `openapi.yaml` e têm um só consumidor, `plan_statement_api.dart`. O corpo em PDF, `source`, `mode`, os dois cabeçalhos e os códigos `401`, `403`, `410` e `503` não aparecem na captura: vêm do código da API e estão só no `openapi.yaml`. No boletim, a API recebe `journey` como JSON livre: os tipos dele e o de `journeyNote` estão só no `openapi.yaml`, porque a captura não os mostra. O mesmo vale para o relatório de imposto, inclusive `listedFunds` e `classNotices` da apuração: a captura não mostra nenhum tipo dele.

## Base da E05

A E05 tem 84 combinações de verbo, caminho e política, com 59 operações v1 candidatas. As 58 da referência publicada continuam protegidas. A rota adicional `POST /api/v1/portfolio/custom-products` exige `Idempotency-Key` e `X-Expected-Revision`. A resposta contém o recibo sem assinatura. O titular é definido pelo servidor. Os cabeçalhos também passam a ser obrigatórios nas escritas versionadas após a ativação explícita da API. Uma prévia de avaliação não grava.

Os produtos e ajustes integram a leitura da carteira. A classe de metas mantém `If-Match` e `targetRevision` independentes do livro. O aplicativo não utiliza o SDK para ler ou alterar dados do livro financeiro. O contrato Firestore distingue os campos privados na API de preferências, notas e alertas no banco nomeado.

## Referência histórica

O arquivo `contracts.runtime.json` é a captura revisada da API candidata. `published.json` guarda versão, caminhos e schemas publicados em 26/12/2026, sem os endereços variáveis dos servidores. O aplicativo de referência é o Flutter `d22897c`, publicado no Render como `ab4f184`. O inventário cobre a API .NET e os clientes Flutter Web, Android e iOS. Os agendamentos usam OIDC próprio e estão fora da sessão do investidor. Ver `openspec/changes/archive/2026-12-29-stage-2-01-contracts/contratos.csv` e `campos.csv`.

## Retirada de operações manuais

A referência publicada original permanece congelada. O comparador exige `410 Gone` sem corpo nas quatro operações v1 retiradas, política `AdminInvestor` também no alias de ingestão e nenhum consumidor Flutter das cinco operações. O diagnóstico autorizado e os dados históricos permanecem. A coleção de confirmações é histórica e saiu da lista de referências ativas do servidor. A E03 preserva os recibos. A referência OpenSpec do app contém os dois caminhos de leitura do status de arquivos.

## Verificação local

Executar da raiz com Node 22, js-yaml 5.6.1 resolvível no NODE_PATH e Flutter 3.50.3. O modo padrão roda em checkout isolado. O modo `--api` também compara os dois projetos irmãos ou recebe o caminho da captura do CI como argumento seguinte.

```powershell
node tool/architecture/check.cjs
node tool/design/literals_check.cjs
node tool/design/catalog_check.cjs
node tool/contracts/check.cjs
node tool/contracts/check.cjs --api
node --test tool/contracts/check.test.cjs
flutter analyze
flutter test --exclude-tags integration --file-reporter json:build/unit.json
flutter test --tags integration --file-reporter json:build/integration.json test/features/e01_contract_test.dart test/features/stage23_acceptance_test.dart
node tool/contracts/check-reports.cjs build/unit.json build/integration.json
```

O teste de integração usa os exemplos sintéticos revisados em `test/fixtures/e01`. Para testar uma nova captura, copiar `financial.json` da suíte unitária e `23-http.json`, `23-restore-2.json` e `23-restore-4.json` gerados pela suíte Recovery para `build` e acrescentar `--dart-define=ACCEPTANCE_23=true --dart-define=ACCEPTANCE_BACKUP=true`. O arquivo `financial.json` é produzido por FinancialContractTests da API. A suíte de integração exige oito testes aprovados. Usar somente exemplos sintéticos.

O [teste fiscal da E07](../../test/features/e01_contract_test.dart) usa o campo `tax` de `financial.json`. Confere o ano de 2026, exercício 2027, revisão 19, corte em 12 de março, três meses e o vínculo do modelo. O relatório percorre o adaptador Dio e o BLoC com transporte simulado. O inventário de clientes das quatro operações fiscais aponta para o [repositório](../../lib/features/explore_fire_tax/data/repositories/dio_tax_report_repository.dart). Métodos, políticas, caminhos e esquemas HTTP permanecem os mesmos.

## Teste de imagem

Cada componente de `lib/core/widgets` tem uma página no catálogo (`lib/widgetbook/stories`) e duas imagens de referência, no escuro e no claro, em `test/golden/<família>/<componente>/`. O texto aparece em blocos, para a imagem não mudar com o sistema. A comparação não tolera diferença: um pixel falha.

```powershell
node tool/design/catalog_check.cjs
flutter test --tags golden test/golden
flutter test --update-goldens --tags golden test/golden
flutter test --update-goldens --dart-define=GOLDEN_TEXT=true --tags golden test/golden
```

O primeiro comando acusa componente sem história ou sem imagem, e imagem sem história. O terceiro regrava as referências depois de uma mudança intencional. O último também grava em `build/golden` as mesmas pranchas com o texto real, só para conferência. Versione apenas as imagens que mudaram de propósito e aprove-as uma a uma na revisão do PR.

No CI, os testes de imagem têm fila própria (`node tool/ci/test-shards.cjs list golden`). Quando falham, o artefato `golden-diff` traz as diferenças e as imagens como o CI as desenha. Se a mudança é intencional e a imagem local difere da do CI, vale a do CI: rode o workflow `Update Reference Images` no ramo (`gh workflow run update-goldens.yml --ref <ramo>`), que redesenha no Linux e entrega as imagens no artefato `reference-images`, sem esperar a CI falhar. Ver `docs/guias/esteira.md`.

Para criar um componente: escreva a história com `CatalogStory`, na família certa de `lib/widgetbook/stories`, rode o terceiro comando e confira a prancha. Peças sem desenho próprio entram na lista de exceções de `catalog_check.cjs`, com o motivo.

## Revisão conjunta

Para uma mudança intencional, comparar a resposta real com a anterior antes de alterar o OpenSpec. Conferir as mesmas políticas nos aliases e não gerar cliente de investidor para o agendador. Manter a captura idêntica à da API e revisar o SHA-256 com finais LF em `tool/architecture/runtime.sha256`. O verificador de fronteiras rejeita novas dependências e exige que itens removidos saiam do inventário.

O comando `node tool/contracts/check.cjs --candidate tool/contracts/published.json` requer somente a API irmã. Grava a proposta em `build`. Comparar o JSON e os CSVs com as versões aceitas antes de promover qualquer arquivo. Referências capturadas em publicação posterior devem incluir a revisão e passar por nova análise de compatibilidade. O CI não regrava hashes nem inventários.
