import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/data/datasources/market_remote_datasource.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/dados_de_mercado_models.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/market_intelligence_models.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/live_market_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/data/repositories/market_intelligence_repository_impl.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/news_reading.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/technical_indicators_service.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/json_adapter.dart';

class _Firestore extends Mock implements FirebaseFirestore {}

class _Prefs extends Mock implements SharedPreferences {}

const _fetched = '2026-12-30T12:00:00Z';

// Tudo fictício.
Map<String, Object?> _ownership() => {
  'ticker': 'CNTA3',
  'companyName': 'Companhia Fictícia S.A.',
  'source': 'brapi',
  'fetchedAt': _fetched,
  'reasons': ['insiders_partial'],
  'insiders': {
    'latestReportDate': '2026-12-10',
    'months': [
      {
        'month': '2026-10',
        'roleGroup': 'board',
        'direction': 'credit',
        'quantity': 100,
        'volumeBrl': null,
      },
      {
        'month': '2026-11',
        'roleGroup': 'grupo_novo',
        'direction': 'debit',
        'quantity': 0,
        'volumeBrl': 50.5,
      },
      {'month': '2026-11', 'roleGroup': 'board', 'direction': 'swap'},
      {'month': 'nunca', 'roleGroup': 'board', 'direction': 'credit'},
    ],
  },
  'shareholders': {
    'referenceDate': '2026-12-01',
    'freeFloatPct': 42.5,
    'holders': [
      {
        'name': 'Holding Fictícia',
        'kind': 'PJ',
        'isController': true,
        'totalPct': 51,
        'commonPct': 60,
        'preferredPct': null,
      },
      {'name': null, 'totalPct': 3},
    ],
    'holderCounts': {'individuals': 10, 'companies': null, 'institutions': 0},
  },
};

Map<String, Object?> _options() => {
  'ticker': 'CNTA3',
  'referenceDate': '2026-12-29',
  'underlyingPrice': null,
  'source': 'brapi',
  'fetchedAt': _fetched,
  'reasons': <String>[],
  'expirations': ['2027-01-15', 'ruim', '2027-02-19'],
  'ivRank': {
    'date': '2026-12-29',
    'ivPct': 31.2,
    'ivRank': 0,
    'ivPercentile': 12.5,
    'windowDays': 252,
  },
};

Map<String, Object?> _chain() => {
  'ticker': 'CNTA3',
  'expiration': '2027-01-15',
  'referenceDate': '2026-12-29',
  'underlyingPrice': 10.5,
  'source': 'brapi',
  'fetchedAt': _fetched,
  'reasons': <String>[],
  'series': [
    {
      'symbol': 'CNTAA10',
      'side': 'call',
      'style': 'american',
      'strike': 10,
      'close': null,
      'openInterest': 300,
      'impliedVolatilityPct': 30,
      'delta': .6,
      'theta': -1.2,
      'vega': 1.1,
    },
    {'symbol': 'CNTAM10', 'side': 'put', 'strike': 10, 'delta': -.4},
    {'symbol': 'CNTAX10', 'side': 'outro', 'strike': 10},
  ],
};

void main() {
  late JsonAdapter adapter;
  late Dio dio;
  late MarketIntelligenceRepositoryImpl intelligence;
  late LiveMarketRepositoryImpl live;

  setUp(() {
    adapter = JsonAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    intelligence = MarketIntelligenceRepositoryImpl(
      MarketRemoteDataSourceImpl(dio),
    );
    live = LiveMarketRepositoryImpl(dio, _Firestore(), _Prefs());
  });

  T ready<T>(Result<Reading<T>> result) =>
      (result.dataOrNull! as ReadingReady<T>).data;

  group('controle', () {
    test('compra e venda por grupo, e o que falta fica nulo', () async {
      adapter.body = _ownership();
      final data = ready(await LoadOwnership(intelligence)(' cnta3.SA '));
      expect(adapter.requests.single.uri.path, '/api/market/ownership/CNTA3');
      expect(data.reasons, ['insiders_partial']);
      expect(data.insiders!.latestReportDate, DateTime(2026, 12, 10));
      // Sentido desconhecido e mês inválido saem; grupo novo fica sem nome.
      expect(data.insiders!.months, [
        InsiderMonth(
          month: DateTime(2026, 10),
          role: InsiderRole.board,
          direction: InsiderDirection.buy,
          quantity: 100,
        ),
        InsiderMonth(
          month: DateTime(2026, 11),
          role: InsiderRole.unknown,
          direction: InsiderDirection.sell,
          quantity: 0,
          volumeBrl: 50.5,
        ),
      ]);
      final structure = data.shareholders!;
      expect(structure.freeFloatPct, 42.5);
      expect(structure.holders.single.isController, isTrue);
      expect(structure.holders.single.preferredPct, isNull);
      expect(
        structure.holderCounts,
        const OwnershipCounts(individuals: 10, institutions: 0),
      );
    });

    test('um bloco ausente não derruba o outro', () async {
      adapter.body = {
        ..._ownership(),
        'reasons': ['not_available'],
        'insiders': null,
      };
      final data = ready(await LoadOwnership(intelligence)('CNTA3'));
      expect(data.insiders, isNull);
      expect(data.shareholders, isNotNull);
    });
  });

  group('opções', () {
    test('vencimentos e volatilidade', () async {
      adapter.body = _options();
      final data = ready(await LoadOptions(intelligence)('CNTA3'));
      expect(adapter.requests.single.uri.path, '/api/market/options/CNTA3');
      expect(data.expirations, [DateTime(2027, 1, 15), DateTime(2027, 2, 19)]);
      expect(data.volatility!.rank, 0);
      expect(data.volatility!.windowDays, 252);
    });

    test('ativo sem opções é uma leitura pronta e vazia', () async {
      adapter.body = {
        ..._options(),
        'reasons': ['no_options'],
        'expirations': <String>[],
        'ivRank': null,
      };
      final data = ready(await LoadOptions(intelligence)('CNTA3'));
      expect(data.expirations, isEmpty);
      expect(data.volatility, isNull);
      expect(data.reasons, ['no_options']);
    });

    test(
      'a grade manda vencimento e lado, e guarda a série sem negócio',
      () async {
        adapter.body = _chain();
        final load = LoadOptionChain(intelligence);
        final data = ready(await load('CNTA3', DateTime(2027, 1, 15)));
        expect(
          adapter.requests.single.uri.path,
          '/api/market/options/CNTA3/chain',
        );
        expect(adapter.requests.single.uri.queryParameters, {
          'expiration': '2027-01-15',
        });
        expect(data.underlyingPrice, 10.5);
        expect(data.series.map((s) => s.side), [
          OptionSide.call,
          OptionSide.put,
        ]);
        expect(data.series.first.close, isNull);
        expect(data.series.first.openInterest, 300);
        expect(data.series.last.impliedVolatilityPct, isNull);

        await load('CNTA3', DateTime(2027, 1, 15), side: OptionSide.put);
        expect(adapter.requests.last.uri.queryParameters['side'], 'put');
      },
    );
  });

  test('404 é ausência prevista, e o resto é falha', () async {
    final calls = <Future<Result<Reading<Object>>> Function()>[
      () => LoadOwnership(intelligence)('CNTA3'),
      () => LoadOptions(intelligence)('CNTA3'),
      () => LoadOptionChain(intelligence)('CNTA3', DateTime(2027, 1, 15)),
    ];
    for (final call in calls) {
      adapter.status = 404;
      for (final (reason, gap) in [
        ('not_applicable', ReadingGap.notApplicable),
        ('not_available', ReadingGap.notAvailable),
      ]) {
        adapter.body = {'reason': reason, 'error': 'Texto do servidor'};
        expect((await call()).dataOrNull!.gapOrNull, gap);
      }
      adapter
        ..status = 503
        ..body = {'error': 'Texto do servidor'};
      expect((await call()).isErr, isTrue);
      adapter
        ..status = 200
        ..body = {..._ownership(), ..._chain(), 'ticker': 'CNTB3'};
      expect((await call()).isErr, isTrue, reason: 'outro ativo');
    }
  });

  test('sem ativo não há pedido', () async {
    expect((await LoadOwnership(intelligence)(' ')).isErr, isTrue);
    expect((await LoadOptions(intelligence)('')).isErr, isTrue);
    expect((await LoadNextEarnings(live)(' ')).isErr, isTrue);
    expect(adapter.requests, isEmpty);
  });

  group('notícias', () {
    Map<String, Object?> item(
      String id, [
      Map<String, Object?> more = const {},
    ]) => {'id': id, 'title': 'Manchete $id', 'source': 'brapi', ...more};

    test('a versão 3 manda os filtros e lê o resumo', () async {
      adapter.body = {
        'total': 2,
        'coverage': {
          'status': 'partial',
          'unavailable': ['yahoo'],
        },
        'items': [
          item('a', {
            'eventType': 'legal_regulatory',
            'sentiment': {'label': 'mixed', 'score': -.2},
            'importance': 4,
            'summary': 'Resumo fictício.',
            'keyPoints': ['Um', '', 'Dois'],
            'sources': [
              {'name': 'Veículo', 'url': 'https://veiculo.test/1'},
              {'url': 'https://sem-nome.test'},
            ],
            'generated': true,
          }),
          item('b', {'eventType': 'tipo_novo', 'importance': 9}),
        ],
      };
      final result = await LoadNewsFeed(live)(
        NewsFeedQuery(
          tickers: const [' cnta3 ', 'CNTA3'],
          minImportance: 4,
          eventTypes: const {
            NewsEventType.earnings,
            NewsEventType.legalRegulatory,
          },
          from: DateTime(2026, 12, 1),
        ),
      );
      expect(adapter.requests.single.uri.queryParameters, {
        'tickers': 'CNTA3',
        'page': '1',
        'feedVersion': '3',
        'minImportance': '4',
        'eventTypes': 'earnings,legal_regulatory',
        'from': '2026-12-01',
        'limit': '100',
      });
      final feed = result.dataOrNull!;
      expect(feed.partial, isTrue);
      expect(feed.unavailable, ['yahoo']);
      expect(
        feed.first.insight,
        const NewsInsight(
          eventType: NewsEventType.legalRegulatory,
          sentiment: NewsSentiment(NewsTone.mixed, score: -.2),
          importance: 4,
          summary: 'Resumo fictício.',
          keyPoints: ['Um', 'Dois'],
          sources: [NewsSource('Veículo', url: 'https://veiculo.test/1')],
          generated: true,
        ),
      );
      // Só com o que este app não conhece, o item fica como os do feed antigo.
      expect(feed.last.insight, isNull);
    });

    test('uma lista curta para no limite e não conta como parcial', () async {
      adapter.body = {
        'total': 40,
        'items': [for (var i = 0; i < 6; i++) item('$i')],
      };
      final feed = (await LoadNewsFeed(live)(
        const NewsFeedQuery(tickers: ['CNTA3'], maxItems: 5),
      )).dataOrNull!;
      expect(feed, hasLength(5));
      expect(feed.partial, isFalse);
      expect(adapter.requests.single.uri.queryParameters['limit'], '100');
    });

    test('a leitura das telas de hoje continua na versão 2', () async {
      adapter.body = {
        'total': 1,
        'items': [item('a')],
      };
      final rows = (await live.fetchNews()).dataOrNull!;
      expect(adapter.requests.single.uri.queryParameters, {
        'page': '1',
        'feedVersion': '2',
        'limit': '100',
      });
      expect(rows.single.insight, isNull);
    });

    test('recusa antes de pedir o filtro que a API recusaria', () async {
      for (final query in [
        const NewsFeedQuery(minImportance: 0),
        const NewsFeedQuery(minImportance: 6),
        const NewsFeedQuery(maxItems: 0),
        NewsFeedQuery(tickers: List.generate(106, (i) => 'T$i')),
      ]) {
        final failure = (await LoadNewsFeed(live)(query)).failureOrNull;
        expect(failure!.code, 'news_filter');
      }
      expect(adapter.requests, isEmpty);
    });
  });

  group('calendário', () {
    Map<String, Object?> earnings(
      String id,
      String date, {
      String status = 'scheduled',
      String ticker = 'CNTA3',
    }) => {
      'id': id,
      'title': 'Resultado fictício',
      'category': 'Balanços',
      'ticker': ticker,
      'eventDate': date,
      'confirmation': 'estimated',
      'status': status,
      'fiscalPeriod': 'FY2026',
      'callDate': '2027-02-11',
    };

    test('o próximo resultado ignora o publicado e o de outro ativo', () async {
      adapter.body = {
        'total': 5,
        'coverage': {'status': 'available', 'unavailable': <String>[]},
        'items': [
          earnings('longe', '2027-05-10'),
          earnings('perto', '2027-02-10'),
          earnings('saiu', '2027-01-05', status: 'published'),
          earnings('outro', '2027-01-02', ticker: 'CNTB3'),
          earnings('sem-data', ''),
        ],
      };
      final next = ready(
        await LoadNextEarnings(live, now: () => DateTime(2026, 12, 31))(
          'cnta3',
        ),
      );
      expect(adapter.requests.single.uri.queryParameters, {
        'tickers': 'CNTA3',
        'from': '2026-12-31',
        'to': '2027-12-31',
        'category': 'Balanços',
        'page': '1',
        'feedVersion': '2',
        'limit': '100',
      });
      expect(next.id, 'perto');
      expect(
        (next.status, next.fiscalPeriod, next.callDate),
        (EarningsStatus.scheduled, 'FY2026', '2027-02-11'),
      );
    });

    test('sem resultado marcado é ausência, e não falha', () async {
      adapter.body = {'total': 0, 'items': <Object?>[]};
      final result = await LoadNextEarnings(live)('CNTA3');
      expect(result.dataOrNull!.gapOrNull, ReadingGap.notAvailable);
    });

    test('a subscrição traz a negociação do direito e o preço', () async {
      adapter.body = {
        'total': 1,
        'coverage': {
          'status': 'partial',
          'unavailable': ['brapi:earnings'],
        },
        'items': [
          {
            'id': 's',
            'title': 'Subscrição fictícia',
            'category': 'Subscrições',
            'eventDate': '2027-01-20',
            'tradingStart': '2027-01-08',
            'tradingEnd': '2027-01-15',
            'priceUnit': 9.5,
          },
        ],
      };
      final events = (await live.fetchMarketCalendar()).dataOrNull!;
      final event = events.single;
      expect(
        (event.tradingStart, event.tradingEnd),
        ('2027-01-08', '2027-01-15'),
      );
      expect(event.priceUnit, 9.5);
      expect(event.status, isNull);
      expect((events as FeedItems).unavailable, ['brapi:earnings']);
    });
  });

  test('curva sem juro real fica sem o ponto, e não em zero', () {
    final curves = MacroSnapshotModel.fromJson({
      'yieldCurves': [
        {
          'maturityMonths': 12,
          'label': '1 ano',
          'preRatePct': 13.5,
          'ipcaRealRatePct': null,
          'impliedInflationPct': 0,
        },
      ],
    }).yieldCurves;
    expect(curves.single.preRatePct, 13.5);
    expect(curves.single.ipcaRealRatePct, isNull);
    expect(curves.single.impliedInflationPct, 0);
  });

  group('alertas', () {
    final fired = DateTime.utc(2026, 12, 30, 15);
    Map<String, dynamic> stored(String rule) => {
      'ownerId': 'dono',
      'ticker': 'CNTA3',
      'ruleType': rule,
      'targetValue': 5,
      'note': '',
      'active': true,
      'createdAt': Timestamp.fromDate(fired),
      'updatedAt': Timestamp.fromDate(fired),
      'lastFiredAt': Timestamp.fromDate(fired),
      'firedValue': 6.5,
    };

    test('o disparo é lido, sobrevive à edição e nunca é enviado', () {
      final alert = PriceAlertModel.fromFirestore(
        stored('day_up_pct'),
        documentId: 'a',
      ).entity;
      expect(alert.ruleType, AlertRuleType.dayUpPct);
      final edited = alert.copyWith(targetValue: 7);
      expect((edited.lastFiredAt, edited.firedValue), (fired, 6.5));
      for (final create in [true, false]) {
        final sent = PriceAlertModel(entity: edited)
            .toFirestore(isCreate: create)
            .keys;
        expect(sent, isNot(contains('lastFiredAt')));
        expect(sent, isNot(contains('firedValue')));
      }
    });

    test('as regras novas não disparam no aparelho', () {
      for (final (raw, rule) in [
        ('day_up_pct', AlertRuleType.dayUpPct),
        ('day_down_pct', AlertRuleType.dayDownPct),
        ('dividend_announced', AlertRuleType.dividendAnnounced),
      ]) {
        final alert = PriceAlertModel.fromFirestore(
          stored(raw),
          documentId: 'a',
        ).entity;
        expect(alert.ruleType, rule);
        final result = const PriceAlertEvaluatorService()
            .evaluate(
              alerts: [alert],
              livePrices: {'CNTA3': 1},
              pvpByTicker: {'CNTA3': 1},
            )
            .single;
        expect(result.isTriggered, isFalse, reason: raw);
      }
    });
  });
}
