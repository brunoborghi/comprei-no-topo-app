import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/assets/domain/entities/reference_securities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/compare_securities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/load_explore_profiles.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screener_stub.dart';

class _Quotes extends Mock implements MarketQuotesRepository {}

class _Financials extends Mock implements MarketIntelligenceRepository {}

void main() {
  test(
    'o comparador aceita a origem brapi, sem refazer a conta dela',
    () async {
      registerFallbackValue(MarketRead());
      final quotes = _Quotes(), financials = _Financials();
      stubScreenerDown(financials);
      when(() => quotes.fetchAssetProfile(any(), read: any(named: 'read')))
          .thenAnswer((_) async => const Err(NetworkFailure()));
      const ratios = CvmRatiosEntity(
        roePct: 12,
        roicPct: 10,
        netMarginPct: 0,
        cagrRevenue5yPct: 5,
        reasons: {'netDebtToEbitda': 'missing_input'},
      );
      when(() => financials.getCvmFinancials(any(), read: any(named: 'read')))
          .thenAnswer(
            (_) async => const Success(
              CvmFinancialsEntity(
                ticker: 'CNTA3',
                companyName: '',
                source: 'brapi',
                updatedAt: '',
                ratios: ratios,
                incomes: [],
                balances: [],
                cashFlows: [],
                documents: [],
              ),
            ),
          );
      final result =
          await CompareSecurities(LoadExploreProfiles(quotes), financials)(
            MarketRead(),
            const [
              ScreenerSecurityEntity(
                ticker: 'CNTA3',
                name: 'Companhia Fictícia',
                assetClass: AssetClass.acoesBr,
                sector: '',
                price: 1,
                pl: 0,
                pvp: 0,
                dyPct: 0,
                roePct: 0,
              ),
            ],
          );
      expect(result.ratios['CNTA3'], ratios);
    },
  );
}
