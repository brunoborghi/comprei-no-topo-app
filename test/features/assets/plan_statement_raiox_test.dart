import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/plan_statement_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../support/cume_widths.dart';

/// O Raio-X do plano com o destino do extrato que o app compõe.
void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  final button = find.byKey(const Key('plan_statement_button'));

  Future<void> show(
    WidgetTester tester,
    RaioXPreviewKind kind, {
    bool masked = false,
  }) async {
    await showCume(
      tester,
      RaioXPreview(key: ValueKey(kind), kind: kind, answer: RaioXAnswer.empty),
      (width: 390, scale: 1, dark: false, masked: masked),
      height: 1800,
    );
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  }

  testWidgets('em cotas: enviar o extrato é a única ação', (tester) async {
    await show(tester, RaioXPreviewKind.plan);
    expect(find.byType(SecurityRaioXPane), findsOneWidget);
    expect(find.text('Registrar'), findsNothing);
    expect(find.text('Configurar curva'), findsNothing);
    // O mesmo destino que o app compõe em portfolio_scope.
    expect(tester.widget<CntButton>(button).onPressed, isNotNull);
    expect(
      tester.element(button).read<AssetDestinations>().planStatement,
      PlanStatementSheet.show,
    );
  });

  testWidgets('mostra cotas, cota com quatro casas e competência', (
    tester,
  ) async {
    await show(tester, RaioXPreviewKind.plan);
    expect(find.text('Cotas'), findsOneWidget);
    expect(find.text('Cota do plano'), findsOneWidget);
    expect(find.textContaining('1,2345', findRichText: true), findsWidgets);
    expect(find.text('Competência'), findsOneWidget);
    expect(find.text('nov/2026'), findsOneWidget);
  });

  testWidgets('valores ocultos: a cota pública fica, a quantidade some', (
    tester,
  ) async {
    await show(tester, RaioXPreviewKind.plan, masked: true);
    expect(find.textContaining('1,2345', findRichText: true), findsWidgets);
    expect(find.textContaining('10.000'), findsNothing);
    expect(find.textContaining('12.345'), findsNothing);
  });

  testWidgets('em reais: o extrato entra ao lado de Registrar', (tester) async {
    await show(tester, RaioXPreviewKind.planInReais);
    expect(find.text('Registrar'), findsOneWidget);
    expect(button, findsOneWidget);
    expect(find.text('Competência'), findsNothing);
  });

  testWidgets('cota ausente ou antiga pede o extrato', (tester) async {
    await show(tester, RaioXPreviewKind.planMissing);
    expect(find.textContaining('Envie o extrato do plano'), findsOneWidget);
    expect(find.text('Registrar'), findsNothing);
    await show(tester, RaioXPreviewKind.planOutdated);
    expect(find.text('Cota desatualizada'), findsOneWidget);
  });

  testWidgets('outros ativos não oferecem o extrato', (tester) async {
    await show(tester, RaioXPreviewKind.bond);
    expect(button, findsNothing);
  });
}
