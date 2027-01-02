import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/app/open_session.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart' show Mock, when;
import 'package:shared_preferences/shared_preferences.dart';

class _Local extends Fake implements PortfolioLocalDataSource {}

class _Market extends Fake implements MarketQuotesRepository {}

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

/// Segura a leitura do titular A até o teste liberar a resposta.
class _Server implements HttpClientAdapter {
  final started = Completer<void>();
  final release = Completer<void>();
  int status = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? body,
    Future<void>? cancel,
  ) async {
    final owner = options.extra['expectedOwnerId'];
    if (owner == 'a') {
      if (!started.isCompleted) started.complete();
      await release.future;
    }
    return ResponseBody.fromString(
      jsonEncode({
        'ownerId': owner,
        'assets': <Object?>[],
        'transactions': <Object?>[],
        'coverage': {
          'revision': owner == 'a' ? 1 : 2,
          'projectionRevision': owner == 'a' ? 1 : 2,
          'targetRevision': 0,
          'complete': true,
          'rejected': 0,
          'status': 'current',
          'assetCount': 0,
          'transactionCount': 0,
        },
      }),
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
  late SessionAccess access;
  late PortfolioRepositoryImpl repo;
  late String uid;

  void signIn(String owner) {
    uid = owner;
    access.approve(owner, access.begin(owner));
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    server = _Server();
    final auth = _Auth();
    final user = _User();
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenAnswer((_) => uid);
    when(() => user.getIdToken(false)).thenAnswer((_) async => 'token');
    access = SessionAccess.forAuth(auth);
    signIn('a');
    final dio = DioClientFactory.create(firebaseAuth: auth)
      ..httpClientAdapter = server;
    addTearDown(dio.close);
    repo = PortfolioRepositoryImpl(_Local(), PortfolioApiDataSourceImpl(dio));
  });

  const clear = PortfolioSubscriptionRequested(
    ownerId: 'guest',
    isAuthenticated: false,
    clearOnly: true,
  );

  /// Interrompe a leitura de A com [leave] e devolve os estados emitidos desde
  /// então e os erros que ninguém tratou.
  Future<({List<PortfolioState> states, List<Object> unhandled})> interrupt(
    void Function(PortfolioBloc bloc) leave,
  ) async {
    final states = <PortfolioState>[];
    final unhandled = <Object>[];
    final finished = Completer<void>();
    unawaited(
      runZonedGuarded(() async {
        const valuation = PortfolioValuationService();
        final bloc = PortfolioBloc(
          repo,
          _Market(),
          valuation,
          RecordTransactionUseCase(repo, valuation, const CustomCurveEngine()),
          SaveClassTargetsUseCase(repo),
          PortfolioCommandCoordinator(),
        );
        bloc.add(
          const PortfolioSubscriptionRequested(
            ownerId: 'a',
            isAuthenticated: true,
          ),
        );
        await server.started.future;
        final watching = bloc.stream.listen(states.add);
        leave(bloc);
        await pumpEventQueue();
        server.release.complete();
        await pumpEventQueue();
        await watching.cancel();
        await bloc.close();
        finished.complete();
      }, (error, _) => unhandled.add(error)),
    );
    await finished.future;
    return (states: states, unhandled: unhandled);
  }

  void expectCleared(List<PortfolioState> states) {
    expect(states, hasLength(1));
    expect(states.single.ownerId, 'guest');
    expect(states.single.snapshot.revision, isNull);
    expect(states.single.summary, isNull);
    expect(states.single.readFailed, isFalse);
  }

  test('sair da conta durante a leitura não solta erro', () async {
    final result = await interrupt((bloc) {
      access.invalidate();
      bloc.add(clear);
    });
    expect(result.unhandled, isEmpty);
    expectCleared(result.states);
  });

  test('bloquear o app durante a leitura não solta erro', () async {
    final result = await interrupt((bloc) {
      renewAccess(access, 'a');
      bloc.add(clear);
    });
    expect(result.unhandled, isEmpty);
    expectCleared(result.states);
  });

  test('trocar de A para B não solta erro nem mostra A', () async {
    final result = await interrupt((bloc) {
      access.invalidate();
      bloc.add(clear);
      signIn('b');
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'b',
          isAuthenticated: true,
        ),
      );
    });
    expect(result.unhandled, isEmpty);
    expect(result.states.map((state) => state.ownerId), isNot(contains('a')));
    expect(
      result.states.map((state) => state.snapshot.revision),
      isNot(contains(1)),
    );
    expect(result.states.last.ownerId, 'b');
    expect(result.states.last.status, PortfolioLoadStatus.ready);
    expect(result.states.last.snapshot.revision, 2);
  });

  test('outra falha depois do cancelamento continua no registro', () async {
    server.status = 500;
    final result = await interrupt((bloc) => bloc.add(clear));
    expect(
      result.unhandled.single,
      isA<DioException>().having(
        (error) => error.response?.statusCode,
        'status',
        500,
      ),
    );
    expectCleared(result.states);
  });

  test('quem ainda ouve recebe a troca de sessão como erro', () async {
    final read = expectLater(
      repo.watchPortfolio(ownerId: 'a', isAuthenticated: true),
      emitsInOrder([
        emitsError(
          isA<DioException>().having(
            (error) => error.type,
            'tipo',
            DioExceptionType.cancel,
          ),
        ),
        emitsDone,
      ]),
    );
    await server.started.future;
    access.invalidate();
    server.release.complete();
    await read;
  });
}
