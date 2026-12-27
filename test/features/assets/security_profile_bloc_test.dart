import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/load_security_profile.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/security_profile_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_test/flutter_test.dart';

final stamp = DateTime.utc(2026, 1, 5);
const compute = ComputeValuationUseCase(SecurityValuationService());
PortfolioAssetEntity asset(String ticker, {double price = 20}) =>
    PortfolioAssetEntity(
      id: ticker,
      ownerId: 'A',
      ticker: ticker,
      name: ticker,
      assetClass: AssetClass.acoesBr,
      sector: 'Geral',
      currency: CurrencyCode.brl,
      quantity: 1,
      avgPrice: 18,
      currentPrice: price,
      fxRate: 1,
      balanceBrl: price,
      investedBrl: 18,
      createdAt: stamp,
      updatedAt: stamp,
    );

DynamicAssetProfileEntity profile(
  String ticker, {
  double dy = 7,
  bool available = true,
}) => DynamicAssetProfileEntity(
  ticker: ticker,
  name: ticker,
  assetClass: 'Ações BR',
  sector: 'Geral',
  exchange: 'B3',
  currency: 'BRL',
  price: 12.3456,
  priceAvailable: available,
  sparkline: const [],
  annualDps5y: const [0, 1.23456, -1, 2.34567, double.nan],
  fundamentals: const AssetFundamentalsEntity(lpa: 2, vpa: 10),
  events: const [],
  source: 'teste',
  brapiEnhanced: false,
  fetchedAt: stamp,
  dy12m: dy,
);

class _Market extends Fake implements MarketQuotesRepository {
  final pending = <Completer<Result<DynamicAssetProfileEntity>>>[];
  @override
  Future<Result<DynamicAssetProfileEntity>> fetchAssetProfile(
    String ticker, {
    MarketRead? read,
  }) {
    final next = Completer<Result<DynamicAssetProfileEntity>>();
    pending.add(next);
    return next.future;
  }
}

void main() {
  test('DPA só considera positivos finitos e o cálculo não arredonda antes da apresentação', () {
    final result = compute.assess(asset('ABC3'), profile('ABC3'), 6);
    expect(result.avgDps5y, closeTo(1.790115, 1e-10));
    expect(result.valuation!.bazinPrice, closeTo(29.83525, 1e-9));
    expect(result.price, 20);
    expect(result.pvp, 2);
    expect(result.checklist!.score, 96);
    expect(
      compute.assess(asset('ABC3', price: 0), profile('ABC3'), 6).price,
      12.3456,
    );
    expect(
      compute
          .assess(asset('ABC3', price: 0), profile('ABC3', available: false), 6)
          .valuation,
      isNull,
    );
    expect(
      compute.assess(asset('ABC3'), null, 6).valuation?.bazinPrice,
      isNull,
    );
  });

  test('A → B → A ignora respostas antigas e usa a última cotação e DY sem outra consulta', () async {
    final market = _Market();
    final bloc = SecurityProfileBloc(
      asset('AAA3'),
      compute,
      LoadSecurityProfile(market),
    );
    addTearDown(bloc.close);
    await pumpEventQueue();
    bloc.add(ProfileRequested(asset('BBB3')));
    await pumpEventQueue();
    bloc.add(ProfileRequested(asset('AAA3')));
    await pumpEventQueue();
    bloc.add(PositionUpdated(asset('AAA3', price: 31.1234)));
    bloc.add(const DesiredYieldChanged(8));
    await pumpEventQueue();
    expect(market.pending, hasLength(3));
    market.pending[2].complete(Success(profile('AAA3')));
    await pumpEventQueue();
    market.pending[0].complete(Success(profile('AAA3', dy: 11)));
    market.pending[1].complete(Success(profile('BBB3')));
    await pumpEventQueue();
    expect(bloc.state.loading, isFalse);
    expect(bloc.state.profile!.ticker, 'AAA3');
    expect(bloc.state.assessment.dy, 7);
    expect(bloc.state.assessment.price, 31.1234);
    expect(
      bloc.state.assessment.valuation!.bazinPrice,
      closeTo(1.790115 / .08, 1e-9),
    );
    expect(market.pending, hasLength(3));
  });

  test('perfil trocado ou indisponível não alimenta outra avaliação', () async {
    final market = _Market();
    final bloc = SecurityProfileBloc(
      asset('AAA3'),
      compute,
      LoadSecurityProfile(market),
    );
    addTearDown(bloc.close);
    await pumpEventQueue();
    market.pending.single.complete(Success(profile('BBB3')));
    await pumpEventQueue();
    expect(bloc.state.failure, isNotNull);
    expect(bloc.state.profile, isNull);
    bloc.add(ProfileRequested(asset('AAA3')));
    await pumpEventQueue();
    market.pending.last.completeError(Exception('offline'));
    await pumpEventQueue();
    expect(bloc.state.loading, isFalse);
    expect(bloc.state.failure, isNotNull);
    expect(bloc.state.assessment.avgDps5y, isNull);
  });
}
