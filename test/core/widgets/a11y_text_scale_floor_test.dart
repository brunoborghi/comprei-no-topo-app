import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('effective text scale uses the max of system and user preference', () {
    expect(effectiveTextScale(systemScale: 1.0, userTextScale: 200), 2.0);
    expect(effectiveTextScale(systemScale: 1.5, userTextScale: 115), 1.5);
  });

  testWidgets(
    'shell header, bottom bar and KPI remain visible at 200 percent text',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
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
            BlocProvider(
              create: (_) => A11yCubit(SharedDevicePreferences(prefs)),
            ),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              textScaler: TextScaler.linear(2),
            ),
            child: MaterialApp(
              theme: CntTheme.light(),
              home: AppShell(
                currentIndex: 0,
                onSelectDestination: (_) {},
                body: Padding(
                  padding: const EdgeInsets.all(12),
                  child: CntSectionCard(
                    title: 'Patrimônio',
                    child: Text(
                      'R\$ 128.450,90',
                      style: CntTheme.darkTextStyles.kpiValue,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Visão Geral'), findsOneWidget);
      expect(find.text('Início'), findsOneWidget);
      expect(find.text('R\$ 128.450,90'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final header = tester.getRect(find.text('Visão Geral'));
      final tab = tester.getRect(find.text('Início'));
      final kpi = tester.getRect(find.text('R\$ 128.450,90'));
      expect(header.height, greaterThan(0));
      expect(tab.height, greaterThan(0));
      expect(kpi.height, greaterThan(0));
    },
  );
}
