import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, TextStyle> roles(CntTextStyles t) => {
    'posterXl': t.posterXl,
    'poster': t.poster,
    'posterSm': t.posterSm,
    'lead': t.lead,
    'figure': t.figure,
    'heading': t.heading,
    'hero': t.hero,
    'display': t.display,
    'pageTitle': t.pageTitle,
    'sectionTitle': t.sectionTitle,
    'kpi': t.kpi,
    'kpiSm': t.kpiSm,
    'body': t.body,
    'bodyStrong': t.bodyStrong,
    'label': t.label,
    'labelStrong': t.labelStrong,
    'caption': t.caption,
    'overline': t.overline,
    'command': t.command,
    'axis': t.axis,
    'kbd': t.kbd,
  };
  List<double?> sizes(CntTextStyles t) => [
    for (final style in roles(t).values) style.fontSize,
  ];
  const displayRoles = {
    'posterXl', 'poster', 'posterSm', 'lead', 'figure', 'heading', //
    'hero', 'display', 'pageTitle', 'sectionTitle',
  };

  test('títulos continuam legíveis no canvas dos dois temas', () {
    for (final colors in [CntColors.light, CntColors.dark]) {
      for (final mobile in [false, true]) {
        final styles = CntTextStyles.fromColors(colors, isMobile: mobile);
        final foreground = styles.pageTitle.color!;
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

  test('os vinte e um papéis têm o tamanho publicado', () {
    CntTextStyles of({bool isMobile = false, bool compact = false}) =>
        CntTextStyles.fromColors(
          CntColors.dark,
          isMobile: isMobile,
          compact: compact,
        );
    expect(sizes(of()), [
      208, 80, 60, 26, 28, 20, //
      48, 32, 24, 17, 26, 20, 15, 15, 13, 13, 12, 12, 17, 11, 11, //
    ]);
    expect(sizes(of(isMobile: true)), [
      120, 56, 44, 22, 24, 18, //
      36, 28, 22, 16, 22, 18, 16, 16, 14, 14, 13, 12, 17, 11, 11, //
    ]);
    // A densidade compacta tira 1 px de body, bodyStrong e label.
    expect(sizes(of(compact: true)), [
      208, 80, 60, 26, 28, 20, //
      48, 32, 24, 17, 26, 20, 14, 14, 12, 13, 12, 12, 17, 11, 11, //
    ]);
  });

  test('duas vozes: display com os três eixos, texto em Plex tabular', () {
    for (final mobile in [false, true]) {
      final styles = CntTextStyles.fromColors(
        CntColors.light,
        isMobile: mobile,
      );
      for (final MapEntry(:key, value: style) in roles(styles).entries) {
        expect(style.fontFeatures, CntTextStyles.tabular, reason: key);
        expect(style.color, isNotNull, reason: key);
        if (!displayRoles.contains(key)) {
          expect(
            style.fontFamily,
            key == 'kbd' ? 'IBM Plex Mono' : 'IBM Plex Sans',
          );
          continue;
        }
        expect(style.fontFamily, 'BricolageGrotesque');
        expect(style.fontSize, greaterThanOrEqualTo(16));
        final axes = {
          for (final axis in style.fontVariations!) axis.axis: axis.value,
        };
        expect(axes.keys, {'wght', 'opsz', 'wdth'});
        expect(
          axes['opsz'],
          math.min(style.fontSize!, CntTextStyles.maxOpticalSize),
          reason: key,
        );
        expect(axes['wdth'], key == 'hero' ? 96 : 100);
      }
    }
  });

  test('atSize leva o eixo opsz e a entreletra junto com o corpo', () {
    final style = CntTheme.darkTextStyles.display.atSize(54);
    expect(style.fontSize, 54);
    expect(style.letterSpacing, closeTo(-.015 * 54, 1e-9));
    expect(style.fontVariations, contains(const FontVariation('opsz', 54)));
    expect(style.fontVariations, hasLength(3));
  });

  test('atSize não passa do maior desenho da fonte', () {
    final style = CntTheme.darkTextStyles.display.atSize(150);
    expect(style.fontSize, 150);
    expect(style.fontVariations, contains(const FontVariation('opsz', 96)));
  });

  testWidgets('a escala da display para em 130%', (tester) async {
    for (final (scale, expected) in [(1.0, 10.0), (1.2, 12.0), (2.0, 13.0)]) {
      late TextScaler scaler;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Builder(
            builder: (context) {
              scaler = CntTextStyles.displayScaler(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(scaler.scale(10), closeTo(expected, 1e-9));
    }
  });

  testWidgets('cntText segue a densidade do tema', (tester) async {
    for (final compact in [false, true]) {
      late BuildContext context;
      await tester.pumpWidget(
        Theme(
          key: ValueKey(compact),
          data: CntTheme.withDensity(CntTheme.dark(), compact: compact),
          child: Builder(
            builder: (inner) {
              context = inner;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(context.cntText.body.fontSize, compact ? 14 : 15);
      expect(context.cntDensity.cardPadding, compact ? 16 : 20);
      expect(context.cntText, same(context.cntText));
    }
  });
}
