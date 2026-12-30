import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/copy/plan_statement_copy.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_revert_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_statement_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/plan_statement_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/plan_statement_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../support/plan_statement_fixture.dart';
import '../../../../support/transfer_fixture.dart';

class _Plans extends Mock implements PlanStatementRepository {}

const _offline = NetworkFailure(
  message: PlanStatementCopy.uncertain,
  code: PlanFailure.uncertain,
);
const _outdated = ConflictFailure(
  message: PlanStatementCopy.outdated,
  code: PlanFailure.outdated,
);
const _migration = PlanMigration(id: planKey, ticker: 'PLANO-A');

ImportSource _source([Uint8List? bytes, String name = 'historico.pdf']) =>
    ImportSource(name, () => Stream.value(bytes ?? planPdf));

void main() {
  late _Plans plans;
  late TestTransferFiles files;
  late int keys;

  final ready = decodePlanStatement(planPreviewJson());
  final legacy = decodePlanStatement(
    planPreviewJson(writable: false, issues: [planIssueJson('legacy_rows')]),
  );
  final swap = decodePlanStatement(planPreviewJson(swap: planSwapJson));

  setUpAll(() {
    registerFallbackValue(PlanStatementMode.append);
    registerFallbackValue(PlanStatementFile('x.pdf', planPdf));
    registerFallbackValue(planAttempt());
    registerFallbackValue(
      const PlanRevertAttempt(
        operationId: planRevertKey,
        ownerId: 'A',
        revision: 1,
        migration: _migration,
      ),
    );
  });

  setUp(() {
    plans = _Plans();
    files = TestTransferFiles();
    keys = 0;
    when(plans.newOperation).thenAnswer((_) => 'chave-${++keys}');
  });

  When<Future<Result<PlanStatementPreview>>> onPreview() => when(
    () => plans.preview(
      ownerId: any(named: 'ownerId'),
      file: any(named: 'file'),
      mode: any(named: 'mode'),
      cancellation: any(named: 'cancellation'),
    ),
  );
  void previews(List<Result<PlanStatementPreview>> answers) {
    var index = 0;
    onPreview().thenAnswer((_) async => answers[index++]);
  }

  void imports(List<Result<PlanImportOutcome>> answers) {
    var index = 0;
    when(() => plans.import(any())).thenAnswer((_) async => answers[index++]);
  }

  List<PlanImportAttempt> sent() =>
      verify(() => plans.import(captureAny())).captured
          .cast<PlanImportAttempt>();

  PlanStatementBloc build() =>
      PlanStatementBloc(plans, files, PortfolioCommandCoordinator());
  PlanFileRequested pick([ImportSource? source]) => PlanFileRequested(
    ownerId: 'A',
    revision: 17,
    dropped: source ?? _source(),
  );
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 5));

  PlanReviewing review(
    PlanStatementPreview preview, {
    PlanStatementMode mode = PlanStatementMode.append,
    int revision = 17,
    Failure? failure,
  }) => PlanReviewing(
    fileName: 'historico.pdf',
    mode: mode,
    revision: revision,
    preview: preview,
    failure: failure,
  );
  const reading = PlanReadingFile('historico.pdf');
  const asking = PlanPreviewing('historico.pdf', PlanStatementMode.append);

  group('arquivo e prévia', () {
    blocTest<PlanStatementBloc, PlanStatementState>(
      'prévia pronta, sem gravar nada',
      setUp: () => previews([Success(ready)]),
      build: build,
      act: (bloc) => bloc.add(pick()),
      wait: const Duration(milliseconds: 5),
      expect: () => [reading, asking, review(ready)],
      verify: (_) => verifyNever(() => plans.import(any())),
    );
    blocTest<PlanStatementBloc, PlanStatementState>(
      'o seletor fechado volta ao início',
      build: build,
      act: (bloc) async {
        bloc.add(const PlanFileRequested(ownerId: 'A', revision: 17));
        await settle();
        files.picks.single.complete(const Success(null));
      },
      wait: const Duration(milliseconds: 5),
      expect: () => [const PlanSelecting(), const PlanIdle()],
    );
    for (final (name, source) in [
      ('nome que não é PDF', _source(null, 'historico.csv')),
      ('conteúdo que não é PDF', _source(Uint8List.fromList([1, 2, 3, 4, 5]))),
      ('mais de 5 MB', _source(Uint8List(PlanStatementFile.maxBytes + 1))),
    ]) {
      blocTest<PlanStatementBloc, PlanStatementState>(
        '$name não sai do aparelho',
        build: build,
        act: (bloc) => bloc.add(pick(source)),
        wait: const Duration(milliseconds: 50),
        verify: (bloc) {
          expect(bloc.state, isA<PlanFailed>());
          expect((bloc.state as PlanFailed).canRetry, isFalse);
          verifyNever(
            () => plans.preview(
              ownerId: any(named: 'ownerId'),
              file: any(named: 'file'),
              mode: any(named: 'mode'),
              cancellation: any(named: 'cancellation'),
            ),
          );
        },
      );
    }
    blocTest<PlanStatementBloc, PlanStatementState>(
      'indisponível: a prévia se repete com o mesmo arquivo',
      setUp: () => previews([const Err(NetworkFailure()), Success(ready)]),
      build: build,
      act: (bloc) async {
        bloc.add(pick());
        await settle();
        bloc.add(const PlanPreviewRequested(revision: 18));
      },
      wait: const Duration(milliseconds: 5),
      expect: () => [
        reading,
        asking,
        const PlanFailed(NetworkFailure(), canRetry: true),
        asking,
        review(ready, revision: 18),
      ],
    );
    test('cancelar descarta a resposta que chega depois', () async {
      final answer = Completer<Result<PlanStatementPreview>>();
      CancellationSignal? signal;
      onPreview().thenAnswer((call) {
        signal = call.namedArguments[#cancellation] as CancellationSignal?;
        return answer.future;
      });
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(pick());
      await settle();
      bloc.add(const PlanStatementReset());
      await settle();
      expect(signal!.cancelled, isTrue);
      answer.complete(Success(ready));
      await settle();
      expect(bloc.state, const PlanIdle());
    });
  });

  group('gravação', () {
    blocTest<PlanStatementBloc, PlanStatementState>(
      'usa a revisão da prévia e termina com o recibo',
      setUp: () {
        previews([Success(ready)]);
        imports([const Success(PlanImportReceipt(imported: 1, quotes: 2))]);
      },
      build: build,
      act: (bloc) async {
        bloc.add(pick());
        await settle();
        bloc
          ..add(const PlanImportConfirmed())
          ..add(const PlanImportConfirmed());
      },
      wait: const Duration(milliseconds: 5),
      skip: 2,
      expect: () => [
        review(ready),
        PlanImporting(review(ready)),
        const PlanImported(
          PlanImportReceipt(imported: 1, quotes: 2),
          PlanStatementMode.append,
        ),
      ],
      verify: (_) {
        final attempt = sent().single;
        expect(attempt.revision, 17);
        expect(attempt.ownerId, 'A');
        expect(attempt.migratedTicker, isNull);
      },
    );
    blocTest<PlanStatementBloc, PlanStatementState>(
      'com avisos, a confirmação é ignorada',
      setUp: () => previews([Success(legacy)]),
      build: build,
      act: (bloc) async {
        bloc.add(pick());
        await settle();
        bloc.add(const PlanImportConfirmed());
      },
      wait: const Duration(milliseconds: 5),
      skip: 2,
      expect: () => [review(legacy)],
      verify: (_) => verifyNever(() => plans.import(any())),
    );
    blocTest<PlanStatementBloc, PlanStatementState>(
      'migração: outra prévia do mesmo arquivo e o plano no envio',
      setUp: () {
        previews([Success(legacy), Success(swap)]);
        imports([
          const Success(PlanImportReceipt(imported: 2, quotes: 2, removed: 3)),
        ]);
      },
      build: build,
      act: (bloc) async {
        bloc.add(pick());
        await settle();
        bloc.add(
          const PlanPreviewRequested(
            revision: 17,
            mode: PlanStatementMode.migrate,
          ),
        );
        await settle();
        bloc.add(const PlanImportConfirmed());
      },
      wait: const Duration(milliseconds: 5),
      verify: (bloc) {
        expect((bloc.state as PlanImported).migrated, isTrue);
        final attempt = sent().single;
        expect(attempt.mode, PlanStatementMode.migrate);
        expect(attempt.migratedTicker, 'PLANO-A');
      },
    );
    blocTest<PlanStatementBloc, PlanStatementState>(
      'conflito: pede outra prévia, com chave e revisão novas',
      setUp: () {
        previews([Success(ready), Success(ready)]);
        imports([
          const Err(_outdated),
          const Success(PlanImportReceipt(imported: 1, quotes: 2)),
        ]);
      },
      build: build,
      act: (bloc) async {
        bloc.add(pick());
        await settle();
        bloc.add(const PlanImportConfirmed());
        await settle();
        expect(bloc.state, const PlanOutdated(_outdated));
        bloc.add(const PlanPreviewRequested(revision: 18));
        await settle();
        bloc.add(const PlanImportConfirmed());
      },
      wait: const Duration(milliseconds: 5),
      verify: (_) {
        final attempts = sent();
        expect(attempts.map((a) => a.revision), [17, 18]);
        expect(attempts.map((a) => a.operationId).toSet(), hasLength(2));
      },
    );
    blocTest<PlanStatementBloc, PlanStatementState>(
      'sem resposta: a repetição é a mesma tentativa',
      setUp: () {
        previews([Success(ready)]);
        imports([const Err(_offline), const Success(PlanImportReceipt())]);
      },
      build: build,
      act: (bloc) async {
        bloc.add(pick());
        await settle();
        bloc.add(const PlanImportConfirmed());
        await settle();
        expect(bloc.state, review(ready, failure: _offline));
        // Uma prévia nova trocaria a chave: não é aceita agora.
        bloc.add(const PlanPreviewRequested(revision: 18));
        await settle();
        bloc.add(const PlanImportConfirmed());
      },
      wait: const Duration(milliseconds: 5),
      verify: (bloc) {
        expect(bloc.state, isA<PlanImported>());
        final attempts = sent();
        expect(attempts, hasLength(2));
        expect(identical(attempts.first, attempts.last), isTrue);
      },
    );
    blocTest<PlanStatementBloc, PlanStatementState>(
      'os avisos que surgem na gravação voltam à prévia',
      setUp: () {
        previews([Success(ready)]);
        imports([Success(PlanImportBlocked(legacy))]);
      },
      build: build,
      act: (bloc) async {
        bloc.add(pick());
        await settle();
        bloc.add(const PlanImportConfirmed());
      },
      wait: const Duration(milliseconds: 5),
      verify: (bloc) => expect(bloc.state, review(legacy)),
    );
    blocTest<PlanStatementBloc, PlanStatementState>(
      'conta sem acesso termina em falha, sem repetição',
      setUp: () {
        previews([Success(ready)]);
        imports([const Err(AuthFailure(message: 'Sem acesso'))]);
      },
      build: build,
      act: (bloc) async {
        bloc.add(pick());
        await settle();
        bloc.add(const PlanImportConfirmed());
      },
      wait: const Duration(milliseconds: 5),
      verify: (bloc) => expect(
        bloc.state,
        const PlanFailed(AuthFailure(message: 'Sem acesso')),
      ),
    );
    test('fechar durante o envio não o interrompe nem emite depois', () async {
      previews([Success(ready)]);
      final answer = Completer<Result<PlanImportOutcome>>();
      when(() => plans.import(any())).thenAnswer((_) => answer.future);
      final bloc = build()..add(pick());
      await settle();
      bloc.add(const PlanImportConfirmed());
      await settle();
      bloc.add(const PlanStatementReset());
      await settle();
      expect(bloc.state, isA<PlanImporting>());
      final closing = bloc.close();
      answer.complete(const Success(PlanImportReceipt()));
      await closing;
      verify(() => plans.import(any())).called(1);
    });
  });

  group('reversão', () {
    PlanRevertBloc build() =>
        PlanRevertBloc(plans, PortfolioCommandCoordinator());
    const load = PlanMigrationsRequested('A');
    const confirm = PlanRevertConfirmed(
      ownerId: 'A',
      migration: _migration,
      revision: 18,
    );
    void known(List<PlanMigration> list) =>
        when(() => plans.migrations('A'))
            .thenAnswer((_) async => Success(list));
    void reverts(List<Result<PlanRevertReceipt>> answers) {
      var index = 0;
      when(() => plans.revert(any())).thenAnswer((_) async => answers[index++]);
    }

    List<PlanRevertAttempt> sent() =>
        verify(() => plans.revert(captureAny())).captured
            .cast<PlanRevertAttempt>();

    blocTest<PlanRevertBloc, PlanRevertState>(
      'sem migração conhecida, não é oferecida',
      setUp: () => known([]),
      build: build,
      act: (bloc) => bloc
        ..add(load)
        ..add(confirm),
      wait: const Duration(milliseconds: 5),
      verify: (bloc) {
        expect(bloc.state, const PlanRevertUnavailable());
        verifyNever(() => plans.revert(any()));
      },
    );
    blocTest<PlanRevertBloc, PlanRevertState>(
      'desfaz a migração confirmada',
      setUp: () {
        known([_migration]);
        reverts([const Success(PlanRevertReceipt(restored: 3, removed: 2))]);
      },
      build: build,
      act: (bloc) async {
        bloc.add(load);
        await settle();
        bloc.add(confirm);
      },
      wait: const Duration(milliseconds: 5),
      expect: () => [
        const PlanRevertAvailable([_migration]),
        const PlanReverting(_migration),
        const PlanReverted(PlanRevertReceipt(restored: 3, removed: 2)),
      ],
      verify: (_) {
        final attempt = sent().single;
        expect(attempt.migration.id, planKey);
        expect(attempt.revision, 18);
      },
    );
    blocTest<PlanRevertBloc, PlanRevertState>(
      'sem resposta, repete com a mesma chave; em conflito, usa outra',
      setUp: () {
        known([_migration]);
        reverts([
          const Err(_offline),
          const Err(_outdated),
          const Success(PlanRevertReceipt()),
        ]);
      },
      build: build,
      act: (bloc) async {
        bloc.add(load);
        await settle();
        bloc.add(confirm);
        await settle();
        expect((bloc.state as PlanRevertAvailable).unconfirmed, isTrue);
        bloc.add(confirm);
        await settle();
        expect((bloc.state as PlanRevertAvailable).unconfirmed, isFalse);
        bloc.add(confirm);
      },
      wait: const Duration(milliseconds: 5),
      verify: (bloc) {
        expect(bloc.state, isA<PlanReverted>());
        final attempts = sent();
        expect(attempts[0].operationId, attempts[1].operationId);
        expect(attempts[2].operationId, isNot(attempts[1].operationId));
      },
    );
    blocTest<PlanRevertBloc, PlanRevertState>(
      'migração inexistente encerra a oferta',
      setUp: () {
        known([_migration]);
        reverts([
          const Err(ConflictFailure(message: 'x', code: PlanFailure.gone)),
        ]);
      },
      build: build,
      act: (bloc) async {
        bloc.add(load);
        await settle();
        bloc.add(confirm);
      },
      wait: const Duration(milliseconds: 5),
      verify: (bloc) => expect(bloc.state, isA<PlanRevertGone>()),
    );
  });
}
