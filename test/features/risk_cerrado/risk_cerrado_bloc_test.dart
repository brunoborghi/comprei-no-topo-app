import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/risk_cerrado_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Notes = Map<String, int>;
typedef _Response = Completer<Result<_Notes>>;

class _Repo implements CerradoNotesRepository {
  final reads = <_Response>[];
  final writes =
      <({String owner, _Notes baseline, _Notes changes, _Response response})>[];
  @override
  LocalCerradoNotes readLocalNotes({required String ownerId}) =>
      (notes: const {}, legacy: false);
  @override
  Future<Result<_Notes>> readConfirmed(String owner) {
    final request = _Response();
    reads.add(request);
    return request.future;
  }

  @override
  Future<Result<_Notes>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required _Notes baseline,
    required _Notes changes,
  }) {
    final response = _Response();
    writes.add((
      owner: ownerId,
      baseline: baseline,
      changes: changes,
      response: response,
    ));
    return response.future;
  }
}

void main() {
  final now = DateTime.utc(2026);
  PortfolioAssetEntity asset(String ticker) {
    return PortfolioAssetEntity(
      id: 'asset_$ticker',
      ownerId: 'guest',
      ticker: ticker,
      name: ticker,
      assetClass: AssetClass.acoesBr,
      sector: 'Teste',
      currency: CurrencyCode.brl,
      quantity: 10,
      avgPrice: 10,
      currentPrice: 12,
      fxRate: 1,
      balanceBrl: 120,
      investedBrl: 100,
      createdAt: now,
      updatedAt: now,
    );
  }

  late _Repo repo;
  late RiskCerradoBloc bloc;
  Future<void> tick() => Future<void>.delayed(Duration.zero);
  Future<void> send(RiskCerradoEvent event) {
    bloc.add(event);
    return tick();
  }

  Future<void> sync(
    String owner, {
    bool ready = true,
    List<PortfolioAssetEntity>? positions,
  }) => send(
    RiskPortfolioChanged(
      ownerId: owner,
      isAuthenticated: true,
      assets: positions ?? [asset('A'), asset('B')],
      ready: ready,
    ),
  );
  Future<void> ready() async {
    await sync('a');
    repo.reads.single.complete(const Success({'A': 6, 'B': 2}));
    await tick();
  }

  setUp(() {
    repo = _Repo();
    bloc = RiskCerradoBloc(const RiskCerradoService(), repo);
    addTearDown(bloc.close);
  });
  const save = CerradoSaveRequested();
  const retry = CerradoReloadRequested();
  const edit = CerradoNoteEdited('A', 9);

  test(
    'E07 · leitura mais recente vence e preserva só os símbolos editados',
    () async {
      await sync('a');
      await send(edit);
      await send(save);
      expect(repo.writes, isEmpty);
      await send(retry);
      repo.reads.last.complete(const Success({'A': 6, 'B': 4}));
      await tick();
      repo.reads.first.complete(const Err(NetworkFailure()));
      await tick();
      expect(bloc.state.notesStatus, CerradoNotesStatus.confirmed);
      expect(bloc.state.failure, isNull);
      expect(bloc.state.draft.visible, {'A': 9, 'B': 4});
      await send(const CerradoEditCancelled());
      expect(bloc.state.draft.visible, {'A': 6, 'B': 4});
    },
  );
  test(
    'E07 · duplo envio, recarga e edição concorrente com a confirmação',
    () async {
      await ready();
      await send(edit);
      bloc.add(save);
      bloc.add(save);
      await send(retry);
      expect(repo.reads, hasLength(1));
      final request = repo.writes.single;
      expect(request.baseline, {'A': 6, 'B': 2});
      expect(request.changes, {'A': 9});
      expect(bloc.state.saving, isTrue);
      await send(const CerradoNoteEdited('A', 6));
      await send(const CerradoContributionChanged(1250.50));
      await sync('a');
      request.response.complete(const Success({'A': 9, 'B': 7}));
      await tick();
      expect(bloc.state.draft.base, {'A': 9, 'B': 7});
      expect(bloc.state.draft.edits, {'A': 6});
      expect(bloc.state.canSave, isTrue);
      expect(bloc.state.writeStatus, CerradoWriteStatus.idle);
      expect(
        bloc.state.rows.map((e) => e.ticker),
        bloc.state.summary!.cerradoAllocations.map((e) => e.ticker),
      );
      expect(
        bloc.state.rows.fold<double>(
          0,
          (v, r) => v + r.suggestedContributionBrl,
        ),
        closeTo(1250.50, .001),
      );
      await send(save);
      expect(repo.writes.last.baseline, {'A': 9, 'B': 7});
      repo.writes.last.response.complete(const Success({'A': 6, 'B': 7}));
      await tick();
      expect(bloc.state.writeStatus, CerradoWriteStatus.saved);
      expect(bloc.state.dirty, isFalse);
    },
  );
  test(
    'E07 · conflito exige releitura e nova decisão sem repetir a escrita',
    () async {
      await ready();
      await send(edit);
      await send(save);
      await send(const CerradoNoteEdited('B', 3));
      repo.writes.single.response.complete(
        const Err(ConflictFailure(message: 'conflito')),
      );
      await tick();
      expect(bloc.state.failure, isA<ConflictFailure>());
      await send(save);
      expect(bloc.state.draft.edits, {'A': 9, 'B': 3});
      await send(retry);
      repo.reads.last.complete(const Success({'A': 4, 'B': 2}));
      await tick();
      expect(repo.writes, hasLength(1));
      expect(bloc.state.draft.base, {'A': 4, 'B': 2});
      expect(bloc.state.draft.edits, {'A': 9, 'B': 3});
      expect(bloc.state.canSave, isTrue);
    },
  );
  test(
    'E07 · saída e reentrada do mesmo titular invalidam confirmação antiga',
    () async {
      await ready();
      await send(edit);
      await send(save);
      await sync('b');
      await sync('a');
      repo.reads.last.complete(const Success({'A': 3}));
      await tick();
      await send(const CerradoNoteEdited('A', 7));
      await send(save);
      repo.writes.first.response.complete(const Success({'A': 9}));
      repo.reads[1].complete(const Success({'A': 1}));
      await tick();
      expect(bloc.state.draft.base, {'A': 3});
      expect(bloc.state.draft.pending, {'A': 7});
      expect(bloc.state.saving, isTrue);
      repo.writes.last.response.complete(const Success({'A': 7}));
      await tick();
      expect(bloc.state.draft.base, {'A': 7});
    },
  );
  test(
    'E07 · carteira incompleta bloqueia envio e remoção efetiva retira edição',
    () async {
      await ready();
      await send(edit);
      await sync('a', ready: false, positions: []);
      await send(save);
      expect(repo.writes, isEmpty);
      expect(bloc.state.dirty, isTrue);
      await sync('a', positions: [asset('B')]);
      expect(bloc.state.dirty, isFalse);
      await send(const CerradoNotesReset());
      expect(bloc.state.draft.edits, {'B': 5});
      expect(repo.reads, hasLength(1));
    },
  );
  test('E07 · ambiguidade de instrumento bloqueia a gravação', () async {
    await ready();
    await sync(
      'a',
      positions: [
        asset('A'),
        asset('A').copyWith(customProductId: 'outro'),
      ],
    );
    await send(edit);
    await send(save);
    expect(bloc.state.failure, isA<ValidationFailure>());
    expect(repo.writes, isEmpty);
  });
  test('E07 · fechar durante a escrita não emite resultado tardio', () async {
    await ready();
    await send(edit);
    await send(save);
    final before = bloc.state;
    await bloc.close();
    repo.writes.single.response.complete(const Success({'A': 9}));
    await tick();
    expect(bloc.state, same(before));
  });
}
