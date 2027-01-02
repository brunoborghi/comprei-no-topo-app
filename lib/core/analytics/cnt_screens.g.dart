// Gerado por tool/analytics/generate.cjs a partir de openspec/contracts/analytics-events.json. Não editar.
// dart format off

/// O evento de tela, enviado por `Analytics.screen`.
abstract final class CntScreenView {
  static const event = 'screen_view';
  static const area = 'area';
  static const tab = 'tab';
  static const ticker = 'ticker';
  static const assetClass = 'asset_class';
}

/// As telas do catálogo. [id] é o nome enviado.
enum CntScreen {
  entrada('entrada'),
  acessoRestrito('acesso-restrito'),
  visaoGeral('visao-geral'),
  bussola('bussola', tabs: {'achados', 'carta', 'perguntas', 'espelho', 'e-se'}),
  ativos('ativos'),
  raioX('raio-x', tabs: {'price', 'business', 'income', 'movements'}),
  proventos('proventos', tabs: {'analise', 'mapa'}),
  extrato('extrato', tabs: {'historico', 'a-receber'}),
  risco('risco', tabs: {'risk', 'targets', 'notes', 'stress'}, gated: true),
  mercado('mercado'),
  noticias('noticias', tabs: {'noticias', 'focus', 'indicadores', 'tesouro', 'fluxo', 'calendario'}),
  explorar('explorar', tabs: {'buscador', 'fiis', 'comparador', 'alertas'}),
  fire('fire', gated: true),
  travessia('travessia', tabs: {'linha', 'topos', 'renda', 'habitos', 'retrospectiva'}),
  ir('ir'),
  pendencias('pendencias'),
  admin('admin', tabs: {'estado', 'config', 'acesso', 'consumo', 'historico'}),
  naoEncontrada('nao-encontrada');

  const CntScreen(this.id, {this.tabs = const {}, this.gated = false});
  final String id;
  final Set<String> tabs;

  /// O administrador pode desligar a tela.
  final bool gated;

  /// Da rota (`GoRouterState.name`) para a tela.
  static const byRoute = <String, CntScreen>{
    'visao-geral': visaoGeral,
    'bussola': bussola,
    'ativos': ativos,
    'proventos': proventos,
    'extrato': extrato,
    'risco': risco,
    'mercado': mercado,
    'noticias': noticias,
    'explorar': explorar,
    'fire': fire,
    'travessia': travessia,
    'ir': ir,
    'pendencias': pendencias,
    'admin': admin,
  };

  /// "travessia/topos". Aba fora do catálogo não entra no nome.
  String named([String? tab]) => tabs.contains(tab) ? '$id/$tab' : id;

  /// "fire/indisponivel".
  String get unavailable => '$id/indisponivel';
}

/// As camadas do catálogo.
enum CntSurface {
  raioX('raio_x', sends: false),
  commandBar('command_bar'),
  moreMenu('more_menu'),
  notices('notices'),
  account('account'),
  emptyGuide('empty_guide'),
  composer('composer'),
  customProducts('custom_products'),
  transactionDetails('transaction_details'),
  transactionEdit('transaction_edit'),
  valuationEditor('valuation_editor'),
  optionChain('option_chain'),
  fiiProperties('fii_properties'),
  importExport('import_export'),
  planStatement('plan_statement'),
  briefingAbout('briefing_about'),
  payerDetails('payer_details'),
  monthDividends('month_dividends'),
  ledgerHistory('ledger_history'),
  fireEdit('fire_edit'),
  fireIncome('fire_income'),
  fireAssumptions('fire_assumptions'),
  taxForms('tax_forms'),
  taxSettings('tax_settings'),
  taxCopy('tax_copy'),
  taxSimulation('tax_simulation'),
  journeyClosing('journey_closing'),
  journeySteps('journey_steps'),
  marketIndicators('market_indicators'),
  marketChartOptions('market_chart_options'),
  marketReference('market_reference'),
  treasuryTitle('treasury_title'),
  calendarEvent('calendar_event'),
  newsDetails('news_details'),
  riskVolatility('risk_volatility'),
  exposure('exposure'),
  treemapGroup('treemap_group'),
  adminSetting('admin_setting'),
  layerPage('layer_page'),
  calendar('calendar'),
  navArrange('nav_arrange'),
  dataOrigin('data_origin'),
  termHelp('term_help'),
  termsHelp('terms_help'),
  cvmPeriod('cvm_period'),
  adminReview('admin_review'),
  landingFeature('landing_feature'),
  confirm('confirm', sends: false);

  const CntSurface(this.id, {this.sends = true});
  final String id;

  /// Falso na confirmação e no Raio-X, que é tela: não enviam `surface_open`.
  final bool sends;
}

/// Os controles locais, um evento por controle.
enum CntOption {
  wealthPeriod('wealth_period_change', {'m1', 'm3', 'm6', 'm12', 'm24', 'm60', 'all'}),
  rankingView('ranking_view_change', {'lists', 'map'}),
  treemapMode('treemap_mode_change', {'change', 'assetClass'}),
  returnsPeriod('returns_period_change', {'m1', 'm3', 'm6', 'm12', 'm24', 'm60', 'all'}),
  benchmarkSeries('benchmark_series_change', {'cdi', 'ipca', 'ibov', 'ifix', 'idiv', 'smll', 'sp500', 'nasdaq', 'dow', 'ftse', 'nikkei', 'dax'}),
  riskReturnView('risk_return_view_change', {'class', 'asset'}),
  returnsGrain('returns_grain_change', {'monthly', 'annual'}),
  assetsView('assets_view_change', {'byClass', 'flat'}),
  assetsOrder('assets_order_change', {'ticker', 'session', 'cost', 'result', 'variation', 'profitability', 'balance'}),
  assetsFilter('assets_filter_change', {'all', 'acoesBr', 'fiis', 'etfs', 'fundosListados', 'bdrs', 'stocksEua', 'cripto', 'tesouro', 'rendaFixa', 'previdenciaOutros', 'margin', 'payers', 'pricingGap'}),
  benchColumns('bench_columns_change', {'quote', 'session', 'trend', 'average', 'quantity', 'cost', 'result', 'variation', 'profitability', 'summit', 'volatility', 'price-earnings', 'price-book', 'yield', 'return-on-equity', 'cost-yield', 'income', 'weight', 'balance'}),
  benchOrder('bench_order_change', {'ticker', 'quote', 'session', 'trend', 'average', 'quantity', 'cost', 'result', 'variation', 'profitability', 'summit', 'volatility', 'price-earnings', 'price-book', 'yield', 'return-on-equity', 'cost-yield', 'income', 'weight', 'balance'}),
  cvmStatement('cvm_statement_change', {'dre', 'balanco', 'dfc'}),
  cvmPeriod('cvm_period_change', {'annual', 'quarterly'}),
  quoteSpan('quote_span_change', {'month', 'half', 'year', 'all'}),
  optionSide('option_side_change', {'call', 'put'}),
  optionExpiration('option_expiration_change'),
  fiiPeriod('fii_period_change', {'year', 'threeYears', 'fiveYears'}),
  insiderUnit('insider_unit_change', {'value', 'quantity'}),
  valuationInput('valuation_input_change', {'desired_yield'}),
  composerMovement('composer_movement_change', {'buy', 'sell', 'other'}),
  composerMode('composer_mode_change', {'standard', 'custom'}),
  importReviewFilter('import_review_filter_change', {'all', 'novo', 'duplicado', 'conflito'}),
  dividendsYear('dividends_year_change'),
  dividendsCompareYear('dividends_compare_year_change'),
  dividendsGrain('dividends_grain_change', {'anual', 'mensal'}),
  dividendsScale('dividends_scale_change', {'global', 'row'}),
  payersOrder('payers_order_change', {'valor', 'participacao', 'meses', 'dy', 'yoc'}),
  payersStatus('payers_status_change', {'received', 'announced'}),
  payersClass('payers_class_change', {'all', 'acoesBr', 'fiis', 'etfs', 'fundosListados', 'bdrs', 'stocksEua', 'cripto', 'tesouro', 'rendaFixa', 'previdenciaOutros'}),
  incomeMapPositions('income_map_positions_change', {'all', 'held'}),
  incomeMapOrder('income_map_order_change', {'amount', 'frequency'}),
  paymentsFilter('payments_filter_change', {'all', 'matched', 'included', 'outside', 'adjusted', 'paired', 'principal', 'different', 'wallet', 'nearby', 'review'}),
  ledgerOrder('ledger_order_change', {'date', 'amount'}),
  ledgerGroup('ledger_group_change', {'all', 'negociacao', 'conversao', 'fluxoExterno', 'renda', 'custo', 'eventoCorporativo'}),
  ledgerPeriod('ledger_period_change', {'this_month', 'previous_month', 'year', 'all', 'custom'}),
  ledgerHistoryView('ledger_history_view_change', {'transactions', 'income', 'rights'}),
  ledgerHistoryGrain('ledger_history_grain_change', {'records', 'months'}),
  ledgerHistoryFilter('ledger_history_filter_change', {'assetClass', 'instrument', 'source', 'status'}),
  journeyFilter('journey_filter_change', {'all', 'tops', 'marks', 'habits'}),
  journeyYear('journey_year_change'),
  constancyView('constancy_view_change', {'rings', 'list'}),
  whatIfScenario('what_if_scenario_change', {'cdi', 'ibov'}),
  fireHorizon('fire_horizon_change', {'10', '20', '30', '40'}),
  fireInput('fire_input_change', {'contribution', 'income', 'return', 'withdrawal'}),
  fireScenarios('fire_scenarios_change', {'on', 'off'}),
  taxYear('tax_year_change'),
  taxBaseView('tax_base_view_change', {'common', 'day_trade', 'fii'}),
  taxMonth('tax_month_change', {'all', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'}),
  taxSection('tax_section_change', {'apuracao', 'renda-variavel', 'bens-e-direitos', 'rendimentos', 'negocios', 'eventos', 'saldos', 'operacoes', 'creditos', 'pendencias', 'resumo-mensal'}),
  taxFilter('tax_filter_change', {'product', 'kind', 'status'}),
  taxOrder('tax_order_change', {'original', 'alphabetical'}),
  taxCopyTab('tax_copy_tab_change', {'portfolio', 'templates'}),
  taxCopyClass('tax_copy_class_change', {'all', 'acoes-br', 'units', 'fiis', 'etfs', 'bdrs', 'tesouro', 'renda-fixa', 'isento', 'stocks-eua', 'reits', 'etfs-internacionais', 'cripto', 'previdencia-outros', 'pgbl', 'vgbl', 'direitos', 'creditos', 'proventos'}),
  taxFormsTab('tax_forms_tab_change', {'balances', 'notes', 'losses'}),
  taxSettingsTab('tax_settings_tab_change', {'losses', 'fees', 'rights', 'receipts'}),
  exploreClass('explore_class_change', {'all', 'acoesBr', 'fiis', 'fundosListados', 'stocksEua'}),
  exploreOrder('explore_order_change', {'ticker', 'price', 'change', 'marketCap', 'pl', 'pvp', 'dy', 'roe', 'netMargin', 'netDebt', 'evEbitda', 'revenueGrowth', 'lastDividend', 'liquidity', 'equity', 'investors'}),
  exploreFilter('explore_filter_change', {'dy', 'pvp', 'pl', 'roe', 'netMargin', 'netDebt', 'evEbitda', 'revenueGrowth', 'marketCap', 'liquidity', 'equity', 'investors', 'sector'}),
  comparisonMetric('comparison_metric_change', {'day_change', 'market_cap', 'liquidity', 'last_dividend', 'low_52_weeks', 'high_52_weeks', 'earnings_per_share', 'book_per_share', 'ebitda_margin', 'current_ratio', 'fundamental_score', 'graham_margin', 'price_earnings', 'price_book', 'ev_ebitda', 'dividend_yield', 'roe', 'roic', 'net_margin', 'net_debt_ebitda', 'revenue_growth', 'profit_growth', 'volatility', 'beta'}),
  chartTimeframe('chart_timeframe_change', {'d1', 'd5', 'm1', 'm3', 'm6', 'y1', 'y5'}),
  chartStyle('chart_style_change', {'candlestick', 'line', 'area'}),
  chartIndicator('chart_indicator_change', {'volume', 'ema9', 'ema21', 'sma50', 'sma200', 'bollinger', 'rsi', 'macd'}),
  chartDrawTool('chart_draw_tool_change', {'cursor', 'horizontal', 'trendline'}),
  chartRefresh('chart_refresh_change'),
  macroStrip('macro_strip_change'),
  watchlistClass('watchlist_class_change', {'all', 'acoesBr', 'fiis', 'etfs', 'fundosListados', 'bdrs', 'stocksEua', 'cripto', 'tesouro', 'rendaFixa', 'previdenciaOutros'}),
  brazilStrip('brazil_strip_change', {'destaques', 'mercado-amplo', 'adrs', 'porte', 'setores', 'estilos', 'etfs'}),
  flowPeriod('flow_period_change', {'30d', '12m', '5y'}),
  focusIndicator('focus_indicator_change', {'ipca', 'selic', 'pib', 'cambio'}),
  focusYear('focus_year_change'),
  treasuryCategory('treasury_category_change', {'all', 'selic', 'ipca', 'prefixado', 'renda', 'educa'}),
  newsFilter('news_filter_change', {'all', 'earnings', 'dividends', 'guidance', 'mna', 'financing', 'buyback', 'rating', 'analyst', 'management', 'legal_regulatory', 'operations', 'market_move', 'macro', 'other', 'mine', 'relevant'}),
  calendarFilter('calendar_filter_change', {'all', 'balancos', 'copom', 'fed', 'datas-com', 'subscricoes', 'mine'}),
  stressScenario('stress_scenario_change', {'mild', 'moderate', 'severe', 'selicShock'}),
  stressInput('stress_input_change', {'duration'}),
  accountTab('account_tab_change', {'preferences', 'portfolio'}),
  filesTab('files_tab_change', {'import', 'export'});

  const CntOption(this.event, [this.accepted]);
  final String event;

  /// Nulo quando a lista é aberta, como a de anos.
  final Set<String>? accepted;
}

/// O que a troca de uma aba mede.
sealed class CntTrack {
  const CntTrack();

  /// A aba é o conteúdo da tela: a troca envia `screen_view`.
  const factory CntTrack.tab(CntScreen screen) = CntTabTrack;

  /// A troca envia o evento do controle.
  const factory CntTrack.option(CntOption option) = CntOptionTrack;

  /// A aba está na URL: quem mede é o roteador.
  static const CntTrack url = CntUrlTrack();

  /// Não mede. Cada uso conta em tool/analytics/baseline.json.
  static const CntTrack none = CntNoTrack();
}

final class CntTabTrack extends CntTrack {
  const CntTabTrack(this.screen);
  final CntScreen screen;
}

final class CntOptionTrack extends CntTrack {
  const CntOptionTrack(this.option);
  final CntOption option;
}

final class CntUrlTrack extends CntTrack {
  const CntUrlTrack();
}

final class CntNoTrack extends CntTrack {
  const CntNoTrack();
}
