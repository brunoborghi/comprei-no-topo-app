# Design: Recargas e configuração pela plataforma (app)

Ler `levantamento.md` e `proposal.md` desta pasta e `recargas-e-configuracao/design.md` em `comprei-no-topo-api` (catálogo de chaves em D0.1, rotas em D0.3, mercados em D1A.5). As linhas citadas são de 31/12/2026: confirme antes de editar.

## Regras gerais

- Teste antes do código: domínio, `bloc_test` e widget, no molde dos vizinhos.
- Nenhum ticker, saldo, valor ou e-mail do titular em código, teste, captura ou PR.
- A Onda 0 não muda comportamento: os padrões de `RemoteSettings.defaults` são os valores de hoje. Cada onda 1 troca os que são dela.
- As ondas 1 não mudam `lib/app/app.dart`, `lib/core/di/register_module.dart`, `injection.config.dart`, `openspec/contracts/*` nem `lib/core/config/remote_settings.dart`. O que precisarem desses arquivos entra na Onda 0. Os padrões de cada trilha ficam em arquivo próprio, em `lib/core/config/remote_defaults/` (D0.2).
- Nenhum token visual novo. Fora de `lib/core/theme`, zero cor, tamanho, raio, espaço ou duração escritos à mão. Os intervalos de recarga não são duração de movimento e vêm de `RemoteSettings`.
- Nenhum cálculo em `build()`. Temporizador e hover isolados, como hoje.
- Nenhum preço, variação ou notícia de exemplo quando a API não responde.

## Onda 0 · Fundação (sozinha, depois da Onda 0 da API)

### D0.1 Contratos

`openspec/contracts/openapi.yaml`: as oito rotas de D0.3 da API. `openspec/contracts/firestore-contract.json`: `system/config`, `system/config/revisions`, `system/access`, `market/shared/usage/brapi/days` e `market/shared/usage/ai/days`, como documentos que só a API lê e escreve. Captura e SHA-256 como nas mudanças anteriores.

### D0.2 Configuração remota

- `lib/core/config/remote_settings.dart`: `RemoteSettings` (Dart puro, `Equatable`), um campo tipado por chave `client` do catálogo, mais `revision`. `RemoteSettings.defaults` com os valores de hoje:

| Campo | Chave | Onda 0 | Depois |
|---|---|---|---|
| `b3Refresh` | `refresh.b3Seconds` | 15 s | 60 s (1A) |
| `usRefresh` | `refresh.usSeconds` | 15 s | 60 s (1A) |
| `continuousRefresh` | `refresh.continuousSeconds` | 15 s | 60 s (1A) |
| `cardsRefresh` | `refresh.cardsSeconds` | 15 s | 300 s (1A) |
| `closedRefresh` | `refresh.closedSeconds` | 15 s | 0 (1A) |
| `chartMinRefresh` | `refresh.chartMinSeconds` | 15 s | 15 s |
| `keepNews`, `keepMacro`, `keepProfile`, `keepHistory`, `keepEvents`, `keepFinancials` | `clientCache.*` | 0 | 300, 900, 600, 3600, 3600, 3600 s (1B) |
| `defaultStrip`, `highlights` | `lists.*` | listas de hoje | iguais |
| `priceAlertsLimit` | `limits.priceAlerts` | 100 | 100 |
| `cdiFallbackPct`, `ipcaFallbackPct` | `finance.*` | 11,25 e 4,50 | 12,15 e 4,50 (1D) |
| `fireMonthlyIncome`, `fireWithdrawalPct`, `fireContribution`, `fireRealReturnPct` | `finance.fire.*` | 8000, 4, 3000, 6,5 | iguais |
| `grahamFactor`, `desiredDyPct` | `finance.valuation.*` | 22,5 e 6 | iguais |
| `maintenance`, `pauseImports`, `pauseTransactions`, `aiEnabled`, `newsEnabled`, `riskEnabled`, `fireEnabled`, `fundamentalsEnabled` | `flags.*` | falso nos três primeiros, verdadeiro nos demais | iguais |

  Enquanto a onda dona não entra, o app ignora o valor da API para as chaves dela e usa o da coluna "Onda 0". Cada onda 1 passa a ler as suas.
- Cada trilha edita só o seu arquivo em `lib/core/config/remote_defaults/`: `refresh_defaults.dart` (1A), `cache_defaults.dart` (1B) e `platform_defaults.dart` (1D). Nele estão os padrões e `adopted`, o conjunto das chaves que o app já usa, vazio na Onda 0. Adotar é pôr a chave em `adopted` e, se for o caso, trocar o padrão. `test/core/config/remote_settings_test.dart` acompanha.
- `b3Hours` e `usHours` (`session.*`, da 1A) também vêm em `client` e alimentam só a regra local de pregão.
- A camada de dados não recebe o cubit: lê `SettingsApi.settingsOf(dio)`, que devolve a configuração da sessão atual ou os padrões. As telas leem o `SettingsCubit`.
- Valor ausente, de tipo errado ou fora do limite do catálogo cai para o padrão, chave a chave. Chave desconhecida é ignorada.
- `lib/core/contracts/market/market_kind.dart`: `MarketKind { b3, us, fx, crypto }` e `MarketKind.of(symbol)`, com a mesma regra de D1A.5 da API. O código da B3 é reconhecido por `^[A-Z][A-Z0-9]{3}\d{1,2}$`, porque só letras deixaria `B3SA3` como ativo dos EUA. `MarketSessions`: por mercado, `open` e `nextChangeAt`. Sem resposta da API, regra local de reserva: B3 e EUA abertos em dia de semana nos horários padrão, câmbio de segunda a sexta, cripto sempre. Se o `nextChangeAt` recebido já passou e não houve leitura nova, só aquele mercado usa a reserva.
- `lib/core/network/settings_api.dart`: `GET /api/v1/config` com `If-None-Match`. Sem retry automático.
- `lib/core/presentation/bloc/settings_cubit.dart`: `SettingsCubit`, estado `RemoteSettings` mais `MarketSessions`. Lê depois da entrada validada, a cada 300 s com o app em primeiro plano, na volta do segundo plano se a última leitura tem mais de 60 s, e 5 s depois do `nextChangeAt` mais próximo. Falha mantém o estado. Limpa ao trocar de conta. Provido em `lib/app/app.dart`, acima do shell.
- Nenhuma tela espera a configuração para abrir.

### D0.3 Faixa padrão de fonte única

`MacroStripPreferences.defaults` passa a ser o único lugar da faixa padrão e usa a mesma lista do padrão de `RemoteSettings.defaultStrip`. A lista vinda da API só chega à tela quando a 1D adotar `lists.defaultStrip`. Saem as cópias de `live_market_macro_strip.dart` e `market_indices_bloc.dart`. A seleção gravada pelo usuário continua valendo.

### D0.4 Camada de dados da administração

`lib/features/admin/domain` e `data`: entidades `AdminSetting`, `SettingsRevision`, `UsageDay`, `AiUsageDay`, `AccessLists`; `AdminRepository` com `Result`; datasource `Dio` para as sete rotas de admin; um caso de uso por operação. Erro `422` vira falha com a lista por chave; `409` vira falha de revisão.

## Onda 1 · Quatro trilhas em paralelo (depois da Onda 0)

### Onda 1A · Recarga por mercado

Dono: `lib/core/widgets/visible_refresh.dart`, `lib/core/widgets/cnt_web_refresh.dart`, `lib/shared/portfolio/portfolio_quote_pulse.dart`, `lib/features/portfolio/presentation/bloc/portfolio_quotes.dart`, `market_news/domain/services/quote_session.dart`, `market_news/presentation/bloc/market_indices_bloc.dart`, `market_reference_bloc.dart`, `market_news/presentation/widgets/brazil_market_strip.dart`, `market_news/presentation/pages/live_market_page.dart`, `live_market_page_toolbar.dart`, `live_market_page_panels.dart`, `live_market_page_layout.dart`, `market_news/data/datasources/market_remote_datasource.dart` (só o tamanho do lote de cotações).

- **D1A.1 Temporizador com mercado.** `VisibleRefreshState` ganha `MarketKind? get market`. Com mercado informado e aberto, o intervalo é o da tela, em geral o da classe, contado da última leitura. Fechado, com `closedRefresh` zero, o temporizador não recarrega e reagenda para `nextChangeAt`; com `closedRefresh` maior que zero, usa esse intervalo. A primeira leitura ao aparecer (`loadOnFirstAppearance`) acontece sempre. Quando o pregão vira, há uma leitura: na abertura e, uma vez, depois do fechamento, inclusive para quem volta à tela horas depois. Sem ela, o preço de antes da virada ficaria até o dia seguinte. A conta é de `MarketRefreshClock`, em `core/contracts/market/market_refresh.dart`. Sem o `SettingsCubit` acima, os mercados contam como abertos. A regra de visibilidade não muda.
- **D1A.2 Pulso da carteira.** A cada batida, o pulso pede só os tickers dos mercados abertos cujo intervalo venceu, e guarda as cotações dos outros. `requestQuotes` ganha `markets` e `symbols`. Um ativo da classe cripto é cripto mesmo com código sem `-USD`. No Mercado, os símbolos da faixa entram no mesmo pedido. O intervalo é o menor entre as classes abertas presentes na carteira e nos quatro índices. Sem nenhum mercado aberto, espera o `nextChangeAt` mais próximo. A primeira carga e o botão de atualizar pedem todos.
- **D1A.3 Um pedido só.** `_quoteChunkSize` passa de 25 para 100, e o corte do datasource, de 35 para 100. A API aceita 105.
- **D1A.4 Faixa de índices.** `MarketIndicesBloc` usa as cotações que o estado da carteira já tem para os símbolos em comum e pede só os que faltam. O botão "Atualizar índices" pede todos. As cotações novas da carteira chegam à faixa sem outro pedido. A faixa padrão vem de `RemoteSettings.defaultStrip`, inclusive se mudar com a tela aberta, e só para quem não gravou a sua. O valor da API passa a valer quando a 1D adotar `lists.defaultStrip`.
- **D1A.5 Sem preço de reserva.** Saem `fallbackPrice` e `fallbackChangePct`. Índice sem resposta mostra o estado sem dado que o cartão já tem, "Indisponível".
- **D1A.6 Gráfico do Mercado.** Símbolo da B3: intervalo `b3Refresh`, sem seletor. Demais: seletor com 15, 30 e 60 s mais o intervalo da classe, sem as opções abaixo de `chartMinRefresh`, e padrão no intervalo da classe. O mercado é o do símbolo resolvido pela API. Mercado fechado segue D1A.1.
- **D1A.7 Cartões com minigráfico.** `cardsRefresh`, e só com a B3 aberta.
- **D1A.8 Rótulo de sessão.** `QuoteSessionClock` usa `MarketKind.of` e `MarketSessions`. `^BVSP` passa a seguir a B3.
- **D1A.9 Puxar para atualizar na Web.** `CntWebRefresh` deixa de recarregar a página. Dispara a mesma releitura do botão: carteira, cotações e a recarga da tela visível, ignorando a guarda de 1B. `ScreenRefresh`, um `Listenable` em `lib/core/widgets/visible_refresh.dart`, avisa os temporizadores visíveis. `ScreenReload`, de `portfolio_scope.dart`, relê a carteira e, depois dela, as cotações. Uma tela sem temporizador, como Notícias, precisa ouvir `ScreenRefresh` para reler o que mostra: isso é da 1B, com `fresh`.
- Padrões que mudam: `b3Refresh`, `usRefresh` e `continuousRefresh` 60 s; `cardsRefresh` 300 s; `closedRefresh` 0.
- **Retorno da recarga.** O catálogo não aceita `refresh.b3Seconds` abaixo de 30 s. A B3 volta no máximo a 30 s pela configuração; os 15 s de antes valem só para `usSeconds` e `continuousSeconds`, e `cardsSeconds` não passa de 60 s para baixo.
- Fora da lista "Dono", por falta de alternativa: `portfolio_event.dart`, `portfolio_view.dart` e `portfolio_scope.dart` (D1A.2 e D1A.9), `live_market_macro_strip.dart` (D1A.5), `cnt_tradingview_types.dart` (D1A.6), `live_market_portfolio_chips.dart` (D1A.8) e a assinatura de `requestQuotes` em sete histórias do Widgetbook.

Testes (`fakeAsync`): B3 aberta, 5 minutos visível, 5 pedidos de cotação; B3 fechada, 1 pedido ao aparecer e nenhum em 30 minutos; carteira só com B3 num sábado e `BTC-USD` na faixa, o pulso pede só `BTC-USD`; abertura às 10h dispara uma leitura sem ação do usuário; 60 tickers saem em 1 pedido; faixa com os 5 padrões e carteira carregada pede só `BTC-USD`; índice sem resposta mostra "Indisponível"; `^BVSP` às 11h de Brasília é "dia"; puxar na Web não chama `window.location.reload`.

### Onda 1B · Guarda de leitura e cargas por aba

Dono: `market_news/data/datasources/market_reads.dart`, `market_remote_datasource.dart` (tudo menos o lote de cotações), `market_news/data/repositories/live_market_repository_impl.dart`, `market_intelligence_repository_impl.dart`, `market_news/presentation/pages/news_focus_page.dart`, `news_focus_bloc.dart`, `market_series_bloc.dart`, `explore_fire_tax/domain/usecases/load_explore_profiles.dart`, `explore_catalog_bloc.dart`.

1A e 1B tocam `market_remote_datasource.dart`: 1A só a constante do lote de cotações, 1B o restante. Quem entrar depois refaz a base.

- **D1B.1 Guarda por sessão.** `MarketReads.get` ganha `keep` (prazo) e `fresh` (ignora e substitui). A chave é a de hoje: sessão, URL e consulta ordenada. Até 200 entradas, a mais antiga sai. Limpa ao trocar de conta. Resposta de erro não é guardada.
- **D1B.2 Prazo por leitura.**

| Leitura | Prazo |
|---|---|
| `news`, `calendar` | `keepNews` |
| `macro`, `treasury`, `investor-flow` | `keepMacro` |
| `profile`, `fii`, `ownership`, `options`, `fundamentals`, `catalog`, `screener` | `keepProfile` |
| `candles` com intervalo `1d` ou `1wk` | `keepHistory` |
| `events` | `keepEvents` |
| `financials` | `keepFinancials` |
| `quotes`, `candles` intraday, busca | sem guarda |

- **D1B.3 Pedido em voo para todas.** `catalog`, `profile`, `events`, `financials`, `news` e `calendar` passam por `MarketReads`. Dois leitores da mesma URL compartilham a resposta mesmo com `CancelToken` diferentes; cancelar um não cancela o outro, como já é com `macro`.
- **D1B.4 Atualização manual.** Todo botão de atualizar e a releitura de D1A.9 usam `fresh`.
- **D1B.5 Panorama por aba.** Sai `MarketSeriesRequested.all()` da criação da página. Cada seção (`macro`, `treasury`, `flow`) é pedida quando a aba aparece pela primeira vez. Notícias, agenda e Focus também: só a aba inicial carrega ao abrir. A mudança dos tickers da carteira recarrega só as abas já abertas.
- **D1B.6 Páginas de notícias e agenda.** Medir, com a carteira de teste, quantas páginas o laço automático pede. Se passar de 2, a lista carrega a página seguinte ao chegar perto do fim, e o laço sai.
- **D1B.7 Explorar.** As linhas visíveis sem fundamentos são preenchidas primeiro por `GET /api/market/screener`, uma chamada por página. Só as que continuarem sem dado pedem `profile`, 4 em paralelo, com a guarda de D1B.2.
- Padrões que mudam: os seis `keep*`.

Como ficou:

- A guarda é uma por cliente HTTP, comum aos repositórios. O prazo é conferido a cada leitura com `SettingsApi.settingsOf`. A troca de conta é notada na leitura seguinte, que começa vazia; a resposta atrasada da conta anterior não entra.
- `fresh` vai no sinal de cancelamento da leitura (`CancellationSignal.fresh`, ligado por `LatestMarketRead.start(fresh: true)`) e chega à guarda como `FreshReadToken`. É falso por padrão. Só o ligam o toque em atualizar, puxar a página na Web e a recarga do gráfico aberto, que pede de novo o ativo e o período à vista. Sem isso, o gráfico diário repetiria a resposta por até 1 hora.
- Resposta `200` em que a fonte falhou não é guardada: cobertura `unavailable`, catálogo `expired` ou `interrupted` e série sem velas.
- `catalog`, `profile`, `events` e o balanço sem período mantêm a nova tentativa automática que já tinham.
- A aba Notícias também pede o Focus, porque o resumo do dia usa as projeções. "Economia" pede Focus e taxas, que são a mesma rota; "Tesouro e B3" pede Tesouro e fluxo.
- Puxar a página na Web (D1A.9): o Panorama ouve `ScreenRefresh` e relê, com `fresh`, tudo o que a aba à vista mostra.
- D1B.6: a página de notícias passou de 50 para 100, o máximo da API, e é a mesma para todos os leitores. Com a medição de `validacao.md`, o laço ficou.
- D1B.7: as listas do Explorar já vinham do buscador e não pedem `profile`. Entrou só o teste. O perfil continua no comparador e nos alertas.
- Fora da lista "Dono", com aval: `cancellation_signal.dart`, `market_read.dart`, `market_transport.dart`, `live_market_bloc.dart` e `explore_comparison_bloc.dart`.

Testes: Visão geral e Panorama abertos em sequência fazem 1 `news`; Raio-X do mesmo ativo aberto duas vezes em 5 minutos faz 1 `profile` e 1 `candles` diário; Proventos e Extrato fazem os lotes de `events` uma vez; `fresh` refaz; troca de conta esvazia; Panorama aberto em Notícias não pede `treasury`; 60 linhas no Explorar com o buscador respondendo fazem 0 `profile`.

### Onda 1C · Administração

Dono: `lib/features/admin/presentation/**`, `lib/app/admin_panel.dart`, as entradas de Widgetbook da administração.

`/admin` ganha abas com `CntUnderlineTabs`, que rolam na largura do celular (cinco rótulos não cabem em `CntSegmentedTabs`), a aba na URL (`/admin?tab=`): `estado` (o cartão de hoje), `config`, `acesso`, `consumo`, `historico`. Cada aba carrega ao ser aberta.

- **D1C.1 Configurações.** Um `CntSectionCard` por grupo do catálogo, na ordem: Tempos, Pregão, Recarga, BRAPI, Chaves, IA, Listas, Limites, Financeiros. Cada linha: nome, valor atual com unidade e um selo de origem ("Plataforma", "Deploy" ou "Padrão").
  - Editar abre o painel lateral (`showCntRightDrawer`; folha inferior no celular) com `CntFieldWell`, o padrão, o mínimo e o máximo, e "Voltar ao padrão".
  - As alterações ficam pendentes. Uma barra fixa mostra quantas são, com "Revisar e salvar" e "Descartar".
  - Revisar lista chave, valor atual e valor novo. Salvar envia um `PUT` com `baseRevision`.
  - `409`: aviso de que a configuração mudou, recarrega e mantém as pendentes para nova revisão. `422`: o erro aparece na linha, com o limite.
  - Nome e ajuda de cada chave em `admin_setting_labels.dart`. Chave que o app não conhece aparece com o próprio nome técnico e continua editável pelo tipo.
  - A origem de uma chave (`env`) não trava a edição: o valor da plataforma vale sobre o do deploy. "Voltar ao padrão" só aparece na chave com valor da plataforma e retira esse valor; se o deploy definir a chave, vale o dele.
  - `409` com `config_from_deploy` não é conflito de revisão e tem mensagem própria.
  - Depois de salvar, o app relê a configuração do cliente (`SettingsCubit.refresh()`).
  - Com `source = env`, a aba avisa que a plataforma está ignorada pelo deploy e não oferece edição.
- **D1C.2 Acesso.** Duas listas, Liberados e Administradores. Incluir por e-mail; remover com confirmação. Itens do deploy e o próprio e-mail aparecem travados, com o motivo. Aviso fixo: a saída vale em até 1 minuto e o acesso em curso termina em até 1 hora. Outro aviso diz que quem for liberado só pela tela ainda não lê a própria carteira direto do banco, porque as regras do Firestore são publicadas com o deploy.
- **D1C.3 Consumo.** BRAPI: restante do mês, enviados hoje sobre o teto, e barras empilhadas por dia e classe (cotação, histórico, eventos, perfil, detalhe), com 7, 30 ou 90 dias. IA: chamadas por dia e rota, reservas, falhas e tokens. Gráficos de `lib/core/widgets/cnt_analytical_charts.dart`, com as cores de dados do tema, `RepaintBoundary`, leitura em `Semantics` e a tabela dos mesmos números abaixo. As datas são UTC e a tela diz isso. Dia com total e sem quebra por classe entra hachurado, como "Sem detalhe"; dia sem registro fica vazio; classe que nenhum dia informa não aparece na legenda.
- **D1C.4 Histórico.** Revisões, da mais recente: quando, quem e as chaves alteradas com valor anterior e novo. "Carregar mais" de 20 em 20, até as 100 que a API devolve. Só a configuração tem histórico; a tela diz que as listas de acesso não têm.
- Estado: `AdminSettingsBloc` (carregar, editar, voltar ao padrão, descartar, salvar), `AdminAccessCubit`, `AdminUsageCubit`, `AdminHistoryCubit`. Estados selados, sem `dynamic`.
- Nada aqui é dinheiro do titular: a máscara de valores não se aplica.

Testes: lista por grupo; edição pendente e descarte; `422` na linha certa; `409` recarrega e mantém pendentes; chave desconhecida aparece; `source = env` sem edição; próprio e-mail travado; consumo com 0, 1 e 90 dias; investidor comum não abre `/admin?tab=config`.

### Onda 1D · Chaves, listas e padrões financeiros

Dono: `lib/core/widgets/app_shell.dart` (só o aviso de manutenção), as entradas de importação e de lançamento, os cartões de IA (`ai_market_briefing_card.dart`, `ai_asset_analysis_card.dart`), `lib/core/navigation/app_destination.dart`, `market_news/presentation/bloc/brazil_reference.dart`, o repositório de alertas (só o limite), `portfolio/domain/entities/yield_curve_config.dart`, `portfolio/data/models/portfolio_asset_model.dart`, `portfolio_transaction_model.dart`, `assets/presentation/widgets/custom_products_overlay.dart`, `portfolio/domain/entities/fire_goal.dart`, `fire_simulator_cubit.dart`, `security_valuation_service.dart`, `security_profile_bloc.dart`.

`app_shell.dart` é override protegido (Categoria A): só entra o aviso, sem mexer em layout, gestos ou animações.

- **D1D.1 Chaves.**

| Chave | O que a tela faz |
|---|---|
| `maintenance` | Aviso no topo do shell, com `CntNotice`. As ações de escrita continuam mostrando a recusa da API, como hoje |
| `pauseImports` | A entrada de importação mostra o aviso e o botão fica desabilitado |
| `pauseTransactions` | O lançamento rápido e a edição mostram o aviso e não enviam |
| `aiEnabled` falso | Os cartões de IA não aparecem |
| `newsEnabled` falso | As listas de notícias mostram o estado vazio "Notícias desligadas pelo administrador" |
| `riskEnabled`, `fireEnabled` falso | O destino sai do menu, de Mais e da busca; a rota direta mostra o estado restrito |
| `fundamentalsEnabled` falso | As seções de fundamentos não aparecem |

- **D1D.2 Listas e limites.** "Destaques" lê `highlights`. O limite de alertas lê `priceAlertsLimit`.
- **D1D.3 Padrões de tela.** Meta FIRE, simulador e valuation usam os valores da configuração só como valor inicial. O que o usuário gravou não muda.
- **D1D.4 CDI e IPCA de referência.** Depende da tarefa 1E.3 da API. A referência padrão deixa de ser constante da entidade: o mapeamento em `data/models` recebe `cdiFallbackPct` e `ipcaFallbackPct`, e `YieldCurveConfig` passa a exigir os dois. O texto de `custom_products_overlay.dart` mostra os valores em uso. Padrão do CDI passa a 12,15.

Testes: cada chave ligada e desligada; destino desligado some da busca; meta FIRE gravada não muda com outro padrão; ativo com referência gravada mantém o cálculo; ativo sem referência usa a da configuração; o texto mostra o mesmo número que o cálculo usa.

Como ficou:

- As telas leem a configuração por `context.settings`, `settingsNow`, `importPause` e `entryPause` (`lib/core/presentation/settings_context.dart`). Os avisos ficam em `PlatformCopy`.
- A API recusa toda escrita com `pauseTransactions`, inclusive a importação. Por isso essa chave também pausa a importação no app.
- Com `fundamentalsEnabled` falso, saem as seções do Raio-X e as colunas P/L, P/VP e ROE da Tabela, e o app não pede esses indicadores. O DY fica: vem da posição.
- Com `aiEnabled` falso, a importação de arquivos continua, sem a leitura pela IA.
- A referência gravada na curva manda na da configuração. Sem nenhuma das duas, vale o padrão do código. A API guarda só o tipo e a taxa da curva.
- `desiredDyPct` é o ponto de partida do Raio-X e entra entre as opções. No Comparador, ele e `grahamFactor` valem direto.
- Ligado depois, nos arquivos da 1B: `priceAlertsLimit` em `live_market_repository_impl.dart`; `newsEnabled` e `aiEnabled` em `news_focus_page.dart`. Com notícias desligadas, a aba não consulta a rota e perde o "Atualizar", a contagem e a frase; com a IA desligada, a lista ocupa a largura toda e a aba não pede o Focus.
- O limite de alertas é lido ao assinar a lista, o que acontece na entrada, antes da configuração. Um valor diferente do padrão só vale quando a lista é recarregada. Assinar de novo na chegada da configuração exige `lib/app/app.dart`.

## Onda 2 · Fecho (sozinha)

- Apagar as constantes que ficaram sem uso e a regra local de pregão que virou reserva duplicada.
- `docs/arquitetura-e-design.md`: seção curta sobre `RemoteSettings`, a regra de recarga por mercado e a guarda de leitura.
- `validacao.md`: na Web, pela aba de rede, contar os pedidos a `/api/` em 10 minutos na Visão geral e no Mercado, com o pregão aberto e fechado, antes e depois. Sem valores do titular.

## Retorno

Pela tela de administração: `refresh.*` perto dos valores antigos (`b3Seconds` 30, `usSeconds` e `continuousSeconds` 15, `cardsSeconds` 60, `closedSeconds` 300) e `clientCache.*` em 60 s devolvem um ritmo próximo do anterior sem publicar o app. A B3 não volta a 15 s: o mínimo do catálogo é 30.

## Validação

`flutter analyze` sem avisos, `flutter test` 100% verde, `node tool/contracts/check.cjs`, `node tool/architecture/check.cjs`, `node tool/design/literals_check.cjs` (o inventário não cresce) e `openspec validate recargas-e-configuracao --strict`. `openspec validate --all --strict` já falha em `origin/main` por specs alheias; não corrigir aqui. As ondas 1C e 1D conferidas em 375, 1024 e 1440 px, nos dois temas, com Widgetbook para cada estado novo.
