import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/copy/plan_statement_copy.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/file_drop.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_file_drop.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_revert_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_statement_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/plan_statement_sheet.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/plan_statement_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/plan_statement_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/cnt_app.dart';
import '../../support/plan_statement_fixture.dart';
import '../../support/pump_loading.dart';
import '../../support/transfer_fixture.dart';

class _Host extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Plans extends Mock implements PlanStatementRepository {}

class _Export extends MockBloc<FileExportEvent, FileExportState>
    implements FileExportBloc {}

class _Importer extends MockBloc<SmartImportEvent, SmartImportState>
    implements SmartImportBloc {
  _Importer() {
    when(() => state).thenReturn(const SmartImportIdle());
  }
}

const _offline = NetworkFailure(
  message: PlanStatementCopy.uncertain,
  code: PlanFailure.uncertain,
);
const _migration = PlanMigration(id: planKey, ticker: 'PLANO-A');

void main() {
  late _Plans plans;
  late _Host host;
  late _Export exporter;
  late PrivacyCubit privacy;
  late StreamController<PortfolioState> changes;
  late PortfolioState book;
  late List<Result<PlanStatementPreview>> previews;
  late List<Result<PlanImportOutcome>> imports;
  late List<PlanStatementMode> modes;
  late List<PlanMigration> known;

  final ready = decodePlanStatement(planPreviewJson());
  final legacy = decodePlanStatement(
    planPreviewJson(
      writable: false,
      issues: [
        planIssueJson('legacy_rows', '2026-10'),
        planIssueJson('quote_conflict', '2026-11'),
        planIssueJson('codigo_novo'),
      ],
    ),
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
    registerFallbackValue(
      const PortfolioFileRequested(
        PortfolioSnapshot(),
        ExportFormat.jsonBackup,
      ),
    );
    registerFallbackValue(
      const PortfolioSubscriptionRequested(ownerId: 'A', isAuthenticated: true),
    );
  });

  setUp(() async {
    plans = _Plans();
    previews = [Success(ready)];
    imports = [const Success(PlanImportReceipt(imported: 1, quotes: 2))];
    modes = [];
    known = [];
    var keys = 0;
    when(plans.newOperation).thenAnswer((_) => 'chave-${++keys}');
    when(
      () => plans.preview(
        ownerId: any(named: 'ownerId'),
        file: any(named: 'file'),
        mode: any(named: 'mode'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((call) async {
      modes.add(call.namedArguments[#mode] as PlanStatementMode);
      return previews.removeAt(0);
    });
    when(() => plans.import(any()))
        .thenAnswer((_) async => imports.removeAt(0));
    when(() => plans.migrations(any())).thenAnswer((_) async => Success(known));
    book = const PortfolioState(
      ownerId: 'A',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      snapshot: PortfolioSnapshot(revision: 17),
    );
    changes = StreamController<PortfolioState>.broadcast();
    host = _Host();
    when(() => host.stream).thenAnswer((_) => changes.stream);
    when(() => host.state).thenAnswer((_) => book);
    exporter = _Export();
    when(() => exporter.state)
        .thenReturn(const FileExportState(FileExportStatus.idle));
    privacy = await testPrivacy();
  });
  tearDown(() async {
    await changes.close();
    await privacy.close();
  });

  Future<void> show(WidgetTester tester, {double width = 920}) async {
    tester.view
      ..physicalSize = Size(width, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider<PrivacyCubit>.value(
        value: privacy,
        child: AppPortfolioScope.value(
          value: host,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: Scaffold(
              body: PlanStatementSheet(
                statementFactory: () => PlanStatementBloc(
                  plans,
                  TestTransferFiles(),
                  PortfolioCommandCoordinator(),
                ),
                revertFactory: () =>
                    PlanRevertBloc(plans, PortfolioCommandCoordinator()),
                exportFactory: () => exporter,
              ),
            ),
          ),
        ),
      ),
    );
    await pumpLoading(tester);
  }

  Future<void> drop(
    WidgetTester tester, {
    String name = 'historico.pdf',
  }) async {
    tester.widget<CntFileDrop>(find.byType(CntFileDrop)).onDrop!(
      DroppedFile(name: name, size: planPdf.length, read: () async => planPdf),
    );
    await tester.pump();
    await pumpLoading(tester);
  }

  Finder button(String label) =>
      find.byWidgetPredicate((w) => w is CntButton && w.label == label);
  bool enabled(WidgetTester tester, String label) =>
      tester.widget<CntButton>(button(label)).onPressed != null;
  Future<void> click(WidgetTester tester, String label) async {
    await tester.ensureVisible(button(label).last);
    await pumpLoading(tester);
    await tester.tap(button(label).last);
    await pumpLoading(tester);
  }

  int reloads() =>
      verify(() => host.add(any(that: isA<PortfolioSubscriptionRequested>())))
          .callCount;
  void noReload() => verifyNever(
    () => host.add(any(that: isA<PortfolioSubscriptionRequested>())),
  );

  testWidgets('prévia pronta: resumo, o que será criado e confirmação', (
    tester,
  ) async {
    await show(tester);
    await drop(tester);
    expect(find.text('nov/2026'), findsWidgets);
    expect(find.text('Perfil B'), findsOneWidget);
    expect(find.text('O que será criado'), findsOneWidget);
    expect(find.text('Antes e depois'), findsNothing);
    await click(tester, 'Gravar extrato');
    expect(find.text('Gravar o extrato?'), findsOneWidget);
    verifyNever(() => plans.import(any()));
    await click(tester, 'Continuar conferindo');
    verifyNever(() => plans.import(any()));
    await click(tester, 'Gravar extrato');
    await click(tester, 'Gravar');
    expect(find.text('Extrato gravado'), findsOneWidget);
    expect(
      find.text('1 movimentação gravada · 2 cotas gravadas'),
      findsOneWidget,
    );
    expect(reloads(), 1);
  });

  testWidgets('avisos: texto por código, período e gravação bloqueada', (
    tester,
  ) async {
    previews = [Success(legacy), Success(swap)];
    await show(tester);
    await drop(tester);
    expect(
      find.text('out/2026 · O plano está registrado em reais'),
      findsOneWidget,
    );
    expect(
      find.text('nov/2026 · Cota já gravada com outro valor'),
      findsOneWidget,
    );
    expect(find.text('Aviso do extrato'), findsOneWidget);
    expect(find.text('Detalhe da API'), findsOneWidget);
    expect(button('Gravar extrato'), findsNothing);
    await click(tester, 'Ver prévia da migração');
    expect(modes, [PlanStatementMode.append, PlanStatementMode.migrate]);
    expect(find.text('Antes e depois'), findsOneWidget);
  });

  testWidgets('aviso sem migração: o botão de gravar fica desligado', (
    tester,
  ) async {
    previews = [
      Success(
        decodePlanStatement(
          planPreviewJson(
            writable: false,
            issues: [planIssueJson('migration_mismatch', '2026')],
          ),
        ),
      ),
    ];
    await show(tester);
    await drop(tester);
    expect(find.text('2026 · Os aportes do ano não batem'), findsOneWidget);
    expect(enabled(tester, 'Gravar extrato'), isFalse);
  });

  testWidgets('migração: antes e depois, exportação e reversão no fim', (
    tester,
  ) async {
    previews = [Success(legacy), Success(swap)];
    imports = [
      const Success(PlanImportReceipt(imported: 2, quotes: 2, removed: 3)),
    ];
    await show(tester);
    await drop(tester);
    await click(tester, 'Ver prévia da migração');
    expect(find.text('Movimentações em reais que saem'), findsOneWidget);
    expect(find.text('Aportes que aguardam a cota'), findsOneWidget);
    await click(tester, 'Exportar carteira');
    final request =
        verify(() => exporter.add(captureAny())).captured.single
            as PortfolioFileRequested;
    expect(request.format, ExportFormat.jsonBackup);
    await click(tester, 'Migrar para cotas');
    expect(find.text('Migrar o plano para cotas?'), findsOneWidget);
    expect(find.text('Você ainda não exportou a carteira.'), findsOneWidget);
    known = [_migration];
    await click(tester, 'Migrar');
    expect(find.text('Plano migrado para cotas'), findsOneWidget);
    expect(button('Desfazer migração'), findsOneWidget);
  });

  testWidgets('conflito recarrega a carteira e pede outra prévia', (
    tester,
  ) async {
    previews = [Success(ready), Success(ready)];
    imports = [
      const Err(
        ConflictFailure(
          message: PlanStatementCopy.outdated,
          code: PlanFailure.outdated,
        ),
      ),
    ];
    await show(tester);
    await drop(tester);
    await click(tester, 'Gravar extrato');
    await click(tester, 'Gravar');
    expect(find.text(PlanStatementCopy.outdated), findsOneWidget);
    expect(reloads(), 1);
    await click(tester, 'Pedir nova prévia');
    expect(find.text('O que será criado'), findsOneWidget);
    expect(modes, hasLength(2));
  });

  testWidgets('sem resposta: repete a mesma tentativa, sem recarregar', (
    tester,
  ) async {
    imports = [const Err(_offline), const Success(PlanImportReceipt())];
    await show(tester);
    await drop(tester);
    await click(tester, 'Gravar extrato');
    await click(tester, 'Gravar');
    expect(find.text(PlanStatementCopy.uncertain), findsOneWidget);
    noReload();
    await click(tester, 'Repetir envio');
    expect(find.text('A gravação foi confirmada.'), findsOneWidget);
    final attempts = verify(() => plans.import(captureAny())).captured;
    expect(attempts, hasLength(2));
    expect(identical(attempts.first, attempts.last), isTrue);
  });

  testWidgets('nada novo não recarrega nem fala em gravação', (tester) async {
    imports = [
      const Success(PlanImportReceipt(imported: 0, quotes: 0, changed: false)),
    ];
    await show(tester);
    await drop(tester);
    await click(tester, 'Gravar extrato');
    await click(tester, 'Gravar');
    expect(find.text('Sua carteira já está em dia'), findsOneWidget);
    noReload();
  });

  testWidgets('reversão pede confirmação e avisa o que muda', (tester) async {
    known = [_migration];
    when(() => plans.revert(any())).thenAnswer(
      (_) async => const Success(PlanRevertReceipt(restored: 3, removed: 2)),
    );
    await show(tester);
    await click(tester, 'Desfazer migração');
    expect(find.text('Desfazer a migração?'), findsOneWidget);
    await click(tester, 'Manter em cotas');
    verifyNever(() => plans.revert(any()));
    await click(tester, 'Desfazer migração');
    await click(tester, 'Desfazer');
    final attempt =
        verify(() => plans.revert(captureAny())).captured.single
            as PlanRevertAttempt;
    expect(attempt.migration, _migration);
    expect(attempt.revision, 17);
    expect(find.text('Migração desfeita'), findsOneWidget);
    expect(reloads(), 1);
  });

  testWidgets('sem carteira lida, o arquivo não é aceito', (tester) async {
    book = const PortfolioState(ownerId: 'A', isAuthenticated: true);
    await show(tester);
    await drop(tester);
    expect(modes, isEmpty);
    expect(tester.widget<CntFileDrop>(find.byType(CntFileDrop)).onPick, isNull);
  });

  testWidgets('arquivo que não é PDF é recusado na área', (tester) async {
    await show(tester);
    await drop(tester, name: 'carteira.csv');
    expect(find.text(PlanStatementCopy.invalidFile), findsOneWidget);
    expect(modes, isEmpty);
  });

  testWidgets('valores ocultos: some o que é da pessoa, fica a cota', (
    tester,
  ) async {
    previews = [Success(legacy)];
    await privacy.setMasked(true);
    await show(tester, width: 390);
    await drop(tester);
    expect(find.textContaining('240,60'), findsNothing);
    expect(find.textContaining('200,5'), findsNothing);
    expect(find.text('Detalhe da API'), findsNothing);
    expect(find.text('nov/2026'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('trocar de conta descarta o arquivo e a prévia', (tester) async {
    await show(tester);
    await drop(tester);
    expect(find.text('O que será criado'), findsOneWidget);
    book = const PortfolioState(
      ownerId: 'B',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      snapshot: PortfolioSnapshot(revision: 3),
    );
    changes.add(book);
    await tester.pump();
    await pumpLoading(tester);
    expect(find.text('O que será criado'), findsNothing);
    expect(find.byType(CntFileDrop), findsOneWidget);
  });

  testWidgets('Importar abre o extrato no lugar da própria janela', (
    tester,
  ) async {
    PlanStatementBloc? opened;
    getIt
      ..registerFactory<SmartImportBloc>(_Importer.new)
      ..registerFactory<PlanStatementBloc>(
        () => opened = PlanStatementBloc(
          plans,
          TestTransferFiles(),
          PortfolioCommandCoordinator(),
        ),
      )
      ..registerFactory<PlanRevertBloc>(
        () => PlanRevertBloc(plans, PortfolioCommandCoordinator()),
      )
      ..registerFactory<FileExportBloc>(testFileExportBloc);
    addTearDown(getIt.reset);
    for (final width in [390.0, 1200.0]) {
      tester.view
        ..physicalSize = Size(width, 1000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        BlocProvider<PrivacyCubit>.value(
          key: ValueKey(width),
          value: privacy,
          child: AppPortfolioScope.value(
            value: host,
            child: MaterialApp(
              theme: CntTheme.light(),
              home: Builder(
                builder: (context) => TextButton(
                  onPressed: () => SmartImportExportSheet.show(context),
                  child: const Text('abrir'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await pumpLoading(tester);
      final entry = find.byKey(const Key('open_plan_statement'));
      await tester.ensureVisible(entry);
      await pumpLoading(tester);
      await tester.tap(entry);
      await pumpLoading(tester, limit: const Duration(seconds: 2));
      expect(find.byType(SmartImportExportSheet), findsNothing);
      expect(find.byType(PlanStatementSheet), findsOneWidget);
      expect(find.text(PlanStatementSheet.title), findsOneWidget);
      expect(opened!.state, const PlanIdle());
      expect(tester.takeException(), isNull);
    }
  });
}
