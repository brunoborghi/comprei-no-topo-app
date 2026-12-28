import 'package:comprei_no_topo_app/app/router/missing_page.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('endereço inexistente explica e leva à Visão geral', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/inexistente',
      errorBuilder: (_, _) => const MissingPage(),
      routes: [
        GoRoute(path: '/visao-geral', builder: (_, _) => const Text('destino')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: CntTheme.dark(), routerConfig: router),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nada por aqui. Nem topo, nem fundo.'), findsOneWidget);
    expect(find.textContaining('Página não encontrada'), findsOneWidget);
    expect(find.textContaining('GoException'), findsNothing);
    await tester.tap(find.text('Ir para a Visão geral'));
    await tester.pumpAndSettle();
    expect(find.text('destino'), findsOneWidget);
  });
}
