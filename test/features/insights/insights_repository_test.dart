import 'dart:convert';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/insights/data/datasources/insights_api.dart';
import 'package:comprei_no_topo_app/features/insights/data/repositories/insights_repository_impl.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_digest.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/question.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/insights_json.dart';
import '../../support/json_adapter.dart';

typedef _Path = List<Object>;

/// Uma cópia de [body] com o campo de [path] trocado, ou sem ele.
Object? _changed(Object? body, _Path path, {Object? to, bool remove = false}) {
  final copy = jsonDecode(jsonEncode(body));
  dynamic parent = copy;
  for (final key in path.take(path.length - 1)) {
    parent = parent[key];
  }
  remove ? (parent as Map).remove(path.last) : parent[path.last] = to;
  return copy;
}

void main() {
  late JsonAdapter adapter;
  late InsightsRepositoryImpl repository;

  setUp(() {
    adapter = JsonAdapter();
    repository = InsightsRepositoryImpl(
      InsightsApi(
        Dio(BaseOptions(baseUrl: 'https://example.com'))
          ..httpClientAdapter = adapter,
      ),
    );
  });

  Future<Result<Object?>> write({CancellationSignal? signal}) =>
      repository.writeLetter(
        'dono',
        findings: const [],
        journey: null,
        playful: false,
        signal: signal,
      );
  Future<Result<Object?>> explain() => repository.explain(
    'dono',
    question: QuestionId.concentration,
    revision: 7,
    facts: const {'topThreePct': 58},
  );
  Future<Result<Object?>> check() =>
      repository.checkThesis('dono', 'CNTA3', force: false);

  /// Cada leitura, uma resposta válida, e os campos que o app exige.
  final reads =
      <String, (Future<Result<Object?>> Function(), Object?, List<_Path>)>{
        'teto': (
          () => repository.loadBudget('dono'),
          budgetJson(),
          [
            ['used'],
            ['limit'],
            ['totalExhausted'],
          ],
        ),
        'vistos': (
          () => repository.loadSeenFindings('dono'),
          {
            'ids': ['a:b:c'],
          },
          [
            ['ids'],
          ],
        ),
        'marcar vistos': (
          () => repository.markFindingsSeen('dono', ['a:b:c']),
          {
            'ids': ['a:b:c'],
          },
          [
            ['ids'],
          ],
        ),
        'cartas': (
          () => repository.loadLetters('dono'),
          {
            'letters': [letterJson()],
          },
          [
            ['letters'],
            for (final field in [
              'week',
              'opening',
              'items',
              'closing',
              'findingIds',
              'generatedAt',
            ])
              ['letters', 0, field],
            ['letters', 0, 'items', 0, 'findingId'],
            ['letters', 0, 'items', 0, 'text'],
          ],
        ),
        'carta': (
          write,
          letterAnswerJson(),
          [
            ['letter'],
            ['stored'],
            ['letter', 'opening'],
          ],
        ),
        'explicação': (
          explain,
          explanationJson(),
          [
            ['text'],
            ['stored'],
            ['generatedAt'],
          ],
        ),
        'teses': (
          () => repository.loadTheses('dono'),
          {
            'theses': [thesisJson()],
          },
          [
            ['theses'],
            for (final field in [
              'ticker',
              'text',
              'version',
              'updatedAt',
              'reason',
              'reference',
              'checkedAt',
            ])
              ['theses', 0, field],
          ],
        ),
        'gravar tese': (
          () =>
              repository.saveThesis('dono', 'CNTA3', text: 'x', baseVersion: 1),
          thesisJson(),
          [
            ['version'],
          ],
        ),
        'conferir tese': (
          check,
          thesisJson(),
          [
            ['checkedAt'],
          ],
        ),
        'balanço': (
          () => repository.loadEarningsNote('dono', 'CNTA3'),
          noteJson(),
          [
            ['note'],
            for (final field in [
              'ticker',
              'endDate',
              'headline',
              'changes',
              'watch',
              'generatedAt',
            ])
              ['note', field],
          ],
        ),
      };

  for (final MapEntry(key: name, value: (call, body, required))
      in reads.entries) {
    test(
      '$name: cada campo ausente ou malformado invalida a resposta',
      () async {
        Future<void> refuses(Object? changed, String reason) async {
          adapter.body = changed;
          final failure = (await call()).failureOrNull;
          expect(failure?.code, 'invalid_format', reason: reason);
        }

        adapter.body = body;
        expect((await call()).isSuccess, isTrue);
        for (final path in required) {
          await refuses(_changed(body, path, remove: true), 'sem $path');
          await refuses(_changed(body, path), '$path nulo');
          await refuses(_changed(body, path, to: {'x': 1}), '$path objeto');
        }
        for (final other in [
          null,
          'texto',
          [body],
        ]) {
          await refuses(other, '$other');
        }
      },
    );
  }

  test('valores fora do formato', () async {
    Future<void> refuses(String name, Map<_Path, List<Object?>> changes) async {
      final (call, body, _) = reads[name]!;
      for (final MapEntry(key: path, value: values) in changes.entries) {
        for (final value in values) {
          adapter.body = _changed(body, path, to: value);
          expect(
            (await call()).failureOrNull?.code,
            'invalid_format',
            reason: '$name $path $value',
          );
        }
      }
    }

    await refuses('teto', {
      ['used']: [-1, 1.5, '10'],
      ['totalExhausted']: ['false', 0],
    });
    await refuses('vistos', {
      ['ids']: [
        [1],
        [''],
      ],
    });
    await refuses('cartas', {
      ['letters', 0, 'week']: [
        '2026-53',
        '2027-S53',
        '2026-S00',
        '2026-S54',
        '',
      ],
      ['letters', 0, 'generatedAt']: ['ontem', 3],
      ['letters', 0, 'items', 0]: ['texto'],
      ['letters', 0, 'opening']: ['  '],
    });
    await refuses('teses', {
      ['theses', 0, 'verdict']: ['quebrada', 3],
      ['theses', 0, 'reference']: ['3T26'],
      ['theses', 0, 'version']: ['2'],
    });
    await refuses('balanço', {
      ['note', 'changes']: [
        ['uma', 'duas'],
        ['uma', 'duas', 3],
      ],
    });
  });

  test('os campos que o app não usa podem faltar', () async {
    adapter.body = {'used': 12, 'limit': 12, 'totalExhausted': false};
    expect((await repository.loadBudget('dono')).dataOrNull!.remaining, 0);
    adapter.body = {
      'letters': [
        letterJson()
          ..remove('model')
          ..remove('usedFallback'),
      ],
    };
    expect((await repository.loadLetters('dono')).isSuccess, isTrue);
  });

  test('teto da plataforma: nada resta, mesmo com sobra da conta', () async {
    adapter.body = budgetJson()..['totalExhausted'] = true;
    final budget = (await repository.loadBudget('dono')).dataOrNull!;
    expect((budget.used, budget.limit, budget.remaining), (10, 12, 0));
  });

  test('carta: semana, fuso e achados enviados', () async {
    adapter.body = {
      'letters': [
        letterJson(),
        letterJson()..['week'] = '2027-S01',
        letterJson()
          ..['week'] = '2026-S01'
          ..['items'] = <Object?>[],
      ],
    };
    final letters = (await repository.loadLetters('dono')).dataOrNull!;
    expect(letters.map((letter) => letter.weekStart), [
      DateTime(2026, 12, 28),
      DateTime(2027, 1, 4),
      DateTime(2025, 12, 29),
    ]);
    expect(letters.first.generatedAt.isUtc, isFalse);
    expect(letters.first.generatedAt.toUtc(), DateTime.utc(2026, 12, 29, 12));
    expect(letters.first.findingIds, hasLength(2));
    expect(letters.last.items, isEmpty);
  });

  test('sem nada a dizer, a carta vem nula', () async {
    adapter.body = {
      'letter': null,
      'stored': false,
      'reason': 'nothing_to_say',
    };
    final answer = (await repository.writeLetter(
      'dono',
      findings: const [],
      journey: null,
      playful: false,
    )).dataOrNull!;
    expect(answer.value, isNull);
  });

  test('tese: situação, período e o que ainda não foi conferido', () async {
    Future<ThesisCheck?> read(Map<String, Object?> changes) async {
      adapter.body = {...thesisJson(), ...changes};
      return (await repository.checkThesis(
        'dono',
        'CNTA3',
        force: false,
      )).dataOrNull!.check;
    }

    for (final (verdict, status) in [
      ('standing', ThesisStatus.standing),
      ('doubt', ThesisStatus.doubtful),
      ('broken', ThesisStatus.broken),
    ]) {
      final check = (await read({'verdict': verdict}))!;
      expect((check.status, check.referencePeriod), (status, '3T26'));
    }
    // O dado de um fundo imobiliário é do mês.
    expect(
      (await read({'reference': '2026-12-01'}))!.referencePeriod,
      'dez/2026',
    );
    final unknown = (await read({
      'verdict': 'unknown',
      'reason': null,
      'reference': null,
    }))!;
    expect(
      (unknown.status, unknown.reason, unknown.referencePeriod),
      (ThesisStatus.noData, null, null),
    );
    adapter.body = {
      for (final key in ['ticker', 'text', 'version', 'updatedAt'])
        key: thesisJson()[key],
    };
    expect(
      (await repository.loadTheses('dono')).failureOrNull?.code,
      'invalid_format',
    );
    expect(
      (await repository.saveThesis(
        'dono',
        'CNTA3',
        text: 'x',
        baseVersion: null,
      )).dataOrNull!.check,
      isNull,
    );
  });

  test('o balanço traz o trimestre e o ponto de atenção', () async {
    adapter.body = noteJson();
    final note = (await repository.loadEarningsNote(
      'dono',
      'CNTA3',
    )).dataOrNull!;
    expect((note.quarter, note.changes.length), ('3T26', 3));
    expect(note.attention, 'O custo também cresceu.');
  });

  test('cada pedido: método, endereço, corpo, titular e tempo de IA', () async {
    Future<void> sends(
      Future<Object?> Function() call,
      String route, [
      Object? data,
    ]) async {
      adapter
        ..requests.clear()
        ..body = null
        ..status = 200;
      await call();
      final request = adapter.requests.single;
      expect('${request.method} ${request.uri.path}', route);
      expect(request.uri.hasQuery, isFalse);
      expect(jsonDecode(jsonEncode(request.data)), data, reason: route);
      expect(request.extra['expectedOwnerId'], 'dono');
      expect(request.receiveTimeout, DioClientFactory.aiReceiveTimeout);
    }

    await sends(() => repository.loadBudget('dono'), 'GET /api/v1/ai/budget');
    await sends(
      () => repository.loadSeenFindings('dono'),
      'GET /api/v1/ai/findings/seen',
    );
    await sends(
      () => repository.markFindingsSeen('dono', ['a:b:c']),
      'PUT /api/v1/ai/findings/seen',
      {
        'ids': ['a:b:c'],
      },
    );
    await sends(() => repository.loadLetters('dono'), 'GET /api/v1/ai/letters');
    await sends(
      () => repository.writeLetter(
        'dono',
        findings: [
          InsightDigestItem(
            id: 'asset_weight:CNTA3:2027T1',
            kind: InsightKind.assetWeight,
            subject: 'CNTA3',
            metrics: const {'pct': 31, 'limit': 25, 'balanceBrl': 9000},
          ),
          InsightDigestItem(
            id: 'below_peak:carteira:2027T1',
            kind: InsightKind.belowPeak,
            metrics: const {'pct': 12},
          ),
        ],
        journey: JourneyDigest(
          pins: [
            JourneyDigestPin(
              kind: 'firstPurchase',
              date: DateTime.utc(2026, 12, 1),
              ticker: 'CNTA3',
            ),
          ],
          playful: true,
          streakMonths: 11,
        ),
        playful: true,
      ),
      'POST /api/v1/ai/letters',
      {
        'findings': [
          {
            'id': 'asset_weight:CNTA3:2027T1',
            'kind': 'asset_weight',
            'subject': 'CNTA3',
            'metrics': {'pct': 31, 'limit': 25},
          },
          {
            'id': 'below_peak:carteira:2027T1',
            'kind': 'below_peak',
            'metrics': {'pct': 12},
          },
        ],
        'journey': {
          'pins': [
            {'kind': 'firstPurchase', 'date': '2026-12-01', 'ticker': 'CNTA3'},
          ],
          'streakMonths': 11,
          'playful': true,
        },
        'playful': true,
      },
    );
    await sends(explain, 'POST /api/v1/ai/explanations', {
      'question': 'concentration',
      'revision': 7,
      'facts': {'topThreePct': 58},
    });
    await sends(() => repository.loadTheses('dono'), 'GET /api/v1/ai/theses');
    await sends(
      () => repository.saveThesis('dono', 'CNTA3', text: 'x', baseVersion: 2),
      'PUT /api/v1/ai/theses/CNTA3',
      {'text': 'x', 'baseVersion': 2},
    );
    await sends(
      () => repository.saveThesis('dono', 'A/B', text: 'x', baseVersion: null),
      'PUT /api/v1/ai/theses/A%2FB',
      {'text': 'x'},
    );
    await sends(
      () => repository.deleteThesis('dono', 'CNTA3'),
      'DELETE /api/v1/ai/theses/CNTA3',
    );
    await sends(
      () => repository.checkThesis('dono', 'CNTA3', force: true),
      'POST /api/v1/ai/theses/CNTA3/check',
      {'force': true},
    );
    await sends(
      () => repository.loadEarningsNote('dono', 'CNTA3'),
      'POST /api/v1/ai/earnings-notes/CNTA3',
    );
  });

  test('apagar aceita a resposta sem corpo', () async {
    adapter
      ..status = 204
      ..body = null;
    expect((await repository.deleteThesis('dono', 'CNTA3')).isSuccess, isTrue);
  });

  test('cada recusa da API tem a sua falha', () async {
    final failures = <Failure>{};
    for (final (status, reason, refusal) in [
      (404, 'no_thesis', InsightRefusal.noThesis),
      (404, 'not_owned', InsightRefusal.notOwned),
      (404, 'not_available', InsightRefusal.notAvailable),
      (404, 'not_applicable', InsightRefusal.notApplicable),
      (404, 'unsupported', InsightRefusal.unsupported),
      (409, 'stale_revision', InsightRefusal.staleRevision),
      (409, 'stale_version', InsightRefusal.staleVersion),
      (409, 'portfolio_conflict', InsightRefusal.portfolioConflict),
      (422, 'unknown_question', InsightRefusal.unknownQuestion),
      (422, 'no_facts', InsightRefusal.noFacts),
      (422, 'invalid_ticker', InsightRefusal.invalidTicker),
      (422, 'invalid_text', InsightRefusal.invalidText),
      (422, 'too_many', InsightRefusal.tooMany),
      (429, 'daily_limit', InsightRefusal.dailyLimit),
      (429, null, InsightRefusal.rateLimited),
      (502, 'text_rejected', InsightRefusal.textRejected),
      (502, null, InsightRefusal.invalidAnswer),
      (503, null, InsightRefusal.unavailable),
    ]) {
      adapter
        ..status = status
        ..body = {'reason': ?reason, 'error': 'texto do servidor'};
      final failure = (await check()).failureOrNull;
      expect(
        failure,
        isA<InsightFailure>().having((f) => f.refusal, 'recusa', refusal),
        reason: '$status $reason',
      );
      expect(failure!.message, isNot(contains('servidor')));
      failures.add(failure);
    }
    expect(failures, hasLength(InsightRefusal.values.length));
  });

  test('ritmo sem corpo, motivo novo e falha comum', () async {
    adapter
      ..status = 429
      ..body = null;
    expect(
      (await check()).failureOrNull,
      InsightFailure(InsightRefusal.rateLimited),
    );
    for (final (status, body, type) in [
      (409, {'reason': 'novo'}, isA<ServerFailure>()),
      (404, null, isA<ServerFailure>()),
      (500, null, isA<ServerFailure>()),
      (401, null, isA<AuthFailure>()),
      (403, {'code': 'INSUFFICIENT_PERMISSION'}, isA<PermissionFailure>()),
    ]) {
      adapter
        ..status = status
        ..body = body;
      expect((await check()).failureOrNull, type, reason: '$status');
    }
  });

  test('sem titular não há pedido, e o cancelamento chega ao pedido', () async {
    expect(
      (await repository.loadLetters(' ')).failureOrNull,
      isA<ValidationFailure>(),
    );
    expect(adapter.requests, isEmpty);
    adapter.hold = true;
    final signal = CancellationSignal(), pending = write(signal: signal);
    await pumpEventQueue();
    signal.cancel();
    expect((await pending).failureOrNull?.code, 'cancelled');
    expect(adapter.cancelled, isTrue);
  });
}
