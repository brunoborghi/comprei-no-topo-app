import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final width in [320.0, 1024.0]) {
    testWidgets('Primeiro acesso sem registros, em $width', (tester) async {
      tester.view.physicalSize = Size(width, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                const Scaffold(body: CntEmptyPortfolioState.start()),
          ),
          GoRoute(
            path: '/explorar',
            builder: (_, _) => const Scaffold(body: Text('Catálogo de ativos')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: width < 500 ? CntTheme.dark() : CntTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(width < 500 ? 2 : 1)),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<CntPinArt>(find.byType(CntPinArt)).scene,
        CntPinScene.inicio,
      );
      // Com largura, a arte fica ao lado das opções. No celular, acima.
      final art = tester.getRect(find.byType(CntPinArt));
      final option = tester.getRect(find.text('Registrar'));
      expect(art.right < option.left, width >= 920);
      expect(art.bottom < option.top, width < 920);
      expect(find.text('Registrar'), findsOneWidget);
      expect(find.text('Importar'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Explorar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Explorar'));
      await tester.pumpAndSettle();
      expect(find.text('Catálogo de ativos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
