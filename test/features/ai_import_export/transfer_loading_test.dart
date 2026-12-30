import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_report_loading.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/cnt_app.dart';
import '../../support/transfer_fixture.dart';
import '../../support/pump_loading.dart';

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Import extends MockBloc<SmartImportEvent, SmartImportState>
    implements SmartImportBloc {}

void main() {
  late PrivacyCubit privacy;
  setUpAll(() => registerFallbackValue(const SmartImportReset()));
  setUp(() async => privacy = await testPrivacy());
  for (final width in [320.0, 1200.0]) {
    for (final state in const <SmartImportState>[
      SmartImportReadingFile('dados.csv'),
      SmartImportApplyingBatch(120, currentChunk: 2, totalChunks: 4),
      SmartImportIdle(),
    ]) {
      testWidgets('Progresso no topo · $width · ${state.runtimeType}', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 760);
        addTearDown(tester.view.reset);
        final portfolio = _Portfolio();
        final importer = _Import();
        when(() => portfolio.state)
            .thenReturn(const PortfolioState(readInProgress: true));
        when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
        when(() => importer.state).thenReturn(state);
        when(() => importer.stream).thenAnswer((_) => const Stream.empty());
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              AppPortfolioScope.value(value: portfolio),
              BlocProvider<SmartImportBloc>.value(value: importer),
            ],
            child: MaterialApp(
              theme: CntTheme.light(),
              home: const Scaffold(
                body: SmartImportExportSheet(exportFactory: testFileExportBloc),
              ),
            ),
          ),
        );
        if (state is SmartImportIdle) {
          expect(find.byType(CntTopProgress), findsNothing);
          await tester.tap(find.text('Exportar').first);
          await pumpLoading(tester);
          expect(
            find.text('Carregando carteira para exportação…'),
            findsOneWidget,
          );
          expect(find.textContaining('Cinco abas'), findsOneWidget);
          expect(
            tester
                .widgetList<CntLinkCard>(find.byType(CntLinkCard))
                .map((card) => card.enabled),
            everyElement(isFalse),
          );
        }
        if (state is SmartImportIdle) {
          final bar = find.byType(CntTopProgress);
          expect(bar, findsOneWidget);
          expect(tester.getTopLeft(bar), Offset.zero);
          expect(tester.getSize(bar).width, width);
          expect(
            tester.getTopLeft(find.text('Arquivos da carteira')).dy,
            greaterThan(tester.getBottomLeft(bar).dy),
          );
        } else {
          // O andamento fica na própria etapa, sem um segundo sinal no topo.
          expect(find.byType(CntTopProgress), findsNothing);
          expect(find.byType(CntProgress), findsOneWidget);
        }
        if (state is SmartImportApplyingBatch) {
          expect(
            tester.widget<CntProgress>(find.byType(CntProgress)).value,
            .25,
          );
          expect(find.text('Gravando parte 2 de 4'), findsOneWidget);
          expect(find.text('Parar após esta parte'), findsOneWidget);
        } else if (state is SmartImportReadingFile) {
          expect(find.byType(ImportReviewRow), findsNWidgets(3));
          expect(find.textContaining('dados.csv'), findsOneWidget);
        }
        if (state is SmartImportIdle) {
          int currentTab() => tester
              .widget<CntUnderlineTabs<int>>(find.byType(CntUnderlineTabs<int>))
              .selected;
          expect(currentTab(), 1);
          // Arrastar não troca de aba (P-04).
          final formats = find.textContaining('Cinco abas');
          await tester.drag(formats, Offset(width * .8, 0));
          await pumpLoading(tester);
          expect(currentTab(), 1);
          await tester.tap(find.text('Importar').first);
          await tester.pump();
          expect(currentTab(), 0);
          expect(formats, findsNothing);
          expect(find.byType(CntTopProgress), findsNothing);
        }
        expect(tester.takeException(), isNull);
      });
    }
    testWidgets('Estrutura de administração e análise $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 760);
      addTearDown(tester.view.reset);
      for (final child in const [
        AdminStatusCard(checkingAccess: true),
        AiReportLoading(briefing: true),
        AiReportLoading(briefing: false),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(body: child),
          ),
        );
        if (child is AdminStatusCard) {
          expect(find.text('Dados compartilhados'), findsOneWidget);
          expect(find.text('Administrador'), findsNothing);
          expect(find.byType(CntAreaSkeleton), findsNWidgets(2));
        }
        expect(
          tester
              .widget<CntAreaSkeleton>(find.byType(CntAreaSkeleton).first)
              .child,
          isNotNull,
        );
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('Esc fecha depois que o botão focado some', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 1000);
    addTearDown(tester.view.reset);
    final portfolio = _Portfolio();
    final importer = _Import();
    final states = StreamController<SmartImportState>.broadcast();
    addTearDown(states.close);
    when(() => portfolio.state).thenReturn(const PortfolioState());
    whenListen(importer, states.stream, initialState: const SmartImportIdle());
    when(importer.close).thenAnswer((_) async {});
    getIt
      ..registerFactory<FileExportBloc>(testFileExportBloc)
      ..registerFactory<SmartImportBloc>(() => importer);
    addTearDown(getIt.reset);
    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: portfolio,
        child: BlocProvider(
          create: (_) => privacy,
          child: MaterialApp(
            theme: CntTheme.light(),
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => SmartImportExportSheet.show(context),
                child: const Text('Abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    final button = find.text('Escolher arquivo');
    Focus.of(tester.element(button)).requestFocus();
    await tester.pump();
    expect(Focus.of(tester.element(button)).hasFocus, isTrue);
    states.add(const SmartImportCompleted(importedCount: 1, ignoredCount: 0));
    await tester.pumpAndSettle();
    expect(button, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(SmartImportExportSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('A importação concluída é festejada uma vez por arquivo', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 1000);
    addTearDown(tester.view.reset);
    final portfolio = _Portfolio();
    when(() => portfolio.state)
        .thenReturn(const PortfolioState(ownerId: 'titular'));
    getIt
      ..registerSingleton<DevicePreferences>(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      )
      ..registerFactory<FileExportBloc>(testFileExportBloc);
    addTearDown(getIt.reset);

    Future<bool> celebrates(SmartImportCompleted done) async {
      final importer = _Import();
      whenListen(
        importer,
        Stream<SmartImportState>.value(done),
        initialState: const SmartImportIdle(),
      );
      when(importer.close).thenAnswer((_) async {});
      await tester.pumpWidget(
        AppPortfolioScope.value(
          value: portfolio,
          child: BlocProvider.value(
            value: privacy,
            child: MaterialApp(
              theme: CntTheme.light(),
              home: Scaffold(
                body: SmartImportExportSheet(importFactory: () => importer),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Importação concluída'), findsOneWidget);
      final wave = tester.widget<CntPinArt>(find.byType(CntPinArt)).ripple;
      if (wave != null) expect(wave.value, 1);
      await tester.pumpWidget(const SizedBox());
      return wave != null;
    }

    SmartImportCompleted done(String? batch, {int count = 3}) =>
        SmartImportCompleted(
          importedCount: count,
          ignoredCount: 0,
          batch: batch,
        );
    expect(await celebrates(done('a')), isTrue);
    expect(await celebrates(done('a')), isFalse);
    expect(await celebrates(done('b')), isTrue);
    // Já estava importado, ou nada entrou.
    expect(await celebrates(done(null)), isFalse);
    expect(await celebrates(done('c', count: 0)), isFalse);
    addTearDown(privacy.close);
  });

  for (final width in [390.0, 1200.0]) {
    testWidgets('Revisão alterada pede confirmação ao fechar · $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 1400);
      addTearDown(tester.view.reset);
      final portfolio = _Portfolio();
      final importer = _Import();
      when(() => portfolio.state).thenReturn(const PortfolioState());
      ImportPreviewRowEntity row(
        String ticker,
        ImportMatchStatus status,
        ImportRowAction action,
      ) => ImportPreviewRowEntity(
        rowId: ticker,
        sheetName: 'Extrato',
        category: 'Compra',
        ticker: ticker,
        name: ticker,
        date: '2026-03-01',
        type: TransactionType.compra,
        assetClass: AssetClass.acoesBr,
        quantity: 1,
        unitPrice: 10,
        totalBrl: 10,
        feesBrl: 0,
        notes: '',
        matchStatus: status,
        action: action,
        reason: 'Motivo de $ticker',
      );
      when(() => importer.state).thenReturn(
        SmartImportReviewingProposal(
          fileName: 'extrato.csv',
          sourceLabel: 'CSV',
          usedAi: false,
          usedFallback: false,
          rows: [
            row('AAAA3', ImportMatchStatus.novo, ImportRowAction.importar),
            row('BBBB3', ImportMatchStatus.duplicado, ImportRowAction.ignorar),
          ],
        ),
      );
      when(importer.close).thenAnswer((_) async {});
      getIt
        ..registerFactory<FileExportBloc>(testFileExportBloc)
        ..registerFactory<SmartImportBloc>(() => importer);
      addTearDown(getIt.reset);
      await tester.pumpWidget(
        AppPortfolioScope.value(
          value: portfolio,
          child: BlocProvider(
            create: (_) => privacy,
            child: MaterialApp(
              theme: CntTheme.light(),
              home: Builder(
                builder: (context) => TextButton(
                  onPressed: () => SmartImportExportSheet.show(context),
                  child: const Text('Abrir'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();

      // O filtro mantém o número da linha do arquivo.
      await tester.tap(find.text('Repetidos').last);
      await tester.pumpAndSettle();
      expect(find.text('AAAA3'), findsNothing);
      expect(find.textContaining('Linha 2'), findsOneWidget);

      // O conteúdo troca num quadro, e a revisão continua como estava.
      await tester.tap(find.text('Exportar').first);
      await tester.pump();
      expect(find.textContaining('Linha 2'), findsNothing);
      final formats = tester.getRect(find.textContaining('Cinco abas'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.textContaining('Cinco abas')), formats);
      await tester.tap(find.text('Importar').first);
      await tester.pump();
      expect(find.text('AAAA3'), findsNothing);
      expect(find.textContaining('Linha 2'), findsOneWidget);
      expect(find.textContaining('Cinco abas'), findsNothing);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ignorar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Importar como distinta'));
      await tester.pumpAndSettle();
      verify(() => importer.add(any(that: isA<SmartImportRowUpdated>())))
          .called(1);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar revisando'));
      await tester.pumpAndSettle();
      expect(find.text('BBBB3'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descartar'));
      await tester.pumpAndSettle();
      expect(find.text('Arquivos da carteira'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
