import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/wealth_daily.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/wealth_daily_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repo extends Mock implements PortfolioRepository {}

const _q = WealthDailyQuery(ownerId: 'a', revision: 7, months: 3);
WealthDailyQuery _of({String owner = 'a', int revision = 7, int months = 3}) =>
    WealthDailyQuery(ownerId: owner, revision: revision, months: months);

WealthDailySeries _series(int revision) => WealthDailySeries(
  revision: revision,
  days: [
    WealthDay(date: DateTime(2026, 1, 2), balanceBrl: 10, netFlowBrl: 0),
    WealthDay(date: DateTime(2026, 1, 5), balanceBrl: 11, netFlowBrl: 0),
  ],
);

void main() {
  late _Repo repo;
  late List<CancellationSignal?> signals;
  setUpAll(() => registerFallbackValue(DateTime(2026)));

  void answer(Future<Result<WealthDailySeries>> Function(int call) result) {
    var call = 0;
    when(
      () => repo.wealthDaily(
        any(),
        any(),
        any(),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((invocation) {
      signals.add(
        invocation.namedArguments[#cancellation] as CancellationSignal?,
      );
      return result(call++);
    });
  }

  setUp(() {
    repo = _Repo();
    signals = [];
    answer((_) async => Success(_series(7)));
  });

  WealthDailyState at(
    WealthDailyStatus status, {
    WealthDailyQuery query = _q,
    WealthDailySeries? series,
    Failure? failure,
  }) => WealthDailyState(
    status: status,
    query: query,
    series: series,
    failure: failure,
  );

  blocTest<WealthDailyBloc, WealthDailyState>(
    'carrega uma vez, e o pedido repetido não consulta de novo',
    build: () => WealthDailyBloc(repo),
    act: (bloc) async {
      bloc
        ..add(const WealthDailyRequested(_q))
        ..add(const WealthDailyRequested(_q));
      await pumpEventQueue();
      bloc.add(const WealthDailyRequested(_q));
    },
    expect: () => [
      at(WealthDailyStatus.loading),
      at(WealthDailyStatus.ready, series: _series(7)),
    ],
    verify: (_) => expect(signals, hasLength(1)),
  );

  blocTest<WealthDailyBloc, WealthDailyState>(
    'um período já lido volta da memória, e outra revisão consulta',
    build: () => WealthDailyBloc(repo),
    act: (bloc) async {
      for (final query in [_q, _of(months: 1), _q]) {
        bloc.add(WealthDailyRequested(query));
        await pumpEventQueue();
      }
      expect(signals, hasLength(2));
      answer((_) async => Success(_series(8)));
      bloc.add(WealthDailyRequested(_of(revision: 8)));
    },
    skip: 5,
    expect: () => [
      at(WealthDailyStatus.loading, query: _of(revision: 8)),
      at(WealthDailyStatus.ready, query: _of(revision: 8), series: _series(8)),
    ],
    verify: (_) => expect(signals, hasLength(3)),
  );

  blocTest<WealthDailyBloc, WealthDailyState>(
    'sem a série não é erro',
    setUp: () =>
        answer((_) async => Success(WealthDailySeries(unavailable: true))),
    build: () => WealthDailyBloc(repo),
    act: (bloc) => bloc.add(const WealthDailyRequested(_q)),
    expect: () => [
      at(WealthDailyStatus.loading),
      at(WealthDailyStatus.unavailable),
    ],
  );

  const failure = ServerFailure(message: 'fora do ar');
  blocTest<WealthDailyBloc, WealthDailyState>(
    'erro, e "Tentar de novo" consulta outra vez',
    setUp: () => answer(
      (call) async => call == 0 ? const Err(failure) : Success(_series(7)),
    ),
    build: () => WealthDailyBloc(repo),
    act: (bloc) async {
      bloc.add(const WealthDailyRequested(_q));
      await pumpEventQueue();
      bloc.add(const WealthDailyRequested(_q, retry: true));
    },
    expect: () => [
      at(WealthDailyStatus.loading),
      at(WealthDailyStatus.failure, failure: failure),
      at(WealthDailyStatus.loading),
      at(WealthDailyStatus.ready, series: _series(7)),
    ],
  );

  blocTest<WealthDailyBloc, WealthDailyState>(
    'série de outra revisão é descartada e pedida mais uma vez',
    setUp: () => answer((call) async => Success(_series(call == 0 ? 6 : 7))),
    build: () => WealthDailyBloc(repo),
    act: (bloc) => bloc.add(const WealthDailyRequested(_q)),
    expect: () => [
      at(WealthDailyStatus.loading),
      at(WealthDailyStatus.ready, series: _series(7)),
    ],
    verify: (_) => expect(signals, hasLength(2)),
  );

  blocTest<WealthDailyBloc, WealthDailyState>(
    'duas vezes de outra revisão: para de pedir e não mostra a série',
    setUp: () => answer((_) async => Success(_series(6))),
    build: () => WealthDailyBloc(repo),
    act: (bloc) => bloc.add(const WealthDailyRequested(_q)),
    expect: () => [at(WealthDailyStatus.loading), at(WealthDailyStatus.stale)],
    verify: (_) => expect(signals, hasLength(2)),
  );

  blocTest<WealthDailyBloc, WealthDailyState>(
    'sair da tela cancela, e voltar consulta',
    setUp: () => answer(
      (call) => call == 0
          ? Completer<Result<WealthDailySeries>>().future
          : Future.value(Success(_series(7))),
    ),
    build: () => WealthDailyBloc(repo),
    act: (bloc) async {
      bloc.add(const WealthDailyRequested(_q));
      await pumpEventQueue();
      bloc.add(const WealthDailyReleased());
      await pumpEventQueue();
      expect(signals.single!.cancelled, isTrue);
      bloc.add(const WealthDailyRequested(_q));
    },
    expect: () => [
      at(WealthDailyStatus.loading),
      const WealthDailyState(),
      at(WealthDailyStatus.loading),
      at(WealthDailyStatus.ready, series: _series(7)),
    ],
  );

  test('outro período e o fechamento cancelam a consulta em curso', () async {
    answer((_) => Completer<Result<WealthDailySeries>>().future);
    final bloc = WealthDailyBloc(repo)..add(const WealthDailyRequested(_q));
    await pumpEventQueue();
    bloc.add(WealthDailyRequested(_of(months: 12)));
    await pumpEventQueue();
    expect(signals.map((s) => s!.cancelled), [true, false]);
    unawaited(bloc.close());
    expect(signals.last!.cancelled, isTrue);
  });

  test('o período termina hoje em Brasília', () async {
    // 1h de 1º de abril em UTC ainda é 31 de março em Brasília.
    await withClock(Clock.fixed(DateTime.utc(2026, 4, 1, 1)), () async {
      final bloc = WealthDailyBloc(repo)
        ..add(WealthDailyRequested(_of(months: 1)));
      await pumpEventQueue();
      await bloc.close();
    });
    verify(
      () => repo.wealthDaily(
        'a',
        DateTime(2026, 2, 28),
        DateTime(2026, 3, 31),
        cancellation: any(named: 'cancellation'),
      ),
    ).called(1);
  });

  test('meses antes, na virada do ano e no fim do mês', () {
    DateTime before(DateTime day, int months) =>
        WealthDailyBloc.monthsBefore(day, months);
    expect(before(DateTime(2026, 1, 15), 3), DateTime(2025, 10, 15));
    expect(before(DateTime(2026, 5, 31), 3), DateTime(2026, 2, 28));
    expect(before(DateTime(2026, 12, 29), 12), DateTime(2025, 12, 29));
  });
}
