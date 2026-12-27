import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('chrome claro no tema claro e grafite só no painel da marca', () {
    final light = CntColors.light, dark = CntColors.dark;
    expect(light.canvas, const Color(0xFFF5F5F8));
    expect(light.card, Colors.white);
    expect(light.surface, light.card);
    expect(light.chrome, const Color(0xFFE7E7EC));
    expect(light.sidebar, light.chrome);
    expect(light.chromeText, light.textPrimary);
    expect(light.graphite, same(dark));
    expect(dark.canvas, const Color(0xFF0E0E12));
    expect(dark.chrome, const Color(0xFF08080B));
    expect(dark.graphite, same(dark));
    expect(
      CntColors.lightHighContrast.graphite,
      same(CntColors.darkHighContrast),
    );
  });

  test('copyWith e lerp preservam todos os papéis', () {
    final light = CntColors.light, dark = CntColors.dark;
    final copy = dark.copyWith(primary: Colors.white);
    expect(copy.primary, Colors.white);
    expect(copy.pin, dark.pin);
    expect(copy.assetClass, dark.assetClass);
    expect(dark.lerp(light, 0).overlay, dark.overlay);
    expect(dark.lerp(light, 1).overlay, light.overlay);
    expect(dark.lerp(light, 1).sequential, light.sequential);
    expect(dark.lerp(light, 1).assetClass, light.assetClass);
  });

  test('indicadores e tinta dos gráficos seguem o tema', () {
    for (final theme in [CntTheme.dark(), CntTheme.light()]) {
      final c = theme.extension<CntColors>()!;
      final chart = theme.extension<CntChartTheme>()!;
      expect(chart.indicators['up'], c.positive);
      expect(chart.indicators['ema9'], c.assetClassColor('BDRs'));
      expect(chart.indicators['ema21'], c.assetClassColor('Tesouro'));
      expect(chart.indicatorDot('bollinger')!.a, 1);
      expect(chart.inkOn(c.card), c.textPrimary);
      expect(chart.inkOn(c.primary), isNot(c.textPrimary));
    }
  });
}
