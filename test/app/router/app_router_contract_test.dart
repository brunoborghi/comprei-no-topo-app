import 'package:comprei_no_topo_app/app/router/app_router.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// O arranjo da navegação muda só a exibição: aqui ficam os ramos e os
/// endereços, que não dependem dele.
void main() {
  test('os ramos do roteador seguem a ordem de AppDestination', () {
    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    final shell = router.configuration.routes
        .whereType<StatefulShellRoute>()
        .single;
    expect(
      [
        for (final branch in shell.branches)
          (branch.routes.single as GoRoute).path,
      ],
      [for (final item in AppDestination.values) item.path],
    );
    expect(
      [for (final item in AppDestination.values) item.id],
      [
        'visao-geral',
        'bussola',
        'ativos',
        'proventos',
        'extrato',
        'risco',
        'mercado',
        'noticias',
        'explorar',
        'fire',
        'travessia',
        'ir',
        'pendencias',
        'admin',
      ],
    );
  });

  testWidgets('os endereços antigos continuam levando à tela certa', (
    tester,
  ) async {
    final router = AppRouter.createRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    for (final MapEntry(key: from, value: to) in {
      '/assets': '/ativos',
      '/assets?ticker=WEGE3': '/ativos?ticker=WEGE3',
      '/market?symbol=IBOV': '/mercado?symbol=IBOV',
      '/explore?tab=buscador': '/explorar?tab=buscador',
      '/dividends': '/proventos',
      '/dividends?tab=extrato': '/extrato',
      '/proventos?month=2026-12': '/extrato?month=2026-12',
      '/travessia?tab=renda': '/travessia?tab=renda',
    }.entries) {
      final match = await router.routeInformationParser
          .parseRouteInformationWithDependencies(
            RouteInformation(uri: Uri.parse(from)),
            context,
          );
      expect(match.uri.toString(), to, reason: from);
    }
  });
}
