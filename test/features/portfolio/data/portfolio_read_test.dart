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
}
