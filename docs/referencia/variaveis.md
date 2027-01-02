# Variáveis

Para quem configura um build, um workflow ou um teste. Ao fim, você sabe que nomes existem, onde são lidos e o que mudam.

Esta página traz só nomes. Nunca escreva o valor de um segredo em arquivo, PR ou conversa.

## Opções do app

Passadas na compilação, com `--dart-define=NOME=valor`.

| Nome | O que muda | Sem ela | Onde é lida |
|---|---|---|---|
| `API_BASE_URL` | Endereço da API | API de produção | [env_config.dart](../../lib/core/config/env_config.dart) e, para o widget do Android, `android/app/build.gradle.kts` |
| `ANALYTICS` | `on` liga a medição. Só os builds de produção passam | Desligada | `env_config.dart` |
| `FIRESTORE_DATABASE_ID` | Banco nomeado do Firestore | O do produto | `env_config.dart` |
| `GOOGLE_SERVER_CLIENT_ID` | Cliente OAuth da Web que o login do Android usa | O do produto | `env_config.dart` |
| `FEED_V2` | `false` volta ao feed de notícias anterior | Ligada | `live_market_repository_impl.dart` |
| `LEDGER_TRANSACTIONS` | `false` esconde o histórico paginado de movimentações do Extrato | Ligada | `dividends_ledger_page_navigation.dart` |
| `UX_TRANSFER_EXAMPLES` | `true` mostra exemplos na importação e exportação | Desligada | `transfer_examples.dart` |

A chave da IA e a da fonte de mercado não existem no app. Ficam só na API.

## Opções de teste

Também com `--dart-define`, no `flutter test`. Nenhuma é necessária na suíte normal.

| Nome | Para quê |
|---|---|
| `GOLDEN_TEXT` | Gravar também as [imagens com o texto real](../guias/imagens-de-referencia.md#ver-com-o-texto-real) |
| `CAPTURE_DIR`, `CAPTURE_ONLY`, `CAPTURE_FULL` | Pasta, filtro e extensão das capturas de `test/widgetbook/*_capture.dart` |
| `CAPTURE_CATALOG` | Gravar as pranchas em `carbon_matrix_test.dart` |
| `TAX_PREVIEW` | Gravar a prévia da tela de imposto |
| `ACCEPTANCE_23`, `ACCEPTANCE_BACKUP`, `ACCEPTANCE_LEDGER` | Testar uma [captura nova da API](../../tool/contracts/README.md#verificação-local) no lugar das fixtures |
| `ASSET_ORDER_REPLAY` | Repetir a jornada de registro com uma resposta gravada |
| `E06_LOOPBACK`, `E06_BEFORE` | Ensaio de [leituras da carteira](../arquitetura/leituras-da-carteira.md) |
| `INV14_SESSION`, `INV14_H`, `INV14_J`, `INV14_K` | Conferência com dados privados de quem testa. Nunca na CI nem em arquivo |

## Variáveis de ambiente locais

| Nome | Quem lê | Para quê |
|---|---|---|
| `NODE_PATH` | Node | Achar o `js-yaml`. Ver [Primeiro dia](../comecar/primeiro-dia.md#4-rode-os-verificadores) |
| `CHROME_PATH` | `tool/charts/tv_chart_check.cjs` | Usar outro executável do Chrome |
| `WIDGET_GOLDEN` | Teste do widget Android | `update` regrava as imagens dele |
| `INV14_EXPORT`, `INV14_BASES` | `test/investor_import_replay_test.dart` e `tool/market14/history14.py` | Conferência com arquivos privados e bases ampliadas, só na máquina de quem confere |
| `FIREBASE_ANALYTICS_WITHOUT_ADID` | Build de iOS | `true` deixa o identificador de publicidade fora. Obrigatória em build de iOS. Ver [Medição](../guias/medicao.md) |

## Assinatura do Android

| No ambiente | Em `android/key.properties` |
|---|---|
| `ANDROID_KEYSTORE_PATH` | `storeFile` |
| `ANDROID_KEYSTORE_PASSWORD` | `storePassword` |
| `ANDROID_KEY_ALIAS` | `keyAlias` |
| `ANDROID_KEY_PASSWORD` | `keyPassword` |

O ambiente tem preferência. Faltando qualquer uma das quatro, o build usa a chave de depuração. O passo a passo está em [Publicar o APK do Android](../guias/publicar-android.md).

## No GitHub

Em **Settings → Secrets and variables → Actions** do repositório.

| Tipo | Nome | Workflow |
|---|---|---|
| Variable | `API_BASE_URL` | `deploy-web-render.yml` e `build-android-apk.yml`. Sem ela, os dois falham |
| Secret | `ANDROID_KEYSTORE_BASE64` | `build-android-apk.yml`. Sem ele, o APK sai com a chave de depuração e um aviso |
| Secret | `ANDROID_KEYSTORE_PASSWORD` | `build-android-apk.yml` |
| Secret | `ANDROID_KEY_ALIAS` | `build-android-apk.yml` |
| Secret | `ANDROID_KEY_PASSWORD` | `build-android-apk.yml` |

`GITHUB_TOKEN` é criado pelo GitHub em cada execução. Não se cadastra.

### Internas dos workflows

Os passos criam ou recebem estas do próprio GitHub. Não se configuram; servem para ler o código de `tool/ci/`.

| Nome | Uso |
|---|---|
| `CI`, `GITHUB_ENV`, `GITHUB_OUTPUT`, `GITHUB_REF`, `GITHUB_REF_NAME`, `GITHUB_SHA`, `GITHUB_REPOSITORY`, `GITHUB_API_URL`, `GITHUB_EVENT_NAME`, `RUNNER_TEMP` | Dadas pelo GitHub |
| `NEEDS`, `CODE`, `ANDROID` | Resultado dos jobs, para `changed.cjs gate` |
| `VERIFY_RESULT`, `VERIFIED`, `RUN_URL`, `GH_TOKEN` | Resultado da verificação da `main`, para `main-alert.cjs` |
| `APK_VERSION` | Nome do arquivo do APK |

As variáveis e os segredos da API estão no repositório dela.

Conferido em 2027-01-02.
