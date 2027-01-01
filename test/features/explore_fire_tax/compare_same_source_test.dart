import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_listings.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/compare_securities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screener_stub.dart';

class _Quotes extends Mock implements MarketQuotesRepository {}

/// O buscador do apoio, com as demonstrações vazias.
final class _Intelligence extends ScreenerStub {
  _Intelligence(super.answer);

  @override
  Future<Result<CvmFinancialsEntity?>> getCvmFinancials(
    String ticker, {
    MarketRead? read,
  }) async => const Success(null);
}

final _now = DateTime.utc(2026, 12, 31);

/// O ativo como o catálogo o devolve: com praça e sem indicadores.
ScreenerSecurityEntity _listed(String ticker, String assetClass) =>
    ExploreListings.fromCatalog(
      MarketSearchItemEntity(
        symbol: ticker,
        displayTicker: ticker,
        name: 'Fictício $ticker',
        exchange: 'B3',
        quoteType: 'EQUITY',
        assetClass: assetClass,
        price: 10,
      ),
      _now,
    );

DynamicAssetProfileEntity _profile(
  String ticker, {
  double? pvp,
  double? dy,
  double? low,
}) => DynamicAssetProfileEntity(
  ticker: ticker,
  name: ticker,
  assetClass: '',
  sector: '',
  exchange: 'B3',
  currency: 'BRL',
  price: 10,
  sparkline: const [],
  changePct: 0,
  fiftyTwoWeekLow: low,
  annualDps5y: const [],
  dy12m: dy,
  fundamentals: AssetFundamentalsEntity(pvp: pvp),
  events: const [],
  source: 'test',
  brapiEnhanced: false,
  fetchedAt: _now,
);

void main() {
  setUpAll(() => registerFallbackValue(MarketRead()));

  const fund = {
    ScreenerKey.pvp: .93,
    ScreenerKey.dividendYieldPct: 11.2,
    ScreenerKey.lastDividend: .8,
  };
  late _Quotes quotes;
  late _Intelligence api;
  late ExploreComparisonBloc bloc;

  setUp(() {
    quotes = _Quotes();
    api = _Intelligence(
      (query) => screenerPage(
        query,
        items: [
          // A busca por texto acha também quem só contém o código.
          screenerRow('XCNTB11', assetClass: 'FIIs'),
          screenerRow('CNTB11', assetClass: 'FIIs', metrics: fund),
        ],
      ),
    );
    bloc = ExploreComparisonBloc(
      CompareSecurities(LoadExploreProfiles(quotes), api),
    );
    addTearDown(bloc.close);
  });

  void answer(Result<DynamicAssetProfileEntity> result) =>
      when(() => quotes.fetchAssetProfile(any(), read: any(named: 'read')))
          .thenAnswer((_) async => result);

  double? read(ScreenerMetric metric) =>
      bloc.state.compareSecurities.single.metric(metric);

  test(
    'o DY e o P/VP da lista chegam ao comparador sem outro pedido',
    () async {
      // A API não traz P/VP de fundo no perfil.
      answer(Success(_profile('CNTB11', dy: 9.5, low: 8)));
      bloc
        ..add(
          ComparisonCatalogChanged(
            [_listed('CNTB11', 'FIIs')],
            listed: [
              ExploreListings.fromScreener(
                screenerRow('CNTB11', assetClass: 'FIIs', metrics: fund),
              ),
            ],
          ),
        )
        ..add(const ComparisonToggled('CNTB11'));
      await pumpEventQueue();
      expect(read(ScreenerMetric.pvp), .93);
      expect(read(ScreenerMetric.dy), 11.2);
      // O que só o perfil traz continua.
      expect(bloc.state.compareSecurities.single.low52, 8);
      expect(api.asked, isEmpty);
      verify(() => quotes.fetchAssetProfile(any(), read: any(named: 'read')))
          .called(1);

      bloc.add(const ComparisonRefreshed());
      await pumpEventQueue();
      expect(api.asked, hasLength(1), reason: 'atualizar pede de novo');
    },
  );

  test('ativo que nenhuma lista mostrou pede a própria linha', () async {
    answer(const Err(NetworkFailure()));
    bloc
      ..add(ComparisonCatalogChanged([_listed('CNTB11', 'FIIs')]))
      ..add(const ComparisonToggled('CNTB11'));
    await pumpEventQueue();
    expect(
      (api.asked.single.market, api.asked.single.search),
      (ScreenerMarket.fiis, 'CNTB11'),
    );
    expect(read(ScreenerMetric.pvp), .93);
    expect(read(ScreenerMetric.dy), 11.2);
  });

  test('sem o buscador, vale o que o perfil trouxer', () async {
    api.answer = (_) => const Err(NetworkFailure());
    answer(Success(_profile('CNTB11', dy: 9.5)));
    bloc
      ..add(ComparisonCatalogChanged([_listed('CNTB11', 'FIIs')]))
      ..add(const ComparisonToggled('CNTB11'));
    await pumpEventQueue();
    expect(read(ScreenerMetric.dy), 9.5);
    expect(read(ScreenerMetric.pvp), isNull);
  });

  test('classe sem buscador não o consulta', () async {
    answer(const Err(NetworkFailure()));
    bloc
      ..add(ComparisonCatalogChanged([_listed('CNTE39', 'BDRs')]))
      ..add(const ComparisonToggled('CNTE39'));
    await pumpEventQueue();
    expect(api.asked, isEmpty);
    expect(bloc.state.compareSecurities.single.ticker, 'CNTE39');
  });
}
