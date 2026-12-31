import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Panorama de mercado: a página de verdade em cada seção, com repositórios
/// fictícios no lugar da API.
const panoramaScreens = <ScreenStory>[
  ScreenStory('Panorama, Notícias', [
    ScreenState('Pronto', _newsReady),
    ScreenState('Sem resumo', _newsWithoutSummary),
    ScreenState('Carregando', _newsLoading),
    ScreenState('Vazio', _newsEmpty),
    ScreenState('Falha', _newsFailure),
    ScreenState('Dado antigo', _newsStale),
    ScreenState('Sem conexão', _newsOffline),
    ScreenState('Valores ocultos', _newsReady, masked: true),
  ]),
  ScreenStory('Panorama, Boletim Focus', [
    ScreenState('Pronto', _focusReady),
    ScreenState('Carregando', _focusLoading),
    ScreenState('Vazio', _focusEmpty),
    ScreenState('Falha', _focusFailure),
    ScreenState('Dado antigo', _focusStale),
  ]),
  ScreenStory('Panorama, Indicadores e juros', [
    ScreenState('Pronto', _ratesReady),
    ScreenState('Carregando', _ratesLoading),
    ScreenState('Vazio', _ratesEmpty),
    ScreenState('Falha', _ratesFailure),
    ScreenState('Dado antigo', _ratesStale),
  ]),
  ScreenStory('Panorama, Tesouro', [
    ScreenState('Pronto', _treasuryReady),
    ScreenState('Carregando', _treasuryLoading),
    ScreenState('Vazio', _treasuryEmpty),
    ScreenState('Falha', _treasuryFailure),
    ScreenState('Dado antigo', _treasuryStale),
  ]),
  ScreenStory('Panorama, Fluxo B3', [
    ScreenState('Pronto', _flowReady),
    ScreenState('Carregando', _flowLoading),
    ScreenState('Vazio', _flowEmpty),
    ScreenState('Falha', _flowFailure),
    ScreenState('Dado antigo', _flowStale),
  ]),
  ScreenStory('Panorama, Calendário', [
    ScreenState('Pronto', _calendarReady),
    ScreenState('Carregando', _calendarLoading),
    ScreenState('Vazio', _calendarEmpty),
    ScreenState('Falha', _calendarFailure),
    ScreenState('Dado antigo', _calendarStale),
  ]),
];

Widget _newsReady(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.noticias);
Widget _newsWithoutSummary(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.noticias, summary: false);
Widget _newsLoading(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.noticias, data: PanoramaData.loading);
Widget _newsEmpty(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.noticias, data: PanoramaData.empty);
Widget _newsFailure(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.noticias, data: PanoramaData.failure);
Widget _newsStale(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.noticias, data: PanoramaData.stale);
Widget _newsOffline(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.noticias, data: PanoramaData.offline);
Widget _focusReady(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.focus);
Widget _focusLoading(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.focus, data: PanoramaData.loading);
Widget _focusEmpty(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.focus, data: PanoramaData.empty);
Widget _focusFailure(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.focus, data: PanoramaData.failure);
Widget _focusStale(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.focus, data: PanoramaData.stale);
Widget _ratesReady(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.indicadores);
Widget _ratesLoading(BuildContext _) => const PanoramaPreview(
  PanoramaSection.indicadores,
  data: PanoramaData.loading,
);
Widget _ratesEmpty(BuildContext _) => const PanoramaPreview(
  PanoramaSection.indicadores,
  data: PanoramaData.empty,
);
Widget _ratesFailure(BuildContext _) => const PanoramaPreview(
  PanoramaSection.indicadores,
  data: PanoramaData.failure,
);
Widget _ratesStale(BuildContext _) => const PanoramaPreview(
  PanoramaSection.indicadores,
  data: PanoramaData.stale,
);
Widget _treasuryReady(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.tesouro);
Widget _treasuryLoading(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.tesouro, data: PanoramaData.loading);
Widget _treasuryEmpty(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.tesouro, data: PanoramaData.empty);
Widget _treasuryFailure(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.tesouro, data: PanoramaData.failure);
Widget _treasuryStale(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.tesouro, data: PanoramaData.stale);
Widget _flowReady(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.fluxo);
Widget _flowLoading(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.fluxo, data: PanoramaData.loading);
Widget _flowEmpty(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.fluxo, data: PanoramaData.empty);
Widget _flowFailure(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.fluxo, data: PanoramaData.failure);
Widget _flowStale(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.fluxo, data: PanoramaData.stale);
Widget _calendarReady(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.calendario);
Widget _calendarLoading(BuildContext _) => const PanoramaPreview(
  PanoramaSection.calendario,
  data: PanoramaData.loading,
);
Widget _calendarEmpty(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.calendario, data: PanoramaData.empty);
Widget _calendarFailure(BuildContext _) => const PanoramaPreview(
  PanoramaSection.calendario,
  data: PanoramaData.failure,
);
Widget _calendarStale(BuildContext _) =>
    const PanoramaPreview(PanoramaSection.calendario, data: PanoramaData.stale);

/// O que os repositórios fictícios respondem. Em [stale], a primeira consulta
/// dá certo e a segunda falha.
enum PanoramaData { ready, loading, empty, failure, stale, offline }

class PanoramaPreview extends StatefulWidget {
  const PanoramaPreview(
    this.section, {
    super.key,
    this.data = PanoramaData.ready,
    this.summary = true,
    this.news,
  });

  /// O feed no lugar do comum. Os filtros valem sobre ele, como na API.
  final FeedItems<NewsItemEntity>? news;

  final PanoramaSection section;

  /// Se o resumo do dia já foi gerado.
  final bool summary;
  final PanoramaData data;

  @override
  State<PanoramaPreview> createState() => _PanoramaPreviewState();
}

class _PanoramaPreviewState extends State<PanoramaPreview> {
  late NewsFocusBloc _news;
  late MarketSeriesBloc _series;

  static const _load = NewsFocusLoaded(
    portfolioTickers: ['VALE3', 'WEGE3', 'HGLG11'],
  );

  void _open() {
    final replies = _Replies(widget.data);
    _news = NewsFocusBloc(_Feed(replies, widget.news))..add(_load);
    _series = MarketSeriesBloc(_Series(replies))
      ..add(const MarketSeriesRequested.all());
    if (widget.data == PanoramaData.stale) unawaited(_again(_news, _series));
  }

  Future<void> _again(NewsFocusBloc news, MarketSeriesBloc series) async {
    await Future.wait([
      news.stream.firstWhere(
        (s) =>
            s.status == NewsFocusStatus.ready &&
            !s.focusPending &&
            !s.calendarPending,
        orElse: () => news.state,
      ),
      series.stream.firstWhere((s) => !s.loading, orElse: () => series.state),
    ]);
    if (news.isClosed || series.isClosed) return;
    for (final section in NewsSection.values) {
      news.add(NewsSectionRequested(section));
    }
    series.add(const MarketSeriesRequested.all());
  }

  void _close() {
    _news.close();
    _series.close();
  }

  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void didUpdateWidget(PanoramaPreview old) {
    super.didUpdateWidget(old);
    if (old.data == widget.data) return;
    _close();
    _open();
  }

  @override
  void dispose() {
    _close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConnectionScope(
    signal: FixedConnection(offline: widget.data == PanoramaData.offline),
    child: MarketActions(
      compose: _nothing,
      openDetails: _noDetails,
      briefing: widget.summary ? _briefing : _noBriefing,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<NewsFocusBloc>.value(value: _news),
          BlocProvider<MarketSeriesBloc>.value(value: _series),
        ],
        child: ColoredBox(
          color: context.cnt.canvas,
          child: CntLoadingHost(
            child: NewsFocusView(initialSection: widget.section),
          ),
        ),
      ),
    ),
  );
}

Future<void> _nothing(
  BuildContext _, {
  required String initialTicker,
  Object? initialAssetClass,
}) async {}

Future<void> _noDetails(
  BuildContext _, {
  required String ticker,
  Object? position,
  double? price,
}) async {}

/// O cartão antes do primeiro pedido.
Widget _noBriefing({
  required List<String> headlines,
  required List<FocusIndicatorEntity> focusIndicators,
}) => Builder(
  builder: (context) => CntCardSurface(
    tone: CntCardTone.featured,
    child: Text('Resumo do dia', style: context.cntText.sectionTitle),
  ),
);

/// Avisa a página da manchete à vista, como o cartão do app.
class _Headline extends StatefulWidget {
  const _Headline(this.text, {required this.child});

  final String text;
  final Widget child;

  @override
  State<_Headline> createState() => _HeadlineState();
}

class _HeadlineState extends State<_Headline> {
  @override
  void initState() {
    super.initState();
    scheduleMicrotask(() {
      if (mounted) BriefingHeadlineChanged(widget.text).dispatch(context);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

const _summaryHeadline = 'Bolsa abre em alta com minério e à espera do Copom';

/// O resumo já gerado. O cartão com o pedido à IA é de outra área.
Widget _briefing({
  required List<String> headlines,
  required List<FocusIndicatorEntity> focusIndicators,
}) => _Headline(
  _summaryHeadline,
  child: Builder(
    builder: (context) => CntCardSurface(
      tone: CntCardTone.featured,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.cntDensity.titleGap,
        children: [
          Text('Resumo do dia', style: context.cntText.sectionTitle),
          AiBriefingContent(
            AiMarketBriefingEntity(
              headline: _summaryHeadline,
              sentiment: 'Cautelosamente otimista',
              summary: 'O minério sobe e puxa a Vale. O dólar fica estável.',
              portfolioImpact:
                  'VALE3 pesa 30% da carteira e concentra o efeito do dia.',
              watchToday: const ['Ata do Copom', 'Produção industrial'],
              macroHighlights: const ['IPCA-15 dentro do esperado'],
              model: 'exemplo',
              usedFallback: false,
              cached: false,
              generatedAt: DateTime.utc(2026, 12, 28, 12),
            ),
            headlineShown: false,
          ),
        ],
      ),
    ),
  ),
);

class _Replies {
  _Replies(this.data);
  final PanoramaData data;
  final _asked = <String, int>{};

  Future<Result<T>> of<T>(String query, {required T full, required T empty}) {
    final time = _asked.update(query, (n) => n + 1, ifAbsent: () => 1);
    return switch (data) {
      PanoramaData.loading => Completer<Result<T>>().future,
      PanoramaData.empty => Future.value(Success(empty)),
      PanoramaData.failure => Future.value(const Err(NetworkFailure())),
      PanoramaData.stale when time > 1 => Future.value(
        const Err(NetworkFailure()),
      ),
      _ => Future.value(Success(full)),
    };
  }
}

class _Feed implements LiveMarketRepository {
  _Feed(this._replies, this._items);
  final _Replies _replies;
  final FeedItems<NewsItemEntity>? _items;

  @override
  Future<Result<FeedItems<NewsItemEntity>>> fetchNewsFeed(
    NewsFeedQuery query, {
    MarketRead? read,
  }) {
    final all = _items ?? FeedItems(_news, partial: false);
    final least = query.minImportance;
    return _replies.of(
      'notícias',
      full: FeedItems(
        all.where((item) {
          final insight = item.insight;
          return (least == null || (insight?.importance ?? 0) >= least) &&
              (query.eventTypes.isEmpty ||
                  query.eventTypes.contains(insight?.eventType));
        }),
        partial: all.partial,
        unavailable: all.unavailable,
      ),
      empty: FeedItems(const [], partial: false),
    );
  }

  @override
  Future<Result<FocusBulletinEntity>> fetchFocusIndicators({
    MarketRead? read,
  }) => _replies.of(
    'focus',
    full: FocusBulletinEntity(
      indicators: _focus,
      source: 'bcb_public',
      updatedAt: _readAt,
    ),
    empty: const FocusBulletinEntity(
      indicators: [],
      source: 'bcb_public',
      updatedAt: _readAt,
    ),
  );

  @override
  Future<Result<List<MarketEventEntity>>> fetchMarketCalendar({
    MarketRead? read,
    List<String> tickers = const [],
    String? from,
    String? to,
    String? category,
  }) => _replies.of('calendário', full: _events, empty: const []);

  /// Cotações e alertas não entram no Panorama.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Series implements MarketIntelligenceRepository {
  _Series(this._replies);
  final _Replies _replies;

  @override
  Future<Result<MacroSnapshotEntity>> getMacroSnapshot({MarketRead? read}) =>
      _replies.of('taxas', full: _macro(true), empty: _macro(false));

  @override
  Future<Result<TreasurySnapshotEntity>> getTreasurySnapshot({
    MarketRead? read,
  }) => _replies.of(
    'tesouro',
    full: TreasurySnapshotEntity(
      source: 'tesouro_transparente',
      updatedAt: _readAt,
      bonds: _bonds,
    ),
    empty: const TreasurySnapshotEntity(
      source: 'unavailable',
      updatedAt: _readAt,
      bonds: [],
      reason: 'source_unavailable',
    ),
  );

  @override
  Future<Result<InvestorFlowEntity>> getInvestorFlow(
    String range, {
    MarketRead? read,
  }) => _replies.of('fluxo', full: _flow(range, 21), empty: _flow(range, 0));

  /// Demonstrativos não entram no Panorama.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _readAt = '2026-12-28T12:00:00Z';

final _news = [
  for (final (i, (title, category, tickers)) in const [
    (
      'Vale anuncia recompra de ações e mantém previsão de produção para 2027',
      'Empresas',
      ['VALE3', 'BRAP4'],
    ),
    (
      'Copom sinaliza cautela com a inflação de serviços e indica que o ciclo '
          'de cortes depende dos próximos dados de emprego e de atividade',
      'Macro',
      <String>[],
    ),
    (
      'WEG amplia fábrica de transformadores em Santa Catarina',
      'Empresas',
      ['WEGE3'],
    ),
    (
      'Fundos imobiliários de logística têm vacância mínima em dez anos',
      'Fundos imobiliários',
      ['HGLG11', 'BTLG11', 'XPLG11'],
    ),
  ].indexed)
    NewsItemEntity(
      id: '$i',
      title: title,
      publisher: i.isEven ? 'Jornal Fictício' : 'Portal de Exemplo',
      link: 'https://example.com/$i',
      publishedAt: DateTime.utc(2026, 12, 28, 13 - i),
      collectedAt: DateTime.utc(2026, 12, 28, 14),
      category: category,
      relatedTickers: tickers,
      source: 'rss',
    ),
];

const _events = [
  MarketEventEntity(
    id: 'a',
    date: '2027-01-08',
    title: 'Provento ITUB4',
    category: 'Datas-Com',
    ticker: 'ITUB4',
    confirmation: 'scheduled',
  ),
  MarketEventEntity(
    id: 'b',
    date: '2027-01-27',
    title: 'Reunião do Copom',
    category: 'Copom',
  ),
  MarketEventEntity(
    id: 'c',
    date: '2027-02-24',
    title: 'Balanço WEGE3',
    category: 'Balanços',
    ticker: 'WEGE3',
    confirmation: 'estimated',
  ),
];

final _focus = [
  for (final (name, unit, value) in const [
    ('IPCA', '%', 4.2),
    ('Selic', '% a.a.', 12.0),
    ('PIB', '%', 2.1),
    ('Câmbio', r'R$', 5.4),
  ])
    FocusIndicatorEntity(
      name: name,
      unit: unit,
      value2026: value,
      value2027: value * .92,
      trend4Weeks: const [],
      weekly: {
        for (final (i, year) in const ['2026', '2027', '2028', '2029'].indexed)
          // O PIB não tem o último ano, para a tabela mostrar a falta.
          if (name != 'PIB' || i < 3)
            year: [
              for (var w = 0; w < 8; w++)
                (
                  date: DateTime.utc(
                    2026,
                    11,
                    2 + w * 7,
                  ).toIso8601String().substring(0, 10),
                  median: value * (1 - i * .05) + math.sin(w / 2) * .1,
                ),
            ],
      },
    ),
];

MacroSnapshotEntity _macro(bool full) => MacroSnapshotEntity(
  source: 'bcb_public',
  updatedAt: _readAt,
  referenceDate: '2026-12-28',
  currentRates: full
      ? const MacroCurrentRatesEntity(
          selicPct: 12,
          cdiPct: 11.9,
          ipca12mPct: 4.32,
          usdBrl: 5.41,
        )
      : const MacroCurrentRatesEntity(
          selicPct: null,
          cdiPct: null,
          ipca12mPct: null,
          usdBrl: null,
        ),
  rateSources: {
    if (full)
      for (final (rate, state) in const [
        ('selicPct', 'observed'),
        ('cdiPct', 'observed'),
        ('ipca12mPct', 'stale'),
        ('usdBrl', 'observed'),
      ])
        rate: {
          'state': state,
          'source': 'bcb_public',
          'referenceDate': '2026-12-28',
        },
  },
  focus: const [],
  yieldCurves: [
    if (full)
      for (final (i, label) in const [
        '6M',
        '1A',
        '2A',
        '3A',
        '5A',
        '10A',
      ].indexed)
        YieldCurvePointEntity(
          maturityMonths: 6 * (i + 1),
          label: label,
          preRatePct: 12 + math.sin(i / 2),
          ipcaRealRatePct: 7 - i * .1,
          impliedInflationPct: 4.6 + i * .1,
          provenance: const {'referenceDate': '2026-12-26'},
        ),
  ],
  history8w: const [],
);

final _bonds = [
  for (final (name, kind, date, rate, price) in const [
    ('Tesouro Selic 2029', 'Selic', '2029-03-01', 'Selic + 0,05%', 17420.55),
    ('Tesouro IPCA+ 2035', 'IPCA+', '2035-05-15', 'IPCA + 7,12%', 2310.4),
    ('Tesouro Prefixado 2032', 'Prefixado', '2032-01-01', '12,85% a.a.', 545.1),
    ('Tesouro Renda+ 2045', 'Renda+', '2064-12-15', 'IPCA + 6,98%', 980.2),
  ])
    TreasuryBondEntity(
      id: name,
      name: name,
      category: kind,
      maturityDate: date,
      annualRateLabel: rate,
      annualRatePct: 12,
      unitPriceBrl: price,
      minInvestmentBrl: price / 100,
      liquidity: 'Diária',
      indexer: kind,
      priceKind: 'buy',
    ),
];

InvestorFlowEntity _flow(String range, int sessions) => InvestorFlowEntity(
  source: 'b3_bdi',
  range: range,
  updatedAt: _readAt,
  complete: sessions > 0,
  frequency: 'session',
  referenceDate: '2026-12-24',
  sessionCount: sessions,
  totalsMn: const InvestorFlowTotalsEntity(
    foreignMn: 2140.5,
    institutionalMn: -1880.2,
    individualMn: -310.4,
    othersMn: 50,
  ),
  series: [
    for (var i = 1; i <= sessions; i++)
      InvestorFlowPointEntity(
        date: '2026-12-${'$i'.padLeft(2, '0')}',
        foreignMn: math.sin(i / 2) * 420,
        institutionalMn: -math.sin(i / 3) * 300,
        individualMn: math.cos(i / 2) * 120,
        othersMn: 0,
      ),
  ],
);
