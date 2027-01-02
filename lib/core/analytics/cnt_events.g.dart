// Gerado por tool/analytics/generate.cjs a partir de openspec/contracts/analytics-events.json. Não editar.
// dart format off
part of 'cnt_event.dart';

/// Os eventos do catálogo que o app envia. Não há outro jeito de criar um.
abstract final class CntEvents {
  /// Abre uma marca de tempo no observador. Não é enviado.
  static CntEvent markStart(String key) => CntEvent._mark(key);

  /// O evento de um controle local, com o valor escolhido. Valor fora da lista do
  /// catálogo não sai do aparelho.
  static CntEvent optionChange(CntOption option, String value) {
    final known = option.accepted == null || option.accepted!.contains(value);
    assert(known, '$value não está no catálogo de ${option.event}');
    return CntEvent._(option.event, {if (known) 'value': ?_id(value)});
  }

  /// AuthStatus passa de authenticating para authenticated.
  static CntEvent login({
    required MethodTag method,
  }) => CntEvent._('login', {
    'method': method.id,
  });

  /// De authenticating para guest com erro.
  static CntEvent loginFailed({
    required MethodTag method,
    required String failure,
  }) => CntEvent._('login_failed', {
    'method': method.id,
    'failure': ?_id(failure),
  });

  /// Estado forbidden.
  static CntEvent accessDenied({
    required AccessDeniedReason reason,
  }) => CntEvent._('access_denied', {
    'reason': reason.id,
  });

  /// AuthSignOutRequested.
  static CntEvent logout() => const CntEvent._('logout', {});

  /// A pessoa desliga a chave. Enviado antes de desligar.
  static CntEvent analyticsOptOut() => const CntEvent._('analytics_opt_out', {});

  /// LandingStopSeen: a parada fica ativa pela primeira vez na visita. As que só passam num salto não contam.
  static CntEvent landingStopView({
    required StopTag stop,
  }) => CntEvent._('landing_stop_view', {
    'stop': stop.id,
  });

  /// LandingStopChosen: toque na faixa de paradas.
  static CntEvent landingStopJump({
    required StopTag stop,
  }) => CntEvent._('landing_stop_jump', {
    'stop': stop.id,
  });

  /// LandingSignInStarted: toque em uma ação de entrar.
  static CntEvent landingSignInStart({
    required LandingSignInStartSource source,
  }) => CntEvent._('landing_sign_in_start', {
    'source': source.id,
  });

  /// LandingTourStarted: toque em Conhecer o app.
  static CntEvent landingTourStart() => const CntEvent._('landing_tour_start', {});

  /// A pessoa abre uma camada de surfaces. Confirmação e Raio-X não enviam. feature e source só com surface landing_feature.
  static CntEvent surfaceOpen({
    required CntSurface surface,
    required CntScreen area,
    String? ticker,
    SurfaceOpenFeature? feature,
    SurfaceOpenSource? source,
  }) => CntEvent._('surface_open', {
    'surface': surface.id,
    'area': area.id,
    'ticker': ?_ticker(ticker),
    'feature': ?feature?.id,
    'source': ?source?.id,
  });

  /// Toque num caminho de CntPathList.
  static CntEvent pathOpen({
    required CntScreen area,
    required String pathId,
  }) => CntEvent._('path_open', {
    'area': area.id,
    'path_id': ?_id(pathId),
  });

  /// Escolha de um resultado na busca ⌘K.
  static CntEvent searchSelect({
    required GroupTag group,
    String? ticker,
    required int queryLength,
  }) => CntEvent._('search_select', {
    'group': group.id,
    'ticker': ?_ticker(ticker),
    'query_length': queryLength,
  });

  /// A busca fecha sem escolha depois de texto digitado e sem resultado.
  static CntEvent searchEmpty({
    required int queryLength,
  }) => CntEvent._('search_empty', {
    'query_length': queryLength,
  });

  /// Escolha de ativo no MarketSearchBloc (registro e Mercado).
  static CntEvent assetSearchSelect({
    required CntScreen area,
    required String ticker,
    required int queryLength,
  }) => CntEvent._('asset_search_select', {
    'area': area.id,
    'ticker': ?_ticker(ticker),
    'query_length': queryLength,
  });

  /// showCntTermHelp.
  static CntEvent termHelpOpen({
    required String term,
    required CntScreen area,
  }) => CntEvent._('term_help_open', {
    'term': ?_id(term),
    'area': area.id,
  });

  /// openExternalArticle.
  static CntEvent externalLinkOpen({
    required ExternalLinkOpenKind kind,
    required String domain,
  }) => CntEvent._('external_link_open', {
    'kind': kind.id,
    'domain': ?_domain(domain),
  });

  /// CntEmptyPortfolioState ou CntClosedPortfolioState exibido.
  static CntEvent emptyStateView({
    required CntScreen area,
    required EmptyStateViewKind kind,
  }) => CntEvent._('empty_state_view', {
    'area': area.id,
    'kind': kind.id,
  });

  /// Toque numa ação do estado vazio.
  static CntEvent emptyStateAction({
    required CntScreen area,
    required EmptyStateActionAction action,
  }) => CntEvent._('empty_state_action', {
    'area': area.id,
    'action': action.id,
  });

  /// transactionStatus: confirmed, uma vez por transactionAttemptId.
  static CntEvent transactionSaved({
    required TxOp op,
    required TransactionTypeTag txType,
    AssetClassTag? assetClass,
    String? ticker,
    CntSurface? surface,
  }) => CntEvent._('transaction_saved', {
    'op': op.id,
    'tx_type': txType.id,
    'asset_class': ?assetClass?.id,
    'ticker': ?_ticker(ticker),
    'surface': ?surface?.id,
  });

  /// transactionStatus: rejected ou uncertain.
  static CntEvent transactionFailed({
    required TxOp op,
    required TransactionTypeTag txType,
    AssetClassTag? assetClass,
    required TransactionFailedReason reason,
  }) => CntEvent._('transaction_failed', {
    'op': op.id,
    'tx_type': txType.id,
    'asset_class': ?assetClass?.id,
    'reason': reason.id,
  });

  /// PortfolioClassTargetsSaved com sucesso.
  static CntEvent classTargetsSaved() => const CntEvent._('class_targets_saved', {});

  /// PortfolioCustomProductSaved com sucesso.
  static CntEvent customProductSaved({
    required AssetClassTag assetClass,
  }) => CntEvent._('custom_product_saved', {
    'asset_class': assetClass.id,
  });

  /// PortfolioAssetValuationUpdated com sucesso.
  static CntEvent valuationUpdated({
    required AssetClassTag assetClass,
    required ValuationUpdatedKind kind,
  }) => CntEvent._('valuation_updated', {
    'asset_class': assetClass.id,
    'kind': kind.id,
  });

  /// PortfolioResetRequested com sucesso.
  static CntEvent portfolioReset({
    required PortfolioResetKind kind,
  }) => CntEvent._('portfolio_reset', {
    'kind': kind.id,
  });

  /// PortfolioReconcileRequested não silencioso.
  static CntEvent portfolioReconciled() => const CntEvent._('portfolio_reconciled', {});

  /// Falha ao salvar metas ou produto, atualizar saldo ou curva, zerar ou restaurar, ou reconciliar.
  static CntEvent portfolioActionFailed({
    required PortfolioActionFailedAction action,
    required String failure,
  }) => CntEvent._('portfolio_action_failed', {
    'action': action.id,
    'failure': ?_id(failure),
  });

  /// SmartImportFileSelected.
  static CntEvent importStarted({
    required FormatTag format,
  }) => CntEvent._('import_started', {
    'format': format.id,
  });

  /// SmartImportReviewingProposal.
  static CntEvent importReviewed({
    required FormatTag format,
    required SourceTag source,
    required bool usedAi,
    required bool usedFallback,
    required CntBucket itemsBucket,
    required bool duplicates,
    required bool conflicts,
  }) => CntEvent._('import_reviewed', {
    'format': format.id,
    'source': source.id,
    'used_ai': usedAi.toString(),
    'used_fallback': usedFallback.toString(),
    'items_bucket': itemsBucket.id,
    'duplicates': duplicates.toString(),
    'conflicts': conflicts.toString(),
  });

  /// SmartImportCompleted com batch não nulo.
  static CntEvent importCompleted({
    required FormatTag format,
    required SourceTag source,
    required bool usedAi,
    required CntBucket itemsBucket,
    required int durationMs,
  }) => CntEvent._('import_completed', {
    'format': format.id,
    'source': source.id,
    'used_ai': usedAi.toString(),
    'items_bucket': itemsBucket.id,
    'duration_ms': durationMs,
  });

  /// SmartImportCompleted com batch nulo (arquivo já importado).
  static CntEvent importRepeated({
    required FormatTag format,
  }) => CntEvent._('import_repeated', {
    'format': format.id,
  });

  /// SmartImportAiFailed ou SmartImportError.
  static CntEvent importFailed({
    FormatTag? format,
    required StageTag stage,
    required String failure,
  }) => CntEvent._('import_failed', {
    'format': ?format?.id,
    'stage': stage.id,
    'failure': ?_id(failure),
  });

  /// SmartImportStopRequested ou SmartImportReset com revisão aberta.
  static CntEvent importAbandoned({
    required FormatTag format,
    required StageTag stage,
  }) => CntEvent._('import_abandoned', {
    'format': format.id,
    'stage': stage.id,
  });

  /// PlanImported.
  static CntEvent planStatementImported({
    required int durationMs,
  }) => CntEvent._('plan_statement_imported', {
    'duration_ms': durationMs,
  });

  /// PlanFailed ou PlanOutdated.
  static CntEvent planStatementFailed({
    required PlanStatementFailedReason reason,
  }) => CntEvent._('plan_statement_failed', {
    'reason': reason.id,
  });

  /// PlanReverted.
  static CntEvent planStatementReverted() => const CntEvent._('plan_statement_reverted', {});

  /// FileExportStatus.delivered ou unconfirmed; LedgerExport; PDF e CSV do IR; PNG da retrospectiva.
  static CntEvent exportCompleted({
    required ExportCompletedKind kind,
    required FormatTag format,
    required ExportCompletedResult result,
  }) => CntEvent._('export_completed', {
    'kind': kind.id,
    'format': format.id,
    'result': result.id,
  });

  /// FileExportStatus.failed; save() do IR devolvendo falso.
  static CntEvent exportFailed({
    required ExportFailedKind kind,
    required FormatTag format,
  }) => CntEvent._('export_failed', {
    'kind': kind.id,
    'format': format.id,
  });

  /// AiAssetAnalysisRequested, AiMarketBriefingRequested.
  static CntEvent aiRequested({
    required FeatureTag feature,
    String? ticker,
    required bool refresh,
  }) => CntEvent._('ai_requested', {
    'feature': feature.id,
    'ticker': ?_ticker(ticker),
    'refresh': refresh.toString(),
  });

  /// A análise ou o resumo chega ao estado ready.
  static CntEvent aiCompleted({
    required FeatureTag feature,
    String? ticker,
    required int durationMs,
  }) => CntEvent._('ai_completed', {
    'feature': feature.id,
    'ticker': ?_ticker(ticker),
    'duration_ms': durationMs,
  });

  /// A análise ou o resumo chega ao estado failure.
  static CntEvent aiFailed({
    required FeatureTag feature,
    required String failure,
    required int durationMs,
  }) => CntEvent._('ai_failed', {
    'feature': feature.id,
    'failure': ?_id(failure),
    'duration_ms': durationMs,
  });

  /// LiveMarketStatus.ready depois de LiveMarketSymbolRequested com símbolo diferente do anterior.
  static CntEvent marketSymbolViewed({
    required String ticker,
    required int durationMs,
  }) => CntEvent._('market_symbol_viewed', {
    'ticker': ?_ticker(ticker),
    'duration_ms': durationMs,
  });

  /// LiveMarketStatus.failure.
  static CntEvent marketSymbolFailed({
    required String ticker,
    required String failure,
  }) => CntEvent._('market_symbol_failed', {
    'ticker': ?_ticker(ticker),
    'failure': ?_id(failure),
  });

  /// showNewsDetails.
  static CntEvent newsOpened({
    String? ticker,
    required String domain,
  }) => CntEvent._('news_opened', {
    'ticker': ?_ticker(ticker),
    'domain': ?_domain(domain),
  });

  /// ComparisonSelectionChanged ou ComparisonToggled.
  static CntEvent comparisonChanged({
    required CntBucket itemsBucket,
  }) => CntEvent._('comparison_changed', {
    'items_bucket': itemsBucket.id,
  });

  /// PriceAlertsBloc com savedId novo.
  static CntEvent priceAlertSaved({
    required String ticker,
  }) => CntEvent._('price_alert_saved', {
    'ticker': ?_ticker(ticker),
  });

  /// PriceAlertDeleted.
  static CntEvent priceAlertDeleted({
    required String ticker,
  }) => CntEvent._('price_alert_deleted', {
    'ticker': ?_ticker(ticker),
  });

  /// PriceAlertsBloc com errorMessage.
  static CntEvent priceAlertFailed({
    required String failure,
  }) => CntEvent._('price_alert_failed', {
    'failure': ?_id(failure),
  });

  /// Abertura de ativo a partir do buscador, dos FIIs ou do comparador.
  static CntEvent exploreAssetOpened({
    required String ticker,
    required AssetClassTag assetClass,
    required ExploreAssetOpenedTab tab,
  }) => CntEvent._('explore_asset_opened', {
    'ticker': ?_ticker(ticker),
    'asset_class': assetClass.id,
    'tab': tab.id,
  });

  /// "Editar valores" aplicado (FireSimulatorCubit.update vindo do painel).
  static CntEvent fireInputsApplied() => const CntEvent._('fire_inputs_applied', {});

  /// state.report depois de TaxReportRequested.
  static CntEvent taxReportLoaded({
    required int durationMs,
  }) => CntEvent._('tax_report_loaded', {
    'duration_ms': durationMs,
  });

  /// TaxReportBloc com failure.
  static CntEvent taxReportFailed({
    required String failure,
  }) => CntEvent._('tax_report_failed', {
    'failure': ?_id(failure),
  });

  /// save() com sucesso.
  static CntEvent taxSettingsSaved() => const CntEvent._('tax_settings_saved', {});

  /// simulate() com sucesso.
  static CntEvent taxSimulated() => const CntEvent._('tax_simulated', {});

  /// save() ou simulate() com falha.
  static CntEvent taxActionFailed({
    required TaxActionFailedAction action,
    required String failure,
  }) => CntEvent._('tax_action_failed', {
    'action': action.id,
    'failure': ?_id(failure),
  });

  /// Cópia de um texto da declaração.
  static CntEvent taxTextCopied({
    required TaxTextCopiedKind kind,
  }) => CntEvent._('tax_text_copied', {
    'kind': kind.id,
  });

  /// CerradoWriteStatus.saved.
  static CntEvent cerradoNotesSaved() => const CntEvent._('cerrado_notes_saved', {});

  /// CerradoContributionChanged, medido no fim da edição.
  static CntEvent contributionSimulated() => const CntEvent._('contribution_simulated', {});

  /// JourneyClosingCubit.save() termina em closed.
  static CntEvent monthClosed() => const CntEvent._('month_closed', {});

  /// JourneyClosingCubit.save() termina em failure.
  static CntEvent monthCloseFailed({
    required String failure,
  }) => CntEvent._('month_close_failed', {
    'failure': ?_id(failure),
  });

  /// JourneyIncomeCubit.saveSteps sem falha.
  static CntEvent incomeStepsSaved({
    required CntBucket itemsBucket,
  }) => CntEvent._('income_steps_saved', {
    'items_bucket': itemsBucket.id,
  });

  /// JourneyRecallCubit.dismiss.
  static CntEvent journeyRecallDismissed({
    required JourneyRecallDismissedKind kind,
  }) => CntEvent._('journey_recall_dismissed', {
    'kind': kind.id,
  });

  /// showCntMoment, ou o momento da importação em smart_import_tab.dart.
  static CntEvent momentShown({
    required MomentShownKind kind,
  }) => CntEvent._('moment_shown', {
    'kind': kind.id,
  });

  /// PushStatus.on depois de enable().
  static CntEvent pushEnabled() => const CntEvent._('push_enabled', {});

  /// PushStatus.denied ou erro depois de enable().
  static CntEvent pushBlocked({
    required PushBlockedReason reason,
  }) => CntEvent._('push_blocked', {
    'reason': reason.id,
  });

  /// PushStatus.off depois de disable().
  static CntEvent pushDisabled() => const CntEvent._('push_disabled', {});

  /// PushService.taps.
  static CntEvent pushOpened() => const CntEvent._('push_opened', {});

  /// NoticesMarkedRead.
  static CntEvent noticesRead() => const CntEvent._('notices_read', {});

  /// O app abre pelo widget, em home_widget_sync.dart, também a frio.
  static CntEvent widgetOpen() => const CntEvent._('widget_open', {});

  /// Escolha da pessoa num cubit de preferência. Não é enviado por syncFromProfile.
  static CntEvent preferenceChange({
    required PreferenceChangeOption option,
    required String value,
  }) => CntEvent._('preference_change', {
    'option': option.id,
    'value': ?_id(value),
  });

  /// CntLoadFailure, CntOfflineNotice, PortfolioReadNotice, aviso de manutenção.
  static CntEvent errorShown({
    required CntScreen area,
    required ErrorShownKind kind,
    String? failure,
  }) => CntEvent._('error_shown', {
    'area': area.id,
    'kind': kind.id,
    'failure': ?_id(failure),
  });

  /// ConnectionMonitor, depois das novas tentativas.
  static CntEvent apiFailed({
    required String endpoint,
    int? statusCode,
    required ApiFailedKind kind,
  }) => CntEvent._('api_failed', {
    'endpoint': ?_id(endpoint),
    'status_code': ?statusCode,
    'kind': kind.id,
  });

  /// Erro não tratado, até 5 por sessão.
  static CntEvent appFailure({
    required bool fatal,
    required String type,
  }) => CntEvent._('app_failure', {
    'fatal': fatal.toString(),
    'type': ?_id(type),
  });

  /// Pontos da lista timing.
  static CntEvent loadTiming({
    required TimingTag timing,
    required int durationMs,
  }) => CntEvent._('load_timing', {
    'timing': timing.id,
    'duration_ms': durationMs,
  });

  /// Salvar configuração, incluir ou retirar acesso.
  static CntEvent adminAction({
    required AdminActionAction action,
    required AdminActionResult result,
  }) => CntEvent._('admin_action', {
    'action': action.id,
    'result': result.id,
  });

  /// A pessoa troca o controle em: Visão geral.
  static CntEvent wealthPeriodChange({
    required WealthPeriodValue value,
  }) => CntEvent._('wealth_period_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Visão geral.
  static CntEvent rankingViewChange({
    required RankingViewValue value,
  }) => CntEvent._('ranking_view_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Visão geral, Mapa de posições.
  static CntEvent treemapModeChange({
    required TreemapModeValue value,
  }) => CntEvent._('treemap_mode_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Visão geral, Rentabilidade contra índices.
  static CntEvent returnsPeriodChange({
    required ReturnsPeriodValue value,
  }) => CntEvent._('returns_period_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Gráficos de rentabilidade e patrimônio.
  static CntEvent benchmarkSeriesChange({
    required BenchmarkSeriesValue value,
  }) => CntEvent._('benchmark_series_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Visão geral, Risco e retorno.
  static CntEvent riskReturnViewChange({
    required RiskReturnViewValue value,
  }) => CntEvent._('risk_return_view_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Pendências, Rentabilidade.
  static CntEvent returnsGrainChange({
    required ReturnsGrainValue value,
  }) => CntEvent._('returns_grain_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Meus ativos.
  static CntEvent assetsViewChange({
    required AssetsViewValue value,
  }) => CntEvent._('assets_view_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Meus ativos.
  static CntEvent assetsOrderChange({
    required AssetsOrderValue value,
  }) => CntEvent._('assets_order_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Meus ativos.
  static CntEvent assetsFilterChange({
    required AssetsFilterValue value,
  }) => CntEvent._('assets_filter_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Tabela.
  static CntEvent benchColumnsChange({
    required BenchColumnsValue value,
  }) => CntEvent._('bench_columns_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Tabela.
  static CntEvent benchOrderChange({
    required BenchOrderValue value,
  }) => CntEvent._('bench_order_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Raio-X.
  static CntEvent cvmStatementChange({
    required CvmStatementValue value,
  }) => CntEvent._('cvm_statement_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Raio-X.
  static CntEvent cvmPeriodChange({
    required CvmPeriodValue value,
  }) => CntEvent._('cvm_period_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Raio-X.
  static CntEvent quoteSpanChange({
    required QuoteSpanValue value,
  }) => CntEvent._('quote_span_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Cadeia de opções.
  static CntEvent optionSideChange({
    required OptionSideValue value,
  }) => CntEvent._('option_side_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Cadeia de opções.
  static CntEvent optionExpirationChange({
    required String value,
  }) => CntEvent._('option_expiration_change', {
    'value': ?_id(value),
  });

  /// A pessoa troca o controle em: Raio-X, FII.
  static CntEvent fiiPeriodChange({
    required FiiPeriodValue value,
  }) => CntEvent._('fii_period_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Raio-X, Negociações de administradores.
  static CntEvent insiderUnitChange({
    required InsiderUnitValue value,
  }) => CntEvent._('insider_unit_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Raio-X, Preço-teto.
  static CntEvent valuationInputChange({
    required ValuationInputValue value,
  }) => CntEvent._('valuation_input_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Registro.
  static CntEvent composerMovementChange({
    required ComposerMovementValue value,
  }) => CntEvent._('composer_movement_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Registro.
  static CntEvent composerModeChange({
    required ComposerModeValue value,
  }) => CntEvent._('composer_mode_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Arquivos, revisão.
  static CntEvent importReviewFilterChange({
    required ImportReviewFilterValue value,
  }) => CntEvent._('import_review_filter_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Proventos.
  static CntEvent dividendsYearChange({
    required String value,
  }) => CntEvent._('dividends_year_change', {
    'value': ?_id(value),
  });

  /// A pessoa troca o controle em: Proventos, ano comparado.
  static CntEvent dividendsCompareYearChange({
    required String value,
  }) => CntEvent._('dividends_compare_year_change', {
    'value': ?_id(value),
  });

  /// A pessoa troca o controle em: Proventos.
  static CntEvent dividendsGrainChange({
    required DividendsGrainValue value,
  }) => CntEvent._('dividends_grain_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Mapa anual.
  static CntEvent dividendsScaleChange({
    required DividendsScaleValue value,
  }) => CntEvent._('dividends_scale_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Proventos.
  static CntEvent payersOrderChange({
    required PayersOrderValue value,
  }) => CntEvent._('payers_order_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Proventos, Pagadores.
  static CntEvent payersStatusChange({
    required PayersStatusValue value,
  }) => CntEvent._('payers_status_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Proventos, Pagadores.
  static CntEvent payersClassChange({
    required PayersClassValue value,
  }) => CntEvent._('payers_class_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Proventos, Mapa de meses.
  static CntEvent incomeMapPositionsChange({
    required IncomeMapPositionsValue value,
  }) => CntEvent._('income_map_positions_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Proventos, Mapa de meses.
  static CntEvent incomeMapOrderChange({
    required IncomeMapOrderValue value,
  }) => CntEvent._('income_map_order_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Proventos, Conferência.
  static CntEvent paymentsFilterChange({
    required PaymentsFilterValue value,
  }) => CntEvent._('payments_filter_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Extrato.
  static CntEvent ledgerOrderChange({
    required LedgerOrderValue value,
  }) => CntEvent._('ledger_order_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Extrato.
  static CntEvent ledgerGroupChange({
    required LedgerGroupValue value,
  }) => CntEvent._('ledger_group_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Extrato.
  static CntEvent ledgerPeriodChange({
    required LedgerPeriodValue value,
  }) => CntEvent._('ledger_period_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Histórico da carteira.
  static CntEvent ledgerHistoryViewChange({
    required LedgerHistoryViewValue value,
  }) => CntEvent._('ledger_history_view_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Histórico da carteira.
  static CntEvent ledgerHistoryGrainChange({
    required LedgerHistoryGrainValue value,
  }) => CntEvent._('ledger_history_grain_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Histórico da carteira.
  static CntEvent ledgerHistoryFilterChange({
    required LedgerHistoryFilterValue value,
  }) => CntEvent._('ledger_history_filter_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Travessia, Linha.
  static CntEvent journeyFilterChange({
    required JourneyFilterValue value,
  }) => CntEvent._('journey_filter_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Travessia.
  static CntEvent journeyYearChange({
    required String value,
  }) => CntEvent._('journey_year_change', {
    'value': ?_id(value),
  });

  /// A pessoa troca o controle em: Travessia, Hábitos.
  static CntEvent constancyViewChange({
    required ConstancyViewValue value,
  }) => CntEvent._('constancy_view_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Bússola, E se.
  static CntEvent whatIfScenarioChange({
    required WhatIfScenarioValue value,
  }) => CntEvent._('what_if_scenario_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: FIRE.
  static CntEvent fireHorizonChange({
    required FireHorizonValue value,
  }) => CntEvent._('fire_horizon_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: FIRE.
  static CntEvent fireInputChange({
    required FireInputValue value,
  }) => CntEvent._('fire_input_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: FIRE.
  static CntEvent fireScenariosChange({
    required FireScenariosValue value,
  }) => CntEvent._('fire_scenarios_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: IR.
  static CntEvent taxYearChange({
    required String value,
  }) => CntEvent._('tax_year_change', {
    'value': ?_id(value),
  });

  /// A pessoa troca o controle em: IR, Composição da base.
  static CntEvent taxBaseViewChange({
    required TaxBaseViewValue value,
  }) => CntEvent._('tax_base_view_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: IR.
  static CntEvent taxMonthChange({
    required TaxMonthValue value,
  }) => CntEvent._('tax_month_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: IR, revisão.
  static CntEvent taxSectionChange({
    required TaxSectionValue value,
  }) => CntEvent._('tax_section_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: IR, revisão.
  static CntEvent taxFilterChange({
    required TaxFilterValue value,
  }) => CntEvent._('tax_filter_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: IR, revisão.
  static CntEvent taxOrderChange({
    required TaxOrderValue value,
  }) => CntEvent._('tax_order_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Textos para a declaração.
  static CntEvent taxCopyTabChange({
    required TaxCopyTabValue value,
  }) => CntEvent._('tax_copy_tab_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Textos para a declaração.
  static CntEvent taxCopyClassChange({
    required TaxCopyClassValue value,
  }) => CntEvent._('tax_copy_class_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Conferir informes.
  static CntEvent taxFormsTabChange({
    required TaxFormsTabValue value,
  }) => CntEvent._('tax_forms_tab_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Ajustes fiscais.
  static CntEvent taxSettingsTabChange({
    required TaxSettingsTabValue value,
  }) => CntEvent._('tax_settings_tab_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Explorar, buscador.
  static CntEvent exploreClassChange({
    required ExploreClassValue value,
  }) => CntEvent._('explore_class_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Explorar.
  static CntEvent exploreOrderChange({
    required ExploreOrderValue value,
  }) => CntEvent._('explore_order_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Explorar.
  static CntEvent exploreFilterChange({
    required ExploreFilterValue value,
  }) => CntEvent._('explore_filter_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Explorar, comparador.
  static CntEvent comparisonMetricChange({
    required ComparisonMetricValue value,
  }) => CntEvent._('comparison_metric_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Mercado.
  static CntEvent chartTimeframeChange({
    required ChartTimeframeValue value,
  }) => CntEvent._('chart_timeframe_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Mercado.
  static CntEvent chartStyleChange({
    required ChartStyleValue value,
  }) => CntEvent._('chart_style_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Mercado.
  static CntEvent chartIndicatorChange({
    required ChartIndicatorValue value,
  }) => CntEvent._('chart_indicator_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Mercado.
  static CntEvent chartDrawToolChange({
    required ChartDrawToolValue value,
  }) => CntEvent._('chart_draw_tool_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Mercado.
  static CntEvent chartRefreshChange({
    required String value,
  }) => CntEvent._('chart_refresh_change', {
    'value': ?_id(value),
  });

  /// A pessoa troca o controle em: Mercado.
  static CntEvent macroStripChange({
    required String value,
  }) => CntEvent._('macro_strip_change', {
    'value': ?_id(value),
  });

  /// A pessoa troca o controle em: Mercado, ativos da carteira.
  static CntEvent watchlistClassChange({
    required WatchlistClassValue value,
  }) => CntEvent._('watchlist_class_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Mercado, referências do Brasil.
  static CntEvent brazilStripChange({
    required BrazilStripValue value,
  }) => CntEvent._('brazil_strip_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Notícias, Fluxo.
  static CntEvent flowPeriodChange({
    required FlowPeriodValue value,
  }) => CntEvent._('flow_period_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Notícias, Focus.
  static CntEvent focusIndicatorChange({
    required FocusIndicatorValue value,
  }) => CntEvent._('focus_indicator_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Notícias, Focus.
  static CntEvent focusYearChange({
    required String value,
  }) => CntEvent._('focus_year_change', {
    'value': ?_id(value),
  });

  /// A pessoa troca o controle em: Notícias, Tesouro.
  static CntEvent treasuryCategoryChange({
    required TreasuryCategoryValue value,
  }) => CntEvent._('treasury_category_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Notícias.
  static CntEvent newsFilterChange({
    required NewsFilterValue value,
  }) => CntEvent._('news_filter_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Notícias, Calendário.
  static CntEvent calendarFilterChange({
    required CalendarFilterValue value,
  }) => CntEvent._('calendar_filter_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Risco, Estresse.
  static CntEvent stressScenarioChange({
    required StressScenarioValue value,
  }) => CntEvent._('stress_scenario_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Risco, Estresse.
  static CntEvent stressInputChange({
    required StressInputValue value,
  }) => CntEvent._('stress_input_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Minha conta.
  static CntEvent accountTabChange({
    required AccountTabValue value,
  }) => CntEvent._('account_tab_change', {
    'value': value.id,
  });

  /// A pessoa troca o controle em: Arquivos.
  static CntEvent filesTabChange({
    required FilesTabValue value,
  }) => CntEvent._('files_tab_change', {
    'value': value.id,
  });
}

/// As propriedades do usuário do catálogo, com os valores aceitos.
enum CntUserProperty {
  theme('theme', {'dark', 'light'}),
  masked('masked', {'true', 'false'}),
  lens('lens', {'price', 'business'}),
  bench('bench', {'true', 'false'}),
  voice('voice', {'plain', 'playful'}),
  readings('readings', {'true', 'false'}),
  density('density', {'confortavel', 'compacta'}),
  textScale('text_scale', {'100', '115', '130', '150', '200'}),
  highContrast('high_contrast', {'true', 'false'}),
  reduceMotion('reduce_motion', {'true', 'false'}),
  layout('layout', {'mobile', 'tablet', 'desktop'}),
  push('push', {'unknown', 'unsupported', 'off', 'denied', 'on'}),
  hasPortfolio('has_portfolio', {'true', 'false'}),
  positionsBucket('positions_bucket', {'0', '1', '2-5', '6-20', '21-100', '101+'}),
  classesCount('classes_count', {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10'}),
  aiEnabled('ai_enabled', {'true', 'false'});

  const CntUserProperty(this.id, this.accepted);
  final String id;
  final Set<String> accepted;
}

enum MethodTag {
  google('google');

  const MethodTag(this.id);
  final String id;
}

enum AccessDeniedReason {
  emailNotAllowlisted('email_not_allowlisted'),
  emailNotVerified('email_not_verified'),
  accessRevoked('access_revoked');

  const AccessDeniedReason(this.id);
  final String id;
}

enum StopTag {
  partida('partida'),
  euforia('euforia'),
  topo('topo'),
  arrependimento('arrependimento'),
  paciencia('paciencia'),
  novoTopo('novo-topo'),
  chegada('chegada');

  const StopTag(this.id);
  final String id;
}

enum LandingSignInStartSource {
  header('header'),
  arrival('arrival'),
  vIndex('index');

  const LandingSignInStartSource(this.id);
  final String id;
}

enum SurfaceOpenFeature {
  visaoGeral('visao-geral'),
  bussola('bussola'),
  ativos('ativos'),
  proventos('proventos'),
  extrato('extrato'),
  risco('risco'),
  pendencias('pendencias'),
  mercado('mercado'),
  noticias('noticias'),
  explorar('explorar'),
  fire('fire'),
  travessia('travessia'),
  ir('ir'),
  importar('importar'),
  privacidade('privacidade'),
  widget('widget');

  const SurfaceOpenFeature(this.id);
  final String id;
}

enum SurfaceOpenSource {
  stop('stop'),
  vIndex('index');

  const SurfaceOpenSource(this.id);
  final String id;
}

enum GroupTag {
  actions('actions'),
  portfolio('portfolio'),
  sections('sections'),
  market('market');

  const GroupTag(this.id);
  final String id;
}

enum ExternalLinkOpenKind {
  news('news'),
  cvm('cvm'),
  tax('tax');

  const ExternalLinkOpenKind(this.id);
  final String id;
}

enum EmptyStateViewKind {
  empty('empty'),
  closed('closed');

  const EmptyStateViewKind(this.id);
  final String id;
}

enum EmptyStateActionAction {
  register('register'),
  import('import'),
  explore('explore'),
  guide('guide');

  const EmptyStateActionAction(this.id);
  final String id;
}

enum TxOp {
  create('create'),
  edit('edit'),
  delete('delete'),
  undo('undo');

  const TxOp(this.id);
  final String id;
}

enum TransactionTypeTag {
  compra('compra'),
  venda('venda'),
  aporte('aporte'),
  retirada('retirada'),
  dividendo('dividendo'),
  rendimento('rendimento'),
  jcp('jcp'),
  taxaCorretagem('taxaCorretagem'),
  desdobramento('desdobramento'),
  grupamento('grupamento'),
  bonificacao('bonificacao'),
  amortizacao('amortizacao');

  const TransactionTypeTag(this.id);
  final String id;
}

enum AssetClassTag {
  acoesBr('acoesBr'),
  fiis('fiis'),
  etfs('etfs'),
  fundosListados('fundosListados'),
  bdrs('bdrs'),
  stocksEua('stocksEua'),
  cripto('cripto'),
  tesouro('tesouro'),
  rendaFixa('rendaFixa'),
  previdenciaOutros('previdenciaOutros');

  const AssetClassTag(this.id);
  final String id;
}

enum TransactionFailedReason {
  rejected('rejected'),
  uncertain('uncertain');

  const TransactionFailedReason(this.id);
  final String id;
}

enum ValuationUpdatedKind {
  balance('balance'),
  curve('curve');

  const ValuationUpdatedKind(this.id);
  final String id;
}

enum PortfolioResetKind {
  reset('reset'),
  restore('restore');

  const PortfolioResetKind(this.id);
  final String id;
}

enum PortfolioActionFailedAction {
  classTargets('class_targets'),
  customProduct('custom_product'),
  valuation('valuation'),
  reset('reset'),
  reconcile('reconcile');

  const PortfolioActionFailedAction(this.id);
  final String id;
}

enum FormatTag {
  xlsx('xlsx'),
  csv('csv'),
  json('json'),
  pdf('pdf'),
  png('png');

  const FormatTag(this.id);
  final String id;
}

enum SourceTag {
  nativeBackup('native_backup'),
  nativeStatement('native_statement'),
  preset('preset'),
  ai('ai'),
  localFallback('local_fallback');

  const SourceTag(this.id);
  final String id;
}

enum CntBucket {
  v0('0'),
  v1('1'),
  v25('2-5'),
  v620('6-20'),
  v21100('21-100'),
  v101('101+');

  const CntBucket(this.id);
  final String id;
}

enum StageTag {
  read('read'),
  ai('ai'),
  review('review'),
  apply('apply');

  const StageTag(this.id);
  final String id;
}

enum PlanStatementFailedReason {
  failed('failed'),
  outdated('outdated');

  const PlanStatementFailedReason(this.id);
  final String id;
}

enum ExportCompletedKind {
  portfolio('portfolio'),
  backup('backup'),
  ledger('ledger'),
  tax('tax'),
  retrospective('retrospective');

  const ExportCompletedKind(this.id);
  final String id;
}

enum ExportCompletedResult {
  delivered('delivered'),
  unconfirmed('unconfirmed');

  const ExportCompletedResult(this.id);
  final String id;
}

enum ExportFailedKind {
  portfolio('portfolio'),
  backup('backup'),
  ledger('ledger'),
  tax('tax'),
  retrospective('retrospective');

  const ExportFailedKind(this.id);
  final String id;
}

enum FeatureTag {
  assetAnalysis('asset_analysis'),
  marketBriefing('market_briefing'),
  importMapping('import_mapping');

  const FeatureTag(this.id);
  final String id;
}

enum ExploreAssetOpenedTab {
  buscador('buscador'),
  fiis('fiis'),
  comparador('comparador');

  const ExploreAssetOpenedTab(this.id);
  final String id;
}

enum TaxActionFailedAction {
  save('save'),
  simulate('simulate');

  const TaxActionFailedAction(this.id);
  final String id;
}

enum TaxTextCopiedKind {
  acoesBr('acoes-br'),
  units('units'),
  fiis('fiis'),
  etfs('etfs'),
  bdrs('bdrs'),
  tesouro('tesouro'),
  rendaFixa('renda-fixa'),
  isento('isento'),
  stocksEua('stocks-eua'),
  reits('reits'),
  etfsInternacionais('etfs-internacionais'),
  cripto('cripto'),
  previdenciaOutros('previdencia-outros'),
  pgbl('pgbl'),
  vgbl('vgbl'),
  direitos('direitos'),
  creditos('creditos'),
  proventos('proventos');

  const TaxTextCopiedKind(this.id);
  final String id;
}

enum JourneyRecallDismissedKind {
  start('start'),
  firstIncome('firstIncome'),
  wealthSummit('wealthSummit'),
  incomeRecord('incomeRecord'),
  anniversary('anniversary'),
  topOvercome('topOvercome'),
  heldThroughDrop('heldThroughDrop'),
  boughtTheDrop('boughtTheDrop'),
  incomeStep('incomeStep'),
  contributionStreak('contributionStreak'),
  closingStreak('closingStreak'),
  balancedStreak('balancedStreak'),
  taxClear('taxClear'),
  magicNumber('magicNumber');

  const JourneyRecallDismissedKind(this.id);
  final String id;
}

enum MomentShownKind {
  primeiroRegistro('primeiro-registro'),
  importacao('importacao'),
  novoTopo('novo-topo'),
  independencia('independencia'),
  nota('nota');

  const MomentShownKind(this.id);
  final String id;
}

enum PushBlockedReason {
  denied('denied'),
  error('error'),
  unsupported('unsupported');

  const PushBlockedReason(this.id);
  final String id;
}

enum PreferenceChangeOption {
  theme('theme'),
  masked('masked'),
  lens('lens'),
  bench('bench'),
  voice('voice'),
  readings('readings'),
  density('density'),
  textScale('text_scale'),
  highContrast('high_contrast'),
  reduceMotion('reduce_motion'),
  pageSize('page_size'),
  sidebar('sidebar');

  const PreferenceChangeOption(this.id);
  final String id;
}

enum ErrorShownKind {
  load('load'),
  offline('offline'),
  read('read'),
  maintenance('maintenance');

  const ErrorShownKind(this.id);
  final String id;
}

enum ApiFailedKind {
  timeout('timeout'),
  offline('offline'),
  http('http');

  const ApiFailedKind(this.id);
  final String id;
}

enum TimingTag {
  appStart('app_start'),
  authCheck('auth_check'),
  portfolioLoad('portfolio_load'),
  raioxLoad('raiox_load'),
  marketChartLoad('market_chart_load');

  const TimingTag(this.id);
  final String id;
}

enum AdminActionAction {
  settingsSave('settings_save'),
  accessInclude('access_include'),
  accessRemove('access_remove');

  const AdminActionAction(this.id);
  final String id;
}

enum AdminActionResult {
  ok('ok'),
  failed('failed');

  const AdminActionResult(this.id);
  final String id;
}

enum WealthPeriodValue {
  m1('m1'),
  m3('m3'),
  m6('m6'),
  m12('m12'),
  m24('m24'),
  m60('m60'),
  all('all');

  const WealthPeriodValue(this.id);
  final String id;
}

enum RankingViewValue {
  lists('lists'),
  map('map');

  const RankingViewValue(this.id);
  final String id;
}

enum TreemapModeValue {
  change('change'),
  assetClass('assetClass');

  const TreemapModeValue(this.id);
  final String id;
}

enum ReturnsPeriodValue {
  m1('m1'),
  m3('m3'),
  m6('m6'),
  m12('m12'),
  m24('m24'),
  m60('m60'),
  all('all');

  const ReturnsPeriodValue(this.id);
  final String id;
}

enum BenchmarkSeriesValue {
  cdi('cdi'),
  ipca('ipca'),
  ibov('ibov'),
  ifix('ifix'),
  idiv('idiv'),
  smll('smll'),
  sp500('sp500'),
  nasdaq('nasdaq'),
  dow('dow'),
  ftse('ftse'),
  nikkei('nikkei'),
  dax('dax');

  const BenchmarkSeriesValue(this.id);
  final String id;
}

enum RiskReturnViewValue {
  vClass('class'),
  asset('asset');

  const RiskReturnViewValue(this.id);
  final String id;
}

enum ReturnsGrainValue {
  monthly('monthly'),
  annual('annual');

  const ReturnsGrainValue(this.id);
  final String id;
}

enum AssetsViewValue {
  byClass('byClass'),
  flat('flat');

  const AssetsViewValue(this.id);
  final String id;
}

enum AssetsOrderValue {
  ticker('ticker'),
  session('session'),
  cost('cost'),
  result('result'),
  variation('variation'),
  profitability('profitability'),
  balance('balance');

  const AssetsOrderValue(this.id);
  final String id;
}

enum AssetsFilterValue {
  all('all'),
  acoesBr('acoesBr'),
  fiis('fiis'),
  etfs('etfs'),
  fundosListados('fundosListados'),
  bdrs('bdrs'),
  stocksEua('stocksEua'),
  cripto('cripto'),
  tesouro('tesouro'),
  rendaFixa('rendaFixa'),
  previdenciaOutros('previdenciaOutros'),
  margin('margin'),
  payers('payers'),
  pricingGap('pricingGap');

  const AssetsFilterValue(this.id);
  final String id;
}

enum BenchColumnsValue {
  quote('quote'),
  session('session'),
  trend('trend'),
  average('average'),
  quantity('quantity'),
  cost('cost'),
  result('result'),
  variation('variation'),
  profitability('profitability'),
  summit('summit'),
  volatility('volatility'),
  priceEarnings('price-earnings'),
  priceBook('price-book'),
  yield('yield'),
  returnOnEquity('return-on-equity'),
  costYield('cost-yield'),
  income('income'),
  weight('weight'),
  balance('balance');

  const BenchColumnsValue(this.id);
  final String id;
}

enum BenchOrderValue {
  ticker('ticker'),
  quote('quote'),
  session('session'),
  trend('trend'),
  average('average'),
  quantity('quantity'),
  cost('cost'),
  result('result'),
  variation('variation'),
  profitability('profitability'),
  summit('summit'),
  volatility('volatility'),
  priceEarnings('price-earnings'),
  priceBook('price-book'),
  yield('yield'),
  returnOnEquity('return-on-equity'),
  costYield('cost-yield'),
  income('income'),
  weight('weight'),
  balance('balance');

  const BenchOrderValue(this.id);
  final String id;
}

enum CvmStatementValue {
  dre('dre'),
  balanco('balanco'),
  dfc('dfc');

  const CvmStatementValue(this.id);
  final String id;
}

enum CvmPeriodValue {
  annual('annual'),
  quarterly('quarterly');

  const CvmPeriodValue(this.id);
  final String id;
}

enum QuoteSpanValue {
  month('month'),
  half('half'),
  year('year'),
  all('all');

  const QuoteSpanValue(this.id);
  final String id;
}

enum OptionSideValue {
  call('call'),
  put('put');

  const OptionSideValue(this.id);
  final String id;
}

enum FiiPeriodValue {
  year('year'),
  threeYears('threeYears'),
  fiveYears('fiveYears');

  const FiiPeriodValue(this.id);
  final String id;
}

enum InsiderUnitValue {
  value('value'),
  quantity('quantity');

  const InsiderUnitValue(this.id);
  final String id;
}

enum ValuationInputValue {
  desiredYield('desired_yield');

  const ValuationInputValue(this.id);
  final String id;
}

enum ComposerMovementValue {
  buy('buy'),
  sell('sell'),
  other('other');

  const ComposerMovementValue(this.id);
  final String id;
}

enum ComposerModeValue {
  standard('standard'),
  custom('custom');

  const ComposerModeValue(this.id);
  final String id;
}

enum ImportReviewFilterValue {
  all('all'),
  novo('novo'),
  duplicado('duplicado'),
  conflito('conflito');

  const ImportReviewFilterValue(this.id);
  final String id;
}

enum DividendsGrainValue {
  anual('anual'),
  mensal('mensal');

  const DividendsGrainValue(this.id);
  final String id;
}

enum DividendsScaleValue {
  global('global'),
  row('row');

  const DividendsScaleValue(this.id);
  final String id;
}

enum PayersOrderValue {
  valor('valor'),
  participacao('participacao'),
  meses('meses'),
  dy('dy'),
  yoc('yoc');

  const PayersOrderValue(this.id);
  final String id;
}

enum PayersStatusValue {
  received('received'),
  announced('announced');

  const PayersStatusValue(this.id);
  final String id;
}

enum PayersClassValue {
  all('all'),
  acoesBr('acoesBr'),
  fiis('fiis'),
  etfs('etfs'),
  fundosListados('fundosListados'),
  bdrs('bdrs'),
  stocksEua('stocksEua'),
  cripto('cripto'),
  tesouro('tesouro'),
  rendaFixa('rendaFixa'),
  previdenciaOutros('previdenciaOutros');

  const PayersClassValue(this.id);
  final String id;
}

enum IncomeMapPositionsValue {
  all('all'),
  held('held');

  const IncomeMapPositionsValue(this.id);
  final String id;
}

enum IncomeMapOrderValue {
  amount('amount'),
  frequency('frequency');

  const IncomeMapOrderValue(this.id);
  final String id;
}

enum PaymentsFilterValue {
  all('all'),
  matched('matched'),
  included('included'),
  outside('outside'),
  adjusted('adjusted'),
  paired('paired'),
  principal('principal'),
  different('different'),
  wallet('wallet'),
  nearby('nearby'),
  review('review');

  const PaymentsFilterValue(this.id);
  final String id;
}

enum LedgerOrderValue {
  date('date'),
  amount('amount');

  const LedgerOrderValue(this.id);
  final String id;
}

enum LedgerGroupValue {
  all('all'),
  negociacao('negociacao'),
  conversao('conversao'),
  fluxoExterno('fluxoExterno'),
  renda('renda'),
  custo('custo'),
  eventoCorporativo('eventoCorporativo');

  const LedgerGroupValue(this.id);
  final String id;
}

enum LedgerPeriodValue {
  thisMonth('this_month'),
  previousMonth('previous_month'),
  year('year'),
  all('all'),
  custom('custom');

  const LedgerPeriodValue(this.id);
  final String id;
}

enum LedgerHistoryViewValue {
  transactions('transactions'),
  income('income'),
  rights('rights');

  const LedgerHistoryViewValue(this.id);
  final String id;
}

enum LedgerHistoryGrainValue {
  records('records'),
  months('months');

  const LedgerHistoryGrainValue(this.id);
  final String id;
}

enum LedgerHistoryFilterValue {
  assetClass('assetClass'),
  instrument('instrument'),
  source('source'),
  status('status');

  const LedgerHistoryFilterValue(this.id);
  final String id;
}

enum JourneyFilterValue {
  all('all'),
  tops('tops'),
  marks('marks'),
  habits('habits');

  const JourneyFilterValue(this.id);
  final String id;
}

enum ConstancyViewValue {
  rings('rings'),
  list('list');

  const ConstancyViewValue(this.id);
  final String id;
}

enum WhatIfScenarioValue {
  cdi('cdi'),
  ibov('ibov');

  const WhatIfScenarioValue(this.id);
  final String id;
}

enum FireHorizonValue {
  v10('10'),
  v20('20'),
  v30('30'),
  v40('40');

  const FireHorizonValue(this.id);
  final String id;
}

enum FireInputValue {
  contribution('contribution'),
  income('income'),
  vReturn('return'),
  withdrawal('withdrawal');

  const FireInputValue(this.id);
  final String id;
}

enum FireScenariosValue {
  on('on'),
  off('off');

  const FireScenariosValue(this.id);
  final String id;
}

enum TaxBaseViewValue {
  common('common'),
  dayTrade('day_trade'),
  fii('fii');

  const TaxBaseViewValue(this.id);
  final String id;
}

enum TaxMonthValue {
  all('all'),
  v1('1'),
  v2('2'),
  v3('3'),
  v4('4'),
  v5('5'),
  v6('6'),
  v7('7'),
  v8('8'),
  v9('9'),
  v10('10'),
  v11('11'),
  v12('12');

  const TaxMonthValue(this.id);
  final String id;
}

enum TaxSectionValue {
  apuracao('apuracao'),
  rendaVariavel('renda-variavel'),
  bensEDireitos('bens-e-direitos'),
  rendimentos('rendimentos'),
  negocios('negocios'),
  eventos('eventos'),
  saldos('saldos'),
  operacoes('operacoes'),
  creditos('creditos'),
  pendencias('pendencias'),
  resumoMensal('resumo-mensal');

  const TaxSectionValue(this.id);
  final String id;
}

enum TaxFilterValue {
  product('product'),
  kind('kind'),
  status('status');

  const TaxFilterValue(this.id);
  final String id;
}

enum TaxOrderValue {
  original('original'),
  alphabetical('alphabetical');

  const TaxOrderValue(this.id);
  final String id;
}

enum TaxCopyTabValue {
  portfolio('portfolio'),
  templates('templates');

  const TaxCopyTabValue(this.id);
  final String id;
}

enum TaxCopyClassValue {
  all('all'),
  acoesBr('acoes-br'),
  units('units'),
  fiis('fiis'),
  etfs('etfs'),
  bdrs('bdrs'),
  tesouro('tesouro'),
  rendaFixa('renda-fixa'),
  isento('isento'),
  stocksEua('stocks-eua'),
  reits('reits'),
  etfsInternacionais('etfs-internacionais'),
  cripto('cripto'),
  previdenciaOutros('previdencia-outros'),
  pgbl('pgbl'),
  vgbl('vgbl'),
  direitos('direitos'),
  creditos('creditos'),
  proventos('proventos');

  const TaxCopyClassValue(this.id);
  final String id;
}

enum TaxFormsTabValue {
  balances('balances'),
  notes('notes'),
  losses('losses');

  const TaxFormsTabValue(this.id);
  final String id;
}

enum TaxSettingsTabValue {
  losses('losses'),
  fees('fees'),
  rights('rights'),
  receipts('receipts');

  const TaxSettingsTabValue(this.id);
  final String id;
}

enum ExploreClassValue {
  all('all'),
  acoesBr('acoesBr'),
  fiis('fiis'),
  fundosListados('fundosListados'),
  stocksEua('stocksEua');

  const ExploreClassValue(this.id);
  final String id;
}

enum ExploreOrderValue {
  ticker('ticker'),
  price('price'),
  change('change'),
  marketCap('marketCap'),
  pl('pl'),
  pvp('pvp'),
  dy('dy'),
  roe('roe'),
  netMargin('netMargin'),
  netDebt('netDebt'),
  evEbitda('evEbitda'),
  revenueGrowth('revenueGrowth'),
  lastDividend('lastDividend'),
  liquidity('liquidity'),
  equity('equity'),
  investors('investors');

  const ExploreOrderValue(this.id);
  final String id;
}

enum ExploreFilterValue {
  dy('dy'),
  pvp('pvp'),
  pl('pl'),
  roe('roe'),
  netMargin('netMargin'),
  netDebt('netDebt'),
  evEbitda('evEbitda'),
  revenueGrowth('revenueGrowth'),
  marketCap('marketCap'),
  liquidity('liquidity'),
  equity('equity'),
  investors('investors'),
  sector('sector');

  const ExploreFilterValue(this.id);
  final String id;
}

enum ComparisonMetricValue {
  dayChange('day_change'),
  marketCap('market_cap'),
  liquidity('liquidity'),
  lastDividend('last_dividend'),
  low52Weeks('low_52_weeks'),
  high52Weeks('high_52_weeks'),
  earningsPerShare('earnings_per_share'),
  bookPerShare('book_per_share'),
  ebitdaMargin('ebitda_margin'),
  currentRatio('current_ratio'),
  fundamentalScore('fundamental_score'),
  grahamMargin('graham_margin'),
  priceEarnings('price_earnings'),
  priceBook('price_book'),
  evEbitda('ev_ebitda'),
  dividendYield('dividend_yield'),
  roe('roe'),
  roic('roic'),
  netMargin('net_margin'),
  netDebtEbitda('net_debt_ebitda'),
  revenueGrowth('revenue_growth'),
  profitGrowth('profit_growth'),
  volatility('volatility'),
  beta('beta');

  const ComparisonMetricValue(this.id);
  final String id;
}

enum ChartTimeframeValue {
  d1('d1'),
  d5('d5'),
  m1('m1'),
  m3('m3'),
  m6('m6'),
  y1('y1'),
  y5('y5');

  const ChartTimeframeValue(this.id);
  final String id;
}

enum ChartStyleValue {
  candlestick('candlestick'),
  line('line'),
  area('area');

  const ChartStyleValue(this.id);
  final String id;
}

enum ChartIndicatorValue {
  volume('volume'),
  ema9('ema9'),
  ema21('ema21'),
  sma50('sma50'),
  sma200('sma200'),
  bollinger('bollinger'),
  rsi('rsi'),
  macd('macd');

  const ChartIndicatorValue(this.id);
  final String id;
}

enum ChartDrawToolValue {
  cursor('cursor'),
  horizontal('horizontal'),
  trendline('trendline');

  const ChartDrawToolValue(this.id);
  final String id;
}

enum WatchlistClassValue {
  all('all'),
  acoesBr('acoesBr'),
  fiis('fiis'),
  etfs('etfs'),
  fundosListados('fundosListados'),
  bdrs('bdrs'),
  stocksEua('stocksEua'),
  cripto('cripto'),
  tesouro('tesouro'),
  rendaFixa('rendaFixa'),
  previdenciaOutros('previdenciaOutros');

  const WatchlistClassValue(this.id);
  final String id;
}

enum BrazilStripValue {
  destaques('destaques'),
  mercadoAmplo('mercado-amplo'),
  adrs('adrs'),
  porte('porte'),
  setores('setores'),
  estilos('estilos'),
  etfs('etfs');

  const BrazilStripValue(this.id);
  final String id;
}

enum FlowPeriodValue {
  v30d('30d'),
  v12m('12m'),
  v5y('5y');

  const FlowPeriodValue(this.id);
  final String id;
}

enum FocusIndicatorValue {
  ipca('ipca'),
  selic('selic'),
  pib('pib'),
  cambio('cambio');

  const FocusIndicatorValue(this.id);
  final String id;
}

enum TreasuryCategoryValue {
  all('all'),
  selic('selic'),
  ipca('ipca'),
  prefixado('prefixado'),
  renda('renda'),
  educa('educa');

  const TreasuryCategoryValue(this.id);
  final String id;
}

enum NewsFilterValue {
  all('all'),
  earnings('earnings'),
  dividends('dividends'),
  guidance('guidance'),
  mna('mna'),
  financing('financing'),
  buyback('buyback'),
  rating('rating'),
  analyst('analyst'),
  management('management'),
  legalRegulatory('legal_regulatory'),
  operations('operations'),
  marketMove('market_move'),
  macro('macro'),
  other('other'),
  mine('mine'),
  relevant('relevant');

  const NewsFilterValue(this.id);
  final String id;
}

enum CalendarFilterValue {
  all('all'),
  balancos('balancos'),
  copom('copom'),
  fed('fed'),
  datasCom('datas-com'),
  subscricoes('subscricoes'),
  mine('mine');

  const CalendarFilterValue(this.id);
  final String id;
}

enum StressScenarioValue {
  mild('mild'),
  moderate('moderate'),
  severe('severe'),
  selicShock('selicShock');

  const StressScenarioValue(this.id);
  final String id;
}

enum StressInputValue {
  duration('duration');

  const StressInputValue(this.id);
  final String id;
}

enum AccountTabValue {
  preferences('preferences'),
  portfolio('portfolio');

  const AccountTabValue(this.id);
  final String id;
}

enum FilesTabValue {
  import('import'),
  export('export');

  const FilesTabValue(this.id);
  final String id;
}

// O que não tem a forma do tipo fica fora do evento: o nome de um produto sem
// código, por exemplo, não é um ticker.
final _tickerShape = RegExp(r'^[A-Z0-9.\-=^]{1,20}$');
String? _ticker(String? value) {
  final code = value?.trim().toUpperCase();
  return code != null && _tickerShape.hasMatch(code) ? code : null;
}

final _domainShape = RegExp(r'^[a-z0-9-]+(\.[a-z0-9-]+)+$');
String? _domain(String? value) {
  final host = value?.trim().toLowerCase();
  return host != null && host.length <= 100 && _domainShape.hasMatch(host) ? host : null;
}

String? _id(String? value) => value == null || value.isEmpty
    ? null
    : value.length > 100
    ? value.substring(0, 100)
    : value;
