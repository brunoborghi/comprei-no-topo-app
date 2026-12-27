import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/theme_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/app_shell.dart';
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

  testWidgets('search, privacy and tabs expose accessible names', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final handle = tester.ensureSemantics();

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
          data: const MediaQueryData(size: Size(390, 844)),
          child: MaterialApp(
            theme: CntTheme.light(),
            home: AppShell(
              currentIndex: 0,
              onSelectDestination: (_) {},
              body: const Center(child: Text('Conteúdo')),
            ),
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Buscar ativo ou seção'), findsOneWidget);
    expect(find.bySemanticsLabel('Ocultar valores pessoais'), findsOneWidget);
    expect(tester.getSemantics(find.text('Início')).label, contains('Início'));
    expect(tester.getSemantics(find.text('Ativos')).label, contains('Ativos'));
    expect(tester.getSemantics(find.text('Mais')).label, contains('Mais'));

    handle.dispose();
  });
}
