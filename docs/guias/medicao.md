# Medição de produto

Identificadores da propriedade do Google Analytics 4 do Comprei no Topo. Nenhum deles é segredo. O plano está em [openspec/changes/medicao-de-produto](../../openspec/changes/medicao-de-produto/proposal.md) e a regra em [.agents/rules/10-product-analytics.md](../../.agents/rules/10-product-analytics.md).

| Item | Valor |
| :--- | :--- |
| Projeto Firebase | `manifest-camera-vlhpf` |
| Conta do Google Analytics | Comprei no Topo (`422357283`) |
| Propriedade | Comprei no Topo (`572221732`) |
| Fluxo Android | `16669968597` |
| Fluxo iOS | `16669968888` |
| Fluxo Web (app) | `16669917991`, `measurementId` `G-JQVST3KV22` |
| Fluxo Web "Servidor" (API) | `16669996817`, `measurementId` `G-80WH60YL08` |

A chave secreta do Measurement Protocol do fluxo "Servidor" é segredo: fica só no Secret Manager e não entra em nenhum arquivo.

## Como a propriedade está configurada

Feito em 01/01/2027, pelo roteiro de [painel.md](../../openspec/changes/medicao-de-produto/painel.md), parte A.

- Fuso de São Paulo (GMT-03:00) e moeda BRL.
- Retenção de 14 meses para dados de evento e de usuário.
- Google Signals desligado. Personalização de anúncios desligada nas 307 regiões.
- Compartilhamento de dados da conta com o Google todo desligado (produtos e serviços, comparativo de mercado, suporte técnico, especialistas de contas).
- Medição aprimorada desligada nos dois fluxos Web.
- Identidade dos relatórios: Misto.
- BigQuery: vínculo com o próprio projeto (`manifest-camera-vlhpf`), local Estados Unidos, exportação diária de eventos e de dados do usuário, sem expiração. Identificadores de publicidade e exportação contínua desligados. O conjunto de dados `analytics_572221732` aparece depois da primeira exportação.
- Acesso: só o titular, além dos grupos automáticos do projeto Firebase.

## O que o app faz hoje

Com `ANALYTICS=on`, saem os eventos automáticos do SDK, o UID da conta como `user_id` e os eventos da entrada (`landing_stop_view`, `landing_stop_jump`, `landing_sign_in_start`, `landing_tour_start` e `surface_open` do painel de detalhe), todos antes do login e sem `user_id`. Os demais eventos próprios entram a partir da onda 2.

| Situação | Coleta |
| :--- | :--- |
| Build sem `ANALYTICS=on` | `NoopAnalytics`: o SDK não é chamado |
| Conferindo a sessão, entrando pela conta guardada ou saindo | Desligada, até se saber de quem é a sessão |
| Sem login, ou acesso restrito | Ligada, sem `user_id` |
| Conta com a chave ligada, ou sem o campo no perfil | Ligada, com `user_id` |
| Conta com a chave desligada | Desligada, sem `user_id` |

Quem decide é `lib/app/analytics/analytics_gate.dart`. Em cada mudança, a identidade e as propriedades da conta anterior são apagadas antes do primeiro envio da próxima.

## Ligar num build local

```
flutter run -d chrome --dart-define=ANALYTICS=on
flutter run -d <aparelho> --dart-define=ANALYTICS=on
```

Só para conferir no DebugView: o que sai vai para a propriedade de produção. Só `deploy-web-render.yml` e `build-android-apk.yml` passam a opção, e a regra V12 de `tool/analytics/check.cjs` falha se outro workflow a passar.

No Android, o SDK guarda o estado da coleta entre execuções. Um build sem a opção, instalado por cima de um que a tinha ligada, continua enviando os eventos automáticos: desinstale o app ou limpe os dados dele antes.

## Ver no DebugView

O DebugView fica no GA4, em Administrador → DebugView. [Documentação](https://firebase.google.com/docs/analytics/debugview).

- **Android:** `adb shell setprop debug.firebase.analytics.app com.compreinotopo.comprei_no_topo_app`. Para desligar, o mesmo comando com `.none.` no lugar do pacote.
- **iOS:** argumento `-FIRDebugEnabled` no esquema do Xcode. Para desligar, `-FIRDebugDisabled`.
- **Web:** a extensão Google Analytics Debugger do Chrome.

Na Web, o app local não passa da entrada: a API de produção só aceita as origens publicadas (`CORS_ALLOWED_ORIGINS`) e recusa `GET /api/auth/me` vindo de `localhost`. O que depende da conta dentro se confere no endereço publicado.

Conferido em 02/01/2027, na Web, num build local com `ANALYTICS=on`, até a tela de entrada (tarefa 1.11):

- O script do Google só carrega depois que a coleta liga, no fluxo `G-JQVST3KV22`.
- `send_page_view`, `allow_google_signals` e `allow_ad_personalization_signals` vão como falsos.
- `page_location` leva só origem e caminho: aberto em `/ativos` com query e fragmento, foi `/ativos`.
- `user_id` nulo sem conta, e continua nulo quando o login do Google passa e a API não confirma a conta.
- Os eventos da entrada saem: rolando a página e tocando numa parada, `landing_stop_view` e `landing_stop_jump` chegam ao SDK com `stop`, e a requisição de coleta vai para `G-JQVST3KV22` sem `uid` e com o endereço sem query. O salto não conta as paradas do caminho.

### A tag do Google na Web

Conferido em 02/01/2027, no endereço publicado e num build de produção local. O `gtag.js` do fluxo Web não trata a configuração do SDK do Firebase como a documentação dele descreve:

- A primeira configuração do SDK (`config` com `update: true`) dispara um `page_view` com o endereço real, query inclusive. `send_page_view`, `page_location` e `allow_ad_personalization_signals` dessa configuração não valem para ele.
- O fluxo ignora configuração repetida, e é por ela que o SDK define `user_id` e propriedades do usuário. Nenhum dos dois chegava às requisições.

Por isso, na Web, o adaptador fala com a tag por `lib/core/analytics/data/web_tag.dart`:

- O envio fica preso (`ga-disable-<id>`) até a configuração do SDK entrar na fila da tag. O `page_view` dela é descartado. Se a configuração não aparecer em 10 s, o envio continua preso.
- Endereço sem query, `user_id` e propriedades vão pelo comando global (`gtag('set', …)`), que a tag aplica a todo evento seguinte. As propriedades vão sempre juntas, porque a tag troca o conjunto inteiro.
- Evento pedido enquanto o envio está preso espera no adaptador e sai depois.

Conferido no build local, antes da entrada: nenhum `page_view`; `landing_stop_view` com `dl` sem query, `npa=1`, `ngs=1`, sem `uid` e sem `dr`. O `user_id` pelo comando global foi visto chegar como `uid` numa página de teste com a mesma tag, com o envio interceptado.

Ainda a conferir, depois do deploy desta correção: `uid` nas requisições com a conta dentro; a chegada no DebugView; e o Android inteiro.

## Acrescentar um evento

1. Na proposta, a seção `## Medição`: a pergunta de produto, os eventos e as telas novos e o que muda nos existentes. Sem nada a medir, `Sem medição nova:` e o motivo.
2. O evento entra em `openspec/contracts/analytics-events.json`, com `capability` e `since`. Depois, `node tool/analytics/generate.cjs --update`. Os arquivos `.g.dart` não se editam à mão.
3. Rota nova entra em `screens`, camada nova recebe `surface` e Bloc novo entra em `tool/analytics/coverage.json`.
4. O tradutor e o teste dele vão no mesmo PR da tela. `node tool/analytics/check.cjs` confere.
5. Dimensão nova é registrada no console do GA4. `node tool/analytics/check.cjs --console` lista o que falta. Depois do registro, atualize `tool/analytics/registered.json`.
6. Depois do deploy, confira o evento no DebugView e, se for evento-chave, marque-o.

## Apagar os dados de uma conta

1. Ache o UID da conta no console do Firebase, em Authentication. Não o copie para arquivo, PR nem conversa.
2. No GA4, em Explorar → Explorador de usuários, abra a pessoa pelo `user_id` e escolha Excluir usuário.
3. Desligue "Ajudar a melhorar o app" na conta, se ela continuar em uso. A chave para o envio e não apaga o passado.
4. A exportação do BigQuery é uma cópia: apague também as linhas com esse `user_id` nas tabelas de `analytics_572221732`.

O que foi medido antes do login não tem `user_id` e não é achado por ele.

## Perfil da conta e regras do Firestore

O perfil (`users/{uid}`) tem dois campos opcionais: `analyticsEnabled` (ausente vale `true`) e `analyticsNoticeSeen` (ausente vale `false`).

As regras do banco nomeado ficam no repositório da API, em `tools/firestore/named.rules`. Conferido em 01/01/2027, lendo o arquivo:

- A lista de campos do perfil é fechada, na criação e na alteração. As regras publicadas até então recusavam os dois campos.
- A branch `claude/medicao-regras-perfil` da API os aceita, como booleanos. Entrou na main pelo PR 168 e foi publicada pelo titular em 02/01/2027, do commit `9dd12fde`.

As regras novas precisam estar publicadas antes do deploy do app que grava os campos. Em 02/01/2027 o deploy da Web saiu primeiro, e as regras vieram no mesmo dia. O procedimento está em `docs/E02.md`, no repositório da API. Voltar às regras antigas depois que um perfil tiver um dos campos bloqueia toda gravação dele, porque a lista vale para o documento inteiro.

O app grava cada campo só quando ele muda: `analyticsEnabled` quando a pessoa mexe na chave, e `analyticsNoticeSeen` quando o aviso aparece. A criação do perfil e as outras preferências não levam nenhum dos dois. Com as regras antigas:

- Mexer na chave mostra "Não foi possível salvar". A medição fica desligada até o fim da sessão e volta na próxima entrada.
- O aviso aparece uma vez por aparelho, e a falha da gravação não é mostrada. O app tenta gravar de novo na próxima entrada.

## O que a documentação dizia

Conferido em 01/01/2027, com `firebase_analytics` 13.2.0.

- **Nomes reservados** ([ajuda do GA4](https://support.google.com/analytics/answer/13316687), [Measurement Protocol](https://developers.google.com/analytics/devguides/collection/protocol/ga4/reference?client_type=firebase)): o GA4 guarda para si nomes de evento, de parâmetro e de propriedade e os prefixos `_`, `firebase_`, `ga_` e `google_`. A regra V1 de `check.cjs` traz as listas e recusa em qualquer situação. Por isso a exceção não tratada se chama `app_failure`.
- **Plataformas:** Android, iOS, macOS e Web ([pub.dev](https://pub.dev/packages/firebase_analytics)).
- **Android**, `<meta-data>` no manifesto ([coleta](https://firebase.google.com/docs/analytics/android/configure-data-collection), [telas](https://firebase.google.com/docs/analytics/screenviews)):
  - `firebase_analytics_collection_enabled` = `false`: coleta desligada até `setAnalyticsCollectionEnabled(true)`. `firebase_analytics_collection_deactivated` desliga para sempre e não é usada.
  - `google_analytics_adid_collection_enabled` = `false`: sem identificador de publicidade.
  - `google_analytics_default_allow_ad_personalization_signals` = `false`: sem personalização de anúncios.
  - `google_analytics_automatic_screen_reporting_enabled` = `false`: sem `screen_view` com o nome da Activity. Ele não está na lista de automáticos do catálogo.
  - O SDK acrescenta a permissão `AD_ID` ([ajuda do Google](https://support.google.com/analytics/answer/11593727)). O manifesto a remove, com as duas de `ADSERVICES`.
- **iOS**, `Info.plist` ([coleta](https://firebase.google.com/docs/analytics/configure-data-collection)): `FIREBASE_ANALYTICS_COLLECTION_ENABLED`, `GOOGLE_ANALYTICS_DEFAULT_ALLOW_AD_PERSONALIZATION_SIGNALS` e `FirebaseAutomaticScreenReportingEnabled`, todas `false`. Não há chave para o IDFA: ele sai deixando o AdSupport fora do build, com `FIREBASE_ANALYTICS_WITHOUT_ADID=true flutter build ios`. Não há build de iOS no CI; quem fizer um precisa passar a variável.
- **Web** ([page_view](https://developers.google.com/analytics/devguides/collection/ga4/views), [configuração](https://developers.google.com/analytics/devguides/collection/ga4/reference/config)): o SDK envia um `page_view` ao iniciar, a menos que `send_page_view` seja `false`. `page_location` é, por padrão, o endereço da página. O plugin aceita a configuração em `webOptions`: o app desliga o `page_view`, fixa `page_location` em origem e caminho e desliga Google Signals e personalização. É a saída (a) de `design.md`, seção 8. O script do Google só é carregado quando a coleta liga pela primeira vez.
