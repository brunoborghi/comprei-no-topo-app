import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/compare_securities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_explore_catalog.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_catalog_bloc.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/bloc/explore_comparison_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class Financials extends Fake implements MarketIntelligenceRepository {
  bool deferred = false;
  final answers = <Completer<Result<CvmFinancialsEntity?>>>[];
  @override
  Future<Result<CvmFinancialsEntity?>> getCvmFinancials(
    String ticker, {
    MarketRead? read,
  }) async {
    if (!deferred) return const Success(null);
    final answer = Completer<Result<CvmFinancialsEntity?>>();
    answers.add(answer);
    return answer.future;
  }
}

class Market extends Fake implements MarketQuotesRepository {
  final profileReads = <MarketRead>[], pageReads = <MarketRead>[];
  final profiles =
      <
        ({String ticker, Completer<Result<DynamicAssetProfileEntity>> answer})
      >[];
  final pages =
      <
        ({
          String market,
          String? query,
          String? cursor,
          int page,
          Completer<Result<MarketCatalogPageEntity>> answer,
        })
      >[];
  @override
  Future<Result<DynamicAssetProfileEntity>> fetchAssetProfile(
    String ticker, {
    MarketRead? read,
  }) {
    profileReads.add(read!);
    final answer = Completer<Result<DynamicAssetProfileEntity>>();
    profiles.add((ticker: ticker, answer: answer));
    return answer.future;
  }

  @override
  Future<Result<MarketCatalogPageEntity>> fetchCatalog({
    String market = 'todos',
    String? search,
    String? sector,
    int limit = 40,
    int page = 1,
    String? cursor,
    MarketRead? read,
  }) {
    pageReads.add(read!);
    final answer = Completer<Result<MarketCatalogPageEntity>>();
    pages.add((
      market: market,
      query: search,
      cursor: cursor,
      page: page,
      answer: answer,
    ));
    return answer.future;
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 18);

  MarketSearchItemEntity item(String ticker, {String exchange = 'B3'}) {
    return MarketSearchItemEntity(
      symbol: ticker,
      displayTicker: ticker,
      name: ticker,
      exchange: exchange,
      quoteType: 'EQUITY',
      assetClass: 'Ações BR',
      price: 20,
      changePct: -1.2,
    );
  }

  MarketCatalogPageEntity pageOf(
    List<MarketSearchItemEntity> items, {
    String? status,
    String? next,
  }) {
    return MarketCatalogPageEntity(
      items: items,
      status: status,
      nextCursor: next,
      totalCount: items.length,
      sectors: const [],
      brapiTokenConfigured: true,
      fetchedAt: now,
    );
  }

  DynamicAssetProfileEntity profile(String ticker, double roe) {
    return DynamicAssetProfileEntity(
      ticker: ticker,
      name: ticker,
      assetClass: 'Ações BR',
      sector: 'Teste',
      exchange: 'B3',
      currency: 'BRL',
      price: 20,
      sparkline: const [],
      changePct: 53.04,
      fiftyTwoWeekLow: 12,
      fiftyTwoWeekHigh: 26,
      annualDps5y: const [],
      fundamentals: AssetFundamentalsEntity(
        pl: 8,
        pvp: 1.2,
        roePct: roe,
        lpa: 2.5,
        vpa: 16.67,
        valorMercadoBi: 80,
      ),
      events: const [],
      source: 'test',
      brapiEnhanced: false,
      fetchedAt: now,
    );
  }

  late Market market;
  late Financials financials;
  late ExploreCatalogBloc catalog;
  late ExploreComparisonBloc comparison;
  setUp(() async {
    market = Market();
    financials = Financials();
    final profiles = LoadExploreProfiles(market);
    catalog = ExploreCatalogBloc(QueryExploreCatalog(market), profiles);
    comparison = ExploreComparisonBloc(CompareSecurities(profiles, financials));
    addTearDown(comparison.close);
    addTearDown(catalog.close);
    await pumpEventQueue();
    market.pages.single.answer.complete(
      Success(pageOf([item('PETR4'), item('VALE3')])),
    );
    await pumpEventQueue();
    comparison.add(ComparisonCatalogChanged(catalog.state.allCatalogItems));
    await pumpEventQueue();
  });
  test('perfil da busca anterior não substitui o da busca atual para o mesmo ticker', () async {
    catalog.add(VisibleProfilesRequested([catalog.state.filteredItems.first]));
    await pumpEventQueue();
    catalog.add(const CatalogRequested(query: 'Petro'));
    await pumpEventQueue();
    market.pages.last.answer.complete(Success(pageOf([item('PETR4')])));
    await pumpEventQueue();
    catalog.add(VisibleProfilesRequested([catalog.state.filteredItems.first]));
    await pumpEventQueue();
    market.profiles[1].answer.complete(Success(profile('PETR4', 22)));
    await pumpEventQueue();
    market.profiles[0].answer.complete(Success(profile('PETR4', 9)));
    await pumpEventQueue();
    expect(catalog.state.filteredItems.single.roePct, 22);
  });
  test(
    'perfil devolvido com outro ticker não altera outra linha visível',
    () async {
      catalog.add(
        VisibleProfilesRequested([catalog.state.filteredItems.first]),
      );
      await pumpEventQueue();
      market.profiles.single.answer.complete(Success(profile('VALE3', 77)));
      await pumpEventQueue();
      expect(catalog.state.filteredItems.last.roePct, 0);
    },
  );
  test(
    'retirar o ativo impede que a comparação atrasada escreva no catálogo',
    () async {
      comparison.add(const ComparisonToggled('PETR4'));
      await pumpEventQueue();
      comparison.add(const ComparisonToggled('PETR4'));
      await pumpEventQueue();
      market.profiles.single.answer.complete(Success(profile('PETR4', 55)));
      await pumpEventQueue();
      expect(comparison.state.compareSecurities, isEmpty);
      expect(catalog.state.filteredItems.first.roePct, 0);
    },
  );
  test(
    'A → B → A preserva a última comparação ao concluir em ordem inversa',
    () async {
      comparison.add(ComparisonSelectionChanged(['PETR4']));
      await pumpEventQueue();
      comparison.add(ComparisonSelectionChanged(['VALE3']));
      await pumpEventQueue();
      comparison.add(ComparisonSelectionChanged(['PETR4']));
      await pumpEventQueue();
      for (final i in [2, 1, 0]) {
        market.profiles[i].answer.complete(
          Success(profile(market.profiles[i].ticker, 10.0 + i)),
        );
        await pumpEventQueue();
      }
      expect(comparison.state.compareSecurities.single.roePct, 12);
    },
  );
  test('troca de busca cancela a página anterior sem interromper FIIs e comparação', () async {
    catalog
      ..add(const CatalogRequested(query: 'antiga'))
      ..add(const FundsRequested(search: 'fundos'));
    comparison.add(const ComparisonToggled('PETR4'));
    await pumpEventQueue();
    catalog
      ..add(const CatalogRequested(query: 'nova'))
      ..add(const CatalogRequested(minRoe: 15));
    await pumpEventQueue();
    expect(market.pages.length, 4);
    expect(market.pageReads[1].cancelled, isTrue);
    expect(market.pageReads[2].cancelled, isFalse);
    expect(market.profileReads.single.cancelled, isFalse);
    market.pages[3].answer.complete(Success(pageOf([item('NOVA3')])));
    market.pages[2].answer.complete(Success(pageOf([item('ALFA11')])));
    market.profiles.single.answer.complete(Success(profile('PETR4', 21)));
    await pumpEventQueue();
    market.pages[1].answer.complete(
      Success(pageOf([item('OLD3')], status: 'continue', next: 'old')),
    );
    await pumpEventQueue();
    expect(catalog.state.filteredItems.single.ticker, 'NOVA3');
    expect(catalog.state.minRoe, 15);
    expect(catalog.state.catalogStatus, isEmpty);
    expect(
      catalog.state.allCatalogItems.map((s) => s.ticker),
      isNot(contains('OLD3')),
    );
    expect(catalog.state.fiiItems.single.ticker, 'ALFA11');
    expect(comparison.state.compareSecurities.single.roePct, 21);
  });
  for (final status in ['expired', 'continue']) {
    test(
      'cursor $status não duplica a página nem contamina a próxima consulta',
      () async {
        catalog.add(const CatalogRequested(query: 'nova'));
        await pumpEventQueue();
        market.pages.last.answer.complete(
          Success(pageOf([item('AAA3')], status: 'continue', next: 'c2')),
        );
        await pumpEventQueue();
        catalog
          ..add(const CatalogRequested(append: true))
          ..add(const CatalogRequested(append: true));
        await pumpEventQueue();
        expect(market.pages.length, 3);
        expect(market.pages.last.cursor, 'c2');
        expect(market.pages.last.page, 2);
        market.pages.last.answer.complete(
          Success(pageOf([item('DESC3')], status: status, next: 'c2')),
        );
        await pumpEventQueue();
        expect(catalog.state.filteredItems.single.ticker, 'AAA3');
        expect(
          catalog.state.catalogStatus,
          status == 'expired' ? 'expired' : 'interrupted',
        );
        catalog
          ..add(const CatalogRequested(append: true))
          ..add(const CatalogRequested());
        await pumpEventQueue();
        expect(market.pages.length, 4);
        expect(market.pages.last.cursor, isNull);
        expect(market.pages.last.page, 1);
        expect(market.pages.last.query, 'nova');
        market.pages.last.answer.complete(
          Success(pageOf([item('REC3')], status: 'end')),
        );
        await pumpEventQueue();
        expect(catalog.state.filteredItems.single.ticker, 'REC3');
        expect(catalog.state.errorMessage, isNull);
      },
    );
  }
  test(
    'falha da CVM preserva o perfil e permite atualizar a comparação',
    () async {
      financials.deferred = true;
      comparison.add(const ComparisonToggled('PETR4'));
      await pumpEventQueue();
      financials.answers.single.complete(const Err(NetworkFailure()));
      market.profiles.single.answer.complete(Success(profile('PETR4', 11)));
      await pumpEventQueue();
      expect(comparison.state.comparing, isFalse);
      expect(comparison.state.ratios, isEmpty);
      expect(comparison.state.compareSecurities.single.roePct, 11);

      comparison.add(const ComparisonRefreshed());
      await pumpEventQueue();
      expect(financials.answers, hasLength(2));
      financials.answers.last.complete(const Success(null));
      market.profiles.last.answer.complete(Success(profile('PETR4', 12)));
      await pumpEventQueue();
      expect(comparison.state.comparing, isFalse);
      expect(comparison.state.ratios, isEmpty);
      expect(comparison.state.compareSecurities.single.roePct, 12);
    },
  );
  test('atualização explícita separa razões CVM atrasadas e remove as do ativo retirado', () async {
    financials.deferred = true;
    comparison.add(const ComparisonToggled('PETR4'));
    await pumpEventQueue();
    comparison.add(const ComparisonRefreshed());
    await pumpEventQueue();
    expect(market.profileReads.first.cancelled, isTrue);
    for (final i in [1, 0]) {
      market.profiles[i].answer.complete(Success(profile('PETR4', 10.0 + i)));
      financials.answers[i].complete(
        Success(
          CvmFinancialsEntity(
            ticker: 'PETR4',
            companyName: 'Teste',
            source: 'dump',
            updatedAt: '',
            ratios: CvmRatiosEntity(roePct: 20.0 + i),
            incomes: const [],
            balances: const [],
            cashFlows: const [],
            documents: const [],
          ),
        ),
      );
      await pumpEventQueue();
    }
    expect(comparison.state.ratios['PETR4']?.roePct, 21);
    expect(comparison.state.compareSecurities.single.roePct, 11);
    expect(catalog.state.filteredItems.first.roePct, 0);
    comparison.add(const ComparisonToggled('PETR4'));
    await pumpEventQueue();
    expect(comparison.state.ratios, isEmpty);
    expect(comparison.state.comparing, isFalse);
  });
  test('seleção antecipada respeita o limite e suspende comparação em praça ambígua', () async {
    comparison
      ..add(ComparisonCatalogChanged([]))
      ..add(
        ComparisonSelectionChanged([
          ' petr4 ',
          'PETR4',
          '',
          'A',
          'B',
          'C',
          'D',
        ]),
      );
    await pumpEventQueue();
    expect(comparison.state.compareTickers, ['PETR4', 'A', 'B', 'C']);
    expect(market.profiles, isEmpty);
    comparison.add(ComparisonCatalogChanged(catalog.state.allCatalogItems));
    await pumpEventQueue();
    comparison
      ..add(const ComparisonToggled('E'))
      ..add(ComparisonCatalogChanged(catalog.state.allCatalogItems));
    await pumpEventQueue();
    expect(market.profiles.length, 1);
    expect(market.profileReads.single.cancelled, isFalse);
    catalog.add(const CatalogRequested(query: 'outra'));
    await pumpEventQueue();
    market.pages.last.answer.complete(
      Success(pageOf([item('PETR4', exchange: 'NYSE')])),
    );
    await pumpEventQueue();
    comparison.add(ComparisonCatalogChanged(catalog.state.allCatalogItems));
    await pumpEventQueue();
    expect(market.profileReads.single.cancelled, isTrue);
    market.profiles.single.answer.complete(Success(profile('PETR4', 99)));
    await pumpEventQueue();
    expect(comparison.state.compareSecurities, isEmpty);
    expect(comparison.state.comparing, isFalse);
  });
  test('perfis do Radar e do Buscador não se sobrescrevem', () async {
    catalog.add(const FundsRequested());
    await pumpEventQueue();
    market.pages.last.answer.complete(Success(pageOf([item('PETR4')])));
    await pumpEventQueue();
    catalog
      ..add(VisibleProfilesRequested(catalog.state.filteredItems.take(1)))
      ..add(VisibleProfilesRequested(catalog.state.fiiItems, funds: true));
    await pumpEventQueue();
    for (final i in [1, 0]) {
      expect(market.profileReads[i].cancelled, isFalse);
      market.profiles[i].answer.complete(Success(profile('PETR4', 11.0 + i)));
      await pumpEventQueue();
    }
    expect(catalog.state.filteredItems.first.roePct, 11);
    expect(catalog.state.fiiItems.single.roePct, 12);
  });
  test('fechamento cancela lote em voo e impede novos perfis', () async {
    catalog.add(const CatalogRequested(query: 'lista'));
    await pumpEventQueue();
    market.pages.last.answer.complete(
      Success(pageOf(List.generate(6, (i) => item('TEST$i')))),
    );
    await pumpEventQueue();
    catalog.add(VisibleProfilesRequested(catalog.state.filteredItems));
    await pumpEventQueue();
    expect(market.profiles.length, 4);
    await catalog.close();
    expect(market.profileReads.every((r) => r.cancelled), isTrue);
    for (final pending in market.profiles) {
      pending.answer.complete(Success(profile(pending.ticker, 44)));
    }
    await pumpEventQueue();
    expect(market.profiles.length, 4);
  });
}
