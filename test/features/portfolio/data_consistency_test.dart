import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/fire_projection_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/fire_simulator_cubit.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Onda B — Consistência de Dados entre Telas', () {
    test(
      'Meta FIRE padrão é idêntica entre FireTargetDefaults e FireSimulatorCubit',
      () {
        final cubit = FireSimulatorCubit(const FireProjectionService());
        addTearDown(cubit.close);

        expect(
          cubit.state.targetMonthlyIncomeBrl,
          FireTargetDefaults.monthlyIncomeBrl,
        );
        expect(cubit.state.swrPct, FireTargetDefaults.swrPct);
        expect(
          cubit.state.projection.fireNumberBrl,
          FireTargetDefaults.targetPatrimonyBrl,
        );
      },
    );

    test(
      'RiskCerradoService calcula Beta/Vol/Sharpe determinísticos para fonte única',
      () {
        final now = DateTime(2026, 12, 19);
        final assets = [
          PortfolioAssetEntity(
            id: '1',
            ownerId: 'u1',
            ticker: 'ITUB4',
            name: 'Itaú',
            assetClass: AssetClass.acoesBr,
            sector: 'Bancos',
            currency: CurrencyCode.brl,
            quantity: 600,
            avgPrice: 31.2,
            currentPrice: 38.39,
            fxRate: 1,
            balanceBrl: 23034,
            investedBrl: 18720,
            createdAt: now,
            updatedAt: now,
          ),
          PortfolioAssetEntity(
            id: '2',
            ownerId: 'u1',
            ticker: 'HGLG11',
            name: 'CSHG Logística',
            assetClass: AssetClass.fiis,
            sector: 'Logística',
            currency: CurrencyCode.brl,
            quantity: 140,
            avgPrice: 158.0,
            currentPrice: 143.75,
            fxRate: 1,
            balanceBrl: 20125,
            investedBrl: 22120,
            createdAt: now,
            updatedAt: now,
          ),
        ];

        final r1 = const RiskCerradoService().compute(
          assets: assets,
          cerradoNotes: const {},
        );
        final r2 = const RiskCerradoService().compute(
          assets: assets,
          cerradoNotes: const {'ITUB4': 8, 'HGLG11': 6},
        );

        expect(r1.weightedBeta, equals(r2.weightedBeta));
        expect(r1.weightedVolatilityPct, equals(r2.weightedVolatilityPct));
        expect(r1.estimatedSharpe, equals(r2.estimatedSharpe));
      },
    );

    test(
      'GlobalIndexSpec usa IFIX.SA e LiveMarketState detecta troca de símbolo',
      () {
        final ifixSpec = GlobalIndexSpec.values
            .firstWhere((e) => e.shortLabel == 'IFIX');
        expect(ifixSpec.symbol, 'IFIX.SA');
        expect(ifixSpec.fallbackPrice, greaterThan(1000));

        final switchingState = LiveMarketState(
          status: LiveMarketStatus.loading,
          symbol: 'ITUB4',
          series: CandleSeriesEntity(
            symbol: 'PETR4',
            resolvedSymbol: 'PETR4.SA',
            name: 'Petrobras PN',
            range: '6mo',
            interval: '1d',
            isIntraday: false,
            currency: 'BRL',
            exchange: 'SAO',
            regularMarketPrice: 40.69,
            changePct: 4.74,
            bars: const [],
            fetchedAt: DateTime(2026, 12, 19),
          ),
        );
        expect(switchingState.isSymbolSwitching, isTrue);

        final loadedState = LiveMarketState(
          status: LiveMarketStatus.ready,
          symbol: 'ITUB4',
          series: CandleSeriesEntity(
            symbol: 'ITUB4',
            resolvedSymbol: 'ITUB4.SA',
            name: 'Itaú Unibanco PN',
            range: '6mo',
            interval: '1d',
            isIntraday: false,
            currency: 'BRL',
            exchange: 'SAO',
            regularMarketPrice: 38.39,
            changePct: -5.19,
            bars: const [],
            fetchedAt: DateTime(2026, 12, 19),
          ),
        );
        expect(loadedState.isSymbolSwitching, isFalse);
      },
    );
  });
}
