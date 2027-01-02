# Catálogo inicial

Versão legível do que a onda 1 transcreve para `openspec/contracts/analytics-events.json`. Depois da onda 1, o JSON é a fonte e este arquivo é histórico.

Convenções: nomes em inglês e `snake_case` (T1); sucesso e falha separados (T2); contagens em faixas (T5); nenhum texto livre (T6); falha pelo tipo (T7); um evento por controle local (T8). Todo evento tem origem `app`, salvo os da seção 4.8 marcados como Kotlin (`android`) e os da seção 4.10 (`server`). **K** marca evento-chave no GA4.

## 1. Parâmetros

37 dimensões e 2 métricas, de 50 e 50 possíveis.

| Parâmetro | Tipo | Valores |
|---|---|---|
| `area` | enum | Nomes de tela da seção 2 |
| `tab` | id | Aba da tela ou da camada |
| `surface` | enum | Seção 3 |
| `ticker` | ticker | Código do ativo |
| `asset_class` | enum | `acoesBr`, `fiis`, `etfs`, `fundosListados`, `bdrs`, `stocksEua`, `cripto`, `tesouro`, `rendaFixa`, `previdenciaOutros` |
| `tx_type` | enum | `compra`, `venda`, `aporte`, `retirada`, `dividendo`, `rendimento`, `jcp`, `taxaCorretagem`, `desdobramento`, `grupamento`, `bonificacao`, `amortizacao` |
| `op` | enum | `create`, `edit`, `delete`, `undo` |
| `format` | enum | `xlsx`, `csv`, `json`, `pdf`, `png` |
| `kind` | enum | Lista por evento, na coluna do evento |
| `feature` | enum | `asset_analysis`, `market_briefing`, `import_mapping` (a Bússola acrescenta os dela) |
| `source` | enum | `native_backup`, `native_statement`, `preset`, `ai`, `local_fallback`. Na entrada, lista por evento |
| `stop` | enum | Parada da entrada: `partida`, `euforia`, `topo`, `arrependimento`, `paciencia`, `novo-topo`, `chegada` |
| `stage` | enum | `read`, `ai`, `review`, `apply` |
| `failure` | id | Nome do tipo de `Failure` em `snake_case` (`ai_quota_or_timeout`, `permission`, `network`...) |
| `reason` | enum | Lista por evento |
| `result` | enum | Lista por evento |
| `action` | enum | Lista por evento |
| `option` | id | Preferência alterada, só em `preference_change` |
| `value` | enum ou id | Valor escolhido, só nos eventos terminados em `_change` |
| `job` | enum | Rotina do servidor, seção 4.10 |
| `group` | enum | `actions`, `portfolio`, `sections`, `market` |
| `method` | enum | `google` |
| `path_id` | id | Identificador do caminho. `CntPath` (`lib/core/navigation/cnt_path.dart`) ainda não tem um: a onda 2 o cria. O texto do caminho traz ticker e percentual e não serve |
| `term` | id | Identificador de `CntTerm` |
| `domain` | domain | Domínio do link externo |
| `timing` | enum | `app_start`, `auth_check`, `portfolio_load`, `raiox_load`, `market_chart_load` |
| `endpoint` | id | Caminho normalizado (design.md, seção 7) |
| `status_code` | int | Código HTTP |
| `type` | id | `runtimeType` da exceção |
| `card` | enum | `agenda`, `movers`, `income`, `week`, `peak` (`WidgetCard` do contrato) |
| `items_bucket` | bucket | `0`, `1`, `2-5`, `6-20`, `21-100`, `101+` |
| `used_ai`, `used_fallback`, `refresh`, `fatal`, `duplicates`, `conflicts` | bool | |
| `duration_ms` | int, métrica | Milissegundos |
| `query_length` | int, métrica | Caracteres digitados |

## 2. Telas (`screen_view`)

Nome enviado: `<tela>` ou `<tela>/<aba>`. Parâmetros: `area`, `tab`, e `ticker` e `asset_class` quando a tela é de um ativo.

| Tela | Abas | Origem da aba |
|---|---|---|
| `entrada` | – | Estado do `AuthBloc` |
| `acesso-restrito` | – | Estado do `AuthBloc` |
| `visao-geral` | – | |
| `bussola` | `achados`, `carta`, `perguntas`, `espelho`, `e-se` | URL |
| `ativos` | – | |
| `raio-x` | `price`, `business`, `income`, `movements` | Local (`_RaioXTab`) |
| `proventos` | `analise`, `mapa` | URL |
| `extrato` | `historico`, `a-receber` | URL |
| `risco` | `risk`, `targets`, `notes`, `stress` | Local |
| `mercado` | – | |
| `noticias` | `noticias`, `focus`, `indicadores`, `tesouro`, `fluxo`, `calendario` | URL |
| `explorar` | `buscador`, `fiis`, `comparador`, `alertas` | Local |
| `fire` | – | |
| `travessia` | `linha`, `topos`, `renda`, `habitos`, `retrospectiva` | URL |
| `ir` | – | |
| `pendencias` | – | |
| `admin` | `estado`, `config`, `acesso`, `consumo`, `historico` | URL |
| `nao-encontrada` | – | `MissingPage` |
| `<tela>/indisponivel` | – | `DestinationGate` (risco, fire) |

## 3. Camadas (`surface_open`)

Parâmetros: `surface`, `area`, `ticker` quando houver. Com `landing_feature`, também `feature` (o identificador da área, `LandingFeature.id`) e `source`: `stop`, `index`.

| `surface` | O que abre | Onde |
|---|---|---|
| `command_bar` | Busca ⌘K | `lib/app/cnt_command_bar.dart` |
| `more_menu` | "Mais seções" no celular | `app_shell.dart` |
| `notices` | Caixa de avisos | `notices_inbox.dart` |
| `account` | Minha conta | `auth_account_button.dart` |
| `empty_guide` | "Como começar sua carteira" | `cnt_empty_portfolio_state.dart` |
| `composer` | Registrar movimentação | `quick_composer_sheet.dart` |
| `custom_products` | Produtos sem código | `custom_products_overlay.dart` |
| `transaction_details` | Detalhe da movimentação | `transaction_actions.dart`, `dividends_ledger_page_details.dart` |
| `transaction_edit` | Editar movimentação | `transaction_actions.dart` |
| `valuation_editor` | Informar saldo, configurar curva | `security_raiox_pane_valuation_editor.dart` |
| `option_chain` | Cadeia de opções | `options_drawer.dart` |
| `fii_properties` | Imóveis do FII | `fii_insight_section.dart` |
| `import_export` | Arquivos | `smart_import_export_sheet.dart` |
| `plan_statement` | Extrato de previdência | `PlanStatementSheet` |
| `briefing_about` | "Sobre este resumo" | `ai_market_briefing_card.dart` |
| `payer_details` | Pagador | `dividends_ledger_page_details.dart` |
| `month_dividends` | Proventos do mês | `dividends_ledger_page_heatmap.dart` |
| `ledger_history` | Histórico da carteira | `ledger_panel.dart` |
| `fire_edit` | Editar valores do FIRE | `fire_simulator_page.dart` |
| `fire_income` | Detalhes dos proventos | `fire_simulator_page_income.dart` |
| `fire_assumptions` | Premissas do cálculo | `fire_simulator_page_result.dart` |
| `tax_forms` | Conferir informes | `tax_report_page.dart` |
| `tax_settings` | Ajustes fiscais | `tax_report_page.dart` |
| `tax_copy` | Textos para a declaração | `tax_report_page.dart` |
| `tax_simulation` | Simulação mensal | `tax_report_page.dart` |
| `journey_closing` | Fechamento do mês | `journey_closing_flow.dart` |
| `journey_steps` | Editar degraus | `journey_income_editor.dart` |
| `market_indicators` | Indicadores | `live_market_page_panels.dart` |
| `market_chart_options` | Opções do gráfico | `live_market_page_panels.dart` |
| `market_reference` | Faixa de referência | `live_market_macro_strip.dart` |
| `treasury_title` | Título do Tesouro | `treasury_flow_tab.dart` |
| `calendar_event` | Evento do calendário | `news_focus_page.dart` |
| `news_details` | Notícia | `lib/shared/news/news_views.dart` |
| `risk_volatility` | Volatilidade do ativo | `risk_cerrado_page_stress.dart` |
| `exposure` | Empresa e "Ver todos" da exposição | `exposure_bars.dart` |
| `treemap_group` | Grupo do mapa | `cnt_treemap.dart` |
| `admin_setting` | Editar configuração | `admin_setting_editor.dart` |
| `layer_page` | Notícias ou Explorar abertos por cima pela busca | `cnt_command_bar.dart` |
| `calendar` | Calendário para escolher data ou período | `cnt_calendar.dart` |
| `nav_arrange` | Organizar menu | `cnt_nav_arrange.dart` |
| `data_origin` | Origem do dado, no celular. Em tela larga é um `CntPopover`, não medido | `cnt_provenance.dart` |
| `term_help` | Ajuda de um termo (`showCntTermHelp`) | `cnt_term_help.dart` |
| `terms_help` | Lista de termos (`showCntTermsHelp`) | `cnt_term_help.dart` |
| `cvm_period` | Período da CVM, no celular | `cvm_financials_section.dart` |
| `admin_review` | "Revisar alterações" do Admin | `admin_settings_tab.dart` |
| `landing_feature` | Detalhe de uma área, na entrada (`entrada-travessia`) | `landing_feature_panel.dart` |
| `confirm` | Confirmações. Não envia | vários |

O Raio-X não está nesta tabela: é tela (seção 2). O contrato o traz como `raio_x`, com `kind: screen`, porque ele abre pelas mesmas primitivas. Não envia `surface_open`.

## 4. Eventos

### 4.1 Entrada e conta

| Evento | Quando | Parâmetros |
|---|---|---|
| `login` **K** | `AuthStatus` passa de `authenticating` para `authenticated` | `method` |
| `login_failed` | De `authenticating` para `guest` com erro | `method`, `failure` |
| `access_denied` | Estado `forbidden` | `reason`: `email_not_allowlisted`, `email_not_verified`, `access_revoked` |
| `logout` | `AuthSignOutRequested` | – |
| `analytics_opt_out` | A pessoa desliga a chave. Enviado antes de desligar | – |

Sessão restaurada (`AuthStarted`) não gera `login`. O GA conta a sessão sozinho.

Da entrada (`entrada-travessia`, capacidade `app-branding-and-splash`), todos antes do login e sem `user_id`. Já ligados (`landing_measures.dart`). Cada um vem de uma `LandingAction` (`landing_action.dart`):

| Evento | Quando | Parâmetros |
|---|---|---|
| `landing_stop_view` | `LandingStopSeen`: a parada fica ativa pela primeira vez na visita | `stop` |
| `landing_stop_jump` | `LandingStopChosen`: toque na faixa de paradas | `stop` |
| `landing_sign_in_start` | `LandingSignInStarted`: toque em uma ação de entrar | `source`: `header`, `arrival`, `index` |
| `landing_tour_start` | `LandingTourStarted`: toque em "Conhecer o app" | – |

### 4.2 Navegação e descoberta

| Evento | Quando | Parâmetros |
|---|---|---|
| `surface_open` | Seção 3 | `surface`, `area`, `ticker` |
| `path_open` | Toque num caminho de `CntPathList`. Depende do identificador que a onda 2 cria em `CntPath` (tarefa 2.7) | `area`, `path_id` |
| `search_select` | Escolha de um resultado na busca ⌘K | `group`, `ticker`, `query_length` |
| `search_empty` | A busca fecha sem escolha depois de texto digitado e sem resultado | `query_length` |
| `asset_search_select` | Escolha de ativo no `MarketSearchBloc` (registro e Mercado) | `area`, `ticker`, `query_length` |
| `term_help_open` | `showCntTermHelp` | `term`, `area` |
| `external_link_open` | `openExternalArticle` | `kind`: `news`, `cvm`, `tax`; `domain` |
| `empty_state_view` | `CntEmptyPortfolioState` ou `CntClosedPortfolioState` exibido | `area`, `kind`: `empty`, `closed` |
| `empty_state_action` | Toque numa ação do estado vazio | `area`, `action`: `register`, `import`, `explore`, `guide` |

### 4.3 Carteira e ativos (`PortfolioBloc`)

| Evento | Quando | Parâmetros |
|---|---|---|
| `transaction_saved` **K** | `transactionStatus: confirmed`, uma vez por `transactionAttemptId` | `op`, `tx_type`, `asset_class`, `ticker`, `surface` |
| `transaction_failed` | `rejected` ou `uncertain` | `op`, `tx_type`, `asset_class`, `reason`: `rejected`, `uncertain` |
| `class_targets_saved` | `PortfolioClassTargetsSaved` com sucesso | – |
| `custom_product_saved` | `PortfolioCustomProductSaved` com sucesso | `asset_class` |
| `valuation_updated` | `PortfolioAssetValuationUpdated` com sucesso | `asset_class`, `kind`: `balance`, `curve` |
| `portfolio_reset` | `PortfolioResetRequested` com sucesso | `kind`: `reset`, `restore` |
| `portfolio_reconciled` | `PortfolioReconcileRequested` não silencioso | – |
| `portfolio_action_failed` | Falha em qualquer das cinco acima | `action`: `class_targets`, `custom_product`, `valuation`, `reset`, `reconcile`; `failure` |

`desfazer` é `transaction_saved` com `op: undo`. Evento corporativo manual é `transaction_saved` com `tx_type` de desdobramento, grupamento ou bonificação.

### 4.4 Arquivos

| Evento | Quando | Parâmetros |
|---|---|---|
| `import_started` | `SmartImportFileSelected` | `format` |
| `import_reviewed` | `SmartImportReviewingProposal` | `format`, `source`, `used_ai`, `used_fallback`, `items_bucket`, `duplicates`, `conflicts` |
| `import_completed` **K** | `SmartImportCompleted` com `batch` não nulo | `format`, `source`, `used_ai`, `items_bucket`, `duration_ms` |
| `import_repeated` | `SmartImportCompleted` com `batch` nulo (arquivo já importado) | `format` |
| `import_failed` | `SmartImportAiFailed` ou `SmartImportError` | `format`, `stage`, `failure` |
| `import_abandoned` | `SmartImportStopRequested` ou `SmartImportReset` com revisão aberta | `format`, `stage` |
| `plan_statement_imported` | `PlanImported` | `duration_ms` |
| `plan_statement_failed` | `PlanFailed` ou `PlanOutdated` | `reason`: `failed`, `outdated` |
| `plan_statement_reverted` | `PlanReverted` | – |
| `export_completed` **K** | `FileExportStatus.delivered` ou `unconfirmed`; `LedgerExport`; PDF e CSV do IR; PNG da retrospectiva | `kind`: `portfolio`, `backup`, `ledger`, `tax`, `retrospective`; `format`; `result`: `delivered`, `unconfirmed` |
| `export_failed` | `FileExportStatus.failed`; `save()` do IR devolvendo falso | `kind`, `format` |

### 4.5 IA

| Evento | Quando | Parâmetros |
|---|---|---|
| `ai_requested` | `AiAssetAnalysisRequested`, `AiMarketBriefingRequested` | `feature`, `ticker`, `refresh` |
| `ai_completed` **K** | Estado `ready` | `feature`, `ticker`, `duration_ms` |
| `ai_failed` | Estado `failure` | `feature`, `failure`, `duration_ms` |

O mapeamento de colunas do importador aparece em `import_reviewed` (`used_ai`) e em `import_failed` (`stage: ai`), não aqui. A Bússola ainda não chama nenhuma rota: os eventos dela entram pela mudança `jornada-de-ia`, onda a onda (tarefa 9.3).

### 4.6 Mercado, Notícias e Explorar

| Evento | Quando | Parâmetros |
|---|---|---|
| `market_symbol_viewed` | `LiveMarketStatus.ready` depois de `LiveMarketSymbolRequested` com símbolo diferente do anterior | `ticker`, `duration_ms` |
| `market_symbol_failed` | `LiveMarketStatus.failure` | `ticker`, `failure` |
| `news_opened` | `showNewsDetails` | `ticker`, `domain` |
| `comparison_changed` | `ComparisonSelectionChanged` ou `ComparisonToggled` | `items_bucket` |
| `price_alert_saved` | `savedId` novo | `ticker` |
| `price_alert_deleted` | `PriceAlertDeleted` | `ticker` |
| `price_alert_failed` | `errorMessage` | `failure` |
| `explore_asset_opened` | Abertura de ativo a partir do buscador, dos FIIs ou do comparador | `ticker`, `asset_class`, `tab` |

Estilo, intervalo, indicador e ferramenta de desenho do gráfico têm cada um o seu evento (seção 5).

### 4.7 FIRE, IR, Risco

| Evento | Quando | Parâmetros |
|---|---|---|
| `fire_inputs_applied` | "Editar valores" aplicado (`FireSimulatorCubit.update` vindo do painel) | – |
| `tax_report_loaded` | `state.report` depois de `TaxReportRequested` | `duration_ms` |
| `tax_report_failed` | `state.failure` | `failure` |
| `tax_settings_saved` | `save()` com sucesso | – |
| `tax_simulated` | `simulate()` com sucesso | – |
| `tax_action_failed` | `save()` ou `simulate()` com falha | `action`: `save`, `simulate`; `failure` |
| `tax_text_copied` | Cópia de um texto da declaração | `kind`, o modelo do texto em `TaxCopyTemplate.catalog` (`tax_copy.dart`): `acoes-br`, `units`, `fiis`, `etfs`, `bdrs`, `tesouro`, `renda-fixa`, `isento`, `stocks-eua`, `reits`, `etfs-internacionais`, `cripto`, `previdencia-outros`, `pgbl`, `vgbl`, `direitos`, `creditos`, `proventos` |
| `cerrado_notes_saved` | `CerradoWriteStatus.saved` | – |
| `contribution_simulated` | `CerradoContributionChanged`, medido no fim da edição | – |

### 4.8 Proventos, Travessia, avisos e widget

| Evento | Quando | Parâmetros |
|---|---|---|
| `month_closed` **K** | `JourneyClosingCubit.save()` → `closed` | – |
| `month_close_failed` | → `failure` | `failure` |
| `income_steps_saved` | `JourneyIncomeCubit.saveSteps` sem falha | `items_bucket` |
| `journey_recall_dismissed` | `JourneyRecallCubit.dismiss` | `kind` (`JourneyKind`, sem o identificador do marco) |
| `moment_shown` | `showCntMoment`, ou o momento da importação (`smart_import_tab.dart`) | `kind`: `primeiro-registro`, `importacao`, `novo-topo`, `independencia`, `nota` |
| `push_enabled` | `PushStatus.on` depois de `enable()` | – |
| `push_blocked` | `PushStatus.denied` ou erro depois de `enable()` | `reason`: `denied`, `error`, `unsupported` |
| `push_disabled` | `PushStatus.off` depois de `disable()` | – |
| `push_opened` | `PushService.taps` | – |
| `notices_read` | `NoticesMarkedRead` | – |
| `widget_added`, `widget_removed` | Kotlin (design.md, seção 9) | – |
| `widget_card_next` | Kotlin | `card` |
| `widget_open` | `home_widget_sync.dart` | – |

Regra da Travessia respeitada: não há evento de "marco atingido" (os marcos são recalculados a cada leitura e não comemoram). `journey_recall_dismissed` envia o tipo, nunca o identificador, que pode trazer data.

### 4.9 Preferências e qualidade

| Evento | Quando | Parâmetros |
|---|---|---|
| `preference_change` | Escolha da pessoa num cubit de preferência. Não é enviado por `syncFromProfile` | `option`: `theme`, `masked`, `lens`, `bench`, `voice`, `readings`, `density`, `text_scale`, `high_contrast`, `reduce_motion`, `page_size`, `sidebar`; `value` |
| `error_shown` | `CntLoadFailure`, `CntOfflineNotice`, `PortfolioReadNotice`, aviso de manutenção | `area`, `kind`: `load`, `offline`, `read`, `maintenance`; `failure` |
| `api_failed` | `ConnectionMonitor`, depois das novas tentativas | `endpoint`, `status_code`, `kind`: `timeout`, `offline`, `http` |
| `app_failure` | Erro não tratado, até 5 por sessão | `fatal`, `type` |
| `load_timing` | Pontos da lista `timing` | `timing`, `duration_ms` |
| `admin_action` | Salvar configuração, incluir ou retirar acesso | `action`: `settings_save`, `access_include`, `access_remove`; `result`: `ok`, `failed` |

### 4.10 Servidor (origem `server`, decisão T9)

Enviados pela API, pelo Measurement Protocol, no fluxo "Servidor". O desenho está na mudança `medicao-de-produto` de `comprei-no-topo-api`.

| Evento | Quando | Conta | Parâmetros |
|---|---|---|---|
| `notice_sent` | `AlertsWorker` grava um aviso e tenta o envio ao aparelho | Sim, com `user_id` | `kind`: `price`, `income`; `ticker`; `result`: `sent`, `no_device`, `refused` |
| `server_job_completed` | Uma rotina termina | Não | `job`; `duration_ms`; `result`: `ok`, `partial` |
| `server_job_failed` | Uma rotina falha | Não | `job`; `failure`; `duration_ms` |

`job`: `alerts_evaluate`, `sync_official`, `sync_fundamentals`, `sync_investor_flow`, `portfolio_fundamentals`, `portfolio_maintenance`, `wealth_backfill`. A lista é conferida contra as rotinas reais na tarefa 1.1 da API.

Conteúdo de IA gerado no servidor (carta da semana, balanço em linguagem simples) ainda não existe: os eventos `ai_content_generated` e `ai_content_failed` entram pela mudança `jornada-de-ia` da API, na onda que cria cada conteúdo.

O título e o corpo do aviso nunca são enviados: eles trazem valores.

## 5. Controles locais (um evento por controle)

Decisão T8. Cada controle tem o próprio evento, `<controle>_change`, com um único parâmetro, `value`. Controle novo é evento novo no catálogo, no mesmo formato.

| Evento | Onde | `value` |
|---|---|---|
| `wealth_period_change` | Visão geral | `m1`, `m3`, `m6`, `m12`, `m24`, `m60`, `all` |
| `ranking_view_change` | Visão geral | `lists`, `map` |
| `treemap_mode_change` | Visão geral, Mapa de posições | `change`, `assetClass` (`CntTreemapMode`) |
| `returns_period_change` | Visão geral, Rentabilidade contra índices | `m1`, `m3`, `m6`, `m12`, `m24`, `m60`, `all` (`OverviewHorizon`) |
| `benchmark_series_change` | Gráficos de rentabilidade e patrimônio | `cdi`, `ipca`, `ibov`, `ifix`, `idiv`, `smll`, `sp500`, `nasdaq`, `dow`, `ftse`, `nikkei`, `dax` (`BenchmarkSeriesKey`), o índice ligado ou desligado |
| `risk_return_view_change` | Visão geral, Risco e retorno | `class`, `asset` |
| `returns_grain_change` | Pendências, Rentabilidade | `monthly`, `annual` |
| `assets_view_change` | Meus ativos | `byClass`, `flat` |
| `assets_order_change` | Meus ativos | `ticker`, `session`, `cost`, `result`, `variation`, `profitability`, `balance` (`PositionOrder`) |
| `assets_filter_change` | Meus ativos | `all`, `acoesBr`, `fiis`, `etfs`, `fundosListados`, `bdrs`, `stocksEua`, `cripto`, `tesouro`, `rendaFixa`, `previdenciaOutros`, `margin`, `payers`, `pricingGap`, a classe ou o recorte |
| `bench_columns_change` | Tabela | Identificador da coluna ligada ou desligada (`BenchColumn.id`) |
| `bench_order_change` | Tabela | `ticker`, `quote`, `session`, `trend`, `average`, `quantity`, `cost`, `result`, `variation`, `profitability`, `summit`, `volatility`, `price-earnings`, `price-book`, `yield`, `return-on-equity`, `cost-yield`, `income`, `weight`, `balance` (`BenchColumn.id`, ou `ticker` sem coluna). Não leva o sentido |
| `cvm_statement_change` | Raio-X | `dre`, `balanco`, `dfc` |
| `cvm_period_change` | Raio-X | `annual`, `quarterly` |
| `quote_span_change` | Raio-X | `month`, `half`, `year`, `all` (`_Span`) |
| `option_side_change` | Cadeia de opções | `call`, `put` |
| `option_expiration_change` | Cadeia de opções | Data de vencimento da série, pública |
| `fii_period_change` | Raio-X, FII | `year`, `threeYears`, `fiveYears` |
| `insider_unit_change` | Raio-X, Negociações de administradores | `value`, `quantity` (`InsiderUnit`), a unidade do gráfico |
| `valuation_input_change` | Raio-X, Preço-teto | `desired_yield`, qual entrada mudou. A taxa nunca sai |
| `composer_movement_change` | Registro | `buy`, `sell`, `other` |
| `composer_mode_change` | Registro | `standard`, `custom` |
| `import_review_filter_change` | Arquivos, revisão | `all`, `novo`, `duplicado`, `conflito` |
| `dividends_year_change` | Proventos | Ano |
| `dividends_compare_year_change` | Proventos, ano comparado | Ano |
| `dividends_grain_change` | Proventos | `anual`, `mensal` (`_YoyChartMode`) |
| `dividends_scale_change` | Mapa anual | `global`, `row` (`_HeatmapScale`) |
| `payers_order_change` | Proventos | `valor`, `participacao`, `meses`, `dy`, `yoc` (`PayerSort`) |
| `payers_status_change` | Proventos, Pagadores | `received`, `announced` |
| `payers_class_change` | Proventos, Pagadores | `all`, `acoesBr`, `fiis`, `etfs`, `fundosListados`, `bdrs`, `stocksEua`, `cripto`, `tesouro`, `rendaFixa`, `previdenciaOutros` (`AssetClass`, ou todas) |
| `income_map_positions_change` | Proventos, Mapa de meses | `all`, `held` |
| `income_map_order_change` | Proventos, Mapa de meses | `amount`, `frequency`, a ordenação, nunca o valor |
| `payments_filter_change` | Proventos, Conferência | `all`, `matched`, `included`, `outside`, `adjusted`, `paired`, `principal`, `different`, `wallet`, `nearby`, `review` (`PaymentResult`, ou todos) |
| `ledger_order_change` | Extrato | `date`, `amount` (`_Order`) |
| `ledger_group_change` | Extrato | `all`, `negociacao`, `conversao`, `fluxoExterno`, `renda`, `custo`, `eventoCorporativo` |
| `ledger_period_change` | Extrato | `this_month`, `previous_month`, `year`, `all`, `custom`, o atalho. As datas digitadas nunca saem |
| `ledger_history_view_change` | Histórico da carteira | `transactions`, `income`, `rights` |
| `ledger_history_grain_change` | Histórico da carteira | `records`, `months` |
| `ledger_history_filter_change` | Histórico da carteira | `assetClass`, `instrument`, `source`, `status`, qual filtro mudou, nunca o escolhido |
| `journey_filter_change` | Travessia, Linha | `all`, `tops`, `marks`, `habits` |
| `journey_year_change` | Travessia | Ano |
| `constancy_view_change` | Travessia, Hábitos | `rings`, `list` |
| `what_if_scenario_change` | Bússola, E se | `cdi`, `ibov` (`WhatIfId.id`). O resultado simulado nunca sai |
| `fire_horizon_change` | FIRE | `10`, `20`, `30`, `40` |
| `fire_input_change` | FIRE | `contribution`, `income`, `return`, `withdrawal`, qual controle mudou, em `onChangeEnd`. O valor nunca sai |
| `fire_scenarios_change` | FIRE | `on`, `off`, comparar cenários |
| `tax_year_change` | IR | Ano |
| `tax_base_view_change` | IR, Composição da base | `common`, `day_trade`, `fii` |
| `tax_month_change` | IR | `all`, `1`, `2`, `3`, `4`, `5`, `6`, `7`, `8`, `9`, `10`, `11`, `12` |
| `tax_section_change` | IR, revisão | `apuracao`, `renda-variavel`, `bens-e-direitos`, `rendimentos`, `negocios`, `eventos`, `saldos`, `operacoes`, `creditos`, `pendencias`, `resumo-mensal`, a seção do relatório da API |
| `tax_filter_change` | IR, revisão | `product`, `kind`, `status`, qual filtro mudou |
| `tax_order_change` | IR, revisão | `original`, `alphabetical` |
| `tax_copy_tab_change` | Textos para a declaração | `portfolio`, `templates` |
| `tax_copy_class_change` | Textos para a declaração | `all`, `acoes-br`, `units`, `fiis`, `etfs`, `bdrs`, `tesouro`, `renda-fixa`, `isento`, `stocks-eua`, `reits`, `etfs-internacionais`, `cripto`, `previdencia-outros`, `pgbl`, `vgbl`, `direitos`, `creditos`, `proventos`, os de `tax_text_copied` ou todas |
| `tax_forms_tab_change` | Conferir informes | `balances`, `notes`, `losses` |
| `tax_settings_tab_change` | Ajustes fiscais | `losses`, `fees`, `rights`, `receipts` |
| `explore_class_change` | Explorar, buscador | `all`, `acoesBr`, `fiis`, `fundosListados`, `stocksEua` (`ExploreScreener.classes`) |
| `explore_order_change` | Explorar | `ticker`, `price`, `change`, `marketCap`, `pl`, `pvp`, `dy`, `roe`, `netMargin`, `netDebt`, `evEbitda`, `revenueGrowth`, `lastDividend`, `liquidity`, `equity`, `investors`, a coluna ordenada |
| `explore_filter_change` | Explorar | `dy`, `pvp`, `pl`, `roe`, `netMargin`, `netDebt`, `evEbitda`, `revenueGrowth`, `marketCap`, `liquidity`, `equity`, `investors`, `sector`, qual filtro mudou, nunca o limite digitado |
| `comparison_metric_change` | Explorar, comparador | `day_change`, `market_cap`, `liquidity`, `last_dividend`, `low_52_weeks`, `high_52_weeks`, `earnings_per_share`, `book_per_share`, `ebitda_margin`, `current_ratio`, `fundamental_score`, `graham_margin`, `price_earnings`, `price_book`, `ev_ebitda`, `dividend_yield`, `roe`, `roic`, `net_margin`, `net_debt_ebitda`, `revenue_growth`, `profit_growth`, `volatility`, `beta` |
| `chart_timeframe_change` | Mercado | `d1`, `d5`, `m1`, `m3`, `m6`, `y1`, `y5` |
| `chart_style_change` | Mercado | `candlestick`, `line`, `area` (`CntTvChartStyle`) |
| `chart_indicator_change` | Mercado | `volume`, `ema9`, `ema21`, `sma50`, `sma200`, `bollinger`, `rsi`, `macd` |
| `chart_draw_tool_change` | Mercado | `cursor`, `horizontal`, `trendline` (`CntTvDrawTool`) |
| `chart_refresh_change` | Mercado | Intervalo em segundos, das opções da tela, ou `paused` e `resumed` |
| `macro_strip_change` | Mercado | Identificador do índice ligado ou desligado |
| `watchlist_class_change` | Mercado, ativos da carteira | `all`, `acoesBr`, `fiis`, `etfs`, `fundosListados`, `bdrs`, `stocksEua`, `cripto`, `tesouro`, `rendaFixa`, `previdenciaOutros` (`AssetClass`, ou todas) |
| `brazil_strip_change` | Mercado, referências do Brasil | `destaques`, `mercado-amplo`, `adrs`, `porte`, `setores`, `estilos`, `etfs`, o grupo de `BrazilReference` |
| `flow_period_change` | Notícias, Fluxo | `30d`, `12m`, `5y` |
| `focus_indicator_change` | Notícias, Focus | `ipca`, `selic`, `pib`, `cambio` |
| `focus_year_change` | Notícias, Focus | Ano |
| `treasury_category_change` | Notícias, Tesouro | `all`, `selic`, `ipca`, `prefixado`, `renda`, `educa` |
| `news_filter_change` | Notícias | `all`, `earnings`, `dividends`, `guidance`, `mna`, `financing`, `buyback`, `rating`, `analyst`, `management`, `legal_regulatory`, `operations`, `market_move`, `macro`, `other`, `mine`, `relevant` |
| `calendar_filter_change` | Notícias, Calendário | `all`, `balancos`, `copom`, `fed`, `datas-com`, `subscricoes`, `mine` |
| `stress_scenario_change` | Risco, Estresse | `mild`, `moderate`, `severe`, `selicShock` (`_StressScenario`) |
| `stress_input_change` | Risco, Estresse | `duration`, qual controle mudou, em `onChangeEnd`. O valor nunca sai |
| `account_tab_change` | Minha conta | `preferences`, `portfolio` |
| `files_tab_change` | Arquivos | `import`, `export` |

Os valores `id` desta tabela (colunas, anos, vencimentos, intervalos, índices) são identificadores públicos ou do app, nunca texto digitado.

Ficam sem evento próprio:

- **Campos e rascunhos de formulário** (registro, produtos sem código, informes e ajustes do IR, alerta de preço, metas por classe, notas do Cerrado): o evento de resultado cobre.
- **Abrir e fechar blocos, "Ver todos", paginação, seleção de um item do gráfico e busca por texto.**
- **Ampliação da letra, densidade, Técnica ou Fundamentos e Tabela:** `preference_change`. Se usarem um seletor, recebem `CntTrack.none`.
- **Abas de URL** (Notícias, Proventos, Extrato, Travessia, Bússola, Admin): `screen_view`, com `CntTrack.url`.
- **Período do consumo no Admin:** `CntTrack.none`. O Admin só tem `screen_view` e `admin_action` (T11).
- **Perguntas e carta da Bússola:** entram pela mudança `jornada-de-ia` (tarefa 9.3).

## 6. Propriedades do usuário

16 de 25.

| Propriedade | Valores | Fonte |
|---|---|---|
| `theme` | `dark`, `light` | `ThemeCubit` |
| `masked` | `true`, `false` | `PrivacyCubit` |
| `lens` | `price`, `business` | `LensCubit` |
| `bench` | `true`, `false` | `BenchCubit` |
| `voice` | `plain`, `playful` | `A11yCubit.playfulTone` |
| `readings` | `true`, `false` | `A11yCubit.chartReadings` |
| `density` | `confortavel`, `compacta` | `A11yCubit` |
| `text_scale` | `100`, `115`, `130`, `150`, `200` | `A11yCubit` |
| `high_contrast` | `true`, `false` | `A11yCubit` |
| `reduce_motion` | `true`, `false` | `A11yCubit` |
| `layout` | `mobile`, `tablet`, `desktop` | Largura da janela, pelos pontos de quebra do shell |
| `push` | Valores de `PushStatus` | `PushCubit` |
| `has_portfolio` | `true`, `false` | `PortfolioBloc` |
| `positions_bucket` | Faixas de T5 | `PortfolioBloc` |
| `classes_count` | `0` a `10` | `PortfolioBloc` |
| `ai_enabled` | `true`, `false` | `SettingsCubit` |

Plataforma, versão do app, sistema, idioma e país o GA já coleta.

## 7. Eventos-chave

`login`, `transaction_saved`, `import_completed`, `export_completed`, `ai_completed`, `month_closed`.

**Ativação** (definição usada no painel): o primeiro `transaction_saved` com `op: create` ou o primeiro `import_completed` da conta.
