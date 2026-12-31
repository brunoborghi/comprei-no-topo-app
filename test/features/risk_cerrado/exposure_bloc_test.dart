import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/portfolio_exposure_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/usecases/load_portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/portfolio_exposure_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Answer = Result<Reading<PortfolioExposure>>;

final class _Repository implements PortfolioExposureRepository {
  final pending = <Completer<_Answer>>[];
  final signals = <CancellationSignal?>[];
  final owners = <String>[];

  /// Sem resposta pronta, cada leitura fica em [pending].
  _Answer? answer;

  @override
  Future<_Answer> getExposure(String ownerId, {CancellationSignal? read}) {
    owners.add(ownerId);
    signals.add(read);
    if (answer case final answer?) return Future.value(answer);
    final next = Completer<_Answer>();
    pending.add(next);
    return next.future;
  }
}

PortfolioExposure _data(double coverage) => PortfolioExposure(
  asOf: DateTime(2026, 12, 30),
  source: 'brapi',
  coveragePct: coverage,
);

void main() {
  late _Repository repository;
  PortfolioExposureBloc build() =>
      PortfolioExposureBloc(LoadPortfolioExposure(repository));
  setUp(() => repository = _Repository());

  final (first, second) = (_data(80), _data(90));
  const failure = NetworkFailure();

  blocTest<PortfolioExposureBloc, PortfolioExposureState>(
    'lê a exposição do titular',
    build: build,
    setUp: () => repository.answer = Success(ReadingReady(first)),
    act: (bloc) =>
        bloc.add(const PortfolioExposureRequested('dono', revision: 3)),
    expect: () => [
      const PortfolioExposureState(request: ('dono', 3), loading: true),
      PortfolioExposureState(request: const ('dono', 3), data: first),
    ],
    verify: (_) => expect(repository.owners, ['dono']),
  );

  blocTest<PortfolioExposureBloc, PortfolioExposureState>(
    'o 404 previsto não é falha',
    build: build,
    setUp: () => repository.answer = const Success(
      ReadingMissing(ReadingGap.notAvailable),
    ),
    act: (bloc) => bloc.add(const PortfolioExposureRequested('dono')),
    skip: 1,
    expect: () => [
      const PortfolioExposureState(request: ('dono', null), missing: true),
    ],
  );

  test('a mesma revisão não é lida de novo; tentar de novo lê', () async {
    final bloc = build();
    addTearDown(bloc.close);
    repository.answer = const Err(failure);
    bloc.add(const PortfolioExposureRequested('dono', revision: 1));
    await pumpEventQueue();
    bloc.add(const PortfolioExposureRequested('dono', revision: 1));
    await pumpEventQueue();
    expect(repository.owners, hasLength(1));
    expect(bloc.state.failure, failure);
    repository.answer = Success(ReadingReady(first));
    bloc.add(
      const PortfolioExposureRequested('dono', revision: 1, retry: true),
    );
    await pumpEventQueue();
    expect(repository.owners, hasLength(2));
    expect((bloc.state.data, bloc.state.failure), (first, null));
  });

  test('outra revisão mantém o dado à vista, também na falha', () async {
    final bloc = build();
    addTearDown(bloc.close);
    repository.answer = Success(ReadingReady(first));
    bloc.add(const PortfolioExposureRequested('dono', revision: 1));
    await pumpEventQueue();
    repository.answer = null;
    bloc.add(const PortfolioExposureRequested('dono', revision: 2));
    await pumpEventQueue();
    expect((bloc.state.loading, bloc.state.data), (true, first));
    repository.pending.single.complete(const Err(failure));
    await pumpEventQueue();
    expect((bloc.state.data, bloc.state.failure), (first, failure));
  });

  test('a revisão nova cancela a leitura anterior', () async {
    final bloc = build();
    addTearDown(bloc.close);
    bloc.add(const PortfolioExposureRequested('dono', revision: 1));
    await pumpEventQueue();
    // Pedido repetido com a leitura em curso: nada muda.
    bloc.add(const PortfolioExposureRequested('dono', revision: 1));
    await pumpEventQueue();
    expect(repository.signals.single!.cancelled, isFalse);
    bloc.add(const PortfolioExposureRequested('dono', revision: 2));
    await pumpEventQueue();
    expect(repository.signals.first!.cancelled, isTrue);
    repository.pending.last.complete(Success(ReadingReady(second)));
    repository.pending.first.complete(Success(ReadingReady(first)));
    await pumpEventQueue();
    expect(bloc.state.data, second);
  });

  test('outro titular não vê o dado do anterior', () async {
    final bloc = build();
    addTearDown(bloc.close);
    repository.answer = Success(ReadingReady(first));
    bloc.add(const PortfolioExposureRequested('dono'));
    await pumpEventQueue();
    repository.answer = null;
    bloc.add(const PortfolioExposureRequested('outro'));
    await pumpEventQueue();
    expect(bloc.state.data, isNull);
    expect(bloc.state.waiting, isTrue);
  });

  test('fechar a tela cancela a leitura', () async {
    final bloc = build()..add(const PortfolioExposureRequested('dono'));
    await pumpEventQueue();
    final closing = bloc.close();
    expect(repository.signals.single!.cancelled, isTrue);
    repository.pending.single.complete(const Err(NetworkFailure()));
    await closing;
  });
}
