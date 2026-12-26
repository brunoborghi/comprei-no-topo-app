import 'dart:async';

import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/repositories/ledger_repository.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/usecases/query_ledger.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/ledger_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements LedgerRepository {
  bool current = true;
  final requests =
      <({LedgerFilters filters, String? cursor, String? exportQuery})>[];
  final pending = <Completer<Result<LedgerPage>>>[];
  int cancellations = 0;
  @override
  bool get isCurrent => current;
  @override
  void cancel() => cancellations++;
  @override
  Future<Result<LedgerPage>> read(
    LedgerFilters filters, {
    String? cursor,
    String? exportQuery,
  }) {
    requests.add((filters: filters, cursor: cursor, exportQuery: exportQuery));
    final result = Completer<Result<LedgerPage>>();
    pending.add(result);
    return result.future;
  }
}

class _File implements LedgerFile {
  final saved = <String>[];
  @override
  Future<Result<void>> save(String filename, String csv) async {
    saved.add('$filename\n$csv');
    return const Success(null);
  }
}

LedgerPage _page({
  String id = 'one',
  int revision = 3,
  int total = 2,
  int length = 1,
  bool complete = true,
  String? next = 'next',
}) => LedgerPage(
  queryId: id,
  revision: revision,
  complete: complete,
  totalCount: complete ? total : null,
  knownCount: total,
  unpriced: 0,
  knownAmountBrl: 12,
  nextCursor: next,
  months: const [],
  rows: List.generate(
    length,
    (i) => (
      id: 'r$i',
      date: '2025-01-01',
      instrument: '=FOO',
      assetClass: 'FII',
      type: 'Compra',
      source: 'manual',
      status: 'Confirmado',
      amountBrl: 6,
    ),
  ),
);

void main() {
  late _Repository repo;
  late _File file;
  late LedgerBloc bloc;
  late bool mask;
  late StreamController<bool> privacy;
  Future<void> flush() => Future<void>.delayed(Duration.zero);
  Future<void> open({bool complete = true}) async {
    bloc.add(
      const LedgerRequested(LedgerFilters(view: LedgerView.transactions)),
    );
    await flush();
    repo.pending.single.complete(Success(_page(complete: complete)));
    await flush();
  }

  setUp(() {
    repo = _Repository();
    file = _File();
    mask = false;
    privacy = StreamController<bool>.broadcast();
    bloc = LedgerBloc(
      QueryLedger(repo),
      file,
      masked: () => mask,
      privacyChanges: privacy.stream,
    );
  });
  tearDown(() async {
    if (!bloc.isClosed) await bloc.close();
    await privacy.close();
  });

  test(
    'filtro substituído não bloqueia nova paginação nem aceita página atrasada',
    () async {
      await open();
      bloc.add(const LedgerNext());
      bloc.add(const LedgerNext());
      await flush();
      expect(repo.requests, hasLength(2));
      expect(repo.requests.last.cursor, 'next');
      bloc.add(const LedgerRequested(LedgerFilters(view: LedgerView.income)));
      await flush();
      repo.pending.last.complete(Success(_page(id: 'two')));
      await flush();
      bloc.add(const LedgerNext());
      await flush();
      expect(repo.requests, hasLength(4));
      repo.pending[1].complete(Success(_page()));
      repo.pending.last.complete(Success(_page(id: 'two', next: null)));
      await flush();
      expect(bloc.state.page?.queryId, 'two');
      expect(bloc.state.number, 2);
      bloc.add(const LedgerPrevious());
      await flush();
      expect(repo.requests.last.cursor, isNull);
      repo.pending.last.complete(Success(_page(id: 'two')));
      await flush();
      expect(bloc.state.number, 1);
    },
  );

  for (final mismatch in ['revision', 'queryId', 'total']) {
    test(
      'descarta a página de outra consulta ou revisão ($mismatch)',
      () async {
        await open();
        bloc.add(const LedgerNext());
        await flush();
        repo.pending.last.complete(
          Success(
            _page(
              revision: mismatch == 'revision' ? 4 : 3,
              id: mismatch == 'queryId' ? 'two' : 'one',
              total: mismatch == 'total' ? 7 : 2,
            ),
          ),
        );
        await flush();
        expect(bloc.state.page, isNull);
        expect(bloc.state.failure, isNotNull);
      },
    );
  }

  for (final scenario in [
    'ok',
    'close',
    'mask',
    'mask-off',
    'owner',
    'revision',
    'queryId',
    'partial',
    'total',
    'missing',
    'cursor',
  ]) {
    test(
      'exportação sempre exige sessão, revisão e quantidade íntegras ($scenario)',
      () async {
        await open();
        bloc.add(const LedgerExport());
        bloc.add(const LedgerExport());
        await flush();
        expect(repo.requests, hasLength(2));
        expect(repo.requests.last.exportQuery, 'one');
        expect(repo.requests.last.cursor, isNull);
        if (scenario == 'close') await bloc.close();
        if (scenario == 'owner') repo.current = false;
        if (scenario == 'mask') mask = true;
        if (scenario == 'mask-off') {
          privacy.add(true);
          privacy.add(false);
          await flush();
        }
        repo.pending.last.complete(
          Success(
            _page(
              next: scenario == 'cursor' ? 'more' : null,
              id: scenario == 'queryId' ? 'two' : 'one',
              revision: scenario == 'revision' ? 5 : 3,
              complete: scenario != 'partial',
              total: scenario == 'total' ? 3 : 2,
              length: scenario == 'total'
                  ? 3
                  : scenario == 'missing'
                  ? 1
                  : 2,
            ),
          ),
        );
        await flush();
        if (scenario == 'ok') {
          expect(file.saved.single, startsWith('extrato-transactions-3.csv'));
          expect(file.saved.single, contains("'=FOO"));
          expect(file.saved.single.split('\r\n'), hasLength(3));
        } else {
          expect(file.saved, isEmpty);
        }
      },
    );
  }

  test('cobertura parcial impede solicitar CSV', () async {
    await open(complete: false);
    bloc.add(const LedgerExport());
    await flush();
    expect(repo.requests, hasLength(1));
    expect(file.saved, isEmpty);
  });
}
