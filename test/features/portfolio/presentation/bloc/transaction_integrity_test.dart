import 'dart:async';

import 'package:comprei_no_topo_app/features/portfolio/application/transaction_draft.dart';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repo extends Mock implements PortfolioRepository {}

class _Market extends Mock implements MarketQuotesRepository {}

final _date = DateTime.utc(2026, 12, 23);

PortfolioTransactionEntity tx(String id, {String owner = 'account-a'}) =>
    PortfolioTransactionEntity(
      id: id,
      ownerId: owner,
      date: '2026-12-23',
      group: TransactionGroup.negociacao,
      type: TransactionType.compra,
      ticker: 'TESTE3',
      assetClass: AssetClass.acoesBr,
      quantity: 1,
      unitPrice: 10,
      totalBrl: 10,
      feesBrl: 0,
      status: 'Confirmado',
      notes: '',
      createdAt: _date,
      updatedAt: _date,
    );

PortfolioTransactionRecorded attempt(String id, {String owner = 'account-a'}) =>
    PortfolioTransactionRecorded(
      TransactionDraft(
        attemptId: id,
        originOwnerId: owner,
        originAuthenticated: true,
        date: '2026-12-23',
        type: TransactionType.compra,
        ticker: 'TESTE3',
        assetName: 'Ativo de teste',
        assetClass: AssetClass.acoesBr,
        sector: 'Teste',
        currency: CurrencyCode.brl,
        quantity: 1,
        unitPrice: 10,
        totalBrl: 10,
        feesBrl: 0,
        notes: '',
      ),
    );

const valuation = PortfolioValuationService();
const empty = PortfolioSnapshot();
PortfolioState seeded() => PortfolioState(
  ownerId: 'account-a',
  isAuthenticated: true,
  status: PortfolioLoadStatus.ready,
  snapshot: empty,
  summary: valuation.computeSummary(empty),
);

Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  late _Repo repo;
  late _Market market;
  late List<Completer<Result<PortfolioTransactionWriteResult>>> writes;
  late List<PortfolioTransactionEntity> submitted;

  setUpAll(() {
    registerFallbackValue(tx('fallback'));
    registerFallbackValue(empty);
  });
  setUp(() {
    repo = _Repo();
    market = _Market();
    writes = [];
    submitted = [];
    when(
      () => repo.saveTransactionAndAssets(
        ownerId: any(named: 'ownerId'),
        isAuthenticated: any(named: 'isAuthenticated'),
        transaction: any(named: 'transaction'),
        updatedAssets: any(named: 'updatedAssets'),
        deletedAssetId: any(named: 'deletedAssetId'),
      ),
    ).thenAnswer((invocation) {
      submitted.add(
        invocation.namedArguments[#transaction] as PortfolioTransactionEntity,
      );
      final pending = Completer<Result<PortfolioTransactionWriteResult>>();
      writes.add(pending);
      return pending.future;
    });
    when(() => market.fetchQuotes(any())).thenAnswer(
      (_) async => Success(
        MarketQuotesBatchEntity(
          quotes: const {},
          liveCount: 0,
          requestedCount: 0,
          fetchedAt: _date,
        ),
      ),
    );
    when(
      () => repo.watchPortfolio(
        ownerId: any(named: 'ownerId'),
        isAuthenticated: true,
      ),
    ).thenAnswer((_) => Stream.value(empty));
  });

  PortfolioBloc build() => PortfolioBloc(
    repo,
    market,
    valuation,
    RecordTransactionUseCase(repo, valuation, const CustomCurveEngine()),
    SaveClassTargetsUseCase(repo),
    PortfolioCommandCoordinator(),
  );
  void confirm(int index, String id, List<PortfolioTransactionEntity> ledger) =>
      writes[index].complete(
        Success(
          PortfolioTransactionWriteResult(
            transaction: tx(id),
            snapshot: PortfolioSnapshot(transactions: ledger),
          ),
        ),
      );

  blocTest<PortfolioBloc, PortfolioState>(
    'duplicate tap + quotes + delayed response: exactly one write; second intentional identical operation and bound undo',
    build: build,
    seed: seeded,
    act: (bloc) async {
      bloc.add(attempt('one'));
      bloc.add(attempt('one'));
      await tick();
      expect(writes, hasLength(1));
      expect(bloc.state.transactionStatus, PortfolioTransactionStatus.pending);
      expect(bloc.state.canUndo, isFalse);
      bloc.add(const PortfolioLiveQuotesRequested());
      await tick();
      expect(bloc.state.transactionStatus, PortfolioTransactionStatus.pending);
      confirm(0, 'server-one', [tx('server-one')]);
      await tick();
      expect(bloc.state.undoTransactionId, 'server-one');
      bloc.add(attempt('two'));
      await tick();
      confirm(1, 'server-two', [tx('server-two'), tx('server-one')]);
      await tick();
      expect(bloc.state.snapshot.transactions.map((e) => e.id), [
        'server-two',
        'server-one',
      ]);
      bloc.add(
        const PortfolioUndoLastTransactionRequested(
          transactionId: 'server-one',
        ),
      );
      await tick();
      verifyNever(
        () => repo.restoreSnapshot(
          ownerId: any(named: 'ownerId'),
          isAuthenticated: any(named: 'isAuthenticated'),
          previousSnapshot: any(named: 'previousSnapshot'),
          transactionIdToRemove: any(named: 'transactionIdToRemove'),
        ),
      );
      when(
        () => repo.restoreSnapshot(
          ownerId: 'account-a',
          isAuthenticated: true,
          previousSnapshot: any(named: 'previousSnapshot'),
          transactionIdToRemove: 'server-two',
        ),
      ).thenAnswer(
        (_) async =>
            Success(PortfolioSnapshot(transactions: [tx('server-one')])),
      );
      bloc.add(
        const PortfolioUndoLastTransactionRequested(
          transactionId: 'server-two',
        ),
      );
      await tick();
      expect(bloc.state.snapshot.transactions.map((e) => e.id), ['server-one']);
    },
    verify: (_) {
      expect(submitted, hasLength(2));
      verify(
        () => repo.restoreSnapshot(
          ownerId: 'account-a',
          isAuthenticated: true,
          previousSnapshot: any(named: 'previousSnapshot'),
          transactionIdToRemove: 'server-two',
        ),
      ).called(1);
    },
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'late response after identity switch does not publish an old ledger or confirmation',
    build: build,
    seed: seeded,
    act: (bloc) async {
      bloc.add(attempt('one'));
      await tick();
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'account-b',
          isAuthenticated: true,
        ),
      );
      await tick();
      confirm(0, 'server-one', [tx('server-one')]);
      await tick();
      expect(bloc.state.ownerId, 'account-b');
      expect(bloc.state.snapshot.transactions, isEmpty);
      expect(bloc.state.canUndo, isFalse);
      expect(bloc.state.transactionStatus, PortfolioTransactionStatus.idle);
      bloc.add(attempt('old', owner: 'account-a'));
      await tick();
      expect(writes, hasLength(1));
    },
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'confirmed write with failed read: real ID, one ledger entry and stale status',
    build: build,
    seed: seeded,
    act: (bloc) async {
      bloc.add(attempt('one'));
      await tick();
      writes.single.complete(
        Success(
          PortfolioTransactionWriteResult(transaction: tx('confirmed-id')),
        ),
      );
      await tick();
      expect(
        bloc.state.transactionStatus,
        PortfolioTransactionStatus.confirmed,
      );
      expect(bloc.state.readFailed, isTrue);
      expect(bloc.state.undoTransactionId, 'confirmed-id');
      expect(bloc.state.snapshot.transactions.single.id, 'confirmed-id');
      bloc.add(const PortfolioLiveQuotesRequested());
      await tick();
      expect(bloc.state.readFailed, isTrue);
      // The surface reports a failed read. A message would repeat it.
      expect(bloc.state.errorMessage, isNull);
      expect(writes, hasLength(1));
    },
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'explicit rejection preserves draft; inconclusive response blocks resubmit until successful read',
    build: build,
    seed: seeded,
    act: (bloc) async {
      bloc.add(attempt('one'));
      await tick();
      writes[0].complete(
        const Err(ServerFailure(message: 'rejeitado', statusCode: 400)),
      );
      await tick();
      expect(bloc.state.transactionStatus, PortfolioTransactionStatus.rejected);
      expect(bloc.recoverableDraft?.ticker, 'TESTE3');
      expect(bloc.state.canUndo, isFalse);
      bloc.add(attempt('two'));
      await tick();
      writes[1].complete(
        const Err(NetworkFailure(code: 'transaction_uncertain')),
      );
      await tick();
      expect(
        bloc.state.transactionStatus,
        PortfolioTransactionStatus.uncertain,
      );
      bloc.add(attempt('three'));
      await tick();
      expect(writes, hasLength(2));
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'account-a',
          isAuthenticated: true,
        ),
      );
      await tick();
      expect(bloc.state.transactionStatus, PortfolioTransactionStatus.rejected);
      expect(bloc.state.snapshot.transactions, isEmpty);
      expect(writes, hasLength(2));
    },
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'automatic reconciliation neither replaces a newly confirmed ledger nor emits a second success',
    build: build,
    seed: seeded,
    act: (bloc) async {
      final oldRead = Completer<Result<PortfolioSnapshot>>();
      when(
        () => repo.reconcilePortfolio(
          ownerId: 'account-a',
          isAuthenticated: true,
        ),
      ).thenAnswer((_) => oldRead.future);
      bloc.add(const PortfolioReconcileRequested(silent: true));
      await tick();
      bloc.add(attempt('one'));
      await tick();
      expect(writes, isEmpty);
      oldRead.complete(const Success(empty));
      await tick();
      confirm(0, 'confirmed', [tx('confirmed')]);
      await tick();
      expect(bloc.state.snapshot.transactions.single.id, 'confirmed');
      expect(bloc.state.undoTransactionId, 'confirmed');
      expect(bloc.state.feedbackMessage, isNull);
      // The superseded pass must not leave the rail lit.
      expect(bloc.state.status, isNot(PortfolioLoadStatus.refreshing));
      when(
        () => repo.reconcilePortfolio(
          ownerId: 'account-a',
          isAuthenticated: true,
        ),
      ).thenAnswer(
        (_) async =>
            Success(PortfolioSnapshot(transactions: [tx('confirmed')])),
      );
      bloc.add(const PortfolioReconcileRequested(silent: true));
      await tick();
      expect(bloc.state.feedbackMessage, isNull);
      expect(bloc.state.undoTransactionId, 'confirmed');
    },
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'undo in flight serializes a new write and does not restore an obsolete ledger',
    build: build,
    seed: seeded,
    act: (bloc) async {
      bloc.add(attempt('one'));
      await tick();
      confirm(0, 'confirmed', [tx('confirmed')]);
      await tick();
      final undo = Completer<Result<PortfolioSnapshot>>();
      when(
        () => repo.restoreSnapshot(
          ownerId: 'account-a',
          isAuthenticated: true,
          previousSnapshot: any(named: 'previousSnapshot'),
          transactionIdToRemove: 'confirmed',
        ),
      ).thenAnswer((_) => undo.future);
      bloc.add(
        const PortfolioUndoLastTransactionRequested(transactionId: 'confirmed'),
      );
      await tick();
      expect(bloc.state.transactionStatus, PortfolioTransactionStatus.pending);
      bloc.add(attempt('two'));
      await tick();
      expect(writes, hasLength(1));
      undo.complete(const Success(empty));
      await tick();
      expect(bloc.state.snapshot.transactions, isEmpty);
      expect(bloc.state.transactionStatus, PortfolioTransactionStatus.pending);
      expect(writes, hasLength(2));
      bloc.add(attempt('two'));
      await tick();
      expect(writes, hasLength(2));
      confirm(1, 'new', [tx('new')]);
      await tick();
      expect(bloc.state.snapshot.transactions.single.id, 'new');
    },
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'valuation ocupa a fila e invalida a prévia de reset antiga ao confirmar',
    build: build,
    seed: () => seeded().copyWith(
      snapshot: const PortfolioSnapshot(revision: 4, resetPreview: 'old'),
    ),
    act: (bloc) async {
      final pending = Completer<Result<PortfolioSnapshot>>();
      when(
        () => repo.updateAssetValuation(
          ownerId: 'account-a',
          isAuthenticated: true,
          ticker: 'RDB-A',
          manualBalanceBrl: 100,
        ),
      ).thenAnswer((_) => pending.future);
      bloc.add(
        const PortfolioAssetValuationUpdated(
          ticker: 'RDB-A',
          manualBalanceBrl: 100,
        ),
      );
      bloc.add(
        const PortfolioResetRequested(confirmPhrase: 'ZERAR', preview: 'old'),
      );
      await tick();
      expect(bloc.state.errorMessage, isNull);
      pending.complete(
        const Success(PortfolioSnapshot(revision: 5, resetPreview: 'new')),
      );
      await tick();
      expect(bloc.state.snapshot.revision, 5);
      expect(bloc.state.errorMessage, contains('prévia'));
      verifyNever(
        () => repo.resetPortfolio(
          ownerId: any(named: 'ownerId'),
          isAuthenticated: true,
          confirmPhrase: 'ZERAR',
          preview: any(named: 'preview'),
          revision: any(named: 'revision'),
        ),
      );
    },
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'troca de conta invalida o comando ainda na fila e a resposta do comando anterior',
    build: build,
    seed: seeded,
    act: (bloc) async {
      bloc.add(attempt('first'));
      bloc.add(
        const PortfolioAssetValuationUpdated(
          ticker: 'RDB-A',
          manualBalanceBrl: 100,
        ),
      );
      await tick();
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'account-b',
          isAuthenticated: true,
        ),
      );
      await tick();
      confirm(0, 'saved', [tx('saved')]);
      await tick();
      expect(bloc.state.ownerId, 'account-b');
      expect(bloc.state.snapshot.transactions, isEmpty);
      verifyNever(
        () => repo.updateAssetValuation(
          ownerId: any(named: 'ownerId'),
          isAuthenticated: true,
          ticker: 'RDB-A',
          manualBalanceBrl: 100,
        ),
      );
    },
  );

  blocTest<PortfolioBloc, PortfolioState>(
    'read failure is unavailable not confirmed empty; same account retains data, new account clears it',
    build: () {
      when(
        () => repo.watchPortfolio(ownerId: 'account-a', isAuthenticated: true),
      ).thenAnswer((_) => Stream.error(StateError('offline')));
      when(
        () => repo.watchPortfolio(ownerId: 'account-b', isAuthenticated: true),
      ).thenAnswer((_) => Stream.error(StateError('offline')));
      return build();
    },
    seed: () {
      final history = PortfolioSnapshot(transactions: [tx('historic')]);
      return seeded().copyWith(
        snapshot: history,
        summary: valuation.computeSummary(history),
      );
    },
    act: (bloc) async {
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'account-a',
          isAuthenticated: true,
        ),
      );
      await tick();
      expect(bloc.state.readFailed, isTrue);
      expect(bloc.state.snapshot.transactions.single.id, 'historic');
      bloc.add(
        const PortfolioSubscriptionRequested(
          ownerId: 'account-b',
          isAuthenticated: true,
        ),
      );
      await tick();
      expect(bloc.state.readFailed, isTrue);
      expect(bloc.state.summary, isNull);
      expect(bloc.state.snapshot.transactions, isEmpty);
    },
  );
}
