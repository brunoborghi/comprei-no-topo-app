import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPortfolioRepository extends Mock implements PortfolioRepository {}

class _MockMarketQuotesRepository extends Mock
    implements MarketQuotesRepository {}

class _MockRecordTransactionUseCase extends Mock
    implements RecordTransactionUseCase {}

class _MockSaveClassTargetsUseCase extends Mock
    implements SaveClassTargetsUseCase {}

PortfolioAssetEntity _asset({
  required String ticker,
  required AssetClass assetClass,
  required double quantity,
  required double avgPrice,
  required double investedBrl,
  CurrencyCode currency = CurrencyCode.brl,
}) {
  final now = DateTime.utc(2026, 12, 20);
  return PortfolioAssetEntity(
    id: ticker,
    ownerId: 'uid-1',
    ticker: ticker,
    name: ticker,
    assetClass: assetClass,
    sector: 'Outros',
    currency: currency,
    quantity: quantity,
    avgPrice: avgPrice,
    currentPrice: avgPrice,
    fxRate: 1.0,
    balanceBrl: investedBrl,
    investedBrl: investedBrl,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  const valuation = PortfolioValuationService();

  group('AssetClass BDRs & Cripto separation', () {
    test('maps BDRs and Cripto to dedicated classes distinct from Ações BR and Outros', () {
      expect(AssetClass.fromContract('BDRs'), AssetClass.bdrs);
      expect(AssetClass.fromContract('BDR'), AssetClass.bdrs);
      expect(AssetClass.fromContract('Cripto'), AssetClass.cripto);
      expect(AssetClass.fromContract('Crypto'), AssetClass.cripto);
      expect(AssetClass.fromContract('Outros'), AssetClass.previdenciaOutros);
    });
  });

  group('PortfolioValuationService Cripto USD->BRL conversion', () {
    test('converts BTC quote in USD to BRL via usdBrlRate and computes real return', () {
      final btc = _asset(
        ticker: 'BTC',
        assetClass: AssetClass.cripto,
        quantity: 0.00028692,
        avgPrice: 352397.87,
        investedBrl: 101.11,
      );

      final updated = valuation.applyLiveQuotes(
        assets: [btc],
        quotes: const {
          'BTC': QuoteUpdateInput(
            price: 50000.0,
            changePct: -2.0,
            currency: 'USD',
          ),
        },
        usdBrlRate: 5.50,
      );

      final res = updated.single;
      expect(res.currentPrice, closeTo(275000.0, 0.01));
      expect(res.balanceBrl, closeTo(78.90, 0.05));
      expect(res.personalReturnPct, closeTo(-21.96, 0.1));
    });
  });

  group('PortfolioBloc auto-fetches live quotes on subscription', () {
    test('automatically fetches quotes for listed BDR/Cripto/Stocks and skips RDB/PREV', () async {
      final repo = _MockPortfolioRepository();
      final quotes = _MockMarketQuotesRepository();
      final recordUc = _MockRecordTransactionUseCase();
      final targetsUc = _MockSaveClassTargetsUseCase();

      final snapshot = PortfolioSnapshot(
        assets: [
          _asset(
            ticker: 'B3SA3',
            assetClass: AssetClass.acoesBr,
            quantity: 100,
            avgPrice: 10,
            investedBrl: 1000,
          ),
          _asset(
            ticker: 'ROXO34',
            assetClass: AssetClass.bdrs,
            quantity: 1,
            avgPrice: 6.10,
            investedBrl: 6.10,
          ),
          _asset(
            ticker: 'BTC',
            assetClass: AssetClass.cripto,
            quantity: 0.00028692,
            avgPrice: 352397.87,
            investedBrl: 101.11,
          ),
          _asset(
            ticker: 'RDB-NU-CLT',
            assetClass: AssetClass.rendaFixa,
            quantity: 1000,
            avgPrice: 1,
            investedBrl: 1000,
          ),
          _asset(
            ticker: 'PREV-IFM-B3',
            assetClass: AssetClass.previdenciaOutros,
            quantity: 76,
            avgPrice: 829,
            investedBrl: 63007.54,
          ),
        ],
      );

      when(
        () => repo.watchPortfolio(
          ownerId: any(named: 'ownerId'),
          isAuthenticated: any(named: 'isAuthenticated'),
        ),
      ).thenAnswer((_) => Stream.value(snapshot));

      final requested = <String>[];
      when(() => quotes.fetchQuotes(any())).thenAnswer((inv) async {
        final tickers = List<String>.from(inv.positionalArguments[0] as List);
        requested.addAll(tickers);
        return Success(
          MarketQuotesBatchEntity(
            quotes: {
              'B3SA3': LiveQuoteEntity(
                clock: const {'operational': true},
                ticker: 'B3SA3',
                price: 12.50,
                changePct: 1.8,
                currency: 'BRL',
                source: 'yahoo',
                updatedAt: DateTime.utc(2026, 12, 20),
              ),
              'ROXO34': LiveQuoteEntity(
                clock: const {'operational': true},
                ticker: 'ROXO34',
                price: 12.22,
                changePct: 2.1,
                currency: 'BRL',
                source: 'yahoo',
                updatedAt: DateTime.utc(2026, 12, 20),
              ),
            },
            liveCount: 2,
            requestedCount: tickers.length,
            fetchedAt: DateTime.utc(2026, 12, 20),
          ),
        );
      });

      final bloc = PortfolioBloc(
        repo,
        quotes,
        valuation,
        recordUc,
        targetsUc,
        PortfolioCommandCoordinator(),
      );
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'uid-1',
          isAuthenticated: true,
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(
        requested,
        containsAll(['B3SA3', 'ROXO34', 'BTC', 'USDBRL=X', 'IFIX.SA']),
      );
      expect(requested, isNot(contains('RDB-NU-CLT')));
      expect(requested, isNot(contains('PREV-IFM-B3')));

      final b3 = bloc.state.snapshot.assets.firstWhere(
        (a) => a.ticker == 'B3SA3',
      );
      expect(b3.currentPrice, 12.50);
      expect(b3.personalReturnPct, closeTo(25.0, 0.01));

      await bloc.close();
    });
  });
}
