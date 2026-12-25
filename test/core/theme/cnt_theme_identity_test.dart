import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('light chrome is graphite and content text is not used on the sidebar', () {
    expect(CntColors.light.chrome, const Color(0xFF16141A));
    expect(CntColors.light.sidebar, const Color(0xFF16141A));
    expect(CntColors.light.chromeText, isNot(CntColors.light.textPrimary));
    expect(CntColors.light.chromeText, const Color(0xFFF4F4F5));
    expect(CntColors.light.canvas, Colors.white);
    expect(CntColors.light.surface, CntColors.light.canvas);
    expect(CntColors.light.card, CntColors.light.canvas);
    expect(CntColors.dark.canvas, const Color(0xFF101114));
  });
}
