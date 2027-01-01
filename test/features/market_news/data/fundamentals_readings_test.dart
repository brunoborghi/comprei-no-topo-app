import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/live_quote_model.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_intelligence_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/json_adapter.dart';

const _fetched = '2026-12-30T12:00:00Z';

/// Tudo fictício.
Map<String, Object?> _financials() => {
  'ticker': 'CNTA3',
  'companyName': 'Companhia Fictícia S.A.',
  'source': 'brapi',
  'updatedAt': _fetched,
  'fetchedAt': _fetched,
  'referenceDate': '2026-09-30',
  'method': 'Trimestres isolados.',
  'period': 'quarterly',
  'fiscalYear': 2026,
  'ratios': {'asOf': '2026-09-30', 'roePct': 18.5, 'roicPct': null},
  'reasons': {'roicPct': 'financial_institution'},
  'incomes': [
    {
      'year': 2026,
      'period': '3T26',
      'endDate': '2026-09-30',
      'filingDate': '2026-11-10',
      'consolidation': 'consolidated',
      'revenueBn': 0,
      'epsBrl': 1.25,
    },
  ],
  'balances': [
    {'year': 2026, 'endDate': '2026-09-30', 'consolidation': 'individual'},
  ],
  'cashFlows': [
    {'year': 2026, 'endDate': '2026-09-30', 'filingDate': '2026-11-10'},
  ],
  'documents': <Object?>[],
};

Map<String, Object?> _fii() => {
  'ticker': 'CNTF11',
  'name': 'Fundo Fictício',
  'segmentType': 'Tijolo',
  'source': 'brapi',
  'fetchedAt': _fetched,
  'reasons': <String>[],
  'indicators': {
    'asOfDate': '2026-11-30',
    'pvp': 0.95,
    'dividendYield12mPct': 0,
    'totalInvestors': 1200,
    'equityBn': null,
  },
  'history': [
    {'referenceDate': '2026-10-31', 'pvp': 0.93, 'totalInvestors': 1100},
    {'referenceDate': null, 'pvp': 9},
  ],
  'vacancy': {
    'referenceDate': '2026-09-30',
    'vacancyPct': null,
    'propertyCount': 2,
  },
  'vacancyHistory': [
    {'referenceDate': '2026-06-30', 'vacancyPct': 0},
  ],
  'properties': [
    {'name': 'Galpão fictício', 'areaM2': 1000, 'revenueSharePct': 60},
  ],
  'allocations': {
    'referenceDate': '2026-11-30',
    'items': [
      {'assetClass': 'real_estate', 'valueBn': null, 'sharePct': null},
      {'assetClass': 'cri', 'valueBn': 0.2, 'sharePct': 100},
    ],
  },
};

Map<String, Object?> _screener() => {
  'items': [
    {
      'symbol': 'cnta3',
      'name': 'Companhia Fictícia',
      'assetClass': 'Ações BR',
      'sector': 'Energia',
      'price': 10.5,
      'changePct': 0,
      'metrics': {'pl': 7.5, 'pvp': null, 'chaveNova': 1, 'totalInvestors': 3},
    },
  ],
  'totalCount': 41,
  'page': 2,
  'hasMore': true,
  'sectors': ['Energia'],
  'source': 'brapi',
  'fetchedAt': _fetched,
};

Map<String, Object?> _ticker() => {
  'ticker': 'CNTA3',
  'assetClass': 'Ações BR',
  'source': 'brapi',
  'collectedAt': _fetched,
  'stale': true,
  'fundamentals': {'pl': 7.5, 'roePct': 0, 'evEbitda': null, 'lpa': 1.4},
  'checks': {
    'pl': {
      'selected': 'brapi',
      'status': 'divergent',
      'values': <String, Object?>{},
    },
    'evEbitda': {
      'selected': 'withheld',
      'status': 'single',
      'values': <String, Object?>{},
    },
    'roePct': {
      'selected': 'brapi',
      'status': 'novo',
      'values': <String, Object?>{},
    },
  },
};

void main() {
  late JsonAdapter adapter;
  late MarketIntelligenceRepository repository;

  setUp(() {
    adapter = JsonAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'))
      ..httpClientAdapter = adapter;
    repository = MarketIntelligenceRepositoryImpl(
      MarketRemoteDataSourceImpl(dio),
    );
  });

  T ready<T>(Result<Reading<T>> result) =>
      (result.dataOrNull! as ReadingReady<T>).data;

  test('demonstrações trimestrais trazem período, entrega e motivos', () async {
    adapter.body = _financials();
    final data = ready(
      await LoadFinancials(repository)(
        'cnta3.SA',
        period: StatementPeriod.quarterly,
      ),
    );
    expect(
      adapter.requests.single.uri.toString(),
      'https://example.com/api/market/financials/CNTA3?period=quarterly',
    );
    final income = data.incomes.single;
    expect(income.endDate, DateTime(2026, 9, 30));
    expect(income.filingDate, DateTime(2026, 11, 10));
    expect(income.consolidation, 'consolidated');
    expect(income.epsBrl, 1.25);
    expect(income.revenueBn, 0);
    expect(income.netIncomeBn, isNull);
    expect(data.balances.single.consolidation, 'individual');
    expect(data.cashFlows.single.filingDate, DateTime(2026, 11, 10));
    expect(data.ratios.asOf, DateTime(2026, 9, 30));
    expect(data.ratios.roicPct, isNull);
    expect(data.ratios.reasons, {'roicPct': 'financial_institution'});
    expect(data.period, 'quarterly');
    expect(data.referenceDate, DateTime(2026, 9, 30));
    expect(data.fetchedAt, DateTime.utc(2026, 12, 30, 12));
  });

  test('a leitura antiga de demonstrações não ganha parâmetro', () async {
    adapter.body = _financials();
    await repository.watchCvmFinancials('CNTA3').first;
    expect(adapter.requests.single.uri.query, isEmpty);
  });

  test('FII: ausente fica nulo, e zero é um valor', () async {
    adapter.body = _fii();
    final data = ready(await LoadFiiInsight(repository)('CNTF11'));
    expect(adapter.requests.single.uri.path, '/api/market/fii/CNTF11');
    expect(data.indicators, {
      FiiIndicator.pvp: .95,
      FiiIndicator.dividendYield12mPct: 0,
      FiiIndicator.totalInvestors: 1200,
    });
    expect(data.asOfDate, DateTime(2026, 11, 30));
    expect(data.history.single.totalInvestors, 1100);
    expect(data.vacancy!.propertyCount, 2);
    expect(data.vacancy!.vacancyPct, isNull);
    expect(data.vacancyHistory.single.vacancyPct, 0);
    expect(data.properties.single.revenueSharePct, 60);
    expect(data.properties.single.delinquencyPct, isNull);
    expect(data.allocations!.items.first.sharePct, isNull);
    expect(data.hasNoProperties, isFalse);
  });

  test('FII sem imóveis é o que a API diz, não o tipo do fundo', () async {
    adapter.body = {
      ..._fii(),
      'segmentType': 'Papel',
      'reasons': ['no_properties'],
      'vacancy': null,
      'properties': <Object?>[],
      'allocations': null,
      'indicators': null,
    };
    final data = ready(await LoadFiiInsight(repository)('CNTF11'));
    expect(data.hasNoProperties, isTrue);
    expect(data.vacancy, isNull);
    expect(data.allocations, isNull);
    expect(data.indicators, isEmpty);
  });

  test('o buscador manda só o que foi escolhido', () async {
    adapter.body = _screener();
    final page = ready(
      await SearchScreener(repository)(
        const ScreenerQuery(
          market: ScreenerMarket.acoes,
          search: '  energia ',
          sort: ScreenerSort.metric(ScreenerKey.roePct),
          ranges: {
            ScreenerKey.pl: (min: null, max: 10),
            ScreenerKey.dividendYieldPct: (min: 6.5, max: null),
          },
          page: 2,
        ),
      ),
    );
    expect(adapter.requests.single.uri.path, '/api/market/screener');
    expect(adapter.requests.single.uri.queryParameters, {
      'market': 'acoes',
      'search': 'energia',
      'sortBy': 'roePct',
      'sortOrder': 'desc',
      'plMax': '10.0',
      'dividendYieldPctMin': '6.5',
      'page': '2',
      'limit': '20',
    });
    expect((page.totalCount, page.page, page.hasMore), (41, 2, true));
    final item = page.items.single;
    expect((item.symbol, item.price, item.changePct), ('CNTA3', 10.5, 0));
    // Chave nova ou de outro mercado não entra.
    expect(item.metrics, {ScreenerKey.pl: 7.5});
  });

  test('o buscador recusa antes de pedir o que a API recusaria', () async {
    final search = SearchScreener(repository);
    for (final (query, code) in [
      (
        const ScreenerQuery(
          market: ScreenerMarket.fiis,
          ranges: {ScreenerKey.pl: (min: 1, max: null)},
        ),
        'screener_key',
      ),
      (
        const ScreenerQuery(
          market: ScreenerMarket.acoes,
          sort: ScreenerSort.metric(ScreenerKey.lastDividend),
        ),
        'screener_key',
      ),
      (
        const ScreenerQuery(
          market: ScreenerMarket.acoes,
          ranges: {ScreenerKey.pl: (min: 9, max: 3)},
        ),
        'screener_range',
      ),
      (
        const ScreenerQuery(market: ScreenerMarket.acoes, limit: 61),
        'screener_page',
      ),
      (
        const ScreenerQuery(market: ScreenerMarket.acoes, page: 0),
        'screener_page',
      ),
    ]) {
      final failure = (await search(query)).failureOrNull;
      expect(failure, isA<ValidationFailure>());
      expect(failure!.code, code);
    }
    expect(adapter.requests, isEmpty);
  });

  test('indicadores do ativo separam divergente, retido e ausente', () async {
    adapter.body = _ticker();
    final data = ready(await LoadTickerFundamentals(repository)('CNTA3'));
    expect(data.values, {
      FundamentalKey.pl: 7.5,
      FundamentalKey.roePct: 0,
      FundamentalKey.lpa: 1.4,
    });
    expect(data.divergent(FundamentalKey.pl), isTrue);
    expect(data.withheld(FundamentalKey.pl), isFalse);
    expect(data.withheld(FundamentalKey.evEbitda), isTrue);
    expect(
      data.origins[FundamentalKey.roePct]!.agreement,
      IndicatorAgreement.unknown,
    );
    expect(data.origins, isNot(contains(FundamentalKey.pvp)));
    expect(data.stale, isTrue);
  });

  group('FII: vacância financeira, origem do DY e falta da BRAPI', () {
    const vacancy = {
      'valuePct': 1.1,
      'referenceMonth': '2026-11',
      'validUntil': '2027-02-28',
      'source': 'manager_report',
      'document': 'https://example.com/relatorio.pdf',
    };
    Future<TickerFundamentals> read(Map<String, Object?> extra) async {
      // A fonte guarda a resposta: cada leitura usa uma nova.
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'))
        ..httpClientAdapter = (JsonAdapter()..body = {..._ticker(), ...extra});
      return ready(
        await LoadTickerFundamentals(
          MarketIntelligenceRepositoryImpl(MarketRemoteDataSourceImpl(dio)),
        )('CNTA3'),
      );
    }

    test('presentes', () async {
      final data = await read({
        'financialVacancy': vacancy,
        'dividendYieldOrigin': {
          'source': 'brapi',
          'referenceDate': '2026-12-30',
          'collectedAt': '2026-12-31T12:00:00+00:00',
        },
      });
      expect(
        data.financialVacancy,
        FinancialVacancy(
          valuePct: 1.1,
          referenceMonth: DateTime(2026, 11),
          validUntil: DateTime(2027, 2, 28),
          source: 'manager_report',
          document: 'https://example.com/relatorio.pdf',
        ),
      );
      expect(data.financialVacancy!.fromManager, isTrue);
      expect(
        data.yieldOrigin,
        YieldOrigin(
          source: 'brapi',
          referenceDate: DateTime(2026, 12, 30),
          collectedAt: DateTime.utc(2026, 12, 31, 12),
        ),
      );
    });

    test('ausentes ou nulos', () async {
      for (final extra in <Map<String, Object?>>[
        {},
        {
          'financialVacancy': null,
          'dividendYieldOrigin': null,
          'unavailable': null,
        },
      ]) {
        final data = await read(extra);
        expect(data.financialVacancy, isNull);
        expect(data.yieldOrigin, isNull);
        expect(data.providerGap, isNull);
      }
    });

    test('vacância sem número, mês ou validade não entra', () async {
      for (final broken in <Map<String, Object?>>[
        {...vacancy}..remove('valuePct'),
        {...vacancy}..remove('referenceMonth'),
        {...vacancy}..remove('validUntil'),
        {...vacancy, 'valuePct': 101},
        {...vacancy, 'valuePct': -1},
        {...vacancy, 'referenceMonth': '2026-13'},
        {...vacancy, 'validUntil': 'fevereiro'},
      ]) {
        final data = await read({'financialVacancy': broken});
        expect(data.financialVacancy, isNull, reason: '$broken');
      }
    });

    test(
      'vacância sem documento ou com link impróprio fica sem link',
      () async {
        for (final document in [
          null,
          '',
          'relatorio.pdf',
          'javascript:alert(1)',
        ]) {
          final data = await read({
            'financialVacancy': {
              ...vacancy,
              'document': document,
              'valuePct': 0,
            },
          });
          expect(data.financialVacancy!.valuePct, 0);
          expect(data.financialVacancy!.document, isNull, reason: '$document');
        }
      },
    );

    test('vale até o último dia da validade, em São Paulo', () async {
      final data = await read({'financialVacancy': vacancy});
      bool valid(DateTime now) => data.financialVacancy!.validAt(now);
      expect(valid(DateTime.utc(2026, 12, 31)), isTrue);
      // 28/02, 23h59 em São Paulo.
      expect(valid(DateTime.utc(2027, 3, 1, 2, 59)), isTrue);
      expect(valid(DateTime.utc(2027, 3, 1, 3)), isFalse);
    });

    test('origem do DY sem data de referência vale; sem fonte, não', () async {
      final partial = await read({
        'dividendYieldOrigin': {'source': 'brapi', 'referenceDate': null},
      });
      expect(partial.yieldOrigin, const YieldOrigin(source: 'brapi'));
      final broken = await read({
        'dividendYieldOrigin': {'referenceDate': '2026-12-30'},
      });
      expect(broken.yieldOrigin, isNull);
    });

    test('DY vencido só com stale verdadeiro', () async {
      for (final (raw, stale) in [
        (true, true),
        (false, false),
        (null, false),
        ('true', false),
      ]) {
        final data = await read({
          'dividendYieldOrigin': {
            'source': 'brapi',
            'referenceDate': null,
            'stale': ?raw,
          },
        });
        expect(data.yieldOrigin?.stale, stale, reason: '$raw');
      }
    });

    test('o motivo da falta é o específico; código novo é ignorado', () async {
      for (final (codes, gap) in [
        (['brapi', 'brapi_not_collected'], ProviderGap.notCollected),
        (['brapi', 'brapi_not_listed'], ProviderGap.notListed),
        (['brapi_stale'], ProviderGap.stale),
        (['brapi'], null),
        (['outro_motivo'], null),
        (<String>[], null),
      ]) {
        final data = await read({'unavailable': codes});
        expect(data.providerGap, gap, reason: '$codes');
      }
    });

    test('o perfil traz a mesma origem do DY', () {
      DynamicAssetProfileEntity profile(Map<String, Object?> extra) =>
          DynamicAssetProfileModel.fromJson({
            'ticker': 'CNTF11',
            'dy12m': 9.9,
            ...extra,
          }).entity;
      expect(profile({}).yieldOrigin, isNull);
      expect(
        profile({
          'dividendYieldOrigin': {
            'source': 'brapi',
            'referenceDate': '2026-12-30',
          },
        }).yieldOrigin,
        YieldOrigin(source: 'brapi', referenceDate: DateTime(2026, 12, 30)),
      );
    });
  });

  test('indicadores das posições não leem saldo da pessoa', () async {
    adapter.body = [
      {
        'ticker': 'CNTA3',
        'assetClass': 'Ações BR',
        'source': 'proprio',
        'collectedAt': _fetched,
        'metrics': {
          'pl': {'value': 8, 'unit': 'x', 'status': 'calculated'},
          'dividendYieldPct': {
            'value': 5,
            'unit': '%',
            'status': 'provisional',
          },
          'statementGrossBalance': {'value': 1, 'unit': 'BRL'},
        },
      },
    ];
    final rows = ready(await LoadPortfolioFundamentals(repository)('dono'));
    final request = adapter.requests.single;
    expect(request.uri.path, '/api/v1/portfolio/fundamentals');
    expect(request.extra['expectedOwnerId'], 'dono');
    expect(request.extra['skipAutomaticRetry'], isTrue);
    expect(rows.single.values, {
      FundamentalKey.pl: 8,
      FundamentalKey.dividendYieldPct: 5,
    });
    expect(rows.single.provisional, {FundamentalKey.dividendYieldPct});
  });

  group('sem dado', () {
    final reads = <String, Future<Result<Reading<Object?>>> Function()>{
      'demonstrações': () => LoadFinancials(repository)('CNTA3'),
      'FII': () => LoadFiiInsight(repository)('CNTA3'),
      'buscador': () => SearchScreener(repository)(
        const ScreenerQuery(market: ScreenerMarket.fiis),
      ),
      'indicadores do ativo': () => LoadTickerFundamentals(repository)('CNTA3'),
      'indicadores da carteira': () =>
          LoadPortfolioFundamentals(repository)('dono'),
    };
    for (final MapEntry(key: name, value: read) in reads.entries) {
      test('$name: 404 é estado previsto e 503 é falha', () async {
        for (final (body, gap) in [
          (
            {'reason': 'not_applicable', 'error': 'x'},
            ReadingGap.notApplicable,
          ),
          ({'reason': 'not_available', 'error': 'x'}, ReadingGap.notAvailable),
          (null, ReadingGap.notAvailable),
        ]) {
          adapter
            ..status = 404
            ..body = body;
          final result = await read();
          expect(result.isSuccess, isTrue, reason: '$body');
          expect(result.dataOrNull!.gapOrNull, gap, reason: '$body');
          expect(result.dataOrNull!.dataOrNull, isNull);
        }
        adapter
          ..status = 503
          ..body = {'error': 'interno'};
        final failed = await read();
        expect(failed.isErr, isTrue);
        expect(failed.failureOrNull!.message, isNot(contains('interno')));
      });
    }
  });

  test('resposta de outro ativo ou sem campo obrigatório é falha', () async {
    adapter.body = _fii();
    expect((await LoadFiiInsight(repository)('CNTB11')).isErr, isTrue);
    adapter.body = {..._fii()}..remove('fetchedAt');
    expect((await LoadFiiInsight(repository)('CNTF11')).isErr, isTrue);
    adapter.body = {..._screener()}..remove('totalCount');
    expect(
      (await SearchScreener(repository)(
        const ScreenerQuery(market: ScreenerMarket.acoes),
      )).isErr,
      isTrue,
    );
  });

  test('sem ativo ou sem dono não há pedido', () async {
    expect((await LoadFinancials(repository)(' ')).isErr, isTrue);
    expect((await LoadFiiInsight(repository)('')).isErr, isTrue);
    expect((await LoadTickerFundamentals(repository)('')).isErr, isTrue);
    expect((await LoadPortfolioFundamentals(repository)('')).isErr, isTrue);
    expect(adapter.requests, isEmpty);
  });

  test('o cancelamento chega ao pedido', () async {
    adapter
      ..body = _screener()
      ..hold = true;
    final read = MarketRead();
    final pending = SearchScreener(repository)(
      const ScreenerQuery(market: ScreenerMarket.acoes),
      read: read,
    );
    await pumpEventQueue();
    read.cancel();
    expect((await pending).isErr, isTrue);
    await pumpEventQueue();
    expect(adapter.cancelled, isTrue);
  });

  test('dinheiro e quantidade ficam marcados, percentual não', () {
    for (final unit in [
      for (final key in ScreenerKey.values) (key.name, key.unit),
      for (final key in FundamentalKey.values) (key.name, key.unit),
      for (final key in FiiIndicator.values) (key.name, key.unit),
    ]) {
      if (unit.$1.endsWith('Pct')) expect(unit.$2, ReadingUnit.percent);
      expect(
        unit.$2.isAmount,
        !{ReadingUnit.percent, ReadingUnit.multiple}.contains(unit.$2),
        reason: unit.$1,
      );
    }
    expect(ScreenerKey.marketCapBn.unit.isMoney, isTrue);
    expect(ScreenerKey.totalInvestors.unit.isMoney, isFalse);
    expect(ScreenerKey.totalInvestors.unit.isAmount, isTrue);
  });
}
