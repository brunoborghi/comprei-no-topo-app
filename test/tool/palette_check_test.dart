import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_palette.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/design/palette_check.dart';

/// Pares abaixo do limite com os valores de `tokens.md`, registrados em
/// "Desvios" de `ds-cume`. A lista só pode diminuir: um par corrigido que
/// continue aqui também falha.
const _known = <String>{};

Map<String, int> _argb(Map<String, Color> colors) => {
  for (final MapEntry(:key, :value) in colors.entries) key: value.toARGB32(),
};

List<PaletteIssue> _theme(String name, CntColors c) {
  final surfaces = _argb({
    'canvas': c.canvas,
    'surface': c.surface,
    'card': c.card,
    'elevated': c.elevated,
    'overlay': c.overlay,
    'fieldWell': c.fieldWell,
  });
  final card = c.card.toARGB32();
  final tones = {
    'primary': c.primary,
    'positive': c.positive,
    'negative': c.negative,
    'warning': c.warning,
    'info': c.info,
  };
  final soft = {
    'primary': c.primarySoft,
    'positive': c.positiveSoft,
    'negative': c.negativeSoft,
    'warning': c.warningSoft,
    'info': c.infoSoft,
  };
  final chart = CntChartTheme.fromColors(c);
  return [
    ...checkContrast(
      name,
      _argb({
        'textPrimary': c.textPrimary,
        'textSecondary': c.textSecondary,
        'primaryHover': c.primaryHover,
        ...tones,
      }),
      surfaces,
      minimum: textContrast,
    ),
    // Sobre `elevated` a regra é usar `textSecondary` (tokens.md 3.1).
    ...checkContrast(
      name,
      _argb({'textTertiary': c.textTertiary}),
      {...surfaces}..remove('elevated'),
      minimum: textContrast,
    ),
    for (final MapEntry(key: ground, value: base) in {
      ...surfaces,
      'chrome': c.chrome.toARGB32(),
    }.entries)
      for (final MapEntry(:key, :value) in tones.entries)
        ...checkContrast(
          '$name em $ground',
          _argb({key: value}),
          _argb({'${key}Soft': soft[key]!}),
          minimum: textContrast,
          base: base,
        ),
    ...checkContrast(
      '$name em card',
      _argb({'primary': c.primary}),
      _argb({'primarySoftHover': c.primarySoftHover}),
      minimum: textContrast,
      base: card,
    ),
    ...checkContrast(
      name,
      _argb({
        'chromeText': c.chromeText,
        'chromeMuted': c.chromeMuted,
        'chromeFaint': c.chromeFaint,
      }),
      _argb({'chrome': c.chrome, 'chromeElevated': c.chromeElevated}),
      minimum: textContrast,
    ),
    ...checkContrast(
      name,
      _argb({'chromeText': c.chromeText}),
      _argb({'chromeActiveBg': c.chromeActiveBg}),
      minimum: textContrast,
      base: c.chrome.toARGB32(),
    ),
    ...checkContrast(
      name,
      _argb({'textOnPrimary': c.textOnPrimary}),
      _argb({
        'primaryButtonBg': c.primaryButtonBg,
        'primaryButtonHover': c.primaryButtonHover,
        'primaryButtonPressed': c.primaryButtonPressed,
        'dangerButtonBg': c.dangerButtonBg,
        'dangerButtonHover': c.dangerButtonHover,
        'dangerButtonPressed': c.dangerButtonPressed,
      }),
      minimum: textContrast,
    ),
    ...checkContrast(
      name,
      _argb({'onPrimary': c.onPrimary}),
      _argb({'primary': c.primary, 'negative': c.negative}),
      minimum: textContrast,
    ),
    // Marcas: borda de controle, foco, alfinete e cores de dado.
    ...checkContrast(
      name,
      _argb({'borderControl': c.borderControl, 'focus': c.focus}),
      surfaces,
      minimum: markContrast,
    ),
    ...checkContrast(
      name,
      _argb({
        'focusOnChrome': c.focusOnChrome,
        'chromeActiveBar': c.chromeActiveBar,
      }),
      _argb({'chrome': c.chrome}),
      minimum: markContrast,
    ),
    ...checkContrast(
      name,
      _argb({
        'pin': c.pin,
        ...c.assetClass,
        for (final MapEntry(:key, :value) in c.benchmark.entries)
          'índice $key': value,
        for (final key in [
          'ema9',
          'ema21',
          'sma50',
          'sma200',
          'rsi',
          'macd',
          'macdSignal',
          'horizontalLine',
          'trendLine',
        ])
          'indicador $key': chart.indicators[key]!,
      }),
      _argb({'card': c.card}),
      minimum: markContrast,
    ),
    ...checkDistances(name, _argb(c.assetClass)),
    for (final (scale, steps) in [
      ('sequential', c.sequential),
      ('diverging', c.diverging),
      ('gainLoss', c.gainLoss),
    ])
      for (final (i, step) in steps.indexed)
        ...checkContrast(
          name,
          _argb({'tinta': chart.inkOn(step)}),
          _argb({'$scale ${i + 1}': step}),
          minimum: textContrast,
        ),
  ];
}

/// O palco é um gradiente: os textos e as marcas passam em cada parada, também
/// sob a área do gráfico e a faixa do ano.
List<PaletteIssue> _stage() {
  final c = CntColors.stage;
  final band = CntChartTheme.fromColors(c).readBand;
  final grounds = {
    for (final (i, color) in CntColors.stageGround.indexed) ...{
      'parada ${i + 1}': color,
      'parada ${i + 1} sob a área': Color.alphaBlend(
        c.primary.withValues(alpha: CntChartTheme.zoneFill),
        Color.alphaBlend(band, color),
      ),
    },
  };
  return [
    ...checkContrast(
      'palco',
      _argb({
        'textPrimary': c.textPrimary,
        'textSecondary': c.textSecondary,
        'primary': c.primary,
      }),
      _argb(grounds),
      minimum: textContrast,
    ),
    ...checkContrast(
      'palco',
      _argb({
        'textTertiary': c.textTertiary,
        'positive': c.positive,
        'warning': c.warning,
      }),
      _argb(grounds),
      minimum: markContrast,
    ),
  ];
}

/// Texto sobre o passo 7 de cada rampa, pela regra de tokens.md 2.
List<PaletteIssue> _solids() {
  const inkInDark = {'amber', 'yellow', 'cyan', 'orange', 'lime'};
  const inkInLight = {'yellow'};
  const white = 0xFFFFFFFF, ink = 0xFF0E0E12;
  return [
    for (final MapEntry(:key, :value) in CntPalette.ramps.entries)
      if (key != 'neutral')
        for (final (theme, steps) in [
          ('escuro', value.dark),
          ('claro', value.light),
        ])
          ...checkContrast(
            '$theme, passo 7',
            {
              'texto':
                  (theme == 'escuro' ? inkInDark : inkInLight).contains(key)
                  ? ink
                  : white,
            },
            {key: steps[6].toARGB32()},
            minimum: textContrast,
          ),
  ];
}

void main() {
  group('Conta', () {
    test('contraste da WCAG em casos conhecidos', () {
      expect(contrast(0xFF000000, 0xFFFFFFFF), closeTo(21, 1e-9));
      expect(contrast(0xFFFFFFFF, 0xFFFFFFFF), 1);
      expect(contrast(0xFF767676, 0xFFFFFFFF), closeTo(4.54, .005));
      expect(contrast(0xFF777777, 0xFFFFFFFF), lessThan(textContrast));
    });

    test('OKLab dos primários e do branco', () {
      void near(int color, Vec3 expected) {
        final lab = oklab(linearRgb(color));
        expect(lab.$1, closeTo(expected.$1, .001));
        expect(lab.$2, closeTo(expected.$2, .001));
        expect(lab.$3, closeTo(expected.$3, .001));
      }

      near(0xFFFFFFFF, (1, 0, 0));
      near(0xFFFF0000, (.628, .225, .126));
      near(0xFF00FF00, (.866, -.234, .179));
      near(0xFF0000FF, (.452, -.032, -.312));
    });

    test('a simulação mantém o cinza e aproxima vermelho e verde', () {
      for (final vision in Vision.values) {
        expect(distance(0xFF808080, 0xFF808080, vision), 0);
        final gray = simulate(linearRgb(0xFF808080), vision);
        expect(gray.$1, closeTo(gray.$2, 1e-5));
        expect(gray.$2, closeTo(gray.$3, 1e-5));
      }
      const red = 0xFFCB4B4B, green = 0xFF6E7F2A;
      final normal = distance(red, green);
      expect(distance(red, green, Vision.deuteranopia), lessThan(normal / 2));
      expect(distance(red, green, Vision.protanopia), lessThan(normal));
    });

    test('mistura de transparência', () {
      expect(blend(0xFF123456, 0xFFFFFFFF), 0xFF123456);
      expect(blend(0x00123456, 0xFFFFFFFF), 0xFFFFFFFF);
      expect(blend(0x80000000, 0xFFFFFFFF), 0xFF7F7F7F);
    });

    test('a paleta de classes anterior é reprovada', () {
      final issues = checkDistances('antes', {
        'Ações BR': 0xFFA78BFA,
        'Stocks EUA': 0xFF60A5FA,
        'Renda Fixa': 0xFF818CF8,
      });
      expect(
        issues.map((i) => i.id),
        containsAll([
          'antes: Ações BR × Stocks EUA (deuteranopia)',
          'antes: Ações BR × Renda Fixa (protanopia)',
        ]),
      );
      expect(
        checkContrast(
          'antes',
          {'cinza': 0xFF777777},
          {'branco': 0xFFFFFFFF},
          minimum: textContrast,
        ),
        hasLength(1),
      );
    });
  });

  test('toda classe de ativo tem cor própria nos quatro temas', () {
    for (final c in [
      CntColors.dark,
      CntColors.light,
      CntColors.darkHighContrast,
      CntColors.lightHighContrast,
    ]) {
      expect(c.assetClass.keys.toSet(), {
        for (final item in AssetClass.values) item.label,
      });
      expect(c.assetClass.values.toSet(), hasLength(AssetClass.values.length));
    }
  });

  test('rampas têm doze passos por tema', () {
    expect(CntPalette.ramps, hasLength(13));
    for (final ramp in CntPalette.ramps.values) {
      expect(ramp.dark, hasLength(12));
      expect(ramp.light, hasLength(12));
    }
  });

  test('a paleta do tema passa nas regras, fora as exceções registradas', () {
    final issues = [
      ..._theme('escuro', CntColors.dark),
      ..._theme('claro', CntColors.light),
      ..._theme('escuro AC', CntColors.darkHighContrast),
      ..._theme('claro AC', CntColors.lightHighContrast),
      ..._theme('Travessia escuro', CntColors.journeyDark),
      ..._theme('Travessia claro', CntColors.journeyLight),
      ..._theme('palco', CntColors.stage),
      ..._stage(),
      ..._solids(),
    ];
    String line(PaletteIssue i) =>
        '${i.id} = ${i.value.toStringAsFixed(3)}, mínimo ${i.minimum}';
    final found = {for (final issue in issues) issue.id};
    expect(
      issues.where((i) => !_known.contains(i.id)).map(line),
      isEmpty,
      reason: 'Pares novos abaixo do limite',
    );
    expect(
      _known.difference(found),
      isEmpty,
      reason: 'Exceções já corrigidas: retire da lista',
    );
  });
}
