import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/data/repositories/portfolio_exposure_repository_impl.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/usecases/load_portfolio_exposure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/json_adapter.dart';

/// Tudo fictício.
Map<String, Object?> _body() => {
  'asOf': '2026-12-30',
  'fetchedAt': '2026-12-30T12:00:00Z',
  'coveragePct': 82.5,
  'source': 'brapi',
  'reasons': ['holdings_partial'],
  'companies': [
    {
      'symbol': 'cnta3',
      'name': 'Companhia Fictícia',
      'weightPct': 12,
      'directPct': 0,
      'indirectPct': 12,
      'via': ['CNTE11'],
    },
    {
      'symbol': null,
      'name': 'Outra Fictícia',
      'weightPct': 3,
      'directPct': 3,
      'indirectPct': 0,
      'via': <String>[],
    },
  ],
  'sectors': [
    {'name': 'Energia', 'weightPct': 15},
  ],
  'countries': [
    {'name': 'Brasil', 'weightPct': 82.5},
  ],
  'funds': [
    {'symbol': 'CNTE11', 'referenceDate': '2026-11-30', 'covered': true},
    {'symbol': 'CNTX11', 'referenceDate': null, 'covered': false},
  ],
};

void main() {
  late JsonAdapter adapter;
  late LoadPortfolioExposure load;

  setUp(() {
    adapter = JsonAdapter()..body = _body();
    load = LoadPortfolioExposure(
      PortfolioExposureRepositoryImpl(
        Dio(BaseOptions(baseUrl: 'https://example.com'))
          ..httpClientAdapter = adapter,
      ),
    );
  });

  test('a exposição vem pronta da API, presa ao dono', () async {
    final data = (await load('dono')).dataOrNull!.dataOrNull!;
    final request = adapter.requests.single;
    expect(request.uri.path, '/api/v1/portfolio/exposure');
    expect(request.extra['expectedOwnerId'], 'dono');
    expect(data.asOf, DateTime(2026, 12, 30));
    expect(data.coveragePct, 82.5);
    expect(data.reasons, ['holdings_partial']);
    final (first, second) = (data.companies.first, data.companies.last);
    expect(
      (first.symbol, first.directPct, first.indirectPct),
      ('CNTA3', 0, 12),
    );
    expect(first.via, ['CNTE11']);
    expect(second.symbol, isNull);
    expect(data.sectors.single.weightPct, 15);
    expect(data.countries.single.name, 'Brasil');
    expect(data.funds.last.covered, isFalse);
    expect(data.funds.last.referenceDate, isNull);
  });

  test('carteira sem posição com preço não tem cobertura', () async {
    adapter.body = {
      ..._body(),
      'coveragePct': null,
      'companies': <Object?>[],
      'reasons': ['positions_unpriced'],
    };
    final data = (await load('dono')).dataOrNull!.dataOrNull!;
    expect(data.coveragePct, isNull);
    expect(data.companies, isEmpty);
  });

  test('404 é estado previsto; 503 e peso ausente são falha', () async {
    adapter
      ..status = 404
      ..body = {'reason': 'not_available', 'error': 'x'};
    expect((await load('dono')).dataOrNull!.gapOrNull, ReadingGap.notAvailable);
    adapter.status = 503;
    expect((await load('dono')).isErr, isTrue);
    adapter
      ..status = 200
      ..body = {
        ..._body(),
        'companies': [
          {'name': 'Sem peso', 'directPct': 1, 'indirectPct': 1},
        ],
      };
    expect((await load('dono')).failureOrNull!.code, 'exposure_invalid');
  });

  test('sem dono não há pedido, e o cancelamento chega ao pedido', () async {
    expect((await load(' ')).failureOrNull, isA<ValidationFailure>());
    expect(adapter.requests, isEmpty);
    adapter.hold = true;
    final read = CancellationSignal(), pending = load('dono', read: read);
    await pumpEventQueue();
    read.cancel();
    expect((await pending).isErr, isTrue);
    expect(adapter.cancelled, isTrue);
  });
}
