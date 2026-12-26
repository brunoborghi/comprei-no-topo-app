import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger_entities.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/repositories/ledger_repository.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/ledger_csv_export_service.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/cubit/ledger_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLedgerRepository extends Mock implements LedgerRepository {}

class _MockLedgerFileSaver extends Mock implements LedgerFileSaver {}

void main() {
  late _MockLedgerRepository repository;
  late _MockLedgerFileSaver fileSaver;

  const samplePage = LedgerPageEntity(
    queryId: 'q-1',
    complete: true,
    knownCount: 1,
    totalCount: 1,
    nextCursor: 'cursor-2',
    rows: [
      LedgerRowEntity(
        id: 'tx-1',
        date: '2025-05-10',
        instrument: 'PETR4',
        assetClass: 'Ações BR',
        type: 'Compra',
        status: 'Confirmado',
        amountBrl: 350.0,
      ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(const LedgerQueryEntity(view: 'transactions'));
  });

  setUp(() {
    repository = _MockLedgerRepository();
    fileSaver = _MockLedgerFileSaver();
  });

  LedgerCubit buildCubit() =>
      LedgerCubit(repository, const LedgerCsvExportService(), fileSaver);

  group('LedgerCubit', () {
    blocTest<LedgerCubit, LedgerState>(
      'emits loading then loaded with cursor history when fetchLedger succeeds',
      build: () {
        when(
          () => repository.fetchLedger(
            query: any(named: 'query'),
            cancelled: any(named: 'cancelled'),
          ),
        ).thenAnswer((_) async => const Success(samplePage));
        return buildCubit();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const LedgerState(status: LedgerStatus.loading, busy: true),
        const LedgerState(
          status: LedgerStatus.loaded,
          page: samplePage,
          cursorHistory: <String?>[null],
          busy: false,
        ),
      ],
    );

    blocTest<LedgerCubit, LedgerState>(
      'emits failure with errorMessage when repository returns Err',
      build: () {
        when(
          () => repository.fetchLedger(
            query: any(named: 'query'),
            cancelled: any(named: 'cancelled'),
          ),
        ).thenAnswer(
          (_) async => const Err(NetworkFailure(message: 'Sem conexão')),
        );
        return buildCubit();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const LedgerState(status: LedgerStatus.loading, busy: true),
        const LedgerState(
          status: LedgerStatus.failure,
          busy: false,
          errorMessage: 'Sem conexão',
        ),
      ],
    );
  });
}
