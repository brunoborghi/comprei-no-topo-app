import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../support/transfer_fixture.dart';

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Import extends MockBloc<SmartImportEvent, SmartImportState>
    implements SmartImportBloc {}

class _Search extends MockBloc<MarketSearchEvent, MarketSearchState>
    implements MarketSearchBloc {}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  Future<void> host(
    WidgetTester tester,
    Size size,
    bool dark,
    Widget Function(BuildContext) child,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final portfolio = _Portfolio();
    when(() => portfolio.state)
        .thenReturn(const PortfolioState(ownerId: 'fixture'));
    when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: portfolio,
        child: MaterialApp(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          home: Scaffold(body: Builder(builder: child)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final dark in [false, true]) {
    testWidgets('V15 from search: pop command, open Import and resize $dark', (
      tester,
    ) async {
      final import = _Import();
      when(() => import.state).thenReturn(const SmartImportIdle());
      when(() => import.stream).thenAnswer((_) => const Stream.empty());
      when(() => import.close()).thenAnswer((_) async {});
      getIt.registerFactory<FileExportBloc>(testFileExportBloc);
      addTearDown(() => getIt.unregister<FileExportBloc>());
      getIt.registerFactory<SmartImportBloc>(() => import);
      addTearDown(() => getIt.unregister<SmartImportBloc>());
      await host(
        tester,
        const Size(360, 640),
        dark,
        (context) => TextButton(
          onPressed: () => CntCommandBar.show(context),
          child: const Text('Buscar'),
        ),
      );
      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Importar');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Importar ou exportar carteira'));
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(432, 532);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Selecionar arquivo'), findsOneWidget);
    });
    testWidgets(
      'V04 baseline reproducer: initial sale quantity is empty $dark',
      (tester) async {
        final search = _Search();
        when(() => search.state).thenReturn(const MarketSearchState());
        when(() => search.stream).thenAnswer((_) => const Stream.empty());
        when(() => search.close()).thenAnswer((_) async {});
        getIt.registerFactory<MarketSearchBloc>(() => search);
        addTearDown(() => getIt.unregister<MarketSearchBloc>());
        await host(
          tester,
          const Size(1200, 900),
          dark,
          (context) => TextButton(
            onPressed: () => QuickComposerSheet.show(
              context,
              initialTxType: TransactionType.venda,
            ),
            child: const Text('Abrir venda'),
          ),
        );
        await tester.tap(find.text('Abrir venda'));
        await tester.pumpAndSettle();
        final field = find.descendant(
          of: find
              .ancestor(
                of: find.text('Quantidade'),
                matching: find.byType(CntFieldWell),
              )
              .first,
          matching: find.byType(TextField),
        );
        expect(tester.widget<TextField>(field).controller!.text, isEmpty);
      },
    );
  }
}
