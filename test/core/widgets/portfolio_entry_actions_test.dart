import 'package:comprei_no_topo_app/core/preferences/app_density_preference.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Densidade conserva o contrato do perfil e o padrão local', () {
    for (final option in AppDensityPreference.values) {
      expect(AppDensityPreference.fromContract(option.value), option);
    }
    for (final value in [null, '', 'desconhecida']) {
      expect(
        AppDensityPreference.fromContract(value),
        AppDensityPreference.confortavel,
      );
    }
  });

  for (final dark in [true, false]) {
    for (final width in [390.0, 768.0, 1200.0, 1440.0]) {
      testWidgets('Ações da carteira em página e guia · $width escuro=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 920);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final received = <String>[];
        late BuildContext origin;
        void accept(BuildContext context, String name) {
          expect(context.mounted, isTrue);
          expect(ModalRoute.of(context), same(ModalRoute.of(origin)));
          received.add(name);
        }

        await tester.pumpWidget(
          MaterialApp(
            theme: dark ? CntTheme.dark() : CntTheme.light(),
            home: PortfolioEntryActions(
              compose: (context) => accept(context, 'Registrar'),
              importData: (context) => accept(context, 'Importar'),
              child: Builder(
                builder: (context) {
                  origin = context;
                  return const Scaffold(body: CntEmptyPortfolioState.start());
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final dialog in [false, true]) {
          for (final label in ['Registrar', 'Importar']) {
            if (dialog) {
              CntEmptyPortfolioState.showGuide(origin);
              await tester.pumpAndSettle();
            }
            final target = dialog
                ? find.descendant(
                    of: find.byType(Dialog),
                    matching: find.text(label),
                  )
                : find.text(label);
            await tester.ensureVisible(target);
            await tester.pumpAndSettle();
            await tester.tap(target);
            await tester.pumpAndSettle();
            expect(find.byType(Dialog), findsNothing);
            expect(tester.takeException(), isNull);
          }
        }
        expect(received, ['Registrar', 'Importar', 'Registrar', 'Importar']);
      });
    }
  }
}
