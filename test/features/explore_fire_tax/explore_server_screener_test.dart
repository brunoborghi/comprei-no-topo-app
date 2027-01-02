import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screener_stub.dart';

class _Quotes extends Mock implements MarketQuotesRepository {}

const _acoes = ExploreCriteria();
const _wait = Duration(milliseconds: 400);

void main() {
  late _Quotes quotes;
  late ScreenerStub api;

  setUp(() {
    quotes = _Quotes();
    api = ScreenerStub(screenerPage);
  });

  ExploreCatalogBloc open(WidgetTester tester) {
    final bloc = ExploreCatalogBloc(
      QueryExploreCatalog(quotes),
      SearchScreener(api),
      LoadExploreProfiles(quotes),
    );
    addTearDown(bloc.close);
    return bloc;
  }

  Future<ExploreCatalogBloc> ready(
    WidgetTester tester, [
    ExploreCriteria criteria = _acoes,
  ]) async {
    final bloc = open(tester)..add(CatalogRequested(criteria: criteria));
    await tester.pump();
    expect(bloc.state.search.status, ExploreStatus.ready);
    return bloc;
  }

  testWidgets('a primeira consulta sai na hora, com a ordem padrão da API', (
    tester,
  ) async {
    final bloc = await ready(tester);
    expect(api.asked, [
      const ScreenerQuery(
        market: ScreenerMarket.acoes,
        sort: ScreenerSort.metric(ScreenerKey.marketCapBn),
        limit: 10,
      ),
    ]);
    final list = bloc.state.search;
    expect((list.items.length, list.total, list.hasMore), (10, 25, true));
    expect(list.sectors, ['Energia', 'Bancos']);
  });

  testWidgets('60 linhas do buscador não pedem perfil, e só atualizar é novo', (
    tester,
  ) async {
    api.answer = (query) => screenerPage(query, total: 60);
    final bloc = open(tester)
      ..add(const CatalogRequested(criteria: _acoes, pageSize: 60));
    await tester.pump();
    expect(bloc.state.search.items, hasLength(60));
    bloc.add(const CatalogRequested());
    await tester.pump();
    expect(api.reads.map((read) => read!.fresh), [false, true]);
    verifyNever(
      () => quotes.fetchAssetProfile(any(), read: any(named: 'read')),
    );
  });

  testWidgets('cada filtro vira parâmetro da consulta, na página 1', (
    tester,
  ) async {
    final bloc = await ready(tester);
    bloc.add(const CatalogRequested(page: 3));
    await tester.pump(_wait);
    expect(api.asked.last.page, 3);
    bloc.add(
      CatalogRequested(
        criteria: _acoes
            .withQuery(' energia ')
            .withSector('Energia')
            .withLimit(ScreenerKey.pl, 12)
            .withLimit(ScreenerKey.dividendYieldPct, 6)
            .withLimit(ScreenerKey.netDebtToEbitda, 2),
      ),
    );
    await tester.pump(_wait);
    final query = api.asked.last;
    expect((query.search, query.sector, query.page), ('energia', 'Energia', 1));
    expect(query.ranges, const {
      ScreenerKey.pl: (min: null, max: 12.0),
      ScreenerKey.dividendYieldPct: (min: 6.0, max: null),
      ScreenerKey.netDebtToEbitda: (min: null, max: 2.0),
    });
  });

  testWidgets('mudanças seguidas esperam 400 ms e fazem uma só consulta', (
    tester,
  ) async {
    final bloc = await ready(tester);
    for (final dy in [2.0, 4.0, 6.0]) {
      bloc.add(
        CatalogRequested(
          criteria: _acoes.withLimit(ScreenerKey.dividendYieldPct, dy),
        ),
      );
      await tester.pump(const Duration(milliseconds: 399));
    }
    expect(api.asked, hasLength(1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(api.asked, hasLength(2));
    expect(api.asked.last.ranges[ScreenerKey.dividendYieldPct], (
      min: 6.0,
      max: null,
    ));
  });

  testWidgets('o que a digitação já esperou conta na espera', (tester) async {
    final bloc = await ready(tester);
    bloc.add(
      CatalogRequested(
        criteria: _acoes.withQuery('vale'),
        waited: const Duration(milliseconds: 300),
      ),
    );
    await tester.pump(const Duration(milliseconds: 99));
    expect(api.asked, hasLength(1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(api.asked.last.search, 'vale');
  });

  testWidgets('a consulta nova cancela a anterior, que não publica', (
    tester,
  ) async {
    final bloc = await ready(tester);
    final slow = Completer<ScreenerResult>();
    api.answer = (_) => slow.future;
    bloc.add(CatalogRequested(criteria: _acoes.withQuery('lento')));
    await tester.pump(_wait);
    expect(api.reads.last!.cancelled, isFalse);

    api.answer = (q) => screenerPage(q, items: [screenerRow('NOVO3')]);
    bloc.add(CatalogRequested(criteria: _acoes.withQuery('novo')));
    await tester.pump();
    expect(api.reads.last!.cancelled, isTrue);
    slow.complete(screenerPage(api.asked.last, items: [screenerRow('ANT3')]));
    await tester.pump();
    expect(bloc.state.search.items, isEmpty);
    await tester.pump(_wait);
    expect(bloc.state.search.items.single.ticker, 'NOVO3');
    expect(
      bloc.state.allCatalogItems.map((s) => s.ticker),
      isNot(contains('ANT3')),
    );
  });

  testWidgets('ordenar consulta de novo e mantém as linhas até a resposta', (
    tester,
  ) async {
    final bloc = await ready(tester);
    bloc.add(
      CatalogRequested(
        criteria: _acoes.sortedBy(
          const ScreenerSort.metric(ScreenerKey.pl, descending: false),
        ),
      ),
    );
    await tester.pump();
    expect(bloc.state.search.items, hasLength(10));
    expect(bloc.state.search.status, ExploreStatus.loading);
    await tester.pump(_wait);
    expect(
      api.asked.last.sort,
      const ScreenerSort.metric(ScreenerKey.pl, descending: false),
    );
  });

  testWidgets('os mesmos critérios não consultam de novo', (tester) async {
    final bloc = await ready(tester);
    bloc.add(const CatalogRequested(criteria: ExploreCriteria()));
    await tester.pump(_wait);
    expect(api.asked, hasLength(1));
  });

  testWidgets('página, tamanho e o próximo lote', (tester) async {
    final bloc = await ready(tester);
    bloc.add(const CatalogRequested(page: 2));
    await tester.pump(_wait);
    expect(bloc.state.search.items.first.ticker, 'ACO10');
    expect(bloc.state.search.page, 2);

    bloc.add(const CatalogRequested(pageSize: 20));
    await tester.pump(_wait);
    expect((api.asked.last.page, api.asked.last.limit), (1, 20));

    bloc.add(const CatalogRequested(append: true));
    await tester.pump();
    expect(bloc.state.search.items, hasLength(25));
    expect(bloc.state.search.hasMore, isFalse);

    // Acabou: nada mais a pedir.
    final before = api.asked.length;
    bloc.add(const CatalogRequested(append: true));
    await tester.pump();
    expect(api.asked, hasLength(before));
  });

  testWidgets('falha do próximo lote guarda a lista e tenta o mesmo lote', (
    tester,
  ) async {
    final bloc = await ready(tester);
    api.answer = (_) => const Err(NetworkFailure());
    bloc.add(const CatalogRequested(append: true));
    await tester.pump();
    expect(bloc.state.search.status, ExploreStatus.failed);
    expect(bloc.state.search.items, hasLength(10));

    // A rolagem não insiste sozinha.
    bloc.add(const CatalogRequested(append: true));
    await tester.pump();
    expect(api.asked, hasLength(2));

    api.answer = screenerPage;
    bloc.add(const CatalogRequested());
    await tester.pump();
    expect(api.asked.last.page, 2);
    expect(bloc.state.search.items, hasLength(20));
  });

  testWidgets('vazio, falha e indisponível são estados diferentes', (
    tester,
  ) async {
    final bloc = await ready(tester);
    api.answer = (q) => screenerPage(q, items: const []);
    bloc.add(CatalogRequested(criteria: _acoes.withQuery('nada')));
    await tester.pump(_wait);
    expect(
      (bloc.state.search.status, bloc.state.search.items.length),
      (ExploreStatus.ready, 0),
    );

    api.answer = (_) => const Err(NetworkFailure());
    bloc.add(CatalogRequested(criteria: _acoes.withQuery('caiu')));
    await tester.pump(_wait);
    expect(bloc.state.search.status, ExploreStatus.failed);

    api.answer = (_) => const Success(ReadingMissing(ReadingGap.notAvailable));
    bloc.add(const CatalogRequested());
    await tester.pump();
    expect(bloc.state.search.status, ExploreStatus.failed);
  });

  testWidgets('atualizar com falha mantém a lista; ordenar com falha, não', (
    tester,
  ) async {
    final bloc = await ready(tester);
    api.answer = (_) => const Err(NetworkFailure());
    bloc.add(const CatalogRequested());
    await tester.pump();
    expect(bloc.state.search.items, hasLength(10));

    bloc.add(
      CatalogRequested(
        criteria: _acoes.sortedBy(const ScreenerSort.metric(ScreenerKey.pl)),
      ),
    );
    await tester.pump(_wait);
    // As linhas à vista não são as da ordem pedida.
    expect(bloc.state.search.items, isEmpty);
  });

  testWidgets('trocar de mercado leva só os filtros que ele tem', (
    tester,
  ) async {
    final bloc = await ready(
      tester,
      _acoes
          .withSector('Energia')
          .withLimit(ScreenerKey.pl, 12)
          .withLimit(ScreenerKey.pvp, 1)
          .sortedBy(const ScreenerSort.metric(ScreenerKey.pl)),
    );
    bloc.add(
      CatalogRequested(
        criteria: bloc.state.search.criteria.inClass(AssetClass.fiis),
      ),
    );
    await tester.pump(_wait);
    expect(
      api.asked.last,
      const ScreenerQuery(
        market: ScreenerMarket.fiis,
        sort: ScreenerSort.metric(ScreenerKey.dailyTradedValueMn),
        ranges: {ScreenerKey.pvp: (min: null, max: 1)},
        limit: 10,
      ),
    );
  });

  testWidgets('Fundos Listados usam o buscador, sem chamar o catálogo', (
    tester,
  ) async {
    api.answer = (q) => screenerPage(
      q,
      items: [
        screenerRow(
          'XINF11',
          assetClass: 'Fundos Listados',
          sector: 'FI-Infra',
          metrics: const {ScreenerKey.equityBn: 1.2},
        ),
      ],
      sectors: const ['FI-Infra', 'Fiagro'],
    );
    final bloc = await ready(
      tester,
      const ExploreCriteria(assetClass: AssetClass.fundosListados),
    );
    expect(api.asked.single.market, ScreenerMarket.fundosListados);
    final fund = bloc.state.search.items.single;
    expect(
      (fund.assetClass, fund.sector),
      (AssetClass.fundosListados, 'FI-Infra'),
    );
    expect(fund.indicators[ScreenerKey.equityBn], 1.2);
    expect(bloc.state.search.sectors, ['FI-Infra', 'Fiagro']);
    verifyZeroInteractions(quotes);
  });

  testWidgets('a aba de FIIs tem consulta própria', (tester) async {
    final bloc = await ready(tester);
    bloc.add(const CatalogRequested(funds: true));
    await tester.pump();
    expect(api.asked.last.market, ScreenerMarket.fiis);
    expect(bloc.state.funds.items, hasLength(10));
    expect(bloc.state.search.items.first.ticker, 'ACO0');
    verifyZeroInteractions(quotes);
  });

  testWidgets('Todas as classes vêm do catálogo, e a ordem é local', (
    tester,
  ) async {
    when(
      () => quotes.fetchCatalog(
        market: any(named: 'market'),
        search: any(named: 'search'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
        cursor: any(named: 'cursor'),
        read: any(named: 'read'),
      ),
    ).thenAnswer(
      (_) async => Success(
        MarketCatalogPageEntity(
          items: const [
            MarketSearchItemEntity(
              symbol: 'TESTE39',
              displayTicker: 'TESTE39',
              name: 'Teste',
              exchange: 'B3',
              quoteType: 'BDR',
              assetClass: 'BDRs',
              currency: 'BRL',
              price: 9,
            ),
          ],
          totalCount: 1,
          status: 'end',
          sectors: const [],
          brapiTokenConfigured: true,
          fetchedAt: DateTime.utc(2026, 12, 31),
        ),
      ),
    );
    const all = ExploreCriteria(assetClass: null);
    final bloc = await ready(tester, all);
    expect(bloc.state.search.items.single.assetClass, AssetClass.bdrs);
    bloc.add(
      CatalogRequested(
        criteria: all.sortedBy(
          const ScreenerSort.column(ScreenerColumn.price, descending: true),
        ),
      ),
    );
    await tester.pump(_wait);
    verify(
      () => quotes.fetchCatalog(
        market: 'todos',
        search: any(named: 'search'),
        limit: any(named: 'limit'),
        page: any(named: 'page'),
        cursor: any(named: 'cursor'),
        read: any(named: 'read'),
      ),
    ).called(1);
    expect(api.asked, isEmpty);
  });

  test('fechar durante a espera não consulta', () {
    fakeAsync((time) {
      final bloc = ExploreCatalogBloc(
        QueryExploreCatalog(quotes),
        SearchScreener(api),
        LoadExploreProfiles(quotes),
      )..add(const CatalogRequested());
      time.elapse(Duration.zero);
      expect(bloc.state.search.status, ExploreStatus.ready);
      bloc.add(CatalogRequested(criteria: _acoes.withQuery('x')));
      time.elapse(Duration.zero);
      expect(time.pendingTimers, hasLength(1));
      unawaited(bloc.close());
      time.elapse(_wait);
      expect(api.asked, hasLength(1));
      expect(time.pendingTimers, isEmpty);
    });
  });
}
