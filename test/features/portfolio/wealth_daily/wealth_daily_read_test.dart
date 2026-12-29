import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/network/dio_client.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/wealth_daily_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/wealth_daily.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Local extends Fake implements PortfolioLocalDataSource {}

class _Server implements HttpClientAdapter {
  final log = <RequestOptions>[];
  Object? body = <String, Object?>{};
  int status = 200;
  bool hang = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancel,
  ) async {
    log.add(options);
    if (hang) await Completer<void>().future;
    return ResponseBody.fromString(
      jsonEncode(body),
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
  group('leitura do JSON', () {
    test('a série completa, em ordem de data', () {
      final series = decodeWealthDaily({
        'revision': 7,
        'from': '2026-01-02',
        'through': '2026-01-05',
        'unavailable': false,
        'novidade': 1,
        'days': [
          {'date': '2026-01-05', 'balanceBrl': 1200, 'netFlowBrl': 100},
          {
            'date': '2026-01-02',
            'balanceBrl': 1000.5,
            'netFlowBrl': 1000,
            'estimated': true,
            'adjusted': true,
          },
        ],
      });
      expect(series.revision, 7);
      expect(series.from, DateTime(2026, 1, 2));
      expect(series.through, DateTime(2026, 1, 5));
      expect(series.unavailable, isFalse);
      expect(series.days, [
        WealthDay(
          date: DateTime(2026, 1, 2),
          balanceBrl: 1000.5,
          netFlowBrl: 1000,
          estimated: true,
          adjusted: true,
        ),
        WealthDay(
          date: DateTime(2026, 1, 5),
          balanceBrl: 1200,
          netFlowBrl: 100,
        ),
      ]);
      expect(series.contributed, [1000.5, 1100.5]);
    });

    test('dia sem saldo ou com data inválida sai, e nunca vira zero', () {
      final series = decodeWealthDaily({
        'days': [
          {'date': '2026-01-02'},
          {'date': '2026-02-30', 'balanceBrl': 1},
          {'date': 3, 'balanceBrl': 1},
          'lixo',
          {'date': '2026-01-05', 'balanceBrl': 10},
          {'date': '2026-01-06', 'balanceBrl': 12},
        ],
      });
      expect(series.days.map((d) => d.balanceBrl), [10, 12]);
      // Falta o fluxo de um dia: não há como somar os aportes.
      expect(series.contributed, isNull);
    });

    test('vazia ou sem a série é indisponível', () {
      expect(decodeWealthDaily({}).unavailable, isTrue);
      expect(decodeWealthDaily({'days': 'x'}).unavailable, isTrue);
      expect(
        decodeWealthDaily({'unavailable': true, 'days': []}).unavailable,
        isTrue,
      );
    });

    test('o resumo aceita a ausência de cada campo', () {
      final none = decodeWealthSummary(null);
      expect((none.peak, none.drawdown, none.fromPeakPct), (null, null, null));
      expect(none.unavailable, isFalse);
      final half = decodeWealthSummary({
        'wealthPeak': {'date': '2026-01-05'},
        'maxDrawdown': {'pct': -3, 'peakDate': '2026-01-05'},
        'fromPeakPct': 'x',
      });
      expect((half.peak, half.drawdown, half.fromPeakPct), (null, null, null));
    });

    test('a queda guarda o tamanho, com ou sem sinal', () {
      for (final pct in [-9.1, 9.1]) {
        final all = decodeWealthSummary({
          'wealthPeak': {'date': '2026-01-05', 'balanceBrl': 500},
          'maxDrawdown': {
            'pct': pct,
            'peakDate': '2026-01-05',
            'troughDate': '2026-02-10',
            'estimated': true,
            'partial': true,
          },
          'fromPeakPct': -4.5,
          'wealthDailyUnavailable': true,
        });
        expect(
          all.peak,
          WealthPeak(date: DateTime(2026, 1, 5), balanceBrl: 500),
        );
        expect(
          all.drawdown,
          MaxDrawdown(
            pct: 9.1,
            peakDate: DateTime(2026, 1, 5),
            troughDate: DateTime(2026, 2, 10),
            estimated: true,
            partial: true,
          ),
        );
        expect(all.fromPeakPct, -4.5);
        expect(all.unavailable, isTrue);
      }
    });
  });

  group('repositório', () {
    setUpAll(() => SharedPreferences.setMockInitialValues({}));
    late _Server server;
    late PortfolioRepositoryImpl repo;
    final from = DateTime(2026, 1, 2), to = DateTime(2026, 4, 2);
    setUp(() {
      server = _Server();
      final dio = DioClientFactory.create()..httpClientAdapter = server;
      addTearDown(dio.close);
      repo = PortfolioRepositoryImpl(_Local(), PortfolioApiDataSourceImpl(dio));
    });

    test('pede só o período, para a conta autenticada', () async {
      server.body = {
        'revision': 7,
        'days': [
          {'date': '2026-01-02', 'balanceBrl': 10, 'netFlowBrl': 0},
        ],
      };
      final result = await repo.wealthDaily('a', from, to);
      expect((result as Success<WealthDailySeries>).data.revision, 7);
      final request = server.log.single;
      expect(request.path, '/api/v1/portfolio/wealth-daily');
      expect(request.queryParameters, {
        'from': '2026-01-02',
        'to': '2026-04-02',
      });
      expect(request.extra['expectedOwnerId'], 'a');
    });

    test('a API sem a rota equivale à carteira sem a série', () async {
      server.status = 404;
      final result = await repo.wealthDaily('a', from, to);
      expect((result as Success<WealthDailySeries>).data.unavailable, isTrue);
    });

    test('outra falha é erro', () async {
      server.status = 503;
      expect(
        await repo.wealthDaily('a', from, to),
        isA<Err<WealthDailySeries>>(),
      );
    });

    test('sem conta confirmada não consulta', () async {
      final result = await repo.wealthDaily('guest', from, to);
      expect((result as Err<WealthDailySeries>).failure, isA<AuthFailure>());
      expect(server.log, isEmpty);
    });

    test('cancelar interrompe a consulta', () async {
      server.hang = true;
      final signal = CancellationSignal();
      final pending = repo.wealthDaily('a', from, to, cancellation: signal);
      await pumpEventQueue();
      signal.cancel();
      final result = await pending;
      expect((result as Err<WealthDailySeries>).failure.code, 'cancelled');
    });

    test('a carteira leva os indicadores e a revisão da série', () async {
      server.body = {
        'ownerId': 'a',
        'assets': <Object?>[],
        'transactions': <Object?>[],
        'coverage': {
          'revision': 7,
          'targetRevision': 0,
          'complete': true,
          'rejected': 0,
          'status': 'current',
          'assetCount': 0,
          'transactionCount': 0,
          'projectionRevision': 7,
        },
        'consolidatedSummary': {
          'wealthPeak': {'date': '2026-01-05', 'balanceBrl': 500},
          'fromPeakPct': -4.5,
        },
      };
      final snapshot = await repo
          .watchPortfolio(ownerId: 'a', isAuthenticated: true)
          .first;
      expect(snapshot.wealthPeak!.balanceBrl, 500);
      expect(snapshot.fromPeakPct, -4.5);
      expect(snapshot.maxDrawdown, isNull);
      expect(snapshot.wealthDailyUnavailable, isFalse);
      expect(snapshot.wealthRevision, 7);
      expect(snapshot.copyWith().wealthPeak, snapshot.wealthPeak);
    });
  });
}
