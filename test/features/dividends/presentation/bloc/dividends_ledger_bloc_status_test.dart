import 'package:comprei_no_topo_app/features/dividends/domain/usecases/load_dividend_events.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockMarketQuotesRepository extends Mock
    implements MarketQuotesRepository {}

void main() {
  final now = DateTime.utc(2026, 12, 21);

  PortfolioAssetEntity petr4() => PortfolioAssetEntity(
    id: 'asset_PETR4',
    ownerId: 'uid-1',
    ticker: 'PETR4',
    name: 'Petrobras',
    assetClass: AssetClass.acoesBr,
    sector: 'Petróleo',
    currency: CurrencyCode.brl,
    quantity: 1000,
    avgPrice: 30,
    currentPrice: 32,
    fxRate: 1.0,
    investedBrl: 30000,
    balanceBrl: 32000,
    createdAt: now,
    updatedAt: now,
  );

  test('BFF A Receber entry stays A Receber in the ledger', () async {
    final bloc = DividendsLedgerBloc.withoutMarket(
      const DividendLedgerService(DividendsAnalyticsService()),
    );
    addTearDown(bloc.close);

    bloc.add(
      DividendPortfolioChanged(
        PortfolioSnapshot(
          assets: [petr4()],
          transactions: const [],
          dividendsSummary: const DividendsConsolidatedSummaryEntity(
            totalAllTimeBrl: 0,
            total12mBrl: 0,
            monthlyAverage12mBrl: 0,
            yoyGrowthPct: 0,
            projectedAnnualBrl: 0,
            monthlySeries: [],
            byTicker: [],
            entries: [
              ConsolidatedDividendEntryEntity(
                id: 'div_PETR4_2026-12-07_dividendo_1.2100',
                date: '2026-12-23',
                exDate: '2026-12-07',
                ticker: 'PETR4',
                assetClass: AssetClass.acoesBr,
                type: 'Dividendo',
                quantity: 1000,
                unitAmountNative: 1.21,
                currency: 'BRL',
                fxRate: 1,
                netTotalBrl: 1210,
                source: 'b3',
                label: 'Dividendo',
                status: 'A Receber',
              ),
            ],
            upcomingTotalBrl: 1210,
          ),
        ),
        ownerId: 'uid-1',
        authenticated: true,
        asOf: now,
      ),
    );
    await pumpEventQueue();

    final income = bloc.state.filteredTransactions
        .where((tx) => tx.type.isIncome)
        .toList();
    expect(income, hasLength(1));
    expect(income.first.ticker, 'PETR4');
    expect(income.first.status, 'A Receber');
    expect(income.first.totalBrl, closeTo(1210, 0.01));
  });

  test('fallback collapses two HGRU11 events of the same competence', () async {
    final quotesRepo = _MockMarketQuotesRepository();
    when(
      () => quotesRepo.fetchCorporateEvents(any(), range: any(named: 'range')),
    ).thenAnswer(
      (_) async => Success(
        CorporateEventsBatchEntity(
          eventsByTicker: {
            'HGRU11': const [
              CorporateEventEntity(
                id: 'hgru-b3',
                ticker: 'HGRU11',
                kind: CorporateEventKind.dividend,
                exDate: '2026-05-29',
                paymentDate: '2026-06-15',
                amountPerShare: 0.90,
                currency: 'BRL',
                source: 'b3',
                label: 'Rendimento',
              ),
              CorporateEventEntity(
                id: 'hgru-cvm',
                ticker: 'HGRU11',
                kind: CorporateEventKind.dividend,
                exDate: '2026-06-30',
                paymentDate: '2026-06-15',
                amountPerShare: 0.90,
                currency: 'BRL',
                source: 'cvm',
                label: 'Rendimento FII (CVM)',
              ),
            ],
          },
          tickersCount: 1,
          totalEvents: 2,
          range: '5y',
          brapiTokenConfigured: true,
          fetchedAt: now,
        ),
      ),
    );

    final bloc = DividendsLedgerBloc(
      const DividendLedgerService(DividendsAnalyticsService()),
      LoadDividendEvents(quotesRepo),
    );
    addTearDown(bloc.close);

    bloc.add(
      DividendPortfolioChanged(
        PortfolioSnapshot(
          assets: [
            PortfolioAssetEntity(
              id: 'asset_HGRU11',
              ownerId: 'uid-1',
              ticker: 'HGRU11',
              name: 'CSHG Renda Urbana',
              assetClass: AssetClass.fiis,
              sector: 'FII',
              currency: CurrencyCode.brl,
              quantity: 401,
              avgPrice: 120,
              currentPrice: 111,
              fxRate: 1.0,
              investedBrl: 48120,
              balanceBrl: 44511,
              createdAt: now,
              updatedAt: now,
            ),
          ],
          transactions: [
            PortfolioTransactionEntity(
              id: 'buy-hgru',
              ownerId: 'uid-1',
              date: '2026-01-10',
              group: TransactionGroup.negociacao,
              type: TransactionType.compra,
              ticker: 'HGRU11',
              assetClass: AssetClass.fiis,
              quantity: 401,
              unitPrice: 120,
              totalBrl: 48120,
              feesBrl: 0,
              status: 'Confirmado',
              notes: '',
              createdAt: now,
              updatedAt: now,
            ),
          ],
        ),
        ownerId: 'uid-1',
        authenticated: true,
        asOf: now,
      ),
    );
    await pumpEventQueue();

    final income = bloc.state.filteredTransactions
        .where((tx) => tx.type.isIncome && tx.ticker == 'HGRU11')
        .toList();
    expect(income, hasLength(1));
    expect(income.first.unitPrice, closeTo(0.90, 0.0001));
    expect(income.first.totalBrl, closeTo(360.90, 0.01));
    expect(income.first.status, 'Pago');
  });

  test('fallback marks a future payment as A Receber', () async {
    final quotesRepo = _MockMarketQuotesRepository();
    when(
      () => quotesRepo.fetchCorporateEvents(any(), range: any(named: 'range')),
    ).thenAnswer(
      (_) async => Success(
        CorporateEventsBatchEntity(
          eventsByTicker: {
            'PETR4': const [
              CorporateEventEntity(
                id: 'petr4-dec',
                ticker: 'PETR4',
                kind: CorporateEventKind.dividend,
                exDate: '2026-12-07',
                paymentDate: '2026-12-23',
                amountPerShare: 1.21,
                currency: 'BRL',
                source: 'b3',
                label: 'Dividendo',
              ),
            ],
          },
          tickersCount: 1,
          totalEvents: 1,
          range: '5y',
          brapiTokenConfigured: true,
          fetchedAt: now,
        ),
      ),
    );

    final bloc = DividendsLedgerBloc(
      const DividendLedgerService(DividendsAnalyticsService()),
      LoadDividendEvents(quotesRepo),
    );
    addTearDown(bloc.close);

    bloc.add(
      DividendPortfolioChanged(
        PortfolioSnapshot(
          assets: [petr4()],
          transactions: [
            PortfolioTransactionEntity(
              id: 'buy-petr4',
              ownerId: 'uid-1',
              date: '2026-01-05',
              group: TransactionGroup.negociacao,
              type: TransactionType.compra,
              ticker: 'PETR4',
              assetClass: AssetClass.acoesBr,
              quantity: 1000,
              unitPrice: 30,
              totalBrl: 30000,
              feesBrl: 0,
              status: 'Confirmado',
              notes: '',
              createdAt: now,
              updatedAt: now,
            ),
          ],
        ),
        ownerId: 'uid-1',
        authenticated: true,
        asOf: now,
      ),
    );
    await pumpEventQueue();

    final income = bloc.state.filteredTransactions
        .where((tx) => tx.type.isIncome && tx.ticker == 'PETR4')
        .toList();
    expect(income, hasLength(1));
    expect(income.first.status, 'A Receber');
  });
}
