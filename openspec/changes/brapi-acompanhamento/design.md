# Design: Acompanhamento pela BRAPI (app)

Ler antes `brapi-acompanhamento/design.md` em `comprei-no-topo-api` (rotas, formas e Firestore) e `docs/arquitetura-e-design.md`. Prefixos: `F/` = `lib/features/`, `MN/` = `lib/features/market_news/`.

## Regras gerais

- As de `brapi-fundamentos/design.md` deste repositório.
- Link externo abre com `url_launcher`, fora do app.
- As ondas 1 a 4 só mexem nos arquivos de que são donas. Modelos, fontes de dados, repositórios, registro, `CntTerm`, `pubspec.yaml`, contratos e encaixes são da Onda 0.
- `lib/core/widgets/app_shell.dart` é override protegido (`openspec/flutter-overrides.md`): só o sino entra, na Onda 3, sem mexer em gesto, animação ou medida.

## Donos dos arquivos e como ficou a Onda 0

Esta seção vale sobre os "Dono:" das ondas abaixo, que são anteriores à leitura do código. Cada onda mexe só no que está na linha dela. Precisa de um arquivo de outra? Pare e avise; não edite.

### Pronto para todas

| O quê | Onde | Como usar |
|---|---|---|
| Contratos | `openapi.yaml`, `firestore-contract.json` `1.7.0`, captura da API `01e3d6d` | 105 rotas. Nenhuma onda precisa mudá-los |
| Casos de uso das leituras | `MN/domain/usecases/load_follow_up.dart` | `ScreenFactory.loadNewsFeed()`, `loadNextEarnings()`, `loadOwnership()`, `loadOptions()`, `loadOptionChain()`. Nulos sem o contêiner. Aceitam `read:` para cancelar |
| Casos de uso dos avisos | `F/notices/domain/usecases/notices_usecases.dart` | `ScreenFactory.watchNotices()`, `markNoticesRead()`, `deleteNotice()`, `registerPushDevice()`, `unregisterPushDevice()` |
| Entidades | `MN/domain/entities/news_reading.dart`, `follow_up_readings.dart`, `market_intelligence_entities.dart`; `F/notices/domain/entities/notice_entity.dart` | Ausente é nulo; zero é valor |
| Resposta que pode não ter dado | `lib/core/contracts/reading.dart` | `Err` é falha; `ReadingMissing` é o `404` previsto, com `notAvailable` ou `notApplicable` |
| Texto dos motivos | `lib/core/copy/reading_reasons.dart` | Entraram `no_options` e `insiders_partial`. Nunca mostrar o código |
| Termos | `lib/core/copy/cnt_terms.dart`, com busca em Meus ativos | `freeFloat`, `volatilidadeImplicita`, `ivRank`, `strike`, `delta`, `contratosEmAberto` |
| Endereço de Notícias por ativo | `/noticias?ticker=CÓDIGO` | Preenche a busca da lista. Serve ao "Ver todas" do Raio-X |
| Transporte de teste | `test/support/json_adapter.dart` | Resposta fictícia e pedidos guardados |

Bloco novo não leva `@injectable`: a tela o cria com o caso de uso de `ScreenFactory`. Só a Onda 3 pode mexer na injeção.

### Encaixes

Todos devolvem nulo hoje e não ocupam espaço. A função é chamada em `build`: o bloco da leitura vive no widget, ou no `Scope`, e não nela.

| Encaixe | Arquivo | Onde aparece | Onda |
|---|---|---|---|
| `securityNewsSlot(ticker)` | `F/assets/presentation/widgets/security_news_section.dart` | abaixo das abas, em ativo com cotação | 1 |
| `ownershipSlot(ticker)` e `ownershipScope` | `ownership_section.dart`, na mesma pasta | fim da aba Fundamentos, só em ação da B3 | 2 |
| `nextEarningsSlot(ticker)` | `next_earnings_badge.dart` | último selo do cabeçalho, só em ação da B3 | 2 |
| `optionsSlot(ticker)` e `optionsScope` | `options_section.dart` | aba Técnica, depois do preço, em ação e ETF da B3 | 4 |

O que está dentro de um `Scope` sobrevive à troca de aba. Em `securityNewsSlot` e `optionsSlot`, o espaço acima é da própria seção, para sumir com ela quando não houver o que mostrar.

### Quem mexe em quê

| Onda | Arquivos do app | Catálogo |
|---|---|---|
| 1 | `MN/presentation/pages/news_focus_page.dart`, `news_focus_page_news.dart` e `news_focus_page_focus.dart`, `MN/presentation/bloc/news_focus_bloc.dart` e `market_overview_bloc.dart`, `MN/presentation/widgets/market_indices_and_news_row.dart` e `panorama_lead.dart`, `lib/shared/portfolio/portfolio_filters.dart`, `security_news_section.dart` e o bloco novo dela | `panorama_noticias.dart`, `raio_x_noticias.dart`, `panorama.dart`, `visao_geral.dart` |
| 2 | `MN/presentation/pages/news_focus_page_calendar.dart`, `MN/presentation/widgets/calendar_event_labels.dart`, `lib/shared/portfolio/calendar_categories.dart`, `ownership_section.dart`, `next_earnings_badge.dart` e os blocos novos deles | `panorama_calendario.dart`, `raio_x_controle.dart` |
| 3 | `F/explore_fire_tax/presentation/pages/explore_page.dart` e `explore_page_alerts.dart`, `F/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart`, `MN/domain/services/technical_indicators_service.dart`, a parte de alertas de `MN/data/repositories/live_market_repository_impl.dart`, `F/notices/` inteira, `F/auth/domain/usecases/sign_out_usecase.dart` e `F/auth/presentation/bloc/auth_bloc.dart`, `lib/app/app.dart`, `portfolio_overview.dart` e `router/app_router.dart`, `lib/core/widgets/app_shell*.dart` (só o sino), `lib/core/notifications/push_service.dart`, `lib/core/di/`, `android/`, `ios/`, `web/` | `avisos.dart`, `explorar.dart`, `moldura.dart` |
| 4 | `MN/presentation/widgets/bcb_macro_section.dart` e `dados_de_mercado_widgets.dart`, `options_section.dart`, `options_drawer.dart` e os blocos novos deles | `panorama_curva.dart`, `raio_x_opcoes.dart` |

`security_raiox_pane*.dart`, `cnt_analytical_charts.dart`, `cnt_terms.dart`, `app_destination.dart`, `screens.dart` e os modelos e fontes de `MN/data/` não são de ninguém: ficam como estão. Gráfico novo, como as barras de compra e venda da Onda 2, vai em arquivo da onda. Testes novos vão em arquivo novo. Cada onda marca só a própria seção de `tasks.md`; `design.md` não muda.

### O que cada onda precisa saber

- **Onda 1.** `LiveMarketRepository.fetchNewsFeed(NewsFeedQuery)` pede a versão 3, com os filtros. `fetchNews` continua na 2, e é o que as telas usam hoje: a troca é desta onda, nos dois blocos, e a injeção não muda. `NewsItemEntity.insight` é nulo no item do feed de reserva. `maxItems` corta a lista do Raio-X em 5 sem marcar cobertura parcial. Item sem importância ou sem tipo não passa pelo filtro correspondente. `FeedItems.unavailable` traz `brapi` quando a fonte falha. O calendário não tem versão 3: não mudar o pedido dele.
- **Onda 2.** `MarketEventEntity` tem `status`, `fiscalPeriod`, `callDate`, `tradingStart`, `tradingEnd` e `priceUnit`. A API já manda `confirmation` igual a `confirmed`, que hoje aparece como "A confirmar": corrigir em `calendar_event_labels.dart`. A data anterior de um resultado remarcado vem só no título. A categoria nova entra em `calendar_categories.dart`. `LoadNextEarnings` devolve o próximo resultado ainda não publicado em até um ano; `confirmation` diz se é estimado. Em `InsiderMonth`, mês sem negociação não vem: completar os 24 na apresentação. O grupo pode ser `fiscalCouncil`, `statutoryBody` ou `unknown`, além dos três do plano. Sem um dos blocos, o outro continua.
- **Onda 3.** O servidor é quem dispara: `lastFiredAt` e `firedValue` são só de leitura e nunca saem em `toFirestore`. Reativar é gravar `active: true`. `AlertRuleType` já tem os três valores novos, que o avaliador do aparelho ignora; o formulário lista as opções à mão e não mudou. `PriceAlertEntity.maxActive` é 50. `kind` do aviso é texto livre até a API definir os valores. A lista traz até 200 avisos sem ordem no servidor, porque as regras exigem o filtro por titular e não há índice composto: a API precisa manter no máximo 200 por titular, ou o mais novo pode ficar de fora. Apagar o registro do aparelho **antes** de encerrar a sessão: depois as regras recusam. Se `/avisos` abrir como rota, ela é só desta onda.
- **Onda 3, push.** Só ter `firebase_messaging` no app já muda o que é gerado: o Android ganha as permissões e os serviços do pacote no manifesto, e as duas plataformas podem criar o token sozinhas ao abrir. Desligar isso é configuração de plataforma, que a Onda 0 não podia mexer: `firebase_messaging_auto_init_enabled` igual a `false` no manifesto do Android e `FirebaseMessagingAutoInitEnabled` igual a `NO` no `Info.plist`. Fazer antes de publicar versão para Android ou iOS.
- **Onda 4.** `OptionsOverview.expirations` vazio, com `no_options`, é o ativo sem opções: a seção não aparece. O preço do ativo vem na grade (`OptionChain.underlyingPrice`), e não na visão geral. `theta` é por ano e `vega`, por 1,00 de volatilidade. Série sem negócio tem preço nulo e pode ter contratos em aberto; a API não manda a data do último negócio de cada série. Na curva, `ipcaRealRatePct` e `impliedInflationPct` já podem ser nulos: o gráfico deixa o vão, em vez de desenhar zero.

### Revisão de 31/12/2026 da Onda 3

O titular decidiu que **o iOS fica fora por enquanto**: a entrega é Web e Android. Não há chave APNs. A chave de Web Push existe, e a parte pública dela está no app. Esta seção vale sobre as notas e sobre "Onda 3" quando houver diferença.

No aplicativo de iOS não há pedido de permissão, token nem registro em `devices`. A caixa de avisos lê o Firestore e funciona igual. O app aberto pelo navegador do iPhone é Web: vale o que o navegador aceitar.

| Arquivo | O que muda com a decisão |
|---|---|
| `ios/Runner/Info.plist` | Só `FirebaseMessagingAutoInitEnabled` igual a `NO`. Sem `aps-environment`, sem modo de segundo plano |
| `lib/core/notifications/push_service.dart` | Fora de Web e Android responde "sem suporte" e não chama o SDK |
| `F/notices/presentation/widgets/push_card.dart` | Sem suporte, diz que os alertas disparados ficam em Avisos |
| `android/` | Criação automática de token desligada, permissão declarada, canal `avisos` criado ao abrir, ícone próprio |
| `web/firebase-messaging-sw.js` | Mensagens em segundo plano e toque. A versão do SDK e a configuração são as do app, e um teste confere |

Desvios do plano, pelo código de hoje:

| Plano | Como fica | Por quê |
|---|---|---|
| A permissão é pedida ao criar o primeiro alerta | Com o primeiro alerta, a aba Alertas mostra a explicação e o botão "Ativar notificações". O pedido sai só do toque nele | O navegador exige um gesto direto. Depois da gravação do alerta ele já não vale |
| O toque no push abre o Raio-X do ativo | Abre a caixa de avisos. O Raio-X abre de cada aviso | `PushMessage` da API leva só título, texto e `alertId`, sem ticker |
| `/avisos` é uma rota própria | `/avisos` leva à Visão geral e abre a caixa por cima. Com o app aberto, o toque abre a caixa sobre a tela atual | A caixa é um painel e precisa de uma tela embaixo |
| - | O registro usa o token de registro do FCM (`getToken`), que o pacote marca como obsoleto | O substituto devolve outro identificador (FID). O contrato e o servidor usam `token` |
| - | Ao sair, o app apaga o registro e também o token. A espera tem prazo | Sem rede, a gravação do Firestore não termina. Sem o token, o push não chega |
| Os preços da carteira alimentam a lista de alertas | O preço da lista é o do catálogo, só para leitura | A avaliação no aparelho saiu, e com ela a escuta da carteira |
| O contador de Explorar é de preços atingidos | É de alertas disparados à espera de "Reativar" | O estado vem do Firestore |
| `cnt_leads.dart`, `cnt_voice.dart` e `openspec/contracts` | Só `cnt_voice.dart` ganha o texto da caixa vazia | Nenhum termo novo de mercado: `CntTerm` não muda |

O que o app espera da API:

- `notices`: `title` e `createdAt` (Timestamp) obrigatórios, além de `ownerId`. `body`, `ticker`, `price`, `tradedAt`, `alertId` e `readAt` são opcionais. `readAt` ausente ou nulo é não lido. **`kind` não muda nada na tela**: qualquer valor serve.
- `priceAlerts`: `lastFiredAt` diz que já disparou. Preço, Bazin, Graham e P/VP descansam com `active: false` e pedem "Reativar". Variação do dia e provento continuam com `active: true`, e a lista mostra o último disparo. `active: false` sem `lastFiredAt` é alerta desligado. `firedValue` está na unidade da regra: moeda do ativo em preço e provento, múltiplo em P/VP e pontos percentuais em variação do dia, com ou sem sinal.
- Push: `message.token`, com `notification.title` e `notification.body`. O canal do Android é `avisos`, que já é o padrão do app. Nenhum link é necessário.

### Podem correr juntas?

As ondas 1, 2 e 4, sim, a partir da `main` com a Onda 0: nenhum arquivo do app está em duas linhas. A Onda 3 não encosta nos arquivos delas, mas depende do servidor: a Onda 3 da API, que avalia e grava os avisos, e as regras do Firestore publicadas. Antes disso, a leitura de avisos volta como falha de permissão.

`market_news_focus_treasury_calendar_test.dart` cobre o assunto das ondas 1, 2 e 4, e `technical_and_alerts_test.dart`, o das ondas 1 e 3. Cada uma ajusta só a asserção do próprio assunto e diz no PR.

### Diferenças entre o plano e a API

| Plano | API | Como ficou |
|---|---|---|
| Calendário e notícias na versão 3 | O calendário só reconhece a 2 | Só as notícias pedem a 3 |
| Data remarcada mostra a anterior | Vem só no título, "(antes: dd/mm)" | Sem campo próprio |
| Resultado "confirmada" ou "estimada" | `confirmation` tem `confirmed`, `estimated`, `scheduled` e `unknown`; o estado do balanço vem à parte, em `status` | Os dois campos existem |
| Três grupos de administradores | Seis valores de `roleGroup` | `InsiderRole`; o que o app não conhece vira `unknown` |
| Encaixe de opções só quando houver vencimentos | Só a leitura diz se há | O encaixe entra em ação e ETF da B3, e a seção some sozinha |
| Encaixes em `security_raiox_pane_body.dart` | - | Controle entrou em `_business.dart` e o próximo resultado, em `_layout.dart`, onde cada parte é desenhada |
| Juro real e implícita sempre com valor | Nulos sem contrato para o prazo | Entidade e gráfico aceitam o vão |
| Preço do ativo nas opções | Nulo na visão geral, presente na grade | Só `OptionChain` o tem |

Fora desta mudança, o contrato registrou o que faltava da tarefa 2.5 de `pendencias-da-carteira`: `evidence` nos quatro esquemas de retorno, `verified` no retorno diário e a leitura nova de `lastPtaxDate`. O app já lia `evidence`; nenhuma tela mudou.

## Onda 0 · Dados e encaixes (sozinha)

- Contrato HTTP: notícias `feedVersion=3`, calendário com os campos novos, `/market/ownership/{ticker}`, `/market/options/{ticker}` e `/chain`, `yieldCurves` com `provenance` e `referenceDate`.
- `openspec/contracts/firestore-contract.json`: `AlertRuleType` ganha `day_up_pct`, `day_down_pct`, `dividend_announced`; `priceAlerts` ganha `lastFiredAt` e `firedValue` (escritos pelo servidor); coleções novas `notices` e `devices`, com os campos do design da API e limite de 200 avisos por titular.
- Dados: leitura de notícias v3 e do calendário em `MN/data/repositories/live_market_repository_impl.dart` e modelos; controle e opções em `MN/data/datasources/market_remote_datasource.dart`; avisos e aparelhos em arquivos novos de `F/notices/data/` e `domain/`.
- `pubspec.yaml`: `firebase_messaging`.
- `CntTerm`: Volatilidade implícita, IV Rank, Strike, Delta, Contratos em aberto, Free float.
- Encaixes em `F/assets/presentation/widgets/security_raiox_pane_body.dart`, com o conteúdo antigo intacto: notícias do ativo, controle (só ações da B3) e opções (só quando houver vencimentos).

## Onda 1 · Notícias

Dono: `MN/presentation/pages/news_focus_page_news.dart`, `MN/presentation/widgets/market_indices_and_news_row.dart`, arquivo novo `F/assets/presentation/widgets/security_news_section.dart`.

- Item: selo do tipo de evento, título, duas linhas de resumo, veículo e hora. Relevância 4 e 5 levam o marcador de destaque; não há cor de ganho ou perda no sentimento, só o rótulo na ajuda.
- Filtro "Relevantes" (relevância mínima 4), desligado por padrão, e filtro por tipo de evento. Os dois vão à API.
- Toque no item abre `showCntRightDrawer`: pontos principais, ativos citados e a lista de fontes, cada uma com link.
- Item com `generated` verdadeiro mostra "Resumo gerado por IA a partir das fontes".
- Item do feed de reserva (sem tipo nem resumo) aparece como hoje.
- Raio-X: as 5 notícias mais recentes do ativo, com "Ver todas" levando a Notícias filtrada pelo ativo.

## Onda 2 · Agenda e controle

Dono: `MN/presentation/pages/news_focus_page_calendar.dart`, `F/assets/presentation/widgets/security_raiox_pane_layout.dart` (só o cabeçalho), arquivos novos `F/assets/presentation/widgets/ownership_section.dart` e `F/assets/presentation/bloc/ownership_bloc.dart`.

- Calendário: resultado com "confirmada" ou "estimada"; resultado publicado ganha o estado; data remarcada mostra a anterior. Categoria nova "Subscrições", com o período de negociação do direito e o preço.
- Cabeçalho do Raio-X: "Resultado em dd/mm" e, se for o caso, "estimada".
- Seção "Controle" no Raio-X:
  - Administradores: barras mensais de 24 meses, compras para cima e vendas para baixo, por grupo (controlador, conselho, diretoria). Sem cor de ganho e perda.
  - Acionistas: os 15 maiores, com percentual total; Free float em destaque; data de referência.

## Onda 3 · Alertas e avisos

Dono: `F/explore_fire_tax/presentation/pages/explore_page_alerts.dart`, `F/explore_fire_tax/presentation/bloc/price_alerts_bloc.dart`, a parte de alertas de `lib/app/app.dart`, `lib/app/portfolio_overview.dart` e `lib/app/router/app_router.dart`, a pasta nova `F/notices/presentation/`, o arquivo novo `lib/core/notifications/push_service.dart`, o sino em `lib/core/widgets/app_shell.dart`, e a configuração de plataforma (`android/`, `ios/`, `web/firebase-messaging-sw.js`).

- A avaliação de alerta no aparelho sai. O estado do alerta (ativo, disparado, com hora e preço) vem do Firestore.
- Formulário: regras atuais mais "Alta no dia maior que", "Queda no dia maior que" e "Provento anunciado" (sem valor). Qualquer ticker do catálogo, não só da carteira.
- Alerta disparado aparece com hora e preço e o botão "Reativar".
- Limite de 50 ativos; ao chegar nele, o formulário explica e não cria.
- Sino no cabeçalho com contador de não lidos. Abre a caixa de avisos em `showCntRightDrawer`: lista por data, toque leva ao Raio-X do ativo e marca como lido; "Marcar todos como lidos".
- Push: a permissão é pedida ao criar o primeiro alerta, depois de uma frase que explica o motivo. Negada, o app não pede de novo; a tela de alertas mostra como ligar nas configurações do sistema.
- O registro do aparelho é gravado em `devices` ao conceder a permissão e a cada troca; apagado ao sair da conta.
- Toque no push abre o Raio-X do ativo, por rota do `GoRouter`.
- A rota `/avisos` existe para o link direto e abre a mesma caixa.
- O alerta de exemplo do visitante (ITUB4) sai.

## Onda 4 · Opções e curva de juros

Dono: arquivos novos `F/assets/presentation/widgets/options_section.dart`, `options_drawer.dart` e `F/assets/presentation/bloc/options_bloc.dart`; `MN/presentation/widgets/bcb_macro_section.dart` (só a curva).

- Raio-X, visão Técnica: "Volatilidade implícita" com o valor, o IV Rank e a data do pregão; botão "Opções".
- Painel lateral: seletor de vencimento; `CntSegmentedTabs` com Calls e Puts; tabela com Strike, último, Volatilidade implícita, Delta e Contratos em aberto; a linha do strike mais próximo do preço do ativo vem marcada. Série sem volatilidade mostra "—".
- Ativo sem opções: a seção não aparece.
- Curva de juros: linha da taxa prefixada por prazo; juro real e inflação implícita só nos pontos em que vierem; data de referência; sai o estado "Curva de juros indisponível" quando houver pontos.

## Validação

O bloco "Validação" de `brapi-fundamentos/design.md` deste repositório. Onda 3, em aparelho: Android recebe o push de um alerta de teste com o app fechado; Web com o app aberto em outra aba. O iOS fica fora (revisão de 31/12/2026).
