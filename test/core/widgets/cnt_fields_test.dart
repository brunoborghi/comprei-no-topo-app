import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final dark in [false, true]) {
    for (final highContrast in [false, true]) {
      testWidgets(
        'Foco, erro e correção sem deslocar o valor · escuro=$dark contraste=$highContrast',
        (tester) async {
          final theme = dark
              ? CntTheme.dark(highContrast: highContrast)
              : CntTheme.light(highContrast: highContrast);
          final c = theme.extension<CntColors>()!;
          final error = ValueNotifier<String?>(null);
          addTearDown(error.dispose);
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ValueListenableBuilder<String?>(
                    valueListenable: error,
                    builder: (context, value, _) => CntFieldPair(
                      first: CntFieldWell(
                        label: 'Preço unitário',
                        errorText: value,
                        prefixText: r'R$',
                        helperText: 'Valor em reais.',
                        child: TextField(
                          decoration: CntFieldWell.innerDecoration(context),
                        ),
                      ),
                      second: CntFieldWell(
                        label: 'Quantidade',
                        suffixText: 'un',
                        child: TextField(
                          decoration: CntFieldWell.innerDecoration(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          final input = find.byType(TextField).first;
          final initial = tester.getRect(input);
          final surface = find
              .descendant(
                of: find.byType(CntFieldWell).first,
                matching: find.byType(AnimatedContainer),
              )
              .first;
          BorderSide edge() {
            final decoration =
                tester.widget<AnimatedContainer>(surface).foregroundDecoration!
                    as ShapeDecoration;
            return (decoration.shape as OutlinedBorder).side;
          }

          expect(edge().width, 1);
          expect(tester.getSize(surface).height, greaterThanOrEqualTo(40));
          await tester.tap(input);
          await tester.pumpAndSettle();
          expect(edge(), BorderSide(color: c.primary, width: 2));
          expect(tester.getRect(input), initial);
          expect(find.text('Valor em reais.'), findsOneWidget);
          error.value = 'Confira o preço.';
          await tester.pumpAndSettle();
          expect(edge(), BorderSide(color: c.negative, width: 2));
          expect(find.byIcon(LucideIcons.circleAlert), findsOneWidget);
          expect(find.text('Valor em reais.'), findsNothing);
          expect(find.text('Confira o preço.'), findsOneWidget);
          expect(tester.getRect(input), initial);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(edge().color, c.negative);
          expect(
            tester
                .widget<EditableText>(find.byType(EditableText).last)
                .focusNode
                .hasFocus,
            isTrue,
          );
          error.value = null;
          await tester.pumpAndSettle();
          expect(edge().width, 1);
          expect(find.byIcon(LucideIcons.circleAlert), findsNothing);
          final style = theme.inputDecorationTheme;
          expect(style.focusedErrorBorder!.borderSide.color, c.negative);
          expect(style.focusedBorder!.borderSide.color, c.focus);
        },
      );
    }
  }

  testWidgets(
    'Texto ampliado empilha campos e mantém o valor bloqueado legível',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: CntTheme.dark(),
          home: const Scaffold(
            body: MediaQuery(
              data: MediaQueryData(
                size: Size(320, 720),
                textScaler: TextScaler.linear(2),
              ),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CntFieldPair(
                  first: CntSelectField<String>(
                    label: 'Moeda',
                    value: 'BRL',
                    options: {'BRL': 'Real brasileiro'},
                    onChanged: null,
                  ),
                  second: CntFieldWell(
                    label: 'Taxa anual',
                    suffixText: '% a.a.',
                    errorText: 'Use um valor entre 0 e 500.',
                    child: TextField(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byIcon(LucideIcons.lock), findsOneWidget);
      expect(find.byIcon(LucideIcons.chevronDown), findsNothing);
      expect(
        tester.getTopLeft(find.text('Taxa anual')).dy,
        greaterThan(tester.getBottomLeft(find.text('Real brasileiro')).dy),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
