import 'dart:async';

import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/datasources/portfolio_daily_attempts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/custom_curve_engine.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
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

void main() {
  const valuation = PortfolioValuationService();
  late _Repo repo;
  late PortfolioBloc bloc;
  late PortfolioSnapshot read;
  late Completer<Result<PortfolioSnapshot>> pending;
  late List<String> calls;
  final today = portfolioDayInBrasilia(DateTime.now());
  PortfolioSnapshot snapshot({
    String? day,
    String? quote,
    String owner = 'account-a',
    int revision = 4,
  }) => PortfolioSnapshot(
    transactions: [tx('a', owner: owner)],
    revision: revision,
    returnReport: day == null
        ? null
        : decodeReturnReport({
            'revision': 'r1',
            'through': day,
            'dailyTwr': {
              'lastQuoteDate': ?quote,
              'method': 'daily_twr',
              'managementOnly': true,
              'scope': 'portfolio_including_rdb',
              'months': [
                {
                  'month': day.substring(0, 7),
                  'returnPct': 0.0,
                  if (quote != null) 'estimates': {'carried_price': 1},
                  'quality': 'estimated',
                },
              ],
            },
          }),
  );
  PortfolioBloc create() {
    final instance = PortfolioBloc(
      repo,
      _Market(),
      valuation,
      RecordTransactionUseCase(repo, valuation, const CustomCurveEngine()),
      SaveClassTargetsUseCase(repo),
      PortfolioCommandCoordinator(const DevicePortfolioDailyAttempts()),
    );
    addTearDown(instance.close);
    return instance;
  }

  Future<void> load({
    String owner = 'account-a',
    bool authenticated = true,
  }) async {
    final loaded = bloc.stream.firstWhere(
      (s) => s.status == PortfolioLoadStatus.ready,
    );
    bloc.add(
      PortfolioSubscriptionRequested(
        ownerId: owner,
        isAuthenticated: authenticated,
      ),
    );
    await loaded;
    await pumpEventQueue();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls = [];
    read = snapshot();
    pending = Completer<Result<PortfolioSnapshot>>();
    repo = _Repo();
    when(
      () => repo.watchPortfolio(
        ownerId: any(named: 'ownerId'),
        isAuthenticated: any(named: 'isAuthenticated'),
      ),
    ).thenAnswer((_) => Stream.value(read));
    when(
      () => repo.reconcilePortfolio(
        ownerId: any(named: 'ownerId'),
        isAuthenticated: true,
      ),
    ).thenAnswer((invocation) {
      calls.add(invocation.namedArguments[#ownerId] as String);
      return pending.future;
    });
    bloc = create();
  });
  tearDown(() async {
    if (!pending.isCompleted) {
      pending.complete(const Err(ServerFailure(message: 'offline')));
    }
    await pumpEventQueue();
  });

  test('O dia muda às 03 UTC', () {
    expect(
      portfolioDayInBrasilia(DateTime.utc(2027, 1, 1, 2, 59)),
      '2026-12-31',
    );
    expect(portfolioDayInBrasilia(DateTime.utc(2027, 1, 1, 3)), '2027-01-01');
  });

  test('Mostra a leitura e atualiza o TWR ausente em segundo plano', () async {
    await load();
    expect(calls, ['account-a']);
    expect(bloc.state.status, PortfolioLoadStatus.ready);
    expect(bloc.state.readInProgress, isFalse);
    expect(bloc.state.snapshot.transactions, read.transactions);
    pending.complete(Success(snapshot(day: today)));
    await pumpEventQueue();
    expect(bloc.state.snapshot.managementReturns.daily?.through, today);
    expect(bloc.state.feedbackMessage, isNull);
  });

  test(
    'Falha silenciosa mantém leitura e limite por conta mesmo em outro bloc',
    () async {
      read = snapshot(day: '2020-01-01');
      await load();
      pending.complete(const Err(ServerFailure(message: 'offline')));
      await pumpEventQueue();
      expect(bloc.state.status, PortfolioLoadStatus.ready);
      expect(bloc.state.readFailed, isFalse);
      expect(bloc.state.errorMessage, isNull);
      expect(
        bloc.state.snapshot.managementReturns.daily?.through,
        '2020-01-01',
      );
      await load();
      bloc = create();
      await load();
      read = snapshot(owner: 'account-b');
      await load(owner: 'account-b');
      expect(calls, ['account-a', 'account-b']);
    },
  );

  test(
    'Ignora carteira vazia, visitante e retorno de hoje inclusive zero',
    () async {
      read = const PortfolioSnapshot();
      await load();
      read = snapshot(owner: 'guest');
      await load(owner: 'guest', authenticated: false);
      read = snapshot(day: today);
      await load();
      expect(calls, isEmpty);
    },
  );

  test('Revisão de hoje com fechamento atrasado atualiza só uma vez', () async {
    read = snapshot(day: today, quote: '2020-01-01');
    await load();
    expect(calls, ['account-a']);
    pending.complete(Success(read));
    await pumpEventQueue();
    await load();
    expect(calls, ['account-a']);
  });

  test('Descarta resposta após troca de conta', () async {
    await load();
    read = const PortfolioSnapshot();
    await load(owner: 'account-b');
    pending.complete(Success(snapshot(day: today)));
    await pumpEventQueue();
    expect(bloc.state.ownerId, 'account-b');
    expect(bloc.state.snapshot.transactions, isEmpty);
    expect(bloc.state.snapshot.managementReturns.daily, isNull);
  });

  test('Descarta revisão anterior à leitura', () async {
    await load();
    pending.complete(Success(snapshot(day: today, revision: 3)));
    await pumpEventQueue();
    expect(bloc.state.snapshot.revision, 4);
    expect(bloc.state.snapshot.managementReturns.daily, isNull);
  });
  test('Não troca o extrato por outro de mesmo tamanho', () async {
    await load();
    pending.complete(
      Success(snapshot(day: today).copyWith(transactions: [tx('outro')])),
    );
    await pumpEventQueue();
    expect(bloc.state.snapshot.transactions.single.id, 'a');
    expect(bloc.state.snapshot.managementReturns.daily, isNull);
  });

  test('Não perde meses válidos se o retorno novo estiver truncado', () async {
    read = snapshot(day: '2020-01-01');
    await load();
    pending.complete(Success(snapshot(day: today)));
    await pumpEventQueue();
    expect(bloc.state.snapshot.managementReturns.daily?.through, '2020-01-01');
  });
}
