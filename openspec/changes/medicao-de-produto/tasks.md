# Tarefas

Onze ondas, da 0 à 10, mais a parte da API, que está na mudança `medicao-de-produto` de `comprei-no-topo-api` e roda em paralelo com as ondas 3 a 8. A 0 e a 10 são do titular no console do Google. A 1, a 2 e a 9 rodam sozinhas. As ondas 3 a 8 rodam em paralelo, cada uma numa sessão e num PR próprios, depois que a 2 estiver na `main`. As regras do paralelo estão em [design.md](design.md), seção 13. As decisões citadas (D, T) estão em [decisoes.md](decisoes.md).

**Toda onda de código termina com** `flutter analyze`, `flutter test --exclude-tags integration`, `flutter test --tags golden test/golden`, `node tool/design/literals_check.cjs`, `node tool/design/material_check.cjs`, `node tool/design/catalog_check.cjs`, `node tool/architecture/check.cjs`, `node tool/analytics/generate.cjs` e `node tool/analytics/check.cjs`, tudo verde. Nenhum literal novo em `tool/design/literals-baseline.json`.

**Antes de começar qualquer onda:** `git fetch` e conferir a distância até `origin/main`. Rota, camada ou Bloc que tenha entrado desde esta proposta entra no catálogo e em `coverage.json` na própria onda.

**Regra de todas as ondas:** nenhum evento, parâmetro ou tela fora de `analytics-events.json`. Se faltar algo, a onda para e o catálogo é corrigido num PR próprio (nas ondas 3 a 8, para não haver dois PRs mexendo no catálogo ao mesmo tempo).

## Onda 0. Propriedade GA4 (titular)

- **Roteiro:** [painel.md](painel.md), parte A.
- **Saída:** propriedade criada, três fluxos, coleta ajustada, BigQuery vinculado.

- [x] 0.1 Passos 1 a 10 de `painel.md`, parte A. A chave secreta do fluxo Servidor vai direto para o Secret Manager (tarefa 2.1 da API).
- [x] 0.2 `flutterfire configure` e PR só com `lib/firebase_options.dart`, `google-services.json` e `GoogleService-Info.plist`. Sem dependência nova: nada é enviado ainda.

## Onda 1. Fundação (sozinha)

- **Arquivos:** `pubspec.yaml`; `openspec/contracts/analytics-events.json`; `openspec/contracts/firestore-contract.json`; `tool/analytics/**`; `lib/core/analytics/**`; `lib/core/config/` (`EnvConfig`); `lib/core/di/**`; `lib/app/analytics/analytics_gate.dart`; `lib/main.dart`; `lib/app/app.dart`; `lib/features/auth/domain/entities/user_profile_entity.dart`, `data/models/user_profile_model.dart`, os dois datasources e o repositório de auth; `auth_account_button.dart`, `account_appearance.dart` e o arquivo de textos; `android/app/src/main/AndroidManifest.xml`; `ios/Runner/Info.plist`; `.github/workflows/*.yml`; `tool/architecture/check.cjs`; `test/core/analytics/**`; `docs/guias/medicao.md`.
- **Requisitos:** "Catálogo de eventos como contrato", "Eventos gerados do catálogo", "Medição só em produção", "Controle da pessoa pela conta", "Aviso único de medição", "Identidade da conta", "Dados que nunca saem", "Medição não bloqueia a interface", "Eventos do servidor no catálogo", "Verificador de medição no CI", "Chave de medição em Minha conta".
- **Depende de:** onda 0.
- **Saída:** com `ANALYTICS=on`, o app envia só os eventos automáticos do SDK, com `user_id`, e respeita a chave. Nenhum evento próprio ainda.

- [x] 1.1 `flutter pub add firebase_analytics`. Conferir na documentação atual do pacote: plataformas, chaves de manifesto e de `Info.plist` para coleta desligada por padrão, para desligar identificador de publicidade e personalização de anúncios, e como o Web trata o `page_view` inicial. Anotar o que foi conferido em `docs/guias/medicao.md`.
- [x] 1.2 Transcrever [catalogo.md](catalogo.md) para `openspec/contracts/analytics-events.json`, no formato de `design.md`, seção 3. Todos os eventos com `status: planned`, `capability`, `origin` (`app`, `android` ou `server`) e `since: medicao-de-produto`. Conferir cada lista de valores contra o enum real no código (`TransactionType`, `AssetClass`, `OverviewHorizon`, `CntTvTimeframe`, `PositionOrder`, `PayerSort`, `JourneyKind`, `PushStatus`, enums de aba) e corrigir o catálogo onde o código diferir.
- [x] 1.3 `tool/analytics/generate.cjs`: gera `cnt_events.g.dart` e `cnt_screens.g.dart` (`CntSurface`, `CntTrack`, `CntOption`, enums de valores), o arquivo de constantes Kotlin do widget e `tool/analytics/server-events.json` (só os eventos de origem `server`, para a API copiar). Modo de comparação sem `--update`.
- [x] 1.4 `tool/analytics/check.cjs` com as regras V1 a V11 de `design.md`, seção 10, e `check.test.cjs` com um caso de falha por regra. `coverage.json` com todo Bloc e Cubit existente, `status: pending` e o campo `wave` (3 a 8). `baseline.json` zerado, com a lista `legacyChanges` das mudanças abertas antes desta (dispensadas da V10 até a tarefa 9.2, que esvazia a lista). `registered.json` vazio. Modo `--console`.
- [x] 1.5 Porta `Analytics`, `CntEvent`, `NoopAnalytics`, `RecordingAnalytics`, faixas de contagem e `FirebaseAnalyticsSink`. Nenhum método lança; teste com um plugin falso que lança.
- [x] 1.6 `EnvConfig.analyticsOn` (`--dart-define=ANALYTICS=on`, padrão desligado) e o registro na DI. `widgetbook/main.dart` e `tool/ux_sim/main.dart` recebem `RecordingAnalytics` ou `NoopAnalytics`, nunca o Firebase. Passar `ANALYTICS=on` em `deploy-web-render.yml` e `build-android-apk.yml`; teste (ou verificação em `check.cjs`) de que `ci-pr.yml` não passa.
- [x] 1.7 Manifesto e `Info.plist`: coleta desligada por padrão, sem identificador de publicidade, sem personalização de anúncios (chaves conferidas na 1.1).
- [x] 1.8 `AnalyticsGate` conforme a tabela de `design.md`, seção 6.2. Testes: cada linha da tabela; troca de conta (o `user_id` muda antes do primeiro evento); saída da conta limpa identidade e propriedades.
- [x] 1.9 Perfil: `analyticsEnabled` e `analyticsNoticeSeen` em `UserProfileEntity`, no modelo e em `firestore-contract.json` (`users.fields`, opcionais, padrão `true` e `false`). `node tool/contracts/check.cjs` verde. **Antes do merge:** localizar as regras de segurança do Firestore nomeado (console do Firebase ou repositório da API) e confirmar que aceitam os dois campos; se validarem lista fechada, a alteração das regras é publicada antes do deploy do app. Registrar em `docs/guias/medicao.md` onde as regras estão e o que foi conferido.
- [x] 1.10 Chave "Ajudar a melhorar o app" em Minha conta, aba Preferências, e o aviso único por `showCntMoment` (`design.md`, seção 6.4). Textos em arquivo de `presentation/copy/`. História no Widgetbook com a chave ligada e desligada; capturas em 390, 1440 e 2560 nos dois temas no PR.
- [ ] 1.11 Conferir no DebugView, num build local com `ANALYTICS=on`, em Web e Android: eventos automáticos chegam, `user_id` presente, chave desligada para o envio, e o que o `page_view` inicial da Web carrega. Se trouxer query, aplicar a saída de `design.md`, seção 8, e conferir de novo.
  - Web até a entrada: conferida em 02/01/2027 num build local (`docs/guias/medicao.md`, "Ver no DebugView"). Sem `page_view` inicial, e `page_location` sem query nem fragmento.
  - Web publicada, com a conta dentro: conferida em 02/01/2027 em `compreinotopo.borghi.dev.br`, pelo `dataLayer` e pelas requisições `g/collect` do fluxo `G-JQVST3KV22`.
    - Passou: a chave salva na conta nos dois sentidos ("Preferências salvas na conta"). Desligada, o app zera `user_id` e as propriedades, marca `ga-disable` e nenhuma requisição sai ao navegar. Religada, o `user_id` volta. Signals desligado (`ngs=1`). Sem `page_referrer`.
    - **Falhou, `page_view` com query:** a Web publicada envia um `page_view` ao abrir, apesar de `send_page_view: false`, e o `page_location` dele é a URL real. Aberta com `?conferir=1`, a query saiu. O fragmento (`#/rota?tab=`) não sai. No build local, antes da entrada, esse evento não existia. Causa: a tag do Google dispara esse `page_view` ao receber a configuração do SDK, e ignora `send_page_view` e `page_location` nela. Corrigido em `web_tag.dart`: o envio fica preso até a configuração passar. Conferido num build de produção local: nenhum `page_view`, e `dl` sem query nos eventos.
    - **Falhou, `user_id` na requisição:** o app define o `user_id` (`config` com `update: true`), mas as requisições vistas depois disso (`page_view`, `user_engagement`) saíram sem `uid`, e `gtag('get', …, 'user_id')` não devolveu valor. Causa: o fluxo ignora configuração repetida. Corrigido em `web_tag.dart`: `user_id` e propriedades vão pelo comando global. Falta ver o `uid` numa requisição com a conta dentro, depois do deploy.
    - `npa=0` nas requisições, com `allow_ad_personalization_signals: false` na configuração: mesma causa. Com o comando global, os eventos saem com `npa=1`.
  - Correção publicada e conferida em 02/01/2027 no endereço aberto com `?conferir=3`, com a conta dentro: nenhum `page_view`; a tag responde a `gtag('get', …)` com o `user_id` da conta, `page_location` sem query, `send_page_view` e `allow_ad_personalization_signals` falsos. Antes da correção, `user_id` vinha vazio.
  - Com a conta dentro não sai nenhuma requisição, porque o app ainda não tem evento depois da entrada e o `page_view` era o único. A sessão de quem já entra logado só passa a contar com o `screen_view` da onda 2. Falta ver o `uid` numa requisição, o que só dá depois dela.
  - Falta: o DebugView (console do Google), e o Android.
- [x] 1.12 `tool/architecture/check.cjs`: `package:firebase_analytics` só em `lib/core/analytics/data/`; `lib/core/analytics` proibido em `lib/features/*/domain/`.
- [x] 1.13 `ci-pr.yml`: `node tool/analytics/generate.cjs`, `node tool/analytics/check.cjs` e `node --test tool/analytics/check.test.cjs` no passo "Contratos revisados da API e Flutter".
- [x] 1.14 `docs/guias/medicao.md`: como ligar num build local, como ver no DebugView, como acrescentar um evento (os seis passos de `design.md`, seção 11), como apagar os dados de uma conta.

## Onda 2. Telas, camadas e controles (sozinha)

- **Arquivos:** `lib/app/analytics/screen_tracker.dart`, `measure_observer.dart`, `measures.dart`, `user_properties.dart`; `lib/app/router/app_router.dart`; `lib/app/app.dart`; `lib/main.dart`; `lib/core/widgets/cnt_layers.dart`, `cnt_page_route.dart`, `cnt_term_help.dart`, `cnt_moment.dart`, `cnt_empty_portfolio_state.dart`, o arquivo de `CntSegmentedTabs`, `CntPathList`; **todos os pontos de chamada** dessas primitivas em `lib/`; `lib/app/cnt_command_bar.dart`; `lib/core/utils/external_url_helper.dart`; um `presentation/analytics/<área>_measures.dart` vazio por área; `lib/widgetbook/**` onde as primitivas são chamadas; testes correspondentes.
- **Requisitos:** "Tela medida por rota, aba e estado de entrada", "Camada com identificador", "Controle local com evento próprio", "Propriedades do usuário".
- **Saída:** `screen_view`, `surface_open`, os eventos `_change` dos controles, `path_open`, `search_select`, `search_empty`, `term_help_open`, `external_link_open`, `empty_state_view`, `empty_state_action`, `moment_shown`, `preference_change` e as 16 propriedades do usuário. O observador instalado, com os seis tradutores registrados e vazios.

- [ ] 2.1 `ScreenTracker` (`design.md`, seção 4.1). Testes: cada rota; cada aba de URL; entrada e acesso restrito sobrepõem a rota; rota fechada; rota desconhecida; mesmo nome não repete; `q` e `month` nunca saem; `ticker` e `symbol` saem como `ticker`.
- [ ] 2.2 `required CntSurface surface` em `showCntRightDrawer`, `showCntSheet`, `showCntDialog`, `showCntAdaptivePanel` e `CntPageRoute`. Preencher todos os pontos de chamada com os identificadores de [catalogo.md](catalogo.md), seção 3. `showTransferPanel` e o `_openPanel` do Mercado só repassam: recebem a camada de quem os chama. Confirmações recebem `CntSurface.confirm`; gravar a contagem em `baseline.json`.
  - O painel da entrada (`landing_feature`) já envia `surface_open` pelo tradutor dela (`landing_measures.dart`), com `feature` e `source`. Ao dar `surface` a `showCntRightDrawer`, esse painel não pode enviar duas vezes: ou a primitiva recebe os dois parâmetros e o tradutor deixa de enviar, ou o painel fica fora do envio da primitiva.
- [ ] 2.3 Raio-X como tela: `openPortfolioPosition` e as três entradas próprias enviam `raio-x/<aba>` com `ticker` e `asset_class`; ao fechar, a tela de baixo é reenviada. Na Tabela, a partir de 1440px, o Raio-X abre ao lado sem camada: medir também essa entrada.
- [ ] 2.4 `required CntTrack track` em `CntSegmentedTabs`, `CntUnderlineTabs` e `CntChartTabs`. Preencher todos os pontos de chamada conforme [catalogo.md](catalogo.md), seções 2 e 5. Abas de Explorar e Risco passam a enviar `screen_view` pela troca local.
- [ ] 2.5 Controles que não são `CntSegmentedTabs` (ano, ordenação, horizonte, período do patrimônio, colunas da Tabela, opções do gráfico): o evento do controle (`<controle>_change`, com `value`) no `onChanged`, sliders em `onChangeEnd`. Um teste por controle da seção 5 de [catalogo.md](catalogo.md). Teste de que hover e `LiveMarketHoverBarChanged` não geram evento.
- [ ] 2.6 Busca ⌘K: `search_select` e `search_empty`, sem o texto. `MarketSearchBloc`: `asset_search_select` no ponto em que a escolha é aplicada.
- [ ] 2.7 Criar o identificador de `CntPath` (`lib/core/navigation/cnt_path.dart`), que hoje não tem nenhum: fixo por caminho, em `cnt_paths.dart` e em cada `CntPath` montado fora dele, sem ticker, percentual nem texto da tela. `path_open` em `CntPathList`, com ele em `path_id`; `term_help_open`; `external_link_open` (só o domínio); `empty_state_view` e `empty_state_action`; `moment_shown`.
- [ ] 2.8 `MeasureObserver` e a interface `Measure` (`design.md`, seção 5), com marcas de tempo por instância. `measures.dart` registra um tradutor por área: `portfolio_assets`, `files_ai`, `dividends_journey_notices`, `market_explore`, `fire_tax_risk`, `core`. Os seis arquivos nascem devolvendo vazio.
- [ ] 2.9 `user_properties.dart` e `preference_change`. Teste: `syncFromProfile` no login muda a propriedade e não gera `preference_change`.
- [ ] 2.10 Conferir no DebugView um passeio por todas as telas em 390 e 1440.

## Onda 3. Carteira e ativos

- **Arquivos:** `lib/features/portfolio/presentation/analytics/**`, `lib/features/assets/presentation/analytics/**`, pontos de ação sem Bloc dessas duas áreas, testes, as linhas `wave: 3` de `coverage.json`.
- **Requisitos:** "Resultado de ação medido com sucesso e falha", "Ação automática não medida".
- **Eventos:** [catalogo.md](catalogo.md), seção 4.3.

- [ ] 3.1 Testes do tradutor antes do código: uma transição por evento; uma vez por `transactionAttemptId`; reconciliação silenciosa e cotações automáticas não geram evento; nenhum parâmetro com valor ou quantidade.
- [ ] 3.2 Tradutor de `PortfolioBloc` e dos Blocs de leitura do Raio-X (`load_timing` com `raiox_load`).
- [ ] 3.3 `coverage.json`: cada Bloc da onda como `measured` ou `exempt` com motivo.

## Onda 4. Arquivos e IA

- **Arquivos:** `lib/features/ai_import_export/presentation/analytics/**`, pontos de ação sem Bloc da área, testes, as linhas `wave: 4` de `coverage.json`.
- **Eventos:** [catalogo.md](catalogo.md), seções 4.4 e 4.5.

- [ ] 4.1 Testes antes do código: o caminho de cada `source`; arquivo repetido gera `import_repeated` e não `import_completed`; abandono na revisão; falha por etapa; duração medida entre a escolha do arquivo e a conclusão.
- [ ] 4.2 Tradutores de `SmartImportBloc`, `PlanStatementBloc`, `PlanRevertBloc`, `FileExportBloc` e `AiAnalystBloc`.
- [ ] 4.3 `coverage.json` da onda. Os cubits de `lib/features/insights` entram como `exempt`, com o motivo "sem lógica até a onda que os liga em jornada-de-ia".

## Onda 5. Proventos, Travessia e avisos

- **Arquivos:** `lib/features/dividends/presentation/analytics/**`, `lib/features/journey/presentation/analytics/**`, `lib/features/notices/presentation/analytics/**`, `lib/app/journey.dart` (só o compartilhamento), `ledger_bloc` (só a exportação), testes, as linhas `wave: 5`.
- **Eventos:** [catalogo.md](catalogo.md), seção 4.8, menos o widget; `export_completed` de `ledger` e `retrospective`.

- [ ] 5.1 Testes antes do código, incluindo: `journey_recall_dismissed` envia o tipo e nunca o identificador do marco; nenhum evento nasce de marco atingido.
- [ ] 5.2 Tradutores de `JourneyClosingCubit`, `JourneyIncomeCubit`, `JourneyRecallCubit`, `PushCubit` e `NoticesBloc`; `push_opened` em `PushService.taps`. Anotar em `docs/guias/medicao.md`, como melhoria futura, que o toque não informa o tipo do aviso, e por isso o funil com `notice_sent` é por conta e por dia.
- [ ] 5.3 `coverage.json` da onda.

## Onda 6. Mercado, Explorar, FIRE, IR e Risco

- **Arquivos:** `lib/features/market_news/presentation/analytics/**`, `lib/features/explore_fire_tax/presentation/analytics/**`, `lib/features/risk_cerrado/presentation/analytics/**`, `tax_report_page.dart` e `tax_copy_drawer.dart` (só os pontos de exportar e copiar), `lib/shared/news/news_views.dart`, testes, as linhas `wave: 6`.
- **Eventos:** [catalogo.md](catalogo.md), seções 4.6 e 4.7; `export_completed` de `tax`.

- [ ] 6.1 Testes antes do código, incluindo: trocar de intervalo no mesmo símbolo não gera `market_symbol_viewed`; `contribution_simulated` sai uma vez no fim da edição.
- [ ] 6.2 Tradutores de `LiveMarketBloc`, `ExploreComparisonBloc`, `PriceAlertsBloc`, `FireSimulatorCubit`, `TaxReportBloc` e `RiskCerradoBloc`. `save()` e `simulate()` do IR medem pelo `Result`.
- [ ] 6.3 `coverage.json` da onda.

## Onda 7. Qualidade

- **Arquivos:** `pubspec.yaml`; `lib/core/analytics/data/crash_sink.dart`; `lib/app/analytics/analytics_gate.dart` (só a ligação do Crashlytics); `android/` (plugin Gradle e manifesto); `ios/` (`Info.plist` e passo de dSYM); `.github/workflows/build-android-apk.yml`; `lib/app/analytics/error_reporter.dart`; `lib/core/network/connection_monitor.dart`; `lib/core/widgets/cnt_loading.dart` (`CntLoadFailure`), `CntOfflineNotice`, `PortfolioReadNotice`, o aviso de manutenção de `app_shell.dart`; `lib/features/admin/presentation/analytics/**`; pontos de `load_timing` em `lib/app/`; testes; as linhas `wave: 7`.
- **Requisitos:** "Erros, exceções e tempos", "Relatório de erro com rastro".
- **Eventos:** [catalogo.md](catalogo.md), seção 4.9, menos `preference_change`, e seção 4.1 (`login`, `login_failed`, `access_denied`, `logout`, `analytics_opt_out`): o `AuthBloc` está em `coverage.json` com `wave: 7`.

- [ ] 7.1 `error_reporter.dart`: `FlutterError.onError` e `PlatformDispatcher.onError` preservando o comportamento anterior; no máximo 5 `app_failure` por sessão; só o tipo. Teste de que a mensagem e o rastro não saem.
- [ ] 7.2 `api_failed` no `ConnectionMonitor`, com a normalização de `design.md`, seção 7. Testes da normalização: query removida, identificador e UID trocados por `{}`, cancelamento não enviado.
- [ ] 7.3 `error_shown` uma vez por exibição. Se `CntLoadFailure` precisar de parâmetro novo, é opcional e lê a tela do tracker por padrão, para não tocar nos cerca de 40 pontos de chamada que as outras ondas também editam.
- [ ] 7.4 `load_timing`: `app_start`, `auth_check`, `portfolio_load`, `market_chart_load`.
- [ ] 7.5 `admin_action` e `coverage.json` da onda (inclui os cubits de `lib/core/presentation/`).
- [ ] 7.6 Crashlytics (`design.md`, seção 7.1): `flutter pub add firebase_crashlytics`; conferir na documentação atual as plataformas e as chaves nativas; coleta desligada por padrão no manifesto e no `Info.plist`; `crash_sink.dart` atrás da porta; o `AnalyticsGate` liga e desliga junto com o Analytics. Teste de cada linha da tabela da seção 6.2 também para o Crashlytics.
- [ ] 7.7 `error_reporter.dart` registra `CntCrash(type)` com o rastro, nunca o erro original. Testes: uma `FormatException` com um valor na mensagem gera um relatório cujo texto é só `FormatException`; nenhum `log()` nem chave com texto livre; na Web nada do Crashlytics é chamado.
- [ ] 7.8 Plugin Gradle do Crashlytics e envio de símbolos em `build-android-apk.yml`. Conferir com um erro de teste disparado num APK de produção: o rastro aparece legível no console, com o tipo e sem mensagem, e nada chega quando a chave da conta está desligada. Remover o gatilho de teste antes do merge.
- [ ] 7.9 Entrada e conta ([catalogo.md](catalogo.md), seção 4.1): tradutor do `AuthBloc`, e `analytics_opt_out` enviado antes de desligar a coleta. Testes: sessão restaurada não gera `login`; `login_failed` sem a mensagem; `access_denied` só com o motivo da lista.

## Onda 8. Widget do Android

- **Arquivos:** `android/app/src/main/kotlin/.../widget/**`, os testes do módulo Android, `lib/app/home_widget_sync.dart`.
- **Requisitos:** "Widget do Android medido".

- [ ] 8.1 `widget_added`, `widget_removed` e `widget_card_next` pelo SDK nativo, com os nomes do arquivo gerado. Teste do módulo Android.
- [ ] 8.2 `widget_open` no Dart, inclusive na abertura a frio.
- [ ] 8.3 Conferir num aparelho: um APK sem `ANALYTICS=on` não envia nada do widget; com a chave da conta desligada, também não.

## Onda 9. Fechamento (sozinha)

- **Depende de:** ondas 3 a 8 na `main`.

- [ ] 9.1 Todos os eventos do catálogo passam a `status: active`. Remover de `check.cjs` as exceções de `planned` e `pending`. `check.cjs` verde: todo evento com uso em `lib/` (ou Kotlin) e em `test/`, todo Bloc decidido.
- [ ] 9.2 Acrescentar `## Medição` à `proposal.md` de cada mudança aberta em `openspec/changes/` (24 pastas em 01/01/2027, fora `archive/`), com os eventos que ela acrescenta ou "Sem medição nova:" e o motivo. Regra V10 verde.
- [ ] 9.3 `jornada-de-ia`: para cada onda ainda aberta, acrescentar ao `tasks.md` dela a tarefa de medição, com os eventos propostos (`feature` novos em `ai_*`, achado aberto, carta lida, tese gravada, pergunta respondida, painel de compra exibido). Os eventos entram no catálogo no PR de cada onda de lá.
- [ ] 9.4 `.agents/workflows/implement-wave.md`, `apply-openspec-change.md` e `verify-architecture.md`: incluir o passo de medição e os dois comandos de `tool/analytics`. `docs/arquitetura-e-design.md`: um parágrafo apontando para `docs/guias/medicao.md` e para a regra 10.
- [ ] 9.5 Consultas de [painel.md](painel.md), seção C4, em `tool/analytics/sql/`.

## Onda 10. Painel (titular, com sessão de navegador se quiser)

- **Depende de:** deploy Web e APK com `ANALYTICS=on` depois da onda 9, deploy da API com a parte dela, e pelo menos alguns dias de dado.
- **Requisitos:** "Painel de produto".

- [ ] 10.1 [painel.md](painel.md), parte B: DebugView nas três plataformas, definições personalizadas (`check.cjs --console`), eventos-chave. Atualizar `registered.json`.
- [ ] 10.2 Parte C1: coleção "Produto" com os 16 relatórios e a visão geral. Conferir que as rotinas do servidor não aparecem como usuário ativo.
- [ ] 10.3 Parte C2: as seis Explorações. Parte C5: alerta de velocidade de erros do Crashlytics.
- [ ] 10.4 Rodar as seis consultas do BigQuery e conferir os números contra os relatórios do GA4.
- [ ] 10.5 Primeira leitura semanal registrada em `docs/guias/medicao.md`: o que os números mostraram e o que mudou no plano de produto por causa deles.
