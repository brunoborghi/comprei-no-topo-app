import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/file_drop.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_file_drop.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_export_encoder.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/data/services/local_file_parser_and_exporter.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/import_deduplication_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/portfolio_export_service.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/transfer_fixture.dart';
import '../../support/pump_loading.dart';

// Keep the widget clock deterministic. The real worker is exercised for
// every format by transfer_files_test.
class _InlineEncoder extends LocalExportEncoder {
  _InlineEncoder(this.codec) : super(codec);
  final LocalFileParserAndExporter codec;
  @override
  Future<Result<TransferDocument>> portfolio(
    PortfolioSnapshot snapshot,
    ExportFormat format,
  ) async => Success(codec.encode(snapshot: snapshot, format: format));
}

class _Host extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _AI extends Mock implements AiImportExportRepository {}

class _Record extends Mock implements RecordTransactionUseCase {}

class _Ledger extends Mock implements PortfolioRepository {}

void main() {
  late _AI ai;
  late _Ledger ledger;
  late TestTransferFiles files;
  late StreamController<PortfolioState> changes;
  late PortfolioState current;
  late SmartImportBloc importer;
  late FileExportBloc exporter;
  Future<void> show(WidgetTester tester) async {
    ai = _AI();
    ledger = _Ledger();
    files = TestTransferFiles();
    final host = _Host();
    current = const PortfolioState(
      ownerId: 'A',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      lastResetBackupJson: '{"teste":"ação"}',
    );
    changes = StreamController<PortfolioState>.broadcast();
    addTearDown(changes.close);
    when(() => host.stream).thenAnswer((_) => changes.stream);
    when(() => host.state).thenAnswer((_) => current);
    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: host,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(
            body: SmartImportExportSheet(
              importFactory: () => importer = SmartImportBloc(
                ai,
                const ImportDeduplicationService(),
                _Record(),
                ledger,
                PortfolioCommandCoordinator(),
                files,
              ),
              exportFactory: () => exporter = FileExportBloc(
                files,
                _InlineEncoder(
                  LocalFileParserAndExporter(const PortfolioExportService()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await pumpLoading(tester);
  }

  Future<void> click(WidgetTester tester, String label) async {
    final target = find.text(label).first;
    await tester.ensureVisible(target);
    await pumpLoading(tester);
    await tester.tap(target);
    await pumpLoading(tester);
  }

  setUpAll(() => registerFallbackValue(Uint8List(0)));
  testWidgets(
    'E07 · seleção completa chega à revisão local sem envio automático',
    (tester) async {
      await show(tester);
      when(
        () => ledger.importProgress(
          'A',
          any(),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Success(null));
      when(
        () => ai.parseLocalFile(
          fileName: 'x.json',
          bytes: any(named: 'bytes'),
        ),
      ).thenAnswer(
        (_) async => const Success(
          ParsedFileOutcome(
            fileName: 'x.json',
            fileType: 'json',
            sheets: [],
            nativeBackupSnapshot: PortfolioSnapshot(),
          ),
        ),
      );
      await click(tester, 'Escolher arquivo');
      files.picks.single.complete(
        Success(
          ImportSource(
            'x.json',
            () => Stream.fromIterable([utf8.encode('{'), utf8.encode('}')]),
          ),
        ),
      );
      await tester.pump();
      await pumpLoading(tester);
      expect(tester.takeException(), isNull);
      expect(importer.state, isA<SmartImportReviewingProposal>());
      final bytes =
          verify(
                () => ai.parseLocalFile(
                  fileName: 'x.json',
                  bytes: captureAny(named: 'bytes'),
                ),
              ).captured.single
              as Uint8List;
      expect(utf8.decode(bytes), '{}');
      verify(
        () => ledger.importProgress(
          'A',
          any(),
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);
      verifyNoMoreInteractions(ledger);
      verifyNoMoreInteractions(ai);
    },
  );

  testWidgets('Arquivo solto na área chega à tela com os mesmos bytes', (
    tester,
  ) async {
    await show(tester);
    when(
      () => ledger.importProgress(
        'A',
        any(),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Success(null));
    when(
      () => ai.parseLocalFile(
        fileName: any(named: 'fileName'),
        bytes: any(named: 'bytes'),
      ),
    ).thenAnswer(
      (_) async => const Success(
        ParsedFileOutcome(
          fileName: 'extrato.CSV',
          fileType: 'csv',
          sheets: [],
          nativeBackupSnapshot: PortfolioSnapshot(),
        ),
      ),
    );
    final sent = Uint8List.fromList(utf8.encode('data;ação\n1;ITSA4'));
    var reads = 0;
    // O navegador entrega o arquivo por este mesmo retorno. A leitura real
    // está em test/file_drop_web_test.dart.
    void drop(String name) =>
        tester.widget<CntFileDrop>(find.byType(CntFileDrop)).onDrop!(
          DroppedFile(
            name: name,
            size: sent.length,
            read: () async {
              reads++;
              return sent;
            },
          ),
        );
    drop('foto.png');
    await pumpLoading(tester);
    expect(find.textContaining('Este formato não é aceito'), findsOneWidget);
    expect(reads, 0);
    verifyZeroInteractions(ai);

    drop('extrato.CSV');
    await tester.pump();
    await pumpLoading(tester);
    expect(reads, 1);
    expect(files.picks, isEmpty);
    expect(importer.state, isA<SmartImportReviewingProposal>());
    final read = verify(
      () => ai.parseLocalFile(
        fileName: 'extrato.CSV',
        bytes: captureAny(named: 'bytes'),
      ),
    ).captured.single;
    expect(read, sent);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E07 · dispensar o seletor não produz erro nem consulta', (
    tester,
  ) async {
    await show(tester);
    await click(tester, 'Escolher arquivo');
    files.picks.single.complete(const Success(null));
    await pumpLoading(tester);
    expect(find.text('Escolher arquivo'), findsOneWidget);
    verifyZeroInteractions(ai);
    verifyZeroInteractions(ledger);
  });
  testWidgets(
    'E07 · cancelamento durante o seletor descarta a seleção tardia',
    (tester) async {
      await show(tester);
      await click(tester, 'Escolher arquivo');
      await click(tester, 'Cancelar importação');
      await click(tester, 'Escolher arquivo');
      var opened = false;
      files.picks.first.complete(
        Success(
          ImportSource('x.csv', () {
            opened = true;
            return const Stream.empty();
          }),
        ),
      );
      await pumpLoading(tester);
      expect(importer.state, isA<SmartImportSelecting>());
      expect(opened, isFalse);
      files.picks.last.complete(const Success(null));
      await pumpLoading(tester);
      verifyZeroInteractions(ledger);
    },
  );
  for (final reason in ['cancelar', 'trocar de titular', 'fechar']) {
    testWidgets('E07 · $reason durante a leitura libera a assinatura', (
      tester,
    ) async {
      await show(tester);
      await click(tester, 'Escolher arquivo');
      final input = StreamController<Uint8List>();
      addTearDown(input.close);
      files.picks.single.complete(
        Success(ImportSource('x.csv', () => input.stream)),
      );
      await pumpLoading(tester);
      expect(input.hasListener, isTrue);
      final previous = importer;
      input.add(utf8.encode('a;b'));
      if (reason == 'fechar') {
        await tester.pumpWidget(const SizedBox.shrink());
      } else if (reason == 'cancelar') {
        await click(tester, 'Cancelar importação');
      } else {
        current = const PortfolioState(
          ownerId: 'B',
          isAuthenticated: true,
          status: PortfolioLoadStatus.ready,
        );
        changes.add(current);
      }
      await pumpLoading(tester);
      expect(input.hasListener, isFalse);
      if (reason != 'cancelar') expect(previous.isClosed, isTrue);
      if (reason != 'fechar') expect(importer.state, isA<SmartImportIdle>());
      verifyZeroInteractions(ai);
      verifyZeroInteractions(ledger);
    });
  }
  testWidgets(
    'E07 · backup usa o JSON da exclusão e não anuncia sucesso ao cancelar',
    (tester) async {
      await show(tester);
      files.result = const Success(FileDelivery.dismissed);
      await click(tester, 'Exportar');
      await tester.dragUntilVisible(
        find.text('Salvar backup JSON'),
        find.byType(ListView).last,
        const Offset(0, -320),
      );
      await pumpLoading(tester);
      await click(tester, 'Salvar backup JSON');
      expect(exporter.state.status, FileExportStatus.cancelled);
      expect(utf8.decode(files.saved.single.bytes), '{"teste":"ação"}');
      expect(files.shared, isEmpty);
      expect(find.text('Salvamento cancelado'), findsOneWidget);
      expect(find.textContaining('Backup preparado'), findsNothing);
      verifyZeroInteractions(ledger);
    },
  );
  testWidgets(
    'E07 · a troca de conta descarta o resultado da exportação anterior',
    (tester) async {
      await show(tester);
      await click(tester, 'Exportar');
      final first = exporter;
      files.pending = Completer<Result<FileDelivery>>();
      final button = find.byType(CntLinkCard).first;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await pumpLoading(tester);
      expect(files.shared, hasLength(1));
      current = const PortfolioState(
        ownerId: 'B',
        isAuthenticated: true,
        status: PortfolioLoadStatus.ready,
      );
      changes.add(current);
      await pumpLoading(tester);
      expect(first.isClosed, isTrue);
      files.pending!.complete(const Success(FileDelivery.delivered));
      await pumpLoading(tester);
      expect(exporter.state.status, FileExportStatus.idle);
      expect(find.textContaining('Arquivo preparado'), findsNothing);
    },
  );
}
