import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/usecases/load_dividend_events.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/income_report.dart';
import 'package:flutter_test/flutter_test.dart';

final day = DateTime.utc(2026, 1, 10);
PortfolioTransactionEntity buy(
  String owner,
  String ticker, [
  double qty = 10,
]) => PortfolioTransactionEntity(
  id: 'buy-$ticker',
  ownerId: owner,
  date: '2026-01-02',
  group: TransactionGroup.negociacao,
  type: TransactionType.compra,
  ticker: ticker,
  assetClass: AssetClass.acoesBr,
  quantity: qty,
  totalBrl: qty * 10,
  feesBrl: 0,
  status: 'Confirmado',
  notes: '',
  createdAt: day,
  updatedAt: day,
);

class _Market extends Fake implements MarketQuotesRepository {
  final calls = <List<String>>[];
  final pending = <Completer<Result<CorporateEventsBatchEntity>>>[];
  @override
  Future<Result<CorporateEventsBatchEntity>> fetchCorporateEvents(
    List<String> tickers, {
    String range = '5y',
  }) {
    expect(range, '5y');
    calls.add(tickers);
    final c = Completer<Result<CorporateEventsBatchEntity>>();
    pending.add(c);
    return c.future;
  }

  void reply(
    int index, {
    String? ticker,
    double amount = 1,
    bool empty = false,
  }) {
    final key = calls[index].first;
    pending[index].complete(
      Success(
        CorporateEventsBatchEntity(
          eventsByTicker: {
            if (!empty)
              key: [
                CorporateEventEntity(
                  id: 'event-$key',
                  ticker: ticker ?? key,
                  kind: CorporateEventKind.dividend,
                  exDate: '2026-01-05',
                  paymentDate: '2026-01-11',
                  currency: 'BRL',
                  label: 'Dividendo',
                  source: 'b3',
                  amountPerShare: amount,
                ),
              ],
          },
          tickersCount: calls[index].length,
          totalEvents: empty ? 0 : 1,
          range: '5y',
          brapiTokenConfigured: false,
          fetchedAt: day,
        ),
      ),
    );
  }
}

void main() {
  late _Market market;
  late DividendsLedgerBloc bloc;
  setUp(() {
    market = _Market();
    bloc = DividendsLedgerBloc(
      const DividendLedgerService(DividendsAnalyticsService()),
      LoadDividendEvents(market),
    );
    addTearDown(bloc.close);
  });
  Future<void> sync(String owner, {DateTime? at, double qty = 10}) async {
    bloc.add(
      DividendPortfolioChanged(
        PortfolioSnapshot(
          revision: at == null ? 7 : 8,
          transactions: [buy(owner, 'ABC3', qty)],
        ),
        ownerId: owner,
        authenticated: true,
        asOf: at ?? day,
      ),
    );
    await pumpEventQueue();
  }

  test('mesmos ativos em outra conta não recebem a resposta antiga', () async {
    await sync('A');
    await sync('B', qty: 20);
    market.reply(0, amount: 9);
    await pumpEventQueue();
    expect(
      bloc.state.filteredTransactions.where((t) => t.type.isIncome),
      isEmpty,
    );
    expect(market.calls, hasLength(2));
    market.reply(1);
    await pumpEventQueue();
    final income = bloc.state.filteredTransactions.singleWhere(
      (t) => t.type.isIncome,
    );
    expect(income.ownerId, 'B');
    expect(income.totalBrl, 20);
  });
  test(
    'mesmos ativos usam data e quantidade da revisão mais recente',
    () async {
      await sync('A');
      await sync('A', at: DateTime.utc(2026, 1, 12), qty: 7);
      expect(market.calls, hasLength(1));
      market.reply(0);
      await pumpEventQueue();
      expect(
        bloc.state.filteredTransactions
            .singleWhere((t) => t.type.isIncome)
            .totalBrl,
        7,
      );
      expect(bloc.state.summary!.announcedYearBrl, 0);
      expect(bloc.state.summary!.monthlyComparison.first.currentYearBrl, 7);
    },
  );
  test('evento com ticker divergente não gera renda', () async {
    await sync('A');
    market.reply(0, ticker: 'XYZ3');
    await pumpEventQueue();
    expect(
      bloc.state.filteredTransactions.where((t) => t.type.isIncome),
      isEmpty,
    );
  });

  test(
    'A → B → A invalida as duas respostas anteriores, inclusive erro',
    () async {
      await sync('A');
      await sync('B');
      await sync('A', qty: 4);
      expect(market.calls, hasLength(3));
      market.reply(2);
      await pumpEventQueue();
      final latest = bloc.state;
      market.pending[0].completeError(Exception('offline'));
      market.reply(1, amount: 50);
      await pumpEventQueue();
      expect(bloc.state, same(latest));
      expect(bloc.state.report!.ledger.last.totalBrl, 4);
      expect(bloc.state.eventsFailure, isNull);
    },
  );

  test(
    'consolidado vazio com livro interrompe lotes sem apagar o aviso parcial',
    () async {
      final txs = [for (var i = 0; i < 20; i++) buy('A', 'ABC$i')];
      bloc.add(
        DividendPortfolioChanged(
          PortfolioSnapshot(transactions: txs),
          ownerId: 'A',
          authenticated: true,
          asOf: day,
        ),
      );
      await pumpEventQueue();
      final summary = DividendsConsolidatedSummaryEntity(
        totalAllTimeBrl: 0,
        total12mBrl: 0,
        monthlyAverage12mBrl: 0,
        yoyGrowthPct: 0,
        projectedAnnualBrl: 0,
        monthlySeries: const [],
        byTicker: const [],
        entries: const [],
        incomeBook: IncomeBook(complete: false),
      );
      bloc.add(
        DividendPortfolioChanged(
          PortfolioSnapshot(
            revision: 9,
            transactions: txs,
            dividendsSummary: summary,
          ),
          ownerId: 'A',
          authenticated: true,
          asOf: day,
        ),
      );
      await pumpEventQueue();
      market.reply(0);
      bloc.add(const DividendEventsRetried());
      await pumpEventQueue();
      expect(market.calls, hasLength(1));
      expect(bloc.state.report!.ledger, txs);
      expect(bloc.state.report!.revision, 9);
      expect(bloc.state.coverage, DividendCoverage.partial);
      expect(bloc.state.isLoadingEvents, isFalse);
    },
  );
  test(
    'erro parcial, filtros durante a consulta, nova tentativa e lote vazio',
    () async {
      final txs = [for (var i = 0; i < 13; i++) buy('A', 'ABC$i')];
      bloc.add(
        DividendPortfolioChanged(
          PortfolioSnapshot(transactions: txs),
          ownerId: 'A',
          authenticated: true,
          asOf: day,
        ),
      );
      await pumpEventQueue();
      bloc
        ..add(const DividendGroupChanged(TransactionGroup.renda))
        ..add(const DividendSearchChanged('ABC0'))
        ..add(const DividendYearsChanged(2026, 2024));
      market.reply(0);
      await pumpEventQueue();
      market.pending[1].completeError(Exception('offline'));
      await pumpEventQueue();
      expect(bloc.state.isLoadingEvents, isFalse);
      expect(bloc.state.coverage, DividendCoverage.partial);
      expect(bloc.state.eventsFailure, isNotNull);
      expect(bloc.state.filteredTransactions.single.ticker, 'ABC0');
      expect(bloc.state.summary!.compareYear, 2024);
      bloc
        ..add(const DividendEventsRetried())
        ..add(const DividendEventsRetried());
      await pumpEventQueue();
      expect(market.calls, hasLength(3));
      expect(bloc.state.coverage, DividendCoverage.partial);
      market.reply(2, empty: true);
      await pumpEventQueue();
      market.reply(3);
      await pumpEventQueue();
      expect(market.calls.map((t) => t.length), [12, 1, 12, 1]);
      expect(bloc.state.eventsFailure, isNull);
      expect(bloc.state.coverage, DividendCoverage.unconfirmed);
      expect(bloc.state.filteredTransactions, isEmpty);
      expect(bloc.state.report!.ledger.last.ticker, market.calls.last.first);
      expect(bloc.state.summary!.compareYear, 2024);
    },
  );
  test(
    'sair da conta limpa filtros e dados, mesmo com os mesmos tickers',
    () async {
      await sync('A');
      market.reply(0);
      bloc.add(const DividendSearchChanged('ABC'));
      await pumpEventQueue();
      bloc.add(
        DividendPortfolioChanged(
          PortfolioSnapshot(transactions: [buy('A', 'ABC3')]),
          ownerId: 'A',
          authenticated: false,
          asOf: day,
        ),
      );
      await pumpEventQueue();
      expect(bloc.state.searchQuery, isEmpty);
      expect(bloc.state.report!.ledger, hasLength(1));
      expect(market.calls, hasLength(2));
      market.reply(1, empty: true);
      await pumpEventQueue();
    },
  );
  test(
    'no máximo 60 símbolos em lotes de 12 e fechamento sem outra carga',
    () async {
      bloc.add(
        DividendPortfolioChanged(
          PortfolioSnapshot(
            transactions: [for (var i = 0; i < 64; i++) buy('A', 'XYZ$i')],
          ),
          ownerId: 'A',
          authenticated: true,
          asOf: day,
        ),
      );
      await pumpEventQueue();
      for (var i = 0; i < 5; i++) {
        market.reply(i, empty: true);
        await pumpEventQueue();
      }
      expect(market.calls.map((l) => l.length), [12, 12, 12, 12, 12]);
      expect(market.calls.expand((l) => l).toSet(), hasLength(60));
      bloc.add(const DividendEventsRetried());
      await pumpEventQueue();
      await bloc.close();
      market.reply(5);
      await pumpEventQueue();
      expect(market.calls, hasLength(6));
    },
  );
}
