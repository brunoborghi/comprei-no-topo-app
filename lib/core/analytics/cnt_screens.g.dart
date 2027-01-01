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
  assetsView('assets_view_change', {'byClass', 'flat'}),
  assetsOrder('assets_order_change', {'ticker', 'session', 'cost', 'result', 'variation', 'profitability', 'balance'}),
  benchColumns('bench_columns_change', {'quote', 'session', 'trend', 'average', 'quantity', 'cost', 'result', 'variation', 'profitability', 'summit', 'volatility', 'price-earnings', 'price-book', 'yield', 'return-on-equity', 'cost-yield', 'income', 'weight', 'balance'}),
  cvmStatement('cvm_statement_change', {'dre', 'balanco', 'dfc'}),
  cvmPeriod('cvm_period_change', {'annual', 'quarterly'}),
  quoteSpan('quote_span_change', {'month', 'half', 'year', 'all'}),
  composerMovement('composer_movement_change', {'buy', 'sell', 'other'}),
  composerMode('composer_mode_change', {'standard', 'custom'}),
  dividendsYear('dividends_year_change'),
  dividendsGrain('dividends_grain_change', {'anual', 'mensal'}),
  dividendsScale('dividends_scale_change', {'global', 'row'}),
  payersOrder('payers_order_change', {'valor', 'participacao', 'meses', 'dy', 'yoc'}),
  ledgerOrder('ledger_order_change', {'date', 'amount'}),
  journeyFilter('journey_filter_change', {'all', 'tops', 'marks', 'habits'}),
  journeyYear('journey_year_change'),
  fireHorizon('fire_horizon_change', {'10', '20', '30', '40'}),
  taxYear('tax_year_change'),
  chartTimeframe('chart_timeframe_change', {'d1', 'd5', 'm1', 'm3', 'm6', 'y1', 'y5'}),
  chartStyle('chart_style_change', {'candlestick', 'line', 'area'}),
  chartIndicator('chart_indicator_change', {'volume', 'ema9', 'ema21', 'sma50', 'sma200', 'bollinger', 'rsi', 'macd'}),
  chartDrawTool('chart_draw_tool_change', {'cursor', 'horizontal', 'trendline'}),
  macroStrip('macro_strip_change'),
  flowPeriod('flow_period_change', {'30d', '12m', '5y'}),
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
