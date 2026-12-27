import 'package:comprei_no_topo_app/features/dividends/domain/usecases/load_dividend_events.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockMarketQuotesRepository extends Mock
    implements MarketQuotesRepository {}

PortfolioTransactionEntity _tx({
  required String id,
  required String date,
  required String ticker,
  required TransactionType type,
  required double quantity,
  double totalBrl = 1000,
  double? eventFactor,
}) {
  final now = DateTime.utc(2026, 1, 1);
  return PortfolioTransactionEntity(
    id: id,
    ownerId: 'uid-1',
    date: date,
    group: type.defaultGroup,
    type: type,
    ticker: ticker,
    assetClass: AssetClass.acoesBr,
    quantity: quantity,
    unitPrice: quantity > 0 ? totalBrl / quantity : 0,
    totalBrl: totalBrl,
    feesBrl: 0,
    status: 'Confirmado',
    notes: '',
    eventFactor: eventFactor,
    createdAt: now,
    updatedAt: now,
  );
}

PortfolioAssetEntity _asset(String ticker, AssetClass cls) {
  final now = DateTime.utc(2026, 1, 1);
  return PortfolioAssetEntity(
    id: ticker,
    ownerId: 'uid-1',
    ticker: ticker,
    name: ticker,
    assetClass: cls,
    sector: 'Outros',
    currency: cls == AssetClass.stocksEua ? CurrencyCode.usd : CurrencyCode.brl,
    quantity: 100,
    avgPrice: 10,
    currentPrice: 10,
    fxRate: 1.0,
    balanceBrl: 1000,
    investedBrl: 1000,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  const analytics = DividendsAnalyticsService();

  group('DividendsAnalyticsService.quantityHeldOnDate', () {
    test('computes exact historical quantity on exDate across buys, splits and sells', () {
      final txs = [
        _tx(
          id: '1',
          date: '2025-03-01',
          ticker: 'ITUB4',
          type: TransactionType.compra,
          quantity: 100,
        ),
        _tx(
          id: '2',
          date: '2025-06-01',
          ticker: 'ITUB4',
          type: TransactionType.desdobramento,
          quantity: 100,
          totalBrl: 0,
          eventFactor: 2.0,
        ),
        _tx(
          id: '3',
          date: '2025-08-01',
          ticker: 'ITUB4',
          type: TransactionType.venda,
          quantity: 50,
        ),
      ];

      expect(
        analytics.quantityHeldOnDate(
          transactions: txs,
          ticker: 'ITUB4',
          exDate: '2025-02-01',
        ),
        0.0,
      );
      expect(
        analytics.quantityHeldOnDate(
          transactions: txs,
          ticker: 'ITUB4',
          exDate: '2025-05-01',
        ),
        100.0,
      );
      expect(
        analytics.quantityHeldOnDate(
          transactions: txs,
          ticker: 'ITUB4',
          exDate: '2025-07-01',
        ),
        200.0,
      );
      expect(
        analytics.quantityHeldOnDate(
          transactions: txs,
          ticker: 'ITUB4',
          exDate: '2025-10-01',
        ),
        150.0,
      );
    });
  });

  group('DividendsLedgerBloc chunked fetch & data-com valuation', () {
    test('filters non-listed assets, chunks 15 listed tickers into 12+3 and uses data-com qty', () async {
      final quotesRepo = _MockMarketQuotesRepository();
      final fetchedChunks = <List<String>>[];

      when(
        () =>
            quotesRepo.fetchCorporateEvents(any(), range: any(named: 'range')),
      ).thenAnswer((inv) async {
        final chunk = List<String>.from(inv.positionalArguments[0] as List);
        fetchedChunks.add(chunk);
        return Success(
          CorporateEventsBatchEntity(
            eventsByTicker: {
              if (chunk.contains('ITUB4'))
                'ITUB4': const [
                  CorporateEventEntity(
                    id: 'ev-before',
                    ticker: 'ITUB4',
                    kind: CorporateEventKind.dividend,
                    exDate: '2025-02-01',
                    paymentDate: '2025-02-15',
                    amountPerShare: 0.50,
                    currency: 'BRL',
                    source: 'yahoo',
                    label: 'Dividendo',
                  ),
                  CorporateEventEntity(
                    id: 'ev-after',
                    ticker: 'ITUB4',
                    kind: CorporateEventKind.dividend,
                    exDate: '2025-05-01',
                    paymentDate: '2025-05-15',
                    amountPerShare: 0.50,
                    currency: 'BRL',
                    source: 'yahoo',
                    label: 'Dividendo',
                  ),
                ],
            },
            tickersCount: chunk.length,
            totalEvents: chunk.contains('ITUB4') ? 2 : 0,
            range: '5y',
            brapiTokenConfigured: true,
            fetchedAt: DateTime.utc(2026, 1, 1),
          ),
        );
      });

      final listed = List.generate(
        14,
        (i) =>
            _asset('STK${i.toString().padLeft(2, '0')}3', AssetClass.acoesBr),
      );
      final assets = [
        _asset('ITUB4', AssetClass.acoesBr),
        ...listed,
        _asset('RDB-NU-CLT', AssetClass.rendaFixa),
        _asset('PREV-IFM-B3', AssetClass.previdenciaOutros),
        _asset('TESOURO-IPCA45', AssetClass.tesouro),
      ];
      final txs = [
        _tx(
          id: 't1',
          date: '2025-03-01',
          ticker: 'ITUB4',
          type: TransactionType.compra,
          quantity: 100,
        ),
        _tx(
          id: 't2',
          date: '2025-08-01',
          ticker: 'ITUB4',
          type: TransactionType.compra,
          quantity: 50,
        ),
      ];

      final bloc = DividendsLedgerBloc(
        DividendLedgerService(analytics),
        LoadDividendEvents(quotesRepo),
      );
      bloc.add(
        DividendPortfolioChanged(
          PortfolioSnapshot(assets: assets, transactions: txs),
          ownerId: 'uid-1',
          authenticated: true,
        ),
      );
      await pumpEventQueue();

      expect(fetchedChunks, hasLength(2));
      expect(fetchedChunks[0], hasLength(12));
      expect(fetchedChunks[1], hasLength(3));
      final allFetched = fetchedChunks.expand((c) => c).toSet();
      expect(allFetched, isNot(contains('RDB-NU-CLT')));
      expect(allFetched, isNot(contains('PREV-IFM-B3')));
      expect(allFetched, isNot(contains('TESOURO-IPCA45')));

      // Only the 2025-05-01 dividend is eligible, with qty = 100 (not 150) => R$ 50,00
      final incomeTxs = bloc.state.filteredTransactions
          .where((t) => t.type.isIncome)
          .toList();
      expect(incomeTxs, hasLength(1));
      expect(incomeTxs.first.quantity, 100.0);
      expect(incomeTxs.first.totalBrl, closeTo(50.0, 0.01));

      await bloc.close();
    });
  });

  group('Admin menu RBAC visibility (AppDestination)', () {
    test('hides Administração from non-admin users and exposes it only for isAdmin', () {
      expect(
        AppDestination.byGroup(AppNavGroup.administracao, includeAdmin: false),
        isEmpty,
      );
      expect(
        AppDestination.byGroup(AppNavGroup.administracao, includeAdmin: true),
        [AppDestination.administracao],
      );
      expect(
        AppDestination.mobileOverflowFor(isAdmin: false),
        isNot(contains(AppDestination.administracao)),
      );
      expect(
        AppDestination.mobileOverflowFor(isAdmin: true),
        contains(AppDestination.administracao),
      );
    });
  });
}
