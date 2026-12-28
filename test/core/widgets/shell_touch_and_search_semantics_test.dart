import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cnt_app.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Future<void> pumpShell(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => ThemeCubit(SharedDevicePreferences(prefs)),
          ),
          BlocProvider(
            create: (_) => PrivacyCubit(SharedDevicePreferences(prefs)),
          ),
        ],
        child: MediaQuery(
          data: MediaQueryData(size: size),
          child: MaterialApp(
            theme: CntTheme.light(),
            home: AppShell(
              currentIndex: 0,
              onSelectDestination: (_) {},
              onOpenCommandSearch: () {},
              body: const Center(child: Text('Conteúdo')),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'Mais suspende os toques na visualização incorporada até fechar',
    (tester) async {
      await pumpShell(tester, const Size(390, 844));
      bool covered() => tester
          .widget<ShellOverlayScope>(find.byType(ShellOverlayScope))
          .covered;
      expect(covered(), isFalse);
      await tester.tap(find.text('Mais'));
      await tester.pumpAndSettle();
      expect(covered(), isTrue);
      Navigator.of(tester.element(find.text('Mais seções'))).pop();
      await tester.pumpAndSettle();
      expect(covered(), isFalse);
    },
  );

  testWidgets('header e fechar de Mais medem pelo menos 44dp', (tester) async {
    await pumpShell(tester, const Size(390, 844));
    final handle = tester.ensureSemantics();

    final privacy = tester.getSize(findNamed('Ocultar valores pessoais'));
    expect(privacy.width, greaterThanOrEqualTo(44));
    expect(privacy.height, greaterThanOrEqualTo(44));

    final search = tester.getSize(findNamed('Buscar ativo ou seção'));
    expect(search.width, greaterThanOrEqualTo(44));
    expect(search.height, greaterThanOrEqualTo(44));

    await tester.tap(find.text('Mais'));
    await tester.pumpAndSettle();
    final close = tester.getSize(findNamed('Fechar').last);
    expect(close.width, greaterThanOrEqualTo(44));
    expect(close.height, greaterThanOrEqualTo(44));

    handle.dispose();
  });

  testWidgets('busca do header anuncia um único nome', (tester) async {
    await pumpShell(tester, const Size(1200, 900));
    final handle = tester.ensureSemantics();

    expect(findNamed('Buscar ativo ou seção'), findsOneWidget);
    expect(find.bySemanticsLabel('Buscar ativo ou seção...'), findsNothing);

    final shellTexts = tester.widgetList<Text>(find.byType(Text));
    for (final text in shellTexts) {
      final size = text.style?.fontSize;
      // A tecla do atalho e o nome do grupo são os únicos textos de 11 px.
      if (size == null ||
          text.style?.fontFamily == 'IBM Plex Mono' ||
          AppNavGroup.values.any((group) => group.label == text.data)) {
        continue;
      }
      expect(size, isNot(11));
    }

    handle.dispose();
  });
}
