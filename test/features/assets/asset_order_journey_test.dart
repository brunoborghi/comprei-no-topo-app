import 'dart:convert';
import 'dart:io';

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/assets/application/prepare_asset_order.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/order_amounts.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_api_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_operations.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Market extends Fake implements MarketQuotesRepository {
  @override
  Future<Result<MarketQuotesBatchEntity>> fetchQuotes(
    List<String> tickers, {
    MarketRead? read,
  }) async => const Err(NetworkFailure(message: 'offline'));
  @override
  Future<Result<DynamicAssetProfileEntity>> fetchAssetProfile(
    String ticker, {
    MarketRead? read,
  }) async => const Err(NetworkFailure(message: 'offline'));
  @override
  Future<Result<CorporateEventsBatchEntity>> fetchCorporateEvents(
    List<String> tickers, {
    String range = '5y',
  }) async => Success(
    CorporateEventsBatchEntity(
      eventsByTicker: {for (final ticker in tickers) ticker: const []},
      tickersCount: tickers.length,
      totalEvents: 0,
      range: range,
      brapiTokenConfigured: false,
      fetchedAt: DateTime.utc(2026, 1, 5),
    ),
  );
}

// A daily reconciliation is a separate write with its own receipt.
class _AlreadyRefreshed implements PortfolioDailyAttempts {
  @override
  Future<bool> reserve(String owner, String day) async => false;
}

class _Local extends Fake implements PortfolioLocalDataSource {}

const owner = 'user@test.com';
PrepareAssetOrder order(
  TransactionType type,
  int revision, {
  bool usd = false,
}) {
  final buy = type == TransactionType.compra,
      sale = type == TransactionType.venda;
  final q = buy
          ? '10'
          : sale
          ? '2,5'
          : '',
      p = buy
          ? '10,125'
          : sale
          ? '12,346'
          : '';
  final currency = usd ? CurrencyCode.usd : CurrencyCode.brl;
  return PrepareAssetOrder(
    owner: owner,
    authenticated: true,
    revision: revision,
    date: buy
        ? '2026-01-02'
        : sale
        ? '2026-01-05'
        : '2026-01-03',
    ticker: usd
        ? 'SYN'
        : buy || sale
        ? 'syn3'
        : 'rdb-syn',
    name: '',
    type: type,
    assetClass: usd
        ? AssetClass.stocksEua
        : buy || sale
        ? AssetClass.acoesBr
        : AssetClass.rendaFixa,
    currency: currency,
    quantityText: q,
    priceText: p,
    totalText: usd
        ? '1.250,50'
        : buy || sale
        ? OrderAmounts.gross(q, p, currency)
        : '120,00',
    feesText: buy
        ? '0,75'
        : sale
        ? '0,125'
        : '2,50',
    notes: '',
    productId: null,
    category: '',
    institution: '',
    curveType: YieldCurveType.ipcaPlus,
    rateText: '',
  );
}

void main() {
  test('USD conserva preço nativo, taxas e total BRL da nota', () {
    final preview = order(TransactionType.venda, 18, usd: true);
    expect(preview.automaticTotal, isEmpty);
    final draft = preview.confirm(attemptId: 'usd', now: DateTime.utc(2026));
    expect(draft.currency, CurrencyCode.usd);
    expect(draft.unitPrice, 12.346);
    expect(draft.totalBrl, 1250.50);
    expect(draft.feesBrl, 0.12);
    expect(draft.expectedRevision, 18);
  });

  test(
    'uma leitura concorrente não altera a revisão de escrita no transporte',
    () async {
      SharedPreferences.setMockInitialValues({});
      final dio = Dio();
      addTearDown(dio.close);
      final operations = PortfolioOperations(dio);
      await operations.settle(
        owner,
        null,
        19,
        {},
        products: {},
        tickers: {},
        targetRevision: 2,
      );
      for (final action in ['add', 'delete']) {
        await expectLater(
          operations.write(
            owner,
            action,
            (_) => fail('Envio indevido'),
            expectedRevision: 18,
          ),
          throwsA(isA<StaleOrderRevision>()),
        );
      }
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    },
  );

  test('E07 · da prévia ao recibo .NET, conflito, vendas, retirada bruta e duas reversões', () async {
    SharedPreferences.setMockInitialValues({});
    const path = bool.fromEnvironment('ASSET_ORDER_REPLAY')
        ? 'build/e0710-orders.json'
        : 'test/fixtures/e07/orders.json';
    final trace = (jsonDecode(File(path).readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    // Steps 3 and 4 belong to the second device. Its deposit invalidates our revision.
    final steps = [
      for (var i = 0; i < trace.length; i++)
        if (i != 3 && i != 4) trace[i],
    ];
    final requests = <RequestOptions>[];
    final dio = Dio();
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          final step = steps[requests.length];
          requests.add(request);
          final data = Map<String, dynamic>.from(step['response'] as Map);
          if (data['receipt'] case final Map receipt) {
            // Only the per-run idempotency key changes, never the server transaction ID.
            data['receipt'] = {
              ...receipt,
              'operationId': request.headers['Idempotency-Key'],
            };
          }
          final response = Response<Map<String, dynamic>>(
            requestOptions: request,
            statusCode: step['status'] as int? ?? 200,
            data: data,
          );
          if (response.statusCode == 409) {
            handler.reject(
              DioException.badResponse(
                statusCode: 409,
                requestOptions: request,
                response: response,
              ),
            );
          } else {
            handler.resolve(response);
          }
        },
      ),
    );
    final repo = PortfolioRepositoryImpl(
      _Local(),
      PortfolioApiDataSourceImpl(dio),
    );
    const valuation = PortfolioValuationService();
    final bloc = PortfolioBloc(
      repo,
      _Market(),
      valuation,
      RecordTransactionUseCase(repo, valuation, const CustomCurveEngine()),
      SaveClassTargetsUseCase(repo),
      PortfolioCommandCoordinator(_AlreadyRefreshed()),
    );
    addTearDown(bloc.close);
    Future<PortfolioState> wait(bool Function(PortfolioState) match) => bloc
        .stream
        .firstWhere(match)
        .timeout(
          const Duration(seconds: 5),
          onTimeout: () => fail(
            'Pedidos ${requests.map((r) => '${r.method} ${r.path}').join(', ')}, revisão ${bloc.state.snapshot.revision}, leitura ${bloc.state.status}, ordem ${bloc.state.transactionStatus}, erro ${bloc.state.transactionError ?? bloc.state.errorMessage}',
          ),
        );
    Future<void> read(int rev) async {
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: owner,
          isAuthenticated: true,
        ),
      );
      await wait(
        (s) => !s.readInProgress && !s.readFailed && s.snapshot.revision == rev,
      );
    }

    Future<PortfolioState> submit(
      TransactionType type,
      int rev, {
      bool rejected = false,
    }) async {
      final preview = order(type, rev);
      final id = bloc.newAttemptId();
      final command = PortfolioTransactionRecorded(
        preview.confirm(attemptId: id, now: DateTime.utc(2026, 1, 6)),
      );
      bloc.add(command);
      bloc.add(command);
      final result = await wait(
        (s) =>
            s.transactionAttemptId == id &&
            s.transactionStatus ==
                (rejected
                    ? PortfolioTransactionStatus.rejected
                    : PortfolioTransactionStatus.confirmed),
      );
      if (!rejected) {
        expect(result.snapshot.revision, rev + 1);
        final tx = result.snapshot.transactions.singleWhere(
          (t) => t.id == result.undoTransactionId,
        );
        expect(tx.totalBrl, preview.total);
        expect(tx.feesBrl, preview.fees);
        expect(tx.quantity, preview.quantity);
        expect(tx.unitPrice, preview.price);
        expect(tx.currency, preview.currency);
        expect(tx.ownerId, owner);
        expect(tx.type, type);
      }
      return result;
    }

    Future<void> undo(String id, int revision) async {
      final event = PortfolioUndoLastTransactionRequested(transactionId: id);
      bloc.add(event);
      bloc.add(event);
      final result = await wait(
        (s) =>
            s.snapshot.revision == revision &&
            s.transactionStatus == PortfolioTransactionStatus.idle,
      );
      expect(result.snapshot.transactions.any((t) => t.id == id), isFalse);
      expect(result.undoTransactionId, isNull);
    }

    double principal(String symbol) => bloc.state.snapshot.assets
        .singleWhere((a) => a.ticker == symbol)
        .investedBrl;
    await read(17);
    final purchase = await submit(TransactionType.compra, 17);
    expect(principal('SYN3'), 102);
    final stale = await submit(TransactionType.venda, 18, rejected: true);
    expect(stale.readFailed, isTrue);
    expect(stale.snapshot.revision, 18);
    expect(stale.snapshot.transactions.single.id, purchase.undoTransactionId);
    await read(19);
    final before = requests.length;
    await submit(TransactionType.venda, 18, rejected: true);
    expect(requests, hasLength(before));
    final sold = await submit(TransactionType.venda, 19);
    expect(principal('SYN3'), 76.5);
    await undo(sold.undoTransactionId!, 21);
    expect(principal('SYN3'), 102);
    final again = await submit(TransactionType.venda, 21);
    expect(again.undoTransactionId, isNot(sold.undoTransactionId));
    final withdrawal = await submit(TransactionType.retirada, 22);
    expect(principal('RDB-SYN'), 80);
    await undo(withdrawal.undoTransactionId!, 24);
    expect(principal('RDB-SYN'), 200);
    expect(principal('SYN3'), 76.5);
    expect(
      bloc.state.snapshot.transactions.map((tx) => tx.id),
      unorderedEquals([
        purchase.undoTransactionId,
        trace[3]['response']['receipt']['transactionId'],
        again.undoTransactionId,
      ]),
    );
    expect(requests, hasLength(steps.length));
    final keys = <String>{};
    for (final (i, r) in requests.indexed) {
      final step = steps[i];
      expect(r.method, step['method']);
      expect(r.extra['expectedOwnerId'], owner);
      if (r.method == 'GET') {
        expect(r.path, '/api/v1/portfolio');
        continue;
      }
      expect(r.headers['X-Expected-Revision'], step['revision'].toString());
      expect(keys.add(r.headers['Idempotency-Key'] as String), isTrue);
      if (r.method == 'DELETE') {
        expect(r.path, '/api/v1/portfolio/transactions/${step["delete"]}');
      } else {
        expect(r.path, '/api/v1/portfolio/transactions');
        final expected = Map<String, dynamic>.from(step['request'] as Map);
        expected.removeWhere(
          (k, v) => v == null && !(r.data as Map).containsKey(k),
        );
        expect(r.data, expected);
      }
    }
  });
}
