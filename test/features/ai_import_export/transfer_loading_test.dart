import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_report_loading.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/transfer_fixture.dart';
import '../../support/pump_loading.dart';

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Import extends MockBloc<SmartImportEvent, SmartImportState>
    implements SmartImportBloc {}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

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
                .widget<OutlinedButton>(
                  find.widgetWithText(OutlinedButton, 'Exportar').first,
                )
                .onPressed,
            isNull,
          );
        }
        final bar = find.byType(CntTopProgress);
        expect(bar, findsOneWidget);
        expect(tester.getTopLeft(bar), Offset.zero);
        expect(tester.getSize(bar).width, width);
        expect(
          tester.getTopLeft(find.text('Arquivos da carteira')).dy,
          greaterThan(tester.getBottomLeft(bar).dy),
        );
        if (state is SmartImportApplyingBatch) {
          expect(tester.widget<CntTopProgress>(bar).value, .25);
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
          await tester.drag(find.byType(TabBarView), Offset(width * .8, 0));
          await tester.pumpAndSettle();
          expect(currentTab(), 0);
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
}
