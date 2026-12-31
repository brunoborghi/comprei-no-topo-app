import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mocktail/mocktail.dart' show Mock, when;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Local extends Fake implements PortfolioLocalDataSource {}

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _Server implements HttpClientAdapter {
  final log = <RequestOptions>[];
  final started = Completer<void>();
  Completer<void>? gate;
  int status = 200;
  int targetRevision = 0;
  Map<String, dynamic> evidence = {
    'managementOnly': true,
    'revision': 7,
    'evidence': <Object?>[],
    'contributions': <Object?>[],
  };
  late Map<String, dynamic> addition = {'incomeEvidence': evidence};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancel,
  ) async {
    log.add(options);
    if (!started.isCompleted) started.complete();
    if (options.path.endsWith('/targets')) {
      targetRevision++;
      return ResponseBody.fromString(
        jsonEncode({
          'updated': true,
          'classTargets': options.data['classTargets'],
          'targetRevision': targetRevision,
        }),
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    }
    final targets = targetRevision;
    await gate?.future;
    final owner = options.extra['expectedOwnerId'];
    final payload = options.path.endsWith('/income-evidence')
        ? evidence
        : {
            'ownerId': owner,
            'assets': <Object?>[],
            'transactions': <Object?>[],
            'coverage': {
              'revision': 7,
              'targetRevision': targets,
              'complete': true,
              'rejected': 0,
              'status': 'current',
              'assetCount': 0,
              'transactionCount': 0,
              'projectionRevision': 7,
            },
            'consolidatedSummary': {
              'returns': {'revision': 'report'},
            },
            ...addition,
          };
    return ResponseBody.fromString(
      jsonEncode(payload),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Server server;
  late PortfolioApiDataSourceImpl api;
  late PortfolioRepositoryImpl repo;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    server = _Server();
    final dio = DioClientFactory.create()..httpClientAdapter = server;
    addTearDown(dio.close);
    api = PortfolioApiDataSourceImpl(dio);
    repo = PortfolioRepositoryImpl(_Local(), api);
  });
  test(
    'risco só vem da raiz e acompanha a revisão textual do retorno',
    () async {
      server.addition = {
        'consolidatedSummary': {
          'returns': {
            'revision': 'R1',
            'risk': {'revision': 'R1'},
          },
        },
        'risk': {'revision': 'R2'},
        'incomeEvidence': server.evidence,
      };
      final snapshot = await repo
          .watchPortfolio(ownerId: 'a', isAuthenticated: true)
          .first;
      expect(snapshot.returnReport!.risk, isNull);
    },
  );
  test(
    'campos novos da renda fixa e nomes neutros não quebram a leitura',
    () async {
      Future<PortfolioSnapshot> load() =>
          repo.watchPortfolio(ownerId: 'a', isAuthenticated: true).first;
      Map<String, dynamic> body({required bool neutral}) => {
        'incomeEvidence': server.evidence,
        'consolidatedSummary': {
          'returns': {
            'revision': 'R1',
            'through': '2026-11-30',
            if (neutral) 'neutralSignals': {'rdb_curve': 'unsupported_curve'},
            'dailyTwr': {
              'method': 'daily_twr',
              'managementOnly': true,
              'scope': 'portfolio_including_rdb',
              'rdbSource': 'investidor10',
              if (neutral) ...{
                'neutralScope': 'portfolio_including_fixed_income',
                'fixedIncomeSource': 'investidor10',
              },
              'months': [
                {'month': '2026-11', 'returnPct': 1, 'linkedPct': 1},
              ],
            },
            'managementScope': {
              'managementOnly': true,
              'scope': 'portfolio_ex_rdb',
              if (neutral) 'neutralScope': 'portfolio_ex_deferred_fixed_income',
              'months': [
                {
                  'month': '2026-11',
                  'returnPct': 1,
                  'deferredRdb': 2,
                  if (neutral) 'deferredFixedIncome': 2,
                },
              ],
            },
          },
        },
        if (neutral)
          'liquidityNotices': [
            {
              'ticker': 'CDB-TESTE',
              'contractId': 'custom-CDB-TESTE',
              'reason': 'grace_period',
              'redeemableFrom': '2027-06-30',
            },
          ],
      };
      server.addition = body(neutral: false);
      final before = (await load()).returnReport!.management;
      server.addition = body(neutral: true);
      final after = (await load()).returnReport!.management;
      expect(after.daily!.rdbSource, 'investidor10');
      expect(after.daily!.months.single.returnPct, 1);
      expect(after.dietz!.months.single.deferredRdb, 2);
      expect(after.daily!.months.length, before.daily!.months.length);
    },
  );
  test(
    'sourceNotices: lê o aviso, descarta o que não entende e não o herda',
    () async {
      Future<PortfolioSnapshot> load() =>
          repo.watchPortfolio(ownerId: 'a', isAuthenticated: true).first;
      Map<String, Object?> notice(Map<String, Object?> change) => {
        'ticker': 'TESTE3',
        'reason': 'source_divergence',
        'count': 2,
        'lastExDate': '2026-11-23',
        ...change,
      };
      server.addition = {
        'incomeEvidence': server.evidence,
        'sourceNotices': [
          notice({}),
          notice({'ticker': ''}),
          notice({'reason': null}),
          notice({'count': 'x'}),
          'ruim',
        ],
      };
      final read = await load();
      expect(read.sourceNotices, const [
        SourceNotice(
          ticker: 'TESTE3',
          reason: 'source_divergence',
          count: 2,
          lastExDate: '2026-11-23',
        ),
      ]);
      expect(read.copyWith().sourceNotices, read.sourceNotices);
      for (final value in <Object?>[null, 'ruim']) {
        server.addition = {
          'incomeEvidence': server.evidence,
          'sourceNotices': value,
        };
        expect((await load()).sourceNotices, isEmpty);
      }
      server.addition = {'incomeEvidence': server.evidence};
      final absent = await load();
      expect(absent.sourceNotices, isEmpty);
      expect(absent, isNot(read));
    },
  );
  test(
    'leitura parcial não herda blocos nem altera o resultado anterior',
    () async {
      Future<PortfolioSnapshot> load(String id) =>
          repo.watchPortfolio(ownerId: id, isAuthenticated: true).first;
      server.addition = {
        'risk': {'revision': 'report', 'through': '2026-11'},
        'incomeEvidence': {...server.evidence, 'through': '2026-12-12'},
        'fire': {
          'goal': {'revision': 99, 'monthlyIncomeBrl': 1200, 'swrPct': 4},
        },
      };
      final first = await load('a');
      server.addition = {
        'incomeEvidence': {...server.evidence, 'revision': 99},
      };
      for (final owner in ['a', 'b']) {
        final partial = await load(owner);
        expect(partial.returnReport!.risk, isNull);
        expect(partial.returnReport!.incomeEvidenceUnavailable, isTrue);
        expect(partial.returnReport!.incomeEvidence, isNull);
        expect(partial.fire, isNull);
      }
      server.addition = {'consolidatedSummary': null};
      expect((await load('a')).returnReport, isNull);
      expect(first.returnReport!.risk!.through, '2026-11');
      expect(first.returnReport!.incomeEvidence!.through, '2026-12-12');
      expect(first.fire!.goal!.revision, 99);
      expect(first.targetRevision, 0);
      expect(first.revision, 7);
      expect(server.log, hasLength(4));
    },
  );
  test('duas aberturas simultâneas compartilham livro e evidências, a manual é nova', () async {
    server.gate = Completer();
    final first = repo
        .watchPortfolio(ownerId: 'a', isAuthenticated: true)
        .first;
    await server.started.future;
    final second = repo
        .watchPortfolio(ownerId: 'a', isAuthenticated: true)
        .first;
    await Future<void>.delayed(Duration.zero);
    server.gate!.complete();
    final results = await Future.wait([first, second]);
    expect(server.log, hasLength(1));
    expect(server.log.single.queryParameters['includeIncomeEvidence'], true);
    expect(server.log.single.queryParameters['useProjection'], true);
    expect(
      results.first.returnReport!.incomeEvidence,
      decodeIncomeEvidence(server.evidence),
    );
    expect(
      results.last.returnReport!.incomeEvidence,
      decodeIncomeEvidence(server.evidence),
    );
    await repo.watchPortfolio(ownerId: 'a', isAuthenticated: true).first;
    expect(server.log, hasLength(2));
  });
  test(
    'logout seguido de login do mesmo titular não compartilha a leitura antiga',
    () async {
      final auth = _Auth();
      final user = _User();
      when(() => auth.currentUser).thenReturn(user);
      when(() => user.uid).thenReturn('a');
      when(() => user.getIdToken(false)).thenAnswer((_) async => 'token');
      final session = SessionAccess.forAuth(auth);
      session.approve('a', session.begin('a'));
      final dio = DioClientFactory.create(firebaseAuth: auth)
        ..httpClientAdapter = server;
      addTearDown(dio.close);
      final source = PortfolioApiDataSourceImpl(dio);
      final wait = server.gate = Completer<void>();
      final stale = expectLater(
        source.fetchPortfolio(ownerId: 'a'),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'tipo',
            DioExceptionType.cancel,
          ),
        ),
      );
      await server.started.future;
      session.invalidate();
      session.approve('a', session.begin('a'));
      server.gate = null;
      final fresh = source.fetchPortfolio(ownerId: 'a');
      wait.complete();
      await stale;
      expect((await fresh).revision, 7);
      expect(server.log, hasLength(2));
      expect(server.log.last.extra['sessionGeneration'], session.generation);
    },
  );

  test(
    'a confirmação de metas separa duas aberturas do mesmo titular',
    () async {
      final wait = server.gate = Completer<void>();
      final stale = expectLater(
        api.fetchPortfolio(ownerId: 'a'),
        throwsA(isA<DioException>()),
      );
      await server.started.future;
      await api.updateClassTargets(
        PortfolioSnapshot.defaultClassTargets,
        'a',
        0,
      );
      server.gate = null;
      final fresh = api.fetchPortfolio(ownerId: 'a');
      wait.complete();
      await stale;
      expect((await fresh).targetRevision, 1);
      expect(server.log.where((r) => r.method == 'GET'), hasLength(2));
    },
  );

  test('outra conta não reutiliza leitura em curso', () async {
    await Future.wait([
      for (final owner in ['a', 'b']) api.fetchPortfolio(ownerId: owner),
    ]);
    expect(
      server.log.map((r) => r.extra['expectedOwnerId']),
      unorderedEquals(['a', 'b']),
    );
  });
  test('somente a resposta antiga permite buscar a rota separada', () async {
    server.addition = {};
    final snapshot = await api.fetchPortfolio(ownerId: 'a');
    expect(server.log.map((r) => r.path), [
      '/api/v1/portfolio',
      '/api/v1/portfolio/income-evidence',
    ]);
    expect(
      snapshot.returnReport!.incomeEvidence,
      decodeIncomeEvidence(server.evidence),
    );
  });
  test('indisponibilidade, revisão divergente ou escopo inválido não geram nova leitura', () async {
    for (final extra in [
      {'incomeEvidenceUnavailable': true},
      {
        'incomeEvidence': {...server.evidence, 'revision': 6},
      },
      {
        'incomeEvidence': {...server.evidence, 'managementOnly': false},
      },
      {'incomeEvidence': server.evidence, 'incomeEvidenceUnavailable': true},
      {'incomeEvidence': null},
    ]) {
      server.log.clear();
      server.addition = extra;
      final result = await api.fetchPortfolio(ownerId: 'a');
      expect(server.log, hasLength(1));
      expect(result.returnReport!.incomeEvidenceUnavailable, isTrue);
      expect(result.returnReport!.incomeEvidence, isNull);
    }
  });
  test('uma resposta conclusiva ou erro de servidor não dispara outra carga integral', () async {
    for (final status in [409, 503]) {
      server.log.clear();
      server.status = status;
      await expectLater(
        api.fetchPortfolio(ownerId: 'a'),
        throwsA(isA<DioException>()),
      );
      expect(server.log, hasLength(1));
    }
    server.status = 200;
    await api.fetchPortfolio(ownerId: 'a');
    expect(server.log, hasLength(2));
  });

  group('rentabilidade por ativo', () {
    Map<String, Object?> asset(String ticker) => {
      'id': ticker.trim(),
      'ownerId': 'a',
      'ticker': ticker,
      'name': ticker.trim(),
      'assetClass': 'Ações BR',
      'sector': 'Outros',
      'currency': 'BRL',
      'quantity': 10.0,
      'avgPrice': 10.0,
      'currentPrice': 12.0,
      'fxRate': 1.0,
      'balanceBrl': 120.0,
      'investedBrl': 100.0,
    };
    Map<String, Object?> strict(String key, num linked) => {
      'scope': 'instrument',
      'key': key,
      'points': [
        {
          'input': {'month': '2026-12'},
          'linkedPct': linked,
        },
      ],
    };
    Future<PortfolioSnapshot> load(List<Object?>? summaries) {
      server.addition = {
        'assets': [asset('ABC3'), asset(' xyz3 '), asset('DEF3')],
        'coverage': {
          'revision': 7,
          'targetRevision': 0,
          'complete': true,
          'rejected': 0,
          'status': 'current',
          'assetCount': 3,
          'transactionCount': 0,
          'projectionRevision': 7,
        },
        'consolidatedSummary': {
          'returns': {
            'revision': 'report',
            'through': '2026-12-27',
            'instruments': [strict('ABC3', 99), strict('DEF3', 5)],
            'managementScope': {
              'scope': 'portfolio_ex_rdb',
              'managementOnly': true,
              'months': <Object?>[],
              'instruments': ?summaries,
            },
          },
        },
        'incomeEvidence': server.evidence,
      };
      return repo.watchPortfolio(ownerId: 'a', isAuthenticated: true).first;
    }

    test('o resumo da API prevalece sobre a série estrita', () async {
      final snapshot = await load([
        {
          'key': 'ABC3',
          'linkedPct': 12.5,
          'linkedQuality': 'estimated',
          'from': '2025-01',
          'months': 24,
          'estimates': {'known_payments_only': 3, 'invalid': 'x'},
          'blocker': null,
          'blockerMonth': null,
        },
        {
          'key': 'XYZ3',
          'linkedPct': 7,
          'linkedQuality': 'verified',
          'months': 2,
          'estimates': <String, Object?>{},
        },
        {
          'key': 'DEF3',
          'linkedPct': null,
          'linkedQuality': 'unavailable',
          'months': 1,
          'estimates': <String, Object?>{},
          'blocker': 'invalid_rate',
          'blockerMonth': '2026-03',
        },
        {'linkedPct': 1},
      ]);
      final byTicker = {for (final a in snapshot.assets) a.ticker.trim(): a};
      final abc = byTicker['ABC3']!;
      expect(abc.observedReturn, 12.5);
      expect(abc.profitabilityMethod, 'management_instrument');
      expect(abc.estimatedReturn, isTrue);
      final xyz = byTicker['xyz3'] ?? byTicker['XYZ3']!;
      expect(xyz.observedReturn, 7);
      expect(xyz.estimatedReturn, isFalse);
      final def = byTicker['DEF3']!;
      expect(def.observedReturn, isNull);
      expect(def.profitabilityBlocker, 'invalid_rate');
      final summaries = snapshot.returnReport!.instrumentReturns;
      expect(summaries.map((s) => s.key), ['ABC3', 'XYZ3', 'DEF3']);
      expect(summaries.first.estimates, {'known_payments_only': 3});
    });

    test('relatório sem o resumo mantém a série estrita', () async {
      for (final summaries in [null, <Object?>[]]) {
        final snapshot = await load(summaries);
        final byTicker = {for (final a in snapshot.assets) a.ticker.trim(): a};
        expect(snapshot.returnReport!.instrumentReturns, isEmpty);
        expect(byTicker['ABC3']!.observedReturn, 99);
        expect(byTicker['ABC3']!.profitabilityMethod, 'modified_dietz_monthly');
        expect(byTicker['ABC3']!.profitabilityQuality, isNull);
        expect(byTicker['DEF3']!.observedReturn, 5);
        expect(byTicker['DEF3']!.profitabilityBlocker, isNull);
      }
    });
  });
}
