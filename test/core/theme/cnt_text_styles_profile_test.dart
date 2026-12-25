import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('page headers stay readable on the canvas in both themes', () {
    for (final colors in [CntColors.light, CntColors.dark]) {
      for (final mobile in [false, true]) {
        final styles = CntTextStyles.fromColors(
          colors,
          sansFamily: 'IBM Plex Sans',
          monoFamily: 'IBM Plex Mono',
          isMobile: mobile,
        );
        final foreground = styles.headerTitle.color!;
        expect(foreground, colors.textPrimary);
        final luminances = [
          foreground.computeLuminance(),
          colors.canvas.computeLuminance(),
        ]..sort();
        final ratio = (luminances.last + 0.05) / (luminances.first + 0.05);
        expect(ratio, greaterThanOrEqualTo(4.5));
      }
    }
  });

  test('desktop typography profile meets editorial floors', () {
    final styles = CntTextStyles.fromColors(
      CntColors.dark,
      sansFamily: 'IBM Plex Sans',
      monoFamily: 'IBM Plex Mono',
    );

    expect(styles.pageTitle.fontSize, greaterThanOrEqualTo(22));
    expect(styles.sectionTitle.fontSize, greaterThanOrEqualTo(16));
    expect(styles.body.fontSize, greaterThanOrEqualTo(15));
    expect(styles.label.fontSize, greaterThanOrEqualTo(13));
    expect(styles.kpiValue.fontSize, greaterThanOrEqualTo(28));
    expect(styles.micro.fontSize, greaterThanOrEqualTo(12));
    expect(styles.chartAxis.fontSize, 11);
  });

  test('mobile typography profile meets larger floors', () {
    final styles = CntTextStyles.fromColors(
      CntColors.light,
      sansFamily: 'IBM Plex Sans',
      monoFamily: 'IBM Plex Mono',
      isMobile: true,
    );

    expect(styles.body.fontSize, greaterThanOrEqualTo(16));
    expect(styles.kpiValue.fontSize, greaterThanOrEqualTo(24));
    expect(styles.headerTitle.fontSize, greaterThanOrEqualTo(20));
    expect(styles.bottomBarLabel.fontSize, greaterThanOrEqualTo(13));
    expect(styles.label.fontSize, greaterThanOrEqualTo(14));
    expect(styles.micro.fontSize, greaterThanOrEqualTo(14));
    expect(styles.pageTitle.fontSize, greaterThanOrEqualTo(22));
  });
}
