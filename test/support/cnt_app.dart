import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PrivacyCubit> testPrivacy() async {
  SharedPreferences.setMockInitialValues({});
  return PrivacyCubit(
    SharedDevicePreferences(await SharedPreferences.getInstance()),
  );
}

/// Um componente no canto da tela, com a largura dada. Com [readings], os
/// gráficos mostram a leitura em frase.
Widget cntApp(
  Widget child, {
  required PrivacyCubit privacy,
  double width = 600,
  double scale = 1,
  bool still = false,
  bool readings = false,
  ThemeData? theme,
  Size screen = const Size(1200, 800),
}) => BlocProvider<PrivacyCubit>.value(
  value: privacy,
  child: CntReadings(
    shown: readings,
    child: MaterialApp(
      theme: theme ?? CntTheme.dark(),
      builder: (context, app) => MediaQuery(
        data: MediaQueryData(
          size: screen,
          textScaler: TextScaler.linear(scale),
          disableAnimations: still,
        ),
        child: app!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: Align(alignment: Alignment.topLeft, child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// O controle que o leitor de tela chama de [name]. Nos botões de ícone, o nome
/// vem do texto de ajuda.
Finder findNamed(String name) => find.byElementPredicate((element) {
  if (element is! RenderObjectElement) return false;
  final node = element.renderObject.debugSemantics;
  return node != null &&
      (node.label.isEmpty ? node.tooltip : node.label) == name;
}, description: 'controle chamado "$name"');

/// Se o desenho do `CntChartFrame` [chart] já se abriu inteiro. Falso durante a
/// entrada.
bool plotRevealed(WidgetTester tester, Finder chart) {
  final plot = find.descendant(
    of: chart,
    matching: find.byKey(const ValueKey('cnt-plot')),
  );
  final clip = tester.widget<ClipPath>(
    find.descendant(of: plot, matching: find.byType(ClipPath)).first,
  );
  final size = tester.getSize(plot);
  return clip.clipper!.getClip(size).getBounds().right > size.width;
}
