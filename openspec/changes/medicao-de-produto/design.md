# Desenho: Medição de produto

Referências: decisões em [decisoes.md](decisoes.md) (D do titular, T do plano), eventos em [catalogo.md](catalogo.md), console e painel em [painel.md](painel.md).

## 1. Situação de partida (conferida em 01/01/2027)

- `pubspec.yaml` tem `firebase_core`, `firebase_auth`, `cloud_firestore` e `firebase_messaging`. Não tem `firebase_analytics`.
- `lib/firebase_options.dart` não traz `measurementId` no app Web: o Analytics não está ligado no projeto `manifest-camera-vlhpf`.
- `lib/main.dart` só inicializa Firebase e DI. Não há `FlutterError.onError`, `PlatformDispatcher.onError` nem `runZonedGuarded`.
- Não há `BlocObserver` nem `NavigatorObserver`. O `GoRouter` (`lib/app/router/app_router.dart`) usa `StatefulShellRoute` com 14 branches e troca de branch por `goBranch`, que um `NavigatorObserver` não enxerga.
- A Web usa URL com hash (`#/rota?query`). As queries carregam `ticker`, `symbol`, `month` e `q` (texto da busca do Extrato).
- O login não é rota: `AuthLoginGate` envolve o roteador. A URL pode ser a de uma tela enquanto a pessoa vê a entrada.
- Eventos e estados dos Blocs têm `props` com a carteira inteira. Um observador genérico que registrasse estados vazaria valores.
- As camadas (`showCntRightDrawer`, `showCntSheet`, `showCntDialog`, `showCntAdaptivePanel`, `CntPageRoute`) não recebem nome. O `title` às vezes é o ticker.
- Um só `Dio` (`lib/core/network/dio_client.dart`), com `ConnectionMonitor` por último, que vê a falha depois das novas tentativas.
- Entradas: `lib/main.dart` (app), `widgetbook/main.dart`, `tool/ux_sim/main.dart`.

## 2. Arquitetura

```text
lib/core/analytics/
├── analytics.dart            # porta: abstract interface class Analytics
├── cnt_event.dart            # CntEvent (nome + parâmetros), imutável
├── cnt_events.g.dart         # GERADO do catálogo: um construtor por evento, enums dos valores
├── cnt_screens.g.dart        # GERADO: rota -> nome de tela, abas válidas, CntSurface, CntTrack
├── analytics_buckets.dart    # faixas de contagem (T5)
├── noop_analytics.dart       # implementação padrão: não faz nada
├── recording_analytics.dart  # para testes e Widgetbook: guarda os eventos numa lista
└── data/
    └── firebase_analytics_sink.dart   # ÚNICO arquivo que importa package:firebase_analytics

lib/app/analytics/
├── analytics_gate.dart       # liga/desliga conforme flag de build, sessão e chave da conta
├── screen_tracker.dart       # ouve o roteador e o AuthBloc; emite screen_view
├── measure_observer.dart     # BlocObserver; entrega transições aos tradutores
├── measures.dart             # lista dos tradutores de todas as áreas
├── user_properties.dart      # ouve os cubits de preferência e a carteira; grava propriedades
└── error_reporter.dart       # FlutterError.onError e PlatformDispatcher.onError -> app_failure e Crashlytics

lib/core/analytics/data/crash_sink.dart   # ÚNICO arquivo que importa package:firebase_crashlytics

lib/features/<área>/presentation/analytics/
└── <área>_measures.dart      # tradutor puro: (bloc, evento, antes, depois) -> eventos
```

### 2.1 Porta

```dart
abstract interface class Analytics {
  void log(CntEvent event);
  void screen(String name, {String? tab, String? ticker, String? assetClass});
  void userProperty(String name, String? value);
  Future<void> identify(String? userId);
  Future<void> setEnabled(bool enabled);
}
```

- `log` e `screen` são síncronos para quem chama e nunca lançam. A implementação Firebase captura qualquer erro do plugin.
- Registrada na DI como singleton. O valor é `NoopAnalytics` quando `EnvConfig.analyticsOn` é falso; `FirebaseAnalyticsSink` quando é verdadeiro.
- `domain/` não importa nada de `lib/core/analytics`. `tool/architecture/check.cjs` ganha essa regra.
- `package:firebase_analytics` e `package:firebase_crashlytics` só podem ser importados em `lib/core/analytics/data/`. Mesma verificação.

### 2.2 Onde cada tipo de evento nasce

| Tipo | Onde | Como |
|---|---|---|
| Tela e aba de URL | `screen_tracker.dart` | Ouve `router.routerDelegate` e o `AuthBloc` |
| Aba e controle local | O widget que troca | `CntSegmentedTabs(track: ...)`, ver 4.3. Um evento por controle |
| Camada | `cnt_layers.dart` e `cnt_page_route.dart` | Parâmetro `surface`, ver 4.2 |
| Resultado de ação com Bloc ou Cubit | `<área>_measures.dart` | Pelo `MeasureObserver`, ver 5 |
| Ação sem Bloc (busca, compartilhar, link externo, PDF do IR) | O ponto da ação, em `presentation/` ou `lib/app/` | `context.read<Analytics>().log(CntEvents.x(...))` |
| Erro mostrado | `CntLoadFailure`, `CntOfflineNotice`, aviso de manutenção | Uma vez por exibição, ver 7 |
| Exceção não tratada | `error_reporter.dart` | Mantém o comportamento padrão do Flutter e acrescenta o evento |
| Falha de rede | `ConnectionMonitor` | Depois das novas tentativas |

Proibido: chamar medição em `Widget.build()`, em `domain/` e em `data/` (exceto `ConnectionMonitor`, que é `core/network`).

## 3. Catálogo como contrato

Arquivo: `openspec/contracts/analytics-events.json`. É a fonte. [catalogo.md](catalogo.md) é a versão legível desta proposta; a onda 1 a transcreve para o JSON, e a partir daí quem manda é o JSON.

```json
{
  "version": "1.0.0",
  "limits": { "eventName": 40, "paramName": 40, "paramValue": 100, "paramsPerEvent": 25,
              "userPropertyName": 24, "userPropertyValue": 36, "userProperties": 25,
              "eventDimensions": 50, "eventMetrics": 50, "distinctEvents": 500 },
  "params": {
    "area":   { "type": "enum", "values": "screens", "dimension": true },
    "ticker": { "type": "ticker", "dimension": true },
    "duration_ms": { "type": "int", "metric": true, "unit": "milliseconds" }
  },
  "screens": [
    { "route": "visao-geral", "screen": "visao-geral", "feature": "portfolio", "tabs": [] },
    { "route": "travessia", "screen": "travessia", "feature": "journey",
      "tabs": ["linha", "topos", "renda", "habitos", "retrospectiva"] }
  ],
  "surfaces": [ { "id": "raio_x", "kind": "screen" }, { "id": "composer", "kind": "layer" } ],
  "events": [
    { "name": "transaction_saved", "capability": "portfolio-client", "since": "medicao-de-produto",
      "status": "active", "keyEvent": true,
      "when": "PortfolioBloc confirma uma movimentação",
      "params": ["op", "tx_type", "asset_class", "ticker", "surface"] }
  ],
  "userProperties": [ { "name": "lens", "values": ["price", "business"] } ],
  "automatic": ["first_open", "session_start", "user_engagement", "app_update", "os_update"]
}
```

Tipos de parâmetro permitidos, e só estes:

| Tipo | Valor | Exemplo |
|---|---|---|
| `enum` | Lista fechada no catálogo | `tx_type`: `compra`, `venda`... |
| `ticker` | Código de ativo em maiúsculas, até 20 caracteres, `[A-Z0-9.\-=^]` | `PETR4` |
| `id` | Identificador de catálogo do app, não de pessoa | `path_id`, `term`, `option` |
| `bucket` | Uma das faixas de T5 | `6-20` |
| `int` | Só `duration_ms`, `status_code`, `query_length` | `840` |
| `bool` | `true` / `false` | `used_ai` |
| `domain` | Domínio de link externo, sem caminho | `valor.globo.com` |

Não existe tipo texto livre. Nomes de parâmetro proibidos, barrados pelo verificador mesmo que alguém invente um tipo: os que contêm `value_brl`, `amount`, `price`, `cost`, `quantity`, `qty`, `balance`, `total`, `email`, `name`, `query`, `text`, `message`, `uid`, `owner`. O parâmetro `value` existe, é `enum` ou `id`, e só nos eventos terminados em `_change`.

### 3.1 Geração

`node tool/analytics/generate.cjs --update` escreve `cnt_events.g.dart` e `cnt_screens.g.dart`. Sem `--update` compara e falha se estiverem desatualizados, como `tool/design/widget_tokens.cjs`. Cada evento vira um construtor nomeado com parâmetros tipados:

```dart
CntEvents.transactionSaved(
  op: TxOp.create, txType: TransactionTypeTag.compra,
  assetClass: AssetClassTag.acoesBr, ticker: 'PETR4', surface: CntSurface.composer,
)
```

Não há construtor público de `CntEvent` fora do arquivo gerado: evento fora do catálogo não compila.

## 4. Telas, camadas e abas

### 4.1 Telas

`ScreenTracker` compõe o nome a partir de duas fontes:

1. `AuthState.status`: enquanto não for `authenticated`, a tela é `entrada` (login), `acesso-restrito` (`forbidden`) ou nada (`loading`). A rota da URL é ignorada.
2. `router.routerDelegate.currentConfiguration.uri`: o nome da rota (`GoRouterState.name`) e, para as rotas com abas na URL, o valor de `tab`.

Nome enviado: `<rota>` ou `<rota>/<aba>`, por exemplo `travessia/topos`. O mesmo nome duas vezes seguidas não é reenviado. Rota desconhecida envia `nao-encontrada`. Rota fechada por `DestinationGate` envia `<rota>/indisponivel`.

Da query, só `ticker` e `symbol` viram parâmetro (`ticker`). `q`, `month`, `painel` e qualquer outro são descartados. A URL nunca é enviada.

O Raio-X é tela, embora abra como camada: `openPortfolioPosition` e as outras três entradas (`lib/app/journey_asset.dart`, `dividends_ledger_page_details.dart`, `explore_page.dart`) enviam `raio-x/<aba>` com `ticker` e `asset_class`, e ao fechar o tracker reenvia a tela de baixo.

Abas lidas da URL mas trocadas localmente (Explorar, Risco) passam a enviar pela troca local (4.3), com o mesmo formato de nome.

### 4.2 Camadas

`showCntRightDrawer`, `showCntSheet`, `showCntDialog`, `showCntAdaptivePanel` e `CntPageRoute` ganham `required CntSurface surface`. `CntSurface` é um enum gerado do catálogo. A primitiva envia `surface_open` ao abrir, com `area` (tela atual, lida do tracker) e `ticker` quando o chamador passar.

`CntSurface.confirm` serve para diálogos de confirmação ("Descartar alterações?", "Excluir…"): não envia nada. O verificador conta os usos de `confirm` contra `tool/analytics/baseline.json`, e a contagem só aumenta com o arquivo alterado no mesmo PR, à vista da revisão.

`openCntMenu` e `CntPopover` não são medidos, exceto a ajuda de termo (`showCntTermHelp` envia `term_help_open`, no popover e na camada). No celular a ajuda abre como camada e envia também `surface_open` com `term_help`. A lista de `showCntTermsHelp` envia só `surface_open` com `terms_help`, porque não trata de um termo.

### 4.3 Abas e controles locais

`CntSegmentedTabs` ganha `required CntTrack track`:

- `CntTrack.tab(screen)`: a troca envia `screen_view` com `<screen>/<aba>`. Para abas que são o conteúdo principal (Explorar, Risco, Raio-X). Minha conta é uma camada, não uma tela: as abas dela enviam `account_tab_change`, por `CntTrack.option`.
- `CntTrack.option(CntOption.x)`: a troca envia o evento daquele controle (`<controle>_change`) com `value`. Para período, escala, modo de lista. `CntOption` é um enum gerado do catálogo, um valor por controle (T8).
- `CntTrack.url`: a aba já está na URL, o tracker cuida.
- `CntTrack.none`: não mede. Mesma contagem em `baseline.json` que `CntSurface.confirm`.

Vale também para `CntUnderlineTabs` e `CntChartTabs`: as abas de Explorar, Risco, Raio-X, Minha conta e Arquivos usam a primeira, e os períodos dos gráficos, a segunda.

Controles que não são `CntSegmentedTabs` (seletor de ano, ordenação, horizonte do FIRE) enviam o evento do controle (`CntEvents.taxYearChange(value: ...)`) no próprio `onChanged`. Controle novo é evento novo no catálogo, com o nome `<controle>_change` e só o parâmetro `value`. Sliders medem em `onChangeEnd`. Hover e `LiveMarketHoverBarChanged` nunca são medidos.

## 5. Resultados de ação: observador e tradutores

```dart
abstract interface class Measure {
  /// Puro. Sem efeito, sem relógio próprio, sem leitura de DI.
  Iterable<CntEvent> translate(MeasureStep step);
}

final class MeasureStep {
  final BlocBase<Object?> bloc;
  final Object? event;      // nulo em Cubit
  final Object? before;
  final Object? after;
  final Duration? elapsed;  // desde a última marca aberta por este bloc, ver abaixo
}
```

`MeasureObserver` (um `BlocObserver`, instalado em `main.dart` só quando `analyticsOn`) chama cada `Measure` registrado em `lib/app/analytics/measures.dart` em `onTransition` (Bloc) e `onChange` (Cubit). Um tradutor devolve vazio para o que não conhece.

Tempo: o tradutor devolve `CntEvents.markStart(key)` para abrir uma marca (evento interno, não enviado) e recebe `elapsed` no passo em que a fecha. O observador guarda as marcas por instância de bloc, com `package:clock`.

Regras dos tradutores:

- Lê só o que precisa de `event`, `before` e `after`. Nunca serializa o estado.
- Distingue ação da pessoa de efeito automático. Exemplos conhecidos: `PortfolioReconcileRequested(silent: true)` e `PortfolioLiveQuotesRequested` automático não geram evento; `syncFromProfile` no login não gera `preference_change`.
- Emite uma vez por tentativa. Para transações, a chave é `transactionAttemptId`.
- Cada tradutor tem teste com `RecordingAnalytics`: uma transição por evento do catálogo, e um teste de que nenhum parâmetro traz valor, quantidade ou texto.

### 5.1 Cobertura de Blocs

`tool/analytics/coverage.json` lista todo arquivo `lib/features/*/presentation/bloc/*_{bloc,cubit}.dart` e os cubits de `lib/core/presentation/`:

```json
{ "lib/features/portfolio/presentation/bloc/portfolio_bloc.dart":
    { "status": "measured", "events": ["transaction_saved", "transaction_failed"] },
  "lib/features/market_news/presentation/bloc/focus_bloc.dart":
    { "status": "exempt", "reason": "só leitura; a tela já é medida por screen_view" } }
```

Bloc novo sem entrada falha no CI. É assim que uma entrega nova é obrigada a decidir.

## 6. Identidade, propriedades e consentimento

### 6.1 Chave de build

`EnvConfig.analyticsOn` lê `--dart-define=ANALYTICS=on` (padrão desligado). Só `deploy-web-render.yml` e `build-android-apk.yml` passam o valor. `ci-pr.yml`, `widgetbook/main.dart` e `tool/ux_sim/main.dart` nunca.

Defesa em profundidade no nativo: `firebase_analytics_collection_enabled=false` no `AndroidManifest.xml` e `FIREBASE_ANALYTICS_COLLECTION_ENABLED=NO` no `Info.plist`. A coleta só começa quando o Dart chama `setEnabled(true)`. Os nomes exatos dessas chaves e os de desligar identificador de publicidade e personalização de anúncios devem ser conferidos na documentação atual do Firebase na onda 1 (não confiar neste texto).

### 6.2 Porteiro

`AnalyticsGate` decide `setEnabled`:

| Build | Sessão | `analyticsEnabled` do perfil | Coleta |
|---|---|---|---|
| `ANALYTICS` desligado | qualquer | qualquer | não existe (`NoopAnalytics`) |
| ligado | sem login | – | ligada, sem `user_id` (mede a entrada e a falha de login) |
| ligado | autenticada | `true` ou ausente | ligada, com `user_id` = UID |
| ligado | autenticada | `false` | desligada; `identify(null)` |
| ligado | acesso restrito (`403`) | – | ligada, sem `user_id` |

Ao sair da conta: `identify(null)` e limpeza das propriedades do usuário. Ao trocar de conta, o `user_id` muda antes do primeiro evento da nova sessão.

### 6.3 Perfil

`UserProfileEntity` ganha `analyticsEnabled` (`bool`, padrão `true`). `firestore-contract.json`, em `users.fields`: `"analyticsEnabled": { "dart": "bool", "required": false, "default": true }`. Ausente vale `true`. Grava por `AuthPreferencesRequested`, como as outras preferências da conta.

Antes de gravar em produção: conferir se as regras de segurança do Firestore nomeado validam a lista de campos de `users/{uid}`. O arquivo de regras não está neste repositório nem na branch atual de `comprei-no-topo-api`. Se validarem, a regra precisa aceitar o campo novo antes do deploy do app (tarefa 1.9).

### 6.4 Chave e aviso

- **Chave:** em Minha conta, aba Preferências (`auth_account_button.dart` e `account_appearance.dart`), um `CntSwitch` (ou o controle de chave do design system em uso nessa aba) com o rótulo "Ajudar a melhorar o app" e o texto de apoio: "Envia ao Google quais telas e recursos você usa, quais ativos registra e consulta e relatórios de erro do app. Nunca envia valores em dinheiro, quantidades, seu nome ou seu e-mail." Desligar tem efeito imediato.
- **Aviso:** uma vez por conta, na primeira entrada autenticada depois desta entrega, por `showCntMoment`, com o mesmo texto resumido e a ação "Ajustar" que abre Minha conta. Sem modal. "Visto" vale pela conta: campo `analyticsNoticeSeen` (`bool`, opcional) no mesmo perfil.
- Os dois textos ficam num arquivo de `presentation/copy/`, com a versão seca e a descontraída iguais (assunto de privacidade não tem tom descontraído).

### 6.5 Propriedades do usuário

Gravadas por `user_properties.dart` a cada mudança, inclusive as vindas de `syncFromProfile` (propriedade descreve o estado; `preference_change` descreve a escolha). Lista em [catalogo.md](catalogo.md), seção 6.

## 7. Qualidade percebida

- `error_shown`: `CntLoadFailure` ganha `required String area` (ou lê a tela do tracker) e o tipo da falha. Emite uma vez por montagem com falha, não a cada rebuild: em `initState` / `didUpdateWidget` quando a falha muda.
- `api_failed`: no `ConnectionMonitor`, com `endpoint` normalizado, `status_code` e `kind` (`timeout`, `offline`, `http`, `cancelled` não é enviado). Normalização do caminho: tira a query; troca por `{}` todo segmento com dígito, letra maiúscula ou mais de 24 caracteres; corta em 100.
- `app_failure`: `fatal` e `type` (o `runtimeType` da exceção, nunca a mensagem nem o rastro). No máximo 5 por sessão, para um laço de erro não gastar a cota.
- `load_timing`: `name` de uma lista fechada (`app_start`, `auth_check`, `portfolio_load`, `raiox_load`, `market_chart_load`) e `duration_ms`. `app_start` vai do `main()` ao primeiro quadro da primeira tela autenticada.
- Duração de IA e de importação vai no próprio evento de conclusão.

### 7.1 Crashlytics (T10)

- Pacote `firebase_crashlytics`, em Android e iOS. Na Web ele não existe: a Web fica com `app_failure`. Conferir na documentação atual do pacote, na onda 7, as plataformas e as chaves nativas.
- Coleta desligada por padrão no nativo (`firebase_crashlytics_collection_enabled=false` no manifesto e a chave equivalente no `Info.plist`, a conferir). O `AnalyticsGate` liga e desliga o Crashlytics junto com o Analytics, pela mesma tabela da seção 6.2: mesma flag de build, mesma chave da conta. Não há chave separada para a pessoa.
- **O relatório leva o tipo do erro e o rastro, nunca a mensagem.** `error_reporter.dart` não usa `recordFlutterFatalError`. Ele registra `recordError(CntCrash(type), stack, fatal: ...)`, em que `CntCrash` é uma exceção própria cujo texto é só o `runtimeType` do erro original. Mensagens de exceção do Dart podem repetir a entrada (`FormatException` com o texto lido, por exemplo), e a entrada pode ser um valor.
- Sem `log()` com texto livre e sem chaves personalizadas com valor. Chaves permitidas: a tela atual (nome do catálogo) e `layout`.
- Identificador do usuário: o UID, como no Analytics, limpo ao sair.
- O Crashlytics mostra os últimos eventos do Analytics como trilha antes do erro. Eles já obedecem à seção 8.
- Erro nativo (Kotlin do widget, motor do Flutter) vai pelo SDK nativo, com a mensagem que o código nativo escreveu. Regra para o módulo do widget: nenhuma mensagem de exceção com valor, quantidade ou ticker.
- Android: plugin Gradle do Crashlytics. Como os builds usam ofuscação ou `--split-debug-info` (conferir em `build-android-apk.yml`), o workflow envia os símbolos, senão o rastro chega ilegível. iOS: envio de dSYM no passo de build, quando houver build de iOS.
- `app_failure` continua sendo enviado nas três plataformas: é ele que alimenta o relatório "Qualidade por versão" do GA4, e o Crashlytics é o lugar do detalhe.

## 8. Privacidade e LGPD

- **O que sai:** nomes de tela, identificadores de camada e de controle, tipos de operação, classe e ticker do ativo, formatos, tipos de falha, durações, faixas de contagem, preferências de interface, o UID como `user_id`. Em Android e iOS, também o relatório de erro do Crashlytics: tipo, rastro, modelo do aparelho e versão do sistema.
- **O que nunca sai:** valor em dinheiro, quantidade, preço, peso percentual da posição, rentabilidade, texto digitado, mensagem de erro, URL, e-mail, nome, iniciais. Com valores ocultos ligados, a medição é a mesma: ela já não carrega nada do que a máscara cobre.
- **Publicidade:** Google Signals desligado, personalização de anúncios desligada na propriedade e no app, sem identificador de publicidade no Android e sem AdSupport no iOS.
- **Retenção:** 14 meses no GA4 (o máximo do plano gratuito). BigQuery: sem expiração das tabelas. Crashlytics: 90 dias, fixo.
- **Servidor:** a API só envia evento ligado a uma conta depois de ler `analyticsEnabled` do perfil dela. Desligou, a API também para (seção 9.1).
- **Apagar os dados de uma conta:** pelo GA4, em Explorar → Explorador de usuários → a pessoa (pelo `user_id`) → Excluir usuário. O roteiro fica em `docs/guias/medicao.md`. Desligar a chave para de enviar; não apaga o passado.
- **Web, primeiro carregamento:** o SDK Web do Firebase envia um `page_view` automático ao iniciar, com a URL da página. Como o app usa hash e a query pode trazer `q` e `ticker`, a onda 1 precisa conferir no DebugView o que esse evento carrega. Se trouxer a query, neutralizar por uma destas saídas, nesta ordem de preferência: (a) desligar o `page_view` automático na configuração do SDK Web, se o plugin expuser; (b) fixar `page_location` sem fragmento em `web/index.html` antes de o SDK carregar; (c) o app limpar `q` da URL antes de ligar a coleta. A medição aprimorada do fluxo Web (mudança de histórico, busca no site, cliques de saída, rolagem, formulários, downloads) fica toda desligada no console ([painel.md](painel.md), passo 5).

## 9. Widget do Android

Em `android/app/src/main/kotlin/.../widget/`, com o SDK nativo que o plugin `firebase_analytics` já traz:

| Evento | Quando |
|---|---|
| `widget_added` | `onEnabled` do `AppWidgetProvider` |
| `widget_removed` | `onDisabled` |
| `widget_card_next` | Toque no "próximo cartão" (`NEXT_CARD`), com `card` (identificador do cartão de destino, da lista fechada do widget) |
| `widget_open` | O app abre pelo widget. Emitido no Dart, em `home_widget_sync.dart`, ao receber `openOverview`, e também na abertura a frio pelo widget se o `Intent` trouxer a marca |

O nativo não tem a flag do Dart. A coleta nativa respeita o estado gravado por `setAnalyticsCollectionEnabled`, que persiste entre execuções; com o padrão desligado no manifesto, um build sem `ANALYTICS=on` nunca envia. Os nomes e parâmetros vêm de constantes geradas para Kotlin pelo mesmo `generate.cjs` (arquivo ao lado dos tokens do widget), para não haver nome à mão.

### 9.1 Eventos do servidor (T9)

A API envia eventos pelo Measurement Protocol do GA4. O desenho e as tarefas estão na mudança `medicao-de-produto` de `comprei-no-topo-api`; aqui fica o que é do app e do contrato.

- O catálogo é um só, neste repositório. Cada evento ganha o campo `origin`: `app`, `android` (Kotlin do widget) ou `server`. Os eventos `server` estão em [catalogo.md](catalogo.md), seção 4.10.
- A regra V8 (uso em `lib/` e em `test/`) não vale para `origin: server`. Quem prova o uso é um teste da API, que compara os nomes e parâmetros que ela envia com uma cópia do catálogo.
- `generate.cjs` escreve também `tool/analytics/server-events.json`, só com os eventos `server` e os parâmetros deles. A API copia esse arquivo para os testes dela, como já faz com as capturas de contrato.
- Um fluxo Web separado, "Servidor", na mesma propriedade, com `measurement_id` e segredo próprios ([painel.md](painel.md), passo 9). Assim o que vem do servidor é filtrável pelo fluxo e o segredo não tem relação com os fluxos do app.
- Evento de conta leva `user_id` = UID, para o funil "aviso enviado → aviso aberto" juntar com o `push_opened` do app. Evento de rotina não leva `user_id`.
- `push_opened` hoje não sabe qual aviso foi tocado (`PushService.taps` é `Stream<void>`). O funil é por conta e por dia, não por aviso. Passar o tipo do aviso no toque fica anotado como melhoria na tarefa 5.2.

## 10. Verificador e CI

`node tool/analytics/check.cjs`, no passo "Contratos revisados da API e Flutter" de `ci-pr.yml`, junto com `generate.cjs` (modo de comparação) e `node --test tool/analytics/check.test.cjs`. Falha em qualquer um:

| # | Regra |
|---|---|
| V1 | Catálogo dentro dos limites do GA4 (`limits`), nomes em `snake_case` começando por letra, sem os prefixos reservados `firebase_`, `google_`, `ga_`. Nenhum evento, parâmetro ou propriedade do usuário com nome reservado pelo GA4, em qualquer situação, inclusive `planned` |
| V2 | Todo parâmetro de evento existe em `params`; nenhum nome proibido (seção 3); nenhum tipo fora da tabela |
| V3 | Dimensões (`dimension: true`) ≤ 50, métricas ≤ 50, propriedades do usuário ≤ 25 |
| V4 | Toda rota nomeada do roteador e todo valor de `AppDestination` têm entrada em `screens`; todo valor dos enums de aba de URL está em `tabs` |
| V5 | Arquivos gerados em dia |
| V6 | `package:firebase_analytics` e `package:firebase_crashlytics` só em `lib/core/analytics/data/`; nenhum `logEvent(` fora dali; nada de `lib/core/analytics` importado em `lib/features/*/domain/` |
| V7 | Todo Bloc e Cubit listado em `coverage.json` (seção 5.1); todo evento citado ali existe no catálogo |
| V8 | Todo evento `active` de origem `app` ou `android` tem pelo menos um uso em `lib/` (ou no Kotlin) e pelo menos um em `test/`. Os de origem `server` são provados pelo teste da API |
| V9 | Usos de `CntSurface.confirm` e `CntTrack.none` iguais a `baseline.json` |
| V10 | Toda pasta de `openspec/changes/` (fora `archive/`) tem `## Medição` em `proposal.md`, com lista de eventos ou a frase "Sem medição nova:" seguida do motivo |
| V11 | Evento removido do catálogo fica com `status: retired`, nunca some: o histórico do GA continua legível |
| V12 | `ANALYTICS=on` só em `deploy-web-render.yml` e `build-android-apk.yml`; `tool/ux_sim` registra `NoopAnalytics`; o Widgetbook não abre o Firebase |

Enquanto esta mudança estiver aberta, eventos `planned` passam em V8 e entradas `pending` passam em V7. A onda 9 remove as duas exceções do verificador.

`flutter test` cobre o resto: `test/core/analytics/` (porteiro, tracker, observador, normalização de caminho, faixas) e um teste por tradutor.

## 11. Disciplina para entregas novas

1. A proposta traz `## Medição`: que pergunta de produto a entrega quer responder, quais eventos e telas novos, quais eventos existentes mudam. Se não houver nada a medir, "Sem medição nova:" e o motivo.
2. Os eventos entram em `analytics-events.json` na mesma mudança, com `capability` e `since`.
3. Rota nova entra em `screens`. Camada nova recebe `surface`. Bloc novo entra em `coverage.json`.
4. O tradutor e o teste dele vão no mesmo PR da tela.
5. Dimensão nova no catálogo gera uma tarefa de console: registrar a dimensão personalizada no GA4 (`node tool/analytics/check.cjs --console` imprime o que falta registrar, comparando com `tool/analytics/registered.json`, que é atualizado à mão depois do registro).
6. Depois do deploy, conferir o evento no DebugView e, se for evento-chave, marcá-lo.

O texto normativo está em `.agents/rules/10-product-analytics.md`.

## 12. Riscos

| Risco | Tratamento |
|---|---|
| Poucas contas (lista fechada): percentuais de coorte oscilam muito | O painel mostra contagens absolutas ao lado dos percentuais; leitura semanal, não diária |
| Limiar de dados do GA esconder linhas | Google Signals desligado e identidade por `user_id` e aparelho evitam o limiar na maior parte dos relatórios; conferir na onda 10 |
| `page_view` inicial da Web com a query | Seção 8, conferência obrigatória na onda 1 |
| Regras do Firestore recusarem o campo novo do perfil | Tarefa 1.9, antes do deploy |
| Medição custar quadros | `log` não bloqueia; nada em `build()`; hover fora; teste de que a troca de aba não espera o plugin |
| Ondas paralelas editando o catálogo | O catálogo inteiro e os arquivos gerados são escritos na onda 1. As ondas 3 a 8 não tocam neles |
| BigQuery passar da cota gratuita (10 GB guardados, 1 TB de consulta por mês) | Improvável no volume do app. As consultas guardadas filtram por `_TABLE_SUFFIX`, e o titular confere o uso no ritmo mensal de leitura |
| Rastro do Crashlytics carregar dado da tela | Só tipo e rastro, nunca a mensagem (seção 7.1); teste de que a mensagem não sai |
| Rastro ilegível no Android por ofuscação | Envio de símbolos no workflow do APK, conferido com um erro de teste na tarefa 7.8 |
| Evento de servidor inflar a contagem de usuários ativos | A API não envia tempo de engajamento; conferir no GA4 na onda 10 que rotinas não viram usuário ativo |
| Um evento por controle encher o catálogo | 78 hoje, de 500 nomes possíveis por app. Todos com o mesmo parâmetro, então as dimensões não crescem |

## 13. Paralelismo

- Ondas 1 e 2 sozinhas, nessa ordem. A 2 toca em `cnt_layers.dart`, `CntSegmentedTabs` e em todos os pontos de chamada, em todas as áreas.
- Ondas 3 a 8 em paralelo depois da 2 na `main`, cada uma numa sessão e num PR. Nenhuma toca em `analytics-events.json`, nos arquivos gerados, em `lib/app/analytics/measures.dart` (a onda 2 já registra os seis tradutores, vazios) nem em `lib/core/analytics/`.
- Arquivo compartilhado com dono: `tool/analytics/coverage.json`. A onda 1 o cria com todas as entradas `pending` e um campo `wave`. Cada onda paralela troca só as linhas da própria onda. Conflito de merge aqui é de linhas vizinhas e se resolve aceitando as duas.
- Onda 9 sozinha, depois de todas. Onda 10 depende do deploy.
- A parte da API roda em paralelo com as ondas 3 a 8, no repositório dela, depois que a onda 1 do app publicar o catálogo.
- Cruzamento com mudanças abertas: `jornada-de-ia` também mexe em `app_router.dart`, `AppDestination` e no Raio-X. Antes de começar as ondas 1 e 2, `git fetch` e conferir a distância até `origin/main`; rota ou Bloc que tenha entrado no meio entra no catálogo e em `coverage.json` na mesma onda.
