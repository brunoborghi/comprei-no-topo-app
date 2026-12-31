import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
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

/// Calendário com balanços e subscrições. Da Onda 2 de `brapi-acompanhamento`.
const panoramaCalendarioScreens = <ScreenStory>[
  ScreenStory('Panorama, Resultados e subscrições', [
    ScreenState('Estimada, confirmada, remarcada e publicada', _agenda),
    ScreenState('Sem evento', _empty),
  ]),
];

Widget _agenda(BuildContext _) =>
    const CalendarPreview(key: ValueKey('agenda'));
Widget _empty(BuildContext _) =>
    const CalendarPreview(key: ValueKey('vazia'), events: []);

/// A página de verdade, aberta no Calendário, com uma agenda fictícia.
class CalendarPreview extends StatelessWidget {
  const CalendarPreview({super.key, this.events = catalogAgenda});

  final List<MarketEventEntity> events;

  @override
  Widget build(BuildContext context) => MarketActions(
    compose: _nothing,
    openDetails: _noDetails,
    briefing: _noBriefing,
    child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              NewsFocusBloc(_Agenda(events))
                ..add(const NewsFocusLoaded(portfolioTickers: ['CNTA3'])),
        ),
        // As séries são das outras abas: nada a pedir aqui.
        BlocProvider(create: (_) => MarketSeriesBloc(const _NoSeries())),
      ],
      child: ColoredBox(
        color: context.cnt.canvas,
        child: const CntLoadingHost(
          child: NewsFocusView(initialSection: PanoramaSection.calendario),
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

Widget _noBriefing({
  required List<String> headlines,
  required List<FocusIndicatorEntity> focusIndicators,
}) => const SizedBox.shrink();

class _Agenda implements LiveMarketRepository {
  const _Agenda(this.events);
  final List<MarketEventEntity> events;

  @override
  Future<Result<FeedItems<NewsItemEntity>>> fetchNewsFeed(
    NewsFeedQuery query, {
    MarketRead? read,
  }) async => Success(FeedItems(const [], partial: false));

  @override
  Future<Result<FocusBulletinEntity>> fetchFocusIndicators({
    MarketRead? read,
  }) async => const Err(NetworkFailure());

  @override
  Future<Result<List<MarketEventEntity>>> fetchMarketCalendar({
    MarketRead? read,
    List<String> tickers = const [],
    String? from,
    String? to,
    String? category,
  }) async => Success(events);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoSeries implements MarketIntelligenceRepository {
  const _NoSeries();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const catalogAgenda = [
  MarketEventEntity(
    id: 'publicado',
    date: '2026-12-17',
    title: 'Balanço CNTD3',
    category: 'Balanços',
    ticker: 'CNTD3',
    source: 'brapi',
    confirmation: 'confirmed',
    status: EarningsStatus.published,
    fiscalPeriod: 'Q32026',
  ),
  MarketEventEntity(
    id: 'direito',
    date: '2027-01-11',
    title: 'Subscrição CNTA3',
    category: 'Subscrições',
    ticker: 'CNTA3',
    source: 'brapi',
    recordDate: '2027-01-06',
    tradingStart: '2027-01-11',
    tradingEnd: '2027-01-22',
    priceUnit: 12.4,
  ),
  MarketEventEntity(
    id: 'direito-sem-dados',
    date: '2027-01-18',
    title: 'Subscrição CNTB3',
    category: 'Subscrições',
    ticker: 'CNTB3',
    source: 'brapi',
  ),
  MarketEventEntity(
    id: 'confirmado',
    date: '2027-02-10',
    title: 'Balanço CNTA3',
    category: 'Balanços',
    ticker: 'CNTA3',
    source: 'brapi',
    confirmation: 'confirmed',
    status: EarningsStatus.scheduled,
    fiscalPeriod: 'FY2026',
    callDate: '2027-02-11',
  ),
  MarketEventEntity(
    id: 'remarcado',
    date: '2027-02-24',
    title: 'Balanço CNTC3 (antes: 18/02)',
    category: 'Balanços',
    ticker: 'CNTC3',
    source: 'brapi',
    confirmation: 'confirmed',
    status: EarningsStatus.scheduled,
    fiscalPeriod: 'FY2026',
    callDate: '2027-02-25',
  ),
  MarketEventEntity(
    id: 'estimado',
    date: '2027-03-03',
    title: 'Balanço CNTB3',
    category: 'Balanços',
    ticker: 'CNTB3',
    source: 'yahoo',
    confirmation: 'estimated',
  ),
];
