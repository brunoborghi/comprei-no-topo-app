import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/core/network/session_access.dart';
import 'package:comprei_no_topo_app/features/insights/data/datasources/insights_api.dart';
import 'package:comprei_no_topo_app/features/insights/data/repositories/insights_repository_impl.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/repositories/insights_repository.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/insights_json.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

/// Responde quando o teste manda, mesmo com o pedido cancelado.
class _LateAdapter implements HttpClientAdapter {
  final started = Completer<void>();
  final answer = Completer<ResponseBody>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    started.complete();
    return answer.future;
  }

  @override
  void close({bool force = false}) {}
}

typedef _Call = Future<Result<Object?>> Function(InsightsRepository repository);

void main() {
  final calls = <String, (_Call, Object?)>{
    'ler teto': ((r) => r.loadBudget('A'), budgetJson()),
    'ler vistos': ((r) => r.loadSeenFindings('A'), {'ids': <Object?>[]}),
    'marcar vistos': (
      (r) => r.markFindingsSeen('A', ['a:b:c']),
      {
        'ids': ['a:b:c'],
      },
    ),
    'ler cartas': ((r) => r.loadLetters('A'), {'letters': <Object?>[]}),
    'pedir carta': (
      (r) =>
          r.writeLetter('A', findings: const [], journey: null, playful: false),
      letterAnswerJson(),
    ),
    'explicar': (
      (r) => r.explain(
        'A',
        question: QuestionId.concentration,
        revision: 1,
        facts: const {'topThreePct': 58},
      ),
      explanationJson(),
    ),
    'ler teses': ((r) => r.loadTheses('A'), {'theses': <Object?>[]}),
    'gravar tese': (
      (r) => r.saveThesis('A', 'CNTA3', text: 'x', baseVersion: null),
      thesisJson(),
    ),
    'apagar tese': ((r) => r.deleteThesis('A', 'CNTA3'), null),
    'conferir tese': (
      (r) => r.checkThesis('A', 'CNTA3', force: false),
      thesisJson(),
    ),
    'pedir balanço': ((r) => r.loadEarningsNote('A', 'CNTA3'), noteJson()),
  };

  ResponseBody reply(Object? body) => ResponseBody.fromString(
    body == null ? '' : jsonEncode(body),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  for (final MapEntry(key: name, value: (call, body)) in calls.entries) {
    for (final next in ['B', 'A']) {
      test('$name: a resposta de A some quando $next entra', () async {
        final auth = _Auth(), a = _User(), b = _User();
        for (final (user, uid) in [(a, 'A'), (b, 'B')]) {
          when(() => user.uid).thenReturn(uid);
          when(() => user.getIdToken(any())).thenAnswer((_) async => uid);
        }
        when(() => auth.currentUser).thenReturn(a);
        final session = SessionAccess.forAuth(auth);
        session.approve('A', session.begin('A'));
        final adapter = _LateAdapter();
        final dio = DioClientFactory.create(
          baseUrl: 'https://example.com',
          firebaseAuth: auth,
        )..httpClientAdapter = adapter;

        final pending = call(InsightsRepositoryImpl(InsightsApi(dio)));
        await adapter.started.future;
        session.invalidate();
        when(() => auth.currentUser).thenReturn(next == 'A' ? a : b);
        session.approve(next, session.begin(next));
        adapter.answer.complete(reply(body));

        final result = await pending;
        expect(result.isSuccess, isFalse);
        expect(result.failureOrNull?.code, 'cancelled');
      });
    }

    test('$name: descarta sem depender do transporte', () async {
      final adapter = _LateAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com'))
        ..httpClientAdapter = adapter;
      final session = SessionAccess()..bind(dio);
      final pending = call(InsightsRepositoryImpl(InsightsApi(dio)));
      await adapter.started.future;
      session.invalidate();
      adapter.answer.complete(reply(body));
      expect((await pending).failureOrNull?.code, 'cancelled');
    });
  }

  test('o pedido de uma conta não sai na sessão de outra', () async {
    final auth = _Auth(), b = _User();
    when(() => b.uid).thenReturn('B');
    when(() => auth.currentUser).thenReturn(b);
    final session = SessionAccess.forAuth(auth);
    session.approve('B', session.begin('B'));
    final adapter = _LateAdapter();
    final dio = DioClientFactory.create(
      baseUrl: 'https://example.com',
      firebaseAuth: auth,
    )..httpClientAdapter = adapter;
    final result = await InsightsRepositoryImpl(InsightsApi(dio))
        .loadLetters('A');
    expect(result.failureOrNull?.code, 'cancelled');
    expect(adapter.started.isCompleted, isFalse);
  });
}
